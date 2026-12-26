"""Build the cobblestone height map that Shaders.metal uses for stone relief.

The method follows a stone segmentation idea: the height comes from the
shape of each stone, not from the brightness of a texel. Steps:

1. Load the vanilla 16x16 cobblestone texture and treat it as periodic, so a
   stone cut by the block edge continues into the next block.
2. Upsample and smooth the brightness. Local maxima are stone centres.
3. Grow the stones with a periodic watershed (priority flood) from those
   centres. The seams between stones and the darkest texels become grout.
4. Per stone, the distance to its edge gives a rounded bevel and a flat,
   slightly raised core. Grout sits at zero.
5. Write the result as a 64x64 uchar table between the markers in
   Shaders.metal, and as raw bytes for the mod, which carves the block mesh
   with it. Mossy cobblestone uses the same stone layout.

Only numpy and Pillow are needed. Run from the project root:

    ./.venv/bin/python scripts/gen_cobble_height.py [--preview out.png]
"""

import argparse
import heapq
import io
import zipfile
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SHADER = ROOT / "native/Shaders.metal"
MESH_TABLE = ROOT / "src/main/resources/assets/m3render/cobble_height.bin"
CLIENT_JAR = Path.home() / "Library/Application Support/minecraft/versions/1.21.4/1.21.4.jar"
TEXTURE = "assets/minecraft/textures/block/cobblestone.png"
BEGIN = "// BEGIN GENERATED cobble height (scripts/gen_cobble_height.py)"
END = "// END GENERATED cobble height"

UP = 4          # samples per texel, 16 * 4 = 64 per block
RES = 16 * UP


def load_gray():
    with zipfile.ZipFile(CLIENT_JAR) as jar:
        img = Image.open(io.BytesIO(jar.read(TEXTURE))).convert("RGB")
    return np.asarray(img, dtype=np.float32).mean(axis=2) / 255.0


def wrap_blur(a, sigma):
    """Periodic Gaussian blur through the FFT."""
    fy = np.fft.fftfreq(a.shape[0])[:, None]
    fx = np.fft.fftfreq(a.shape[1])[None, :]
    kernel = np.exp(-2.0 * (np.pi * sigma) ** 2 * (fx * fx + fy * fy))
    return np.real(np.fft.ifft2(np.fft.fft2(a) * kernel)).astype(np.float32)


def wrap_upsample(a, up):
    """Periodic bilinear upsample, texel centres kept at texel centres."""
    n = a.shape[0]
    c = (np.arange(n * up) + 0.5) / up - 0.5
    i0 = np.floor(c).astype(int)
    f = (c - i0).astype(np.float32)
    i1 = (i0 + 1) % n
    i0 %= n
    rows = a[i0] * (1 - f)[:, None] + a[i1] * f[:, None]
    return rows[:, i0] * (1 - f)[None, :] + rows[:, i1] * f[None, :]


def find_centres(smooth, radius, threshold):
    n = smooth.shape[0]
    peaks = []
    for y in range(n):
        for x in range(n):
            v = smooth[y, x]
            if v < threshold:
                continue
            ys = np.arange(y - radius, y + radius + 1) % n
            xs = np.arange(x - radius, x + radius + 1) % n
            if v >= smooth[np.ix_(ys, xs)].max():
                peaks.append((y, x))
    # Plateaus give several neighbouring peaks. Keep one per plateau.
    kept = []
    for p in peaks:
        if all(min(abs(p[0] - q[0]), n - abs(p[0] - q[0])) + min(abs(p[1] - q[1]), n - abs(p[1] - q[1])) > radius for q in kept):
            kept.append(p)
    return kept


def watershed(smooth, centres, compactness):
    n = smooth.shape[0]
    labels = np.zeros((n, n), dtype=np.int32)
    heap = []
    for i, (y, x) in enumerate(centres, start=1):
        labels[y, x] = i
        heapq.heappush(heap, (-smooth[y, x], 0, y, x, i, y, x))
    order = 0
    while heap:
        _, _, y, x, lab, cy, cx = heapq.heappop(heap)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = (y + dy) % n, (x + dx) % n
            if labels[ny, nx]:
                continue
            labels[ny, nx] = lab
            ddy = min(abs(ny - cy), n - abs(ny - cy))
            ddx = min(abs(nx - cx), n - abs(nx - cx))
            order += 1
            prio = -smooth[ny, nx] + compactness * np.hypot(ddy, ddx)
            heapq.heappush(heap, (prio, order, ny, nx, lab, cy, cx))
    return labels


def wrap_edge_distance(labels):
    """Distance from each sample to the nearest sample of another stone."""
    n = labels.shape[0]
    edge = np.zeros_like(labels, dtype=bool)
    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        edge |= labels != np.roll(labels, (dy, dx), axis=(0, 1))
    ey, ex = np.nonzero(edge)
    yy, xx = np.mgrid[0:n, 0:n]
    dist = np.full((n, n), np.inf, dtype=np.float32)
    for y, x in zip(ey, ex):
        ddy = np.abs(yy - y)
        ddx = np.abs(xx - x)
        d = np.hypot(np.minimum(ddy, n - ddy), np.minimum(ddx, n - ddx))
        # Only an edge sample of a different stone bounds this stone.
        other = labels != labels[y, x]
        dist = np.where(other, np.minimum(dist, d), dist)
    return dist


def build_height():
    gray = load_gray()
    hi = wrap_upsample(gray, UP)
    smooth = wrap_blur(hi, 0.7 * UP)
    centres = find_centres(smooth, radius=2 * UP, threshold=0.43)
    labels = watershed(smooth, centres, compactness=0.03 / UP)
    dist = wrap_edge_distance(labels) / UP  # in texels

    height = np.zeros_like(dist)
    for lab in np.unique(labels):
        mask = labels == lab
        d = dist[mask]
        dmax = d.max()
        bevel = np.clip(d / 1.1, 0.0, 1.0)
        bevel = bevel * bevel * (3.0 - 2.0 * bevel)
        core_start = 1.8
        core = np.clip((d - core_start) / max(dmax - core_start, 1e-6), 0.0, 1.0)
        core = np.sin(core * np.pi / 2) ** 2
        height[mask] = 0.85 * bevel + 0.35 * core

    # Dark texels are grout in the painted texture as well. Pull them down so
    # the relief agrees with what the eye sees, even where no seam runs.
    dark = np.clip((smooth - 0.36) / (0.50 - 0.36), 0.0, 1.0)
    height *= 0.35 + 0.65 * dark
    # A trace of the texel brightness gives the stone faces a rough skin.
    height += 0.06 * (hi - smooth)
    height = wrap_blur(height, 0.45 * UP)
    height -= height.min()
    height /= height.max()
    return gray, labels, height


def write_shader(height):
    q = np.clip(np.round(height * 255.0), 0, 255).astype(np.uint8)
    lines = [BEGIN, f"constant uchar cobbleHeightMap[{RES * RES}] = {{"]
    for row in q:
        lines.append("    " + ",".join(str(v) for v in row) + ",")
    lines.append("};")
    lines.append(END)
    block = "\n".join(lines)
    src = SHADER.read_text()
    start = src.index(BEGIN)
    stop = src.index(END) + len(END)
    SHADER.write_text(src[:start] + block + src[stop:])
    MESH_TABLE.parent.mkdir(parents=True, exist_ok=True)
    MESH_TABLE.write_bytes(q.tobytes())


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--preview", help="write a 3x3 tiled preview PNG")
    args = ap.parse_args()
    gray, labels, height = build_height()
    write_shader(height)
    print(f"stones: {len(np.unique(labels))}, map {RES}x{RES} written to {SHADER.name} and {MESH_TABLE.name}")
    if args.preview:
        h = np.tile(height, (3, 3))
        g = np.tile(np.repeat(np.repeat(gray, UP, 0), UP, 1), (3, 3))
        gy, gx = np.gradient(h * 6.0)
        light = np.clip(0.55 + (-gx * 0.6 - gy * 0.8) / np.sqrt(1 + gx * gx + gy * gy), 0, 1)
        out = np.concatenate([g, h, light, g * (0.35 + 0.9 * light)], axis=1)
        Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8)).resize(
            (out.shape[1] * 2, out.shape[0] * 2), Image.Resampling.NEAREST).save(args.preview)
        print(f"preview: {args.preview}")


if __name__ == "__main__":
    main()
