"""Build the relief height maps that BlockRelief.java carves block meshes with.

Each map is 64x64 bytes (row v, column u, 0 = deepest groove, 255 = surface),
tiled like the texture it belongs to, and is written to
src/main/resources/assets/m3render/relief/<texture>.bin.

Two modes:

* mortar: bricks, tiles and boards. Joints are found from the brightness of
  the texture (dark joints, or light ones for clay bricks). Each brick gets a
  rounded bevel toward its joints and a faint rough skin.
* boards: planks and clay bricks. One joint row every four texels, and in
  each course the columns that stand out as board or brick ends.
* luma: bark and trodden earth. The height follows the smoothed brightness.

Cobblestone keeps its own stone segmentation from gen_cobble_height.py.

Only numpy and Pillow are needed. Run from the project root:

    ./.venv/bin/python scripts/gen_relief_maps.py [--preview out.png]
"""

import argparse
import io
import zipfile
from pathlib import Path

import numpy as np
from PIL import Image

import gen_cobble_height as cobble

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "src/main/resources/assets/m3render/relief"
UP = 4
RES = 16 * UP

WOODS = ["oak", "spruce", "birch", "jungle", "acacia", "dark_oak", "mangrove", "cherry", "pale_oak"]
STEMS = ["crimson", "warped"]

# texture -> (mode, joint fraction or contrast, dark joints)
MAPS = {
    "stone_bricks": ("mortar", 0.20, True),
    "bricks": ("boards", 0.07, False),
    "deepslate_bricks": ("mortar", 0.20, True),
    "deepslate_tiles": ("mortar", 0.20, True),
    "polished_blackstone_bricks": ("mortar", 0.20, True),
    "end_stone_bricks": ("mortar", 0.20, True),
    "mud_bricks": ("mortar", 0.20, True),
    "nether_bricks": ("mortar", 0.22, True),
    "dirt_path_top": ("luma", 1.0, True),
}
for wood in WOODS + ["bamboo"] + STEMS:
    MAPS[f"{wood}_planks"] = ("boards", 0.07, True)
for wood in WOODS:
    MAPS[f"{wood}_log"] = ("luma", 1.0, True)
    MAPS[f"{wood}_log_top"] = ("luma", 0.6, True)
    MAPS[f"stripped_{wood}_log"] = ("luma", 0.5, True)
for stem in STEMS:
    MAPS[f"{stem}_stem"] = ("luma", 1.0, True)


def load_gray(name):
    with zipfile.ZipFile(cobble.CLIENT_JAR) as jar:
        img = Image.open(io.BytesIO(jar.read(f"assets/minecraft/textures/block/{name}.png"))).convert("RGB")
    a = np.asarray(img, dtype=np.float32)[:16, :16]
    return a.mean(axis=2) / 255.0


def mortar_map(gray, fraction, dark):
    hi = cobble.wrap_upsample(gray, UP)
    smooth = cobble.wrap_blur(hi, 0.35 * UP)
    if not dark:
        smooth = -smooth
    joint = smooth <= np.quantile(smooth, fraction)
    # Distance to the nearest joint sample, periodic, in texels.
    labels = np.where(joint, 0, 1)
    ey, ex = np.nonzero(joint)
    yy, xx = np.mgrid[0:RES, 0:RES]
    dist = np.full((RES, RES), np.inf, dtype=np.float32)
    for y, x in zip(ey, ex):
        ddy = np.abs(yy - y)
        ddx = np.abs(xx - x)
        dist = np.minimum(dist, np.hypot(np.minimum(ddy, RES - ddy), np.minimum(ddx, RES - ddx)))
    dist = np.where(labels == 0, 0.0, dist) / UP
    bevel = np.clip(dist / 1.2, 0.0, 1.0)
    height = bevel * bevel * (3.0 - 2.0 * bevel)
    height += 0.05 * (hi - smooth) * (1 if dark else -1)
    height = cobble.wrap_blur(height, 0.35 * UP)
    return height


def boards_map(gray, step, dark):
    """Joint rows every 4 texels, plus end joints within each course."""
    g = gray if dark else 1.0 - gray
    rows = g.mean(axis=1)
    offset = min(range(4), key=lambda k: rows[k::4].sum())
    joint = np.zeros((16, 16), dtype=bool)
    joint[offset::4, :] = True
    for start in range(offset + 1, offset + 16, 4):
        course = [(start + i) % 16 for i in range(3)]
        cols = g[course].mean(axis=0)
        joint[np.ix_(course, np.nonzero(cols < np.median(cols) - step)[0])] = True
    hi = cobble.wrap_upsample(gray, UP)
    mask = np.repeat(np.repeat(joint, UP, 0), UP, 1)
    ey, ex = np.nonzero(mask)
    yy, xx = np.mgrid[0:RES, 0:RES]
    dist = np.full((RES, RES), np.inf, dtype=np.float32)
    for y, x in zip(ey, ex):
        ddy = np.abs(yy - y)
        ddx = np.abs(xx - x)
        dist = np.minimum(dist, np.hypot(np.minimum(ddy, RES - ddy), np.minimum(ddx, RES - ddx)))
    bevel = np.clip(dist / UP / 1.0, 0.0, 1.0)
    height = bevel * bevel * (3.0 - 2.0 * bevel)
    height += 0.08 * (hi - cobble.wrap_blur(hi, 0.8 * UP)) * (1 if dark else -1)
    return cobble.wrap_blur(height, 0.3 * UP)


def luma_map(gray, contrast):
    hi = cobble.wrap_upsample(gray, UP)
    smooth = cobble.wrap_blur(hi, 0.6 * UP)
    lo, top = np.quantile(smooth, [0.03, 0.97])
    height = np.clip((smooth - lo) / max(top - lo, 1e-6), 0.0, 1.0)
    return 1.0 - contrast * (1.0 - height)


def build(name):
    mode, param, dark = MAPS[name]
    gray = load_gray(name)
    if mode == "mortar":
        height = mortar_map(gray, param, dark)
    elif mode == "boards":
        height = boards_map(gray, param, dark)
    else:
        height = luma_map(gray, param)
    height -= height.min()
    height /= max(height.max(), 1e-6)
    return gray, height


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--preview", help="write texture | height rows for every map")
    args = ap.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    rows = []
    for name in MAPS:
        gray, height = build(name)
        q = np.clip(np.round(height * 255.0), 0, 255).astype(np.uint8)
        (OUT / f"{name}.bin").write_bytes(q.tobytes())
        if args.preview:
            g = np.repeat(np.repeat(gray, UP, 0), UP, 1)
            gy, gx = np.gradient(height * 4.0)
            light = np.clip(0.55 + (-gx * 0.6 - gy * 0.8) / np.sqrt(1 + gx * gx + gy * gy), 0, 1)
            rows.append(np.concatenate([np.tile(g, (1, 2)), np.tile(height, (1, 2)),
                                        np.tile(g * (0.35 + 0.9 * light), (1, 2))], axis=1))
    print(f"{len(MAPS)} maps written to {OUT.relative_to(ROOT)}")
    if args.preview:
        out = np.concatenate(rows[:len(rows)], axis=0)
        Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8)).resize(
            (out.shape[1] * 2, out.shape[0] * 2), Image.Resampling.NEAREST).save(args.preview)
        print(f"preview: {args.preview}")


if __name__ == "__main__":
    main()
