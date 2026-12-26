#!/usr/bin/env python3
"""Draw the plots of the README's science section into docs/images/science/.

The ocean amplitudes and the water table come out of the mod's own classes
(Dump.java runs OceanSpectrum and WaterOptics from build/classes). The other
curves use the same formulas and constants as native/Shaders.metal; the
function each one mirrors is named next to it, keep them in step.

    ./gradlew classes
    pip install -r scripts/science/requirements.txt
    python scripts/science/make_plots.py
"""

from __future__ import annotations

import subprocess
import tempfile
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.colors import LinearSegmentedColormap

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "docs/images/science"

INK, SOFT, GRID, AXIS = "#191919", "#666666", "#e6e6e6", "#c2c2c2"
BLUE, ORANGE, AQUA, YELLOW = "#257de0", "#f47230", "#00b894", "#f2a600"
RED, GREEN = "#ec4647", "#008a17"
SEA = LinearSegmentedColormap.from_list("sea", ["#0e3d7e", "#2370cd", "#6aabf1", "#cce3fd"])

G = 9.81
N = 256
PATCH = (256.0, 48.0, 9.0)
# The mod's defaults (M3Settings).
WIND, SEA_HEIGHT, SURF_BREAK = 7.0, 0.7, 0.78

plt.rcParams.update({
    "font.family": "sans-serif", "font.sans-serif": ["Helvetica Neue", "Helvetica", "Arial", "DejaVu Sans"],
    "font.size": 10, "text.color": INK, "axes.labelcolor": SOFT, "xtick.color": SOFT, "ytick.color": SOFT,
    "axes.edgecolor": AXIS, "axes.linewidth": 0.8, "axes.spines.top": False, "axes.spines.right": False,
    "axes.grid": True, "grid.color": GRID, "grid.linewidth": 0.7, "axes.axisbelow": True,
    "xtick.major.size": 0, "ytick.major.size": 0, "xtick.minor.size": 0, "ytick.minor.size": 0,
    "lines.linewidth": 1.8, "lines.solid_capstyle": "round", "legend.frameon": False,
    "figure.facecolor": "white", "savefig.facecolor": "white", "mathtext.fontset": "dejavusans",
})


def figure(columns: int, ratios=None, height: float = 3.9):
    fig, axes = plt.subplots(1, columns, figsize=(10.0, height), layout="constrained",
                             gridspec_kw={"width_ratios": ratios} if ratios else None)
    fig.get_layout_engine().set(w_pad=0.12, h_pad=0.1, wspace=0.06)
    return fig, np.atleast_1d(axes)


def title(ax, head: str, sub: str) -> None:
    ax.set_title(head, loc="left", fontsize=11.5, fontweight="bold", pad=24)
    ax.text(0.0, 1.03, sub, transform=ax.transAxes, fontsize=9, color=SOFT, va="bottom")


def limit(ax, label: str, *, x=None, y=None, at=0.0, **text) -> None:
    line = {"color": SOFT, "lw": 1.2, "ls": (0, (5, 3.4)), "zorder": 1.5}
    if x is not None:
        ax.axvline(x, **line)
        ax.text(x, at, label, fontsize=9, color=SOFT, **text)
    else:
        ax.axhline(y, **line)
        ax.text(at, y, label, fontsize=9, color=SOFT, **text)


def save(fig, name: str) -> None:
    fig.savefig(OUT / f"{name}.png", dpi=180)
    plt.close(fig)
    print(name)


def dump() -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run(["java", "-cp", str(ROOT / "build/classes/java/main"),
                        str(Path(__file__).with_name("Dump.java")), tmp, str(WIND), str(SEA_HEIGHT)], check=True)
        return tuple(np.fromfile(Path(tmp) / f"{n}.f32", ">f4").astype(float) for n in ("ocean", "water", "colours"))


# ---------------------------------------------------------------- ocean

def wave_numbers(c: int):
    k = (np.arange(N) - N // 2) * (2 * np.pi / PATCH[c])
    kx, kz = np.meshgrid(k, k)
    return kx, kz, np.hypot(kx, kz)


def sea_field(ocean: np.ndarray, c: int, t: float):
    """Height, shift and compression of one cascade: oceanWaveAt and oceanColumns."""
    a = ocean[c * N * N * 4:(c + 1) * N * N * 4].reshape(N, N, 4)
    kx, kz, k = wave_numbers(c)
    k1 = np.where(k > 0, k, 1.0)
    e = np.exp(1j * np.sqrt(G * k) * t)
    h = (a[..., 0] + 1j * a[..., 1]) * e + (a[..., 2] + 1j * a[..., 3]) * np.conj(e)

    def inverse(f):
        return np.real(np.fft.ifft2(np.fft.ifftshift(f))) * N * N
    return (inverse(h), inverse(1j * h * kx / k1), inverse(1j * h * kz / k1),
            inverse(-h * kx * kx / k1), inverse(-h * kz * kz / k1), inverse(-h * kx * kz / k1))


def ocean_plots(ocean: np.ndarray) -> None:
    sea_scale = ocean[-1]
    peak = np.clip(np.clip(0.6 * WIND ** 2, 11 * SEA_HEIGHT, 18 * SEA_HEIGHT), 5, 120)
    wp = np.sqrt(G * 2 * np.pi / peak)
    alpha = 0.076 * (WIND * wp / (22 * G)) ** 0.66
    ws = np.sqrt(G * 2 * np.pi / np.clip(2.3 * peak, 24, 128))
    w = np.linspace(0.6, 5.0, 900)
    r = np.exp(-(w - wp) ** 2 / (2 * np.where(w <= wp, 0.07, 0.09) ** 2 * wp ** 2))
    # h0(k) and conj h0(-k) both carry the density, hence twice the variance;
    # the scale to the wanted wave height takes that into account.
    wind_sea = 2 * alpha * G ** 2 / w ** 5 * np.exp(-1.25 * (wp / w) ** 4) * 3.3 ** r * sea_scale ** 2
    swell = np.exp(-0.5 * ((w - ws) / (0.09 * ws)) ** 2)
    swell *= 0.3 * (SEA_HEIGHT / 4) ** 2 / np.trapezoid(swell, w)

    # Variance of the real amplitudes, sorted into bands of frequency.
    edges = np.linspace(0.6, 5.0, 34)
    power = np.zeros(len(edges) - 1)
    for c in range(2):
        a = ocean[c * N * N * 4:(c + 1) * N * N * 4].reshape(N, N, 4)
        _, _, k = wave_numbers(c)
        power += np.histogram(np.sqrt(G * k), edges, weights=2 * (a[..., 0] ** 2 + a[..., 1] ** 2))[0]
    power /= np.diff(edges)

    fig, (ax, bx) = figure(2, [1.25, 1])
    title(ax, "Energy of the sea by frequency", f"Default sea: wind {WIND:.0f} m/s, significant wave height {SEA_HEIGHT} blocks")
    ax.plot(w, wind_sea, color=BLUE, label="Wind sea, JONSWAP")
    ax.plot(w, swell, color=ORANGE, label="Swell from far away")
    ax.plot((edges[1:] + edges[:-1]) / 2, power, "o", color=INK, ms=4.5, mec="white", mew=1, label="Amplitudes in the mod's FFT grid")
    ax.set(xlabel="Angular frequency ω (rad/s)", ylabel="Variance density S(ω) (blocks²·s)", xlim=(0.6, 5), ylim=(0, None))
    ax.legend(loc="upper right", fontsize=9)

    t = 40.0
    f = [sea_field(ocean, c, t) for c in range(2)]
    height = f[0][0]
    # The 48 block cascade repeats over the 256 block patch.
    at = (np.arange(N) + 0.5) * PATCH[0] / N
    rows = np.floor(at / PATCH[1] * N).astype(int) % N
    height = height + f[1][0][np.ix_(rows, rows)]
    hs = 4 * np.sqrt(sum(np.var(q[0]) for q in f))
    print(f"  significant wave height of the field: {hs:.3f}")
    title(bx, "The sea those waves add up to", f"One 256 × 256 block tile from above, 4σ = {hs:.2f} blocks")
    top = 0.5
    im = bx.imshow(height, extent=(0, 256, 0, 256), cmap=SEA, vmin=-top, vmax=top, interpolation="bicubic")
    bx.grid(False)
    bx.set(xlabel="Blocks", xticks=(0, 64, 128, 192, 256), yticks=(0, 64, 128, 192, 256))
    bar = fig.colorbar(im, ax=bx, shrink=0.85, pad=0.03, ticks=(-0.5, 0, 0.5))
    bar.set_label("Height (blocks)")
    bar.outline.set_visible(False)
    save(fig, "ocean_spectrum")

    # Crests: a line through the 256 block cascade, still and shifted (choppy = 1.10).
    choppy = 0.75 + 0.35
    kx, kz, _ = wave_numbers(0)
    fold = [np.sqrt(np.sum((wave_numbers(c)[2] ** 2)[..., None] * ocean[c * N * N * 4:(c + 1) * N * N * 4].reshape(N, N, 4) ** 2)) for c in range(2)]
    jac = (1 + choppy * f[1][3]) * (1 + choppy * f[1][4]) - (choppy * f[1][5]) ** 2
    print(f"  compression 1-J of the 48 block cascade: sigma {np.std(1 - jac):.3f}, from the spectrum {choppy * fold[1]:.3f}")

    fig, (ax, bx) = figure(2)
    hb = np.array([0.5, 1.0, 2.0])
    depth = np.linspace(0.05, 12, 1200)
    title(ax, "Waves stand up in shallow water", "Height against depth, for three sizes of surf")
    for size, colour in zip(hb, (BLUE, ORANGE, AQUA)):
        h = size * np.clip((size / (SURF_BREAK * depth)) ** 0.25, 0.75, 3.0)
        broken = SURF_BREAK * depth < h
        ax.plot(depth[~broken], h[~broken], color=colour)
        ax.plot(size / SURF_BREAK, size, "o", ms=7, color=colour, mec="white", mew=1.5, zorder=4)
        ax.text(11.9, h[-1] + 0.05, f"{size:g} block{'' if size == 1 else 's'} at the break", ha="right", va="bottom", fontsize=9)
    ax.plot(depth, SURF_BREAK * depth, color=SOFT, lw=1.2, ls=(0, (5, 3.4)))
    ax.text(3.35, 2.45, "Breaks: H = 0.78 h", fontsize=9, color=SOFT)
    ax.set(xlabel="Water depth h (blocks)", ylabel="Wave height H (blocks)", xlim=(0, 12), ylim=(0, 2.8))

    u = np.linspace(2, 20, 300)
    title(bx, "Whitecaps grow with the wind", "Share of the open sea that is white or breaking")
    bx.plot(u, 3.84e-6 * u ** 3.41 * 100, color=BLUE)
    bx.plot(u, 1.3e-6 * u ** 3.41 * 100, color=ORANGE)
    bx.text(15.6, 5.2, "White water, Monahan\nand O'Muircheartaigh", fontsize=9, ha="right")
    bx.text(19.9, 0.45, "Breaking at this moment", fontsize=9, ha="right")
    limit(bx, "Default wind, 7 m/s", x=WIND, at=9.3, ha="left", va="top")
    bx.texts[-1].set_x(WIND + 0.25)
    bx.set(xlabel="Wind speed U (m/s)", ylabel="Share of the surface (%)", xlim=(2, 20), ylim=(0, 10.5))
    save(fig, "surf_whitecaps")


# ---------------------------------------------------------------- water

def fresnel(cos_i, n1, n2):
    sin_t2 = (n1 / n2) ** 2 * (1 - cos_i ** 2)
    cos_t = np.sqrt(np.clip(1 - sin_t2, 0, 1))
    rs = (n1 * cos_i - n2 * cos_t) / (n1 * cos_i + n2 * cos_t)
    rp = (n1 * cos_t - n2 * cos_i) / (n1 * cos_t + n2 * cos_i)
    return np.where(sin_t2 >= 1, 1.0, 0.5 * (rs ** 2 + rp ** 2))


def fresnel_plot() -> None:
    a = np.linspace(0, 89.99, 3000)
    c = np.cos(np.radians(a))
    fig, (ax,) = figure(1, height=3.7)
    title(ax, "How much light the water's surface reflects", "Unpolarised Fresnel reflectance, n = 1.333")
    ax.plot(a, fresnel(c, 1.0, 1.333) * 100, color=BLUE)
    ax.plot(a, fresnel(c, 1.333, 1.0) * 100, color=ORANGE)
    ax.text(73, 24, "Seen from above", ha="right", fontsize=9.5)
    ax.text(46.8, 60, "Seen from under water", ha="right", fontsize=9.5)
    crit = np.degrees(np.arcsin(1 / 1.333))
    limit(ax, f"Critical angle {crit:.1f}°: beyond it, a perfect mirror", x=crit, at=88, ha="left", va="center")
    ax.texts[-1].set_x(crit + 1)
    ax.text(1, 5, f"{fresnel(np.array(1.0), 1.0, 1.333) * 100:.1f} % straight down", fontsize=9, color=SOFT)
    ax.set(xlabel="Angle from the vertical (degrees)", ylabel="Reflected (%)", xlim=(0, 90), ylim=(0, 104), xticks=range(0, 91, 15))
    save(fig, "fresnel")


NAMES = ["Clear sea", "Open ocean", "Cold ocean", "Lake", "River", "Pond", "Swamp", "Mangrove"]
# WaterOptics.CONCENTRATIONS and PURE_WATER.
MIX = [(0, 0, .03), (.05, .03, .15), (.20, .05, .25), (.15, .08, .25), (.15, .12, 1.1), (.55, .22, .5), (1.1, 1.2, 1.0), (.6, .7, 2.6)]
PURE = np.array([.00663, .00473, .00454, .00495, .00635, .00922, .00979, .01060, .01270, .01500, .02040, .03250, .04090, .04340, .04740,
                 .05650, .06190, .06950, .08960, .13510, .22240, .26440, .27550, .29160, .31080, .34000, .41000, .43900, .46500, .51600, .62400])


def absorption(kind: int) -> np.ndarray:
    lam = 400.0 + 10 * np.arange(31)
    algae, dye, silt = MIX[kind]

    def bump(mu, s):
        return np.exp(-0.5 * ((lam - mu) / s) ** 2)
    return (PURE + algae * (0.24 * bump(440, 28) + 0.15 * bump(675, 22) + 0.018)
            + dye * np.exp(-0.014 * (lam - 440)) + silt * 0.195 * np.exp(-0.011 * (lam - 440)))


def water_plot(table: np.ndarray, colours: np.ndarray) -> None:
    table = table.reshape(8, 9)
    lam = 400.0 + 10 * np.arange(31)
    for t in range(8):  # The curves drawn here must be the ones the mod reduces to rgb.
        for ch, (mid, wide) in enumerate(((605, 32), (545, 30), (460, 24))):
            weight = np.exp(-0.5 * ((lam - mid) / wide) ** 2)
            assert abs(np.sum(weight * absorption(t)) / np.sum(weight) - table[t, ch]) < 1e-4 * max(1, table[t, ch])
    fig, (ax, bx) = figure(2, [1, 1.15], height=4.1)
    title(ax, "What each water swallows", "Absorption by wavelength, four of the eight types")
    for kind, colour in ((0, BLUE), (3, ORANGE), (5, AQUA), (6, YELLOW)):
        ax.plot(lam, absorption(kind), color=colour, label=NAMES[kind])
    ax.set_yscale("log")
    ax.set(xlabel="Wavelength λ (nm)", ylabel="Absorption a (1/m)", xlim=(400, 700), ylim=(0.008, 5),
           yticks=(0.01, 0.1, 1), yticklabels=("0.01", "0.1", "1"))
    ax.legend(loc="lower right", fontsize=9)

    title(bx, "What is left of white light", "After d blocks of water, and the colour of the deep on the right")
    d = np.linspace(0, 16, 640)
    strip = np.exp(-table[:, None, :3] * d[None, :, None]) ** (1 / 2.2)
    for t in range(8):
        bx.imshow(strip[t][None], extent=(0, 16, t + 0.42, t - 0.42), aspect="auto", interpolation="bilinear")
        bx.imshow(colours.reshape(8, 3)[t][None, None], extent=(16.5, 18.2, t + 0.42, t - 0.42), aspect="auto")
    bx.grid(False)
    bx.spines[["left", "bottom"]].set_visible(False)
    bx.set(xlim=(0, 18.2), ylim=(7.5, -0.5), yticks=range(8), xticks=(0, 4, 8, 12, 16), xlabel="Distance d (blocks)")
    bx.set_yticklabels(NAMES, color=INK)
    save(fig, "water_types")


# ---------------------------------------------------------------- clouds, fire, lens

def hg(mu, g):
    return (1 - g * g) / (4 * np.pi * (1 + g * g - 2 * g * mu) ** 1.5)


def cloud_plot() -> None:
    """The three orders of scattering in cloudMarch."""
    def phases(mu):
        return (0.68 * hg(mu, 0.82) + 0.32 * hg(mu, -0.18), 0.55 * hg(mu, 0.45) + 0.45 * hg(mu, -0.12),
                0.3 * hg(mu, 0.15) + 0.7 * 0.25 / np.pi)
    a = np.linspace(0, 180, 721)
    p = phases(np.cos(np.radians(a)))
    fig, (ax, bx) = figure(2)
    title(ax, "Where droplets send the light", "Phase function, 0° is straight on: the silver lining")
    names = ("Scattered once", "A few times", "Many times")
    for q, colour, name in zip(p, (BLUE, ORANGE, AQUA), names):
        ax.plot(a, q, color=colour, label=name)
    ax.set_yscale("log")
    ax.set(xlabel="Angle to the sun's direction (degrees)", ylabel="Phase function p (1/sr)", xlim=(0, 180), xticks=range(0, 181, 45),
           ylim=(0.02, 6), yticks=(0.1, 1), yticklabels=("0.1", "1"))
    ax.legend(loc="upper right", fontsize=9)

    tau = np.linspace(0, 20, 500)
    q = phases(0.0)
    once = np.exp(-tau) * q[0] * 11
    total = once + np.exp(-0.32 * tau) * q[1] * 6.5 + np.exp(-0.09 * tau) * q[2] * 2.6
    title(bx, "Why thick clouds do not turn black", "Sunlight at 90° against the cloud between point and sun")
    bx.plot(tau, total / total[0] * 100, color=BLUE)
    bx.plot(tau, once / total[0] * 100, color=ORANGE)
    bx.text(5.4, 26, "All three orders", fontsize=9.5)
    bx.text(3.3, 3.2, "Scattered once only", fontsize=9.5)
    bx.set(xlabel="Optical depth τ", ylabel="Light (% of the sunlit edge)", xlim=(0, 20), ylim=(0, 104), xticks=range(0, 21, 5))
    save(fig, "clouds")


def fire_plot() -> None:
    """blastGlow, and the composite's tonemap on it."""
    kelvin = np.linspace(900, 3400, 900)
    lam = np.array([0.610, 0.549, 0.468])
    glow = np.exp(np.array([10.45, 10.25, 10.00])[:, None] - 14388 / (lam[:, None] * kelvin))
    fig, axes = plt.subplots(2, 1, figsize=(10, 4.0), layout="constrained", sharex=True, gridspec_kw={"height_ratios": [6, 1]})
    fig.get_layout_engine().set(w_pad=0.16, h_pad=0.1)
    ax, bx = axes
    title(ax, "A fireball cools from white to dull red", "Radiance at the three wavelengths of the screen, against temperature")
    for q, colour, name in zip(glow, (RED, GREEN, BLUE), ("610 nm", "549 nm", "468 nm")):
        ax.plot(kelvin, q, color=colour, label=name)
    ax.set_yscale("log")
    ax.set(ylabel="Radiance (scene units)", ylim=(1e-5, 100), xlim=(900, 3400), yticks=(1e-4, 1e-2, 1, 100), yticklabels=("0.0001", "0.01", "1", "100"))
    ax.legend(loc="lower right", fontsize=9)
    x = glow
    seen = np.clip(x * (2.51 * x + 0.03) / (x * (2.43 * x + 0.59) + 0.14), 0, 1) ** (1 / 2.2)
    bx.imshow(seen.T[None], extent=(900, 3400, 0, 1), aspect="auto")
    bx.grid(False)
    bx.spines[["left", "bottom"]].set_visible(False)
    bx.set(yticks=(), xlabel="Temperature T (K), with the colour on screen after the ACES curve")
    save(fig, "fire")


def lens_plot() -> None:
    """lensBlur with strength 1; a full-frame sensor is 24 mm high."""
    z = np.geomspace(0.8, 200, 1200)
    focus = 5.0
    fig, (ax,) = figure(1, height=3.8)
    title(ax, "Depth of field from the thin lens equation", "Size of the disc a point blurs to, focus at 5 blocks, picture 1440 pixels high")
    for (mm, stop), colour in zip(((85, 1.4), (50, 1.8), (35, 2.8), (35, 8.0)), (BLUE, ORANGE, AQUA, YELLOW)):
        f = mm / 1000
        disc = f / stop * f * np.abs(z - focus) / (z * (focus - f))
        px = disc / 0.024 * 1440
        ax.plot(z, px, color=colour, label=f"{mm} mm f/{stop:g}")
    ax.set_xscale("log")
    ax.set(xlabel="Distance of the point (blocks, 1 block = 1 m)", ylabel="Blur disc (pixels)", xlim=(1, 200), ylim=(0, 100),
           xticks=(1, 2, 5, 10, 20, 50, 100, 200), xticklabels=("1", "2", "5", "10", "20", "50", "100", "200"))
    ax.minorticks_off()
    ax.legend(loc="upper right", fontsize=9, ncols=2, bbox_to_anchor=(1.0, 1.02))
    save(fig, "lens")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    ocean, table, colours = dump()
    ocean_plots(ocean)
    fresnel_plot()
    water_plot(table, colours)
    cloud_plot()
    fire_plot()
    lens_plot()


if __name__ == "__main__":
    main()
