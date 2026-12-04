"""Arabaların ve küçük sokak eşyalarının ayrıntılı hâli (K-164; binalar models_town_detail.py).

Arabanın önü +X; jantlı lastik, kabarık çamurluk, tampon, ızgara, far, stop, plaka, ayna, kapı çizgisi, eğik camlar.
Küçük eşyalar en çok 3.000 üçgen.
"""

import math

import models_town as mt
from common import Builder


# --- arabalar --------------------------------------------------------------------------

def _wheel(b: Builder, x: float, y: float, r: float = 0.32) -> None:
    b.prism(16, r, 0.22, (x, y, r), "charcoal", rot_x=math.pi * 0.5, bevel=0.04)
    b.prism(12, r * 0.6, 0.23, (x, y, r), "steel", rot_x=math.pi * 0.5, bevel=0.01)
    b.prism(8, r * 0.2, 0.24, (x, y, r), "white_soft", rot_x=math.pi * 0.5, bevel=0.0)


def car(body: str = "red", kind: str = "sedan") -> None:
    """Araba (önü +X): jantlı lastikler, kabarık çamurluklar, tamponlar, ızgara, farlar, stoplar, plakalar, yan
    aynalar, kapı çizgileri ve kolları, eğik ön/arka cam ve yan camlar. kind: sedan, hatch (kısa, dik arka),
    van (minibüs: yüksek kasa, sıra yan camlar, sürgülü kapı çizgisi, tavan barları)."""
    b = Builder("car")
    L = {"sedan": 3.8, "hatch": 3.4, "van": 4.2}[kind]
    Wd = 1.7
    hw = Wd * 0.5
    axle = L * 0.32
    for x in (-axle, axle):
        for y in (-hw + 0.12, hw - 0.12):
            _wheel(b, x, y)
    body_h = 1.25 if kind == "van" else 0.5
    b.box((L, Wd, body_h), (0, 0, 0.32 + body_h * 0.5), body, bevel=0.14, segments=2)
    for x in (-axle, axle):
        b.box((1.0, Wd + 0.06, 0.3), (x, 0, 0.72), body, bevel=0.13, segments=2)
    # Tamponlar, ızgara, farlar, stoplar, plakalar.
    for s in (-1.0, 1.0):
        b.box((0.16, Wd + 0.04, 0.2), (s * (L * 0.5 + 0.02), 0, 0.42), "charcoal", bevel=0.06, segments=1)
        b.box((0.03, 0.42, 0.11), (s * (L * 0.5 + 0.1), 0, 0.44), "white_soft", bevel=0.0)
        for y in (-0.55, 0.55):
            light = "pastel_yellow" if s > 0 else "red"
            b.box((0.06, 0.32, 0.14), (s * (L * 0.5 + 0.0), y, 0.68), "white_soft", bevel=0.02, segments=1)
            b.box((0.05, 0.26, 0.1), (s * (L * 0.5 + 0.02), y, 0.68), light, bevel=0.02, segments=1)
    b.box((0.04, 0.7, 0.16), (L * 0.5 + 0.01, 0, 0.66), "ink", bevel=0.0)
    for z in (0.62, 0.68):
        b.box((0.03, 0.66, 0.02), (L * 0.5 + 0.03, 0, z), "steel", bevel=0.0)
    if kind == "van":
        # Yüksek kasa: önde eğik cam, sıra yan camlar, sürgülü kapı çizgisi, tavan barları.
        b.box((0.06, Wd - 0.2, 0.55), (L * 0.5 - 0.18, 0, 1.25), "screen", bevel=0.0, rot_y=-0.45)
        for i in range(4):
            x = L * 0.3 - i * 0.85
            for s in (-1.0, 1.0):
                b.box((0.7, 0.03, 0.42), (x, s * (hw + 0.005), 1.25), "screen", bevel=0.02, segments=1)
        for s in (-1.0, 1.0):
            b.box((0.02, 0.02, 0.85), (-0.2, s * (hw + 0.01), 0.95), "ink", bevel=0.0)
            b.box((1.5, 0.02, 0.02), (-0.95, s * (hw + 0.01), 1.52), "steel", bevel=0.0)
            b.box((L * 0.7, 0.04, 0.04), (-0.1, s * (hw - 0.15), 1.62), "steel", bevel=0.0)
        top = 1.57
    else:
        # Kabin: tavan, eğik ön ve arka cam, yan camlar, direkler.
        cab_l = L * (0.46 if kind == "sedan" else 0.52)
        cab_x = -0.12 if kind == "sedan" else -L * 0.1
        cz = 1.05
        b.box((cab_l, Wd - 0.22, 0.48), (cab_x, 0, cz), "screen", bevel=0.1, segments=2)
        b.box((cab_l - 0.1, Wd - 0.18, 0.08), (cab_x, 0, cz + 0.27), body, bevel=0.04, segments=1)
        b.box((0.06, Wd - 0.3, 0.5), (cab_x + cab_l * 0.5 + 0.12, 0, cz - 0.02), "glass", bevel=0.0, rot_y=-0.6)
        rear_tilt = 0.6 if kind == "sedan" else 0.15
        b.box((0.06, Wd - 0.3, 0.48), (cab_x - cab_l * 0.5 - 0.06, 0, cz - 0.02), "glass", bevel=0.0, rot_y=rear_tilt)
        for s in (-1.0, 1.0):
            b.box((cab_l - 0.2, 0.03, 0.34), (cab_x, s * (hw - 0.1), cz), "glass", bevel=0.0)
            b.box((0.07, 0.04, 0.4), (cab_x + 0.08, s * (hw - 0.09), cz), body, bevel=0.0)
            b.box((0.02, 0.02, 0.4), (cab_x + 0.08, s * (hw + 0.005), 0.62), "ink", bevel=0.0)
            b.box((0.02, 0.02, 0.4), (cab_x - cab_l * 0.45, s * (hw + 0.005), 0.62), "ink", bevel=0.0)
        top = cz + 0.3
    for s in (-1.0, 1.0):
        b.box((0.1, 0.04, 0.03), (0.25, s * (hw + 0.02), 0.74), "steel", bevel=0.0)
        b.box((0.1, 0.04, 0.03), (-0.65, s * (hw + 0.02), 0.74), "steel", bevel=0.0)
        mx = L * 0.5 - 0.35 if kind == "van" else 0.55
        b.box((0.12, 0.16, 0.1), (mx, s * (hw + 0.08), 0.95 if kind != "van" else 1.05), body, bevel=0.03, segments=1)
    _ = top
    mt._centered(b)


# --- küçük sokak eşyaları ---------------------------------------------------------------

def trash_bin() -> None:
    """Çıtalı çöp kutusu: alt ve üst halka, 12 dikey çıta, içte koyu gövde, kubbe kapak ve atma ağzı, ayak."""
    b = Builder("trash_bin")
    b.cylinder(0.14, 0.14, 0.06, (0, 0, 0), "charcoal", segments=12, bevel=0.0)
    b.cylinder(0.2, 0.22, 0.72, (0, 0, 0.08), "ink", segments=12, bevel=0.0)
    for z in (0.12, 0.74):
        b.cylinder(0.26, 0.26, 0.06, (0, 0, z), "charcoal", segments=16, bevel=0.01)
    for i in range(12):
        a = math.tau * i / 12
        b.box((0.07, 0.025, 0.62), (math.cos(a) * 0.245, math.sin(a) * 0.245, 0.46), "lamp_green", bevel=0.0,
              rot_z=a + math.pi * 0.5)
    b.blob(0.27, (0, 0, 0.82), "lamp_green", subdiv=2, squash=(1, 1, 0.45), wobble=0.0)
    b.box((0.22, 0.06, 0.08), (0, -0.24, 0.86), "ink", bevel=0.0)
    b.box((0.16, 0.02, 0.1), (0, -0.26, 0.5), "white_soft", bevel=0.0)
    mt._centered(b)


def mailbox() -> None:
    """Posta kutusu: tabanlı direk, kavisli kapaklı sarı kutu, öne eğik ağız kapağı, amblem, alt kapı ve kilit."""
    b = Builder("mailbox")
    b.box((0.25, 0.25, 0.04), (0, 0, 0.02), "charcoal", bevel=0.01, segments=1)
    b.box((0.08, 0.08, 0.8), (0, 0, 0.42), "charcoal", bevel=0.0)
    b.box((0.45, 0.35, 0.5), (0, 0, 1.05), "mustard", bevel=0.04, segments=1)
    b.prism(16, 0.2, 0.45, (0, 0, 1.3), "mustard", rot_x=0.0, bevel=0.02)
    b.box((0.3, 0.06, 0.08), (0, -0.19, 1.2), "charcoal", bevel=0.01, segments=1, rot_x=0.3)
    b.prism(14, 0.07, 0.02, (0, -0.18, 1.02), "charcoal", rot_x=math.pi * 0.5, bevel=0.0)
    b.box((0.36, 0.02, 0.22), (0, -0.18, 0.9), "terracotta_dark", bevel=0.0)
    b.box((0.04, 0.02, 0.04), (0.12, -0.19, 0.9), "brass", bevel=0.0)
    mt._centered(b)


def bus_stop() -> None:
    """Otobüs durağı: çerçeveli camlar, yeşil-beyaz şeritli çatı alnı ve oluk, kolçaklı ayaklı bank, tarife ve harita
    panosu, reklam panosu, durak levhalı direk. Ön yüz -Y (yola). Bankın oturma yeri ortadan 0.3 m arkada."""
    b = Builder("bus_stop")
    for x in (-1.5, 1.5):
        for y in (-0.6, 0.6):
            b.box((0.08, 0.08, 2.4), (x, y, 1.2), "charcoal", bevel=0.0)
    b.box((3.3, 1.5, 0.1), (0, 0, 2.45), "lamp_green", bevel=0.03, segments=1)
    b.box((3.32, 0.06, 0.22), (0, -0.76, 2.42), "lamp_green", bevel=0.01, segments=1)
    b.box((3.0, 0.02, 0.06), (0, -0.8, 2.42), "white_soft", bevel=0.0)
    b.box((3.36, 0.1, 0.08), (0, 0.78, 2.36), "steel", bevel=0.0)
    b.box((3.0, 0.04, 1.8), (0, 0.6, 1.2), "glass", bevel=0.0)
    for x in (-1.5, 1.5):
        b.box((0.04, 1.1, 1.8), (x, 0.0, 1.2), "glass", bevel=0.0)
    for z in (0.3, 2.1):
        b.box((3.0, 0.06, 0.05), (0, 0.6, z), "charcoal", bevel=0.0)
        for x in (-1.5, 1.5):
            b.box((0.06, 1.1, 0.05), (x, 0.0, z), "charcoal", bevel=0.0)
    for x in (-0.5, 0.5):
        b.box((0.04, 0.06, 1.8), (x, 0.6, 1.2), "charcoal", bevel=0.0)
    b.box((2.2, 0.42, 0.06), (0, 0.3, 0.45), "wood", bevel=0.01, segments=1)
    b.box((2.2, 0.05, 0.3), (0, 0.5, 0.65), "wood", bevel=0.01, segments=1)
    for x in (-1.0, 0.0, 1.0):
        b.box((0.05, 0.36, 0.42), (x, 0.3, 0.21), "charcoal", bevel=0.0)
    for x in (-1.1, 1.1):
        b.box((0.05, 0.4, 0.05), (x, 0.3, 0.62), "charcoal", bevel=0.0)
    b.box((1.0, 0.03, 1.4), (-0.95, 0.57, 1.3), "pastel_blue", bevel=0.0)
    b.box((0.6, 0.03, 0.8), (0.9, 0.57, 1.45), "white_soft", bevel=0.0)
    for k in range(5):
        b.box((0.45, 0.01, 0.03), (0.9, 0.555, 1.7 - k * 0.12), "ink", bevel=0.0)
    b.box((0.06, 0.06, 2.6), (1.8, -0.5, 1.3), "steel", bevel=0.0)
    b.prism(16, 0.22, 0.04, (1.8, -0.5, 2.5), "lamp_green", rot_x=math.pi * 0.5, bevel=0.0)
    b.prism(16, 0.16, 0.05, (1.8, -0.5, 2.5), "white_soft", rot_x=math.pi * 0.5, bevel=0.0)
    b.box((0.3, 0.06, 0.4), (1.8, -0.5, 1.6), "white_soft", bevel=0.01, segments=1)
    mt._centered(b)


def traffic_light() -> None:
    """Trafik ışığı: cıvatalı kaide, direk ve başlığı, yaya düğmesi kutusu, arka levhalı üç gözlü kafa, güneşlikler.
    Gözler koyu; oyun yanan gözü kendisi çizer (models.json neighborhood.life.lenses). Taban ve kafa simetrik."""
    b = Builder("traffic_light")
    b.box((0.4, 0.4, 0.08), (0, 0, 0.04), "charcoal", bevel=0.02, segments=1)
    for x in (-0.14, 0.14):
        for y in (-0.14, 0.14):
            b.cylinder(0.025, 0.025, 0.03, (x, y, 0.08), "steel", segments=6, bevel=0.0)
    b.cylinder(0.09, 0.07, 0.3, (0, 0, 0.08), "charcoal", segments=12, bevel=0.0)
    b.cylinder(0.06, 0.05, 2.0, (0, 0, 0.38), "charcoal", segments=12, bevel=0.0)
    b.box((0.12, 0.1, 0.18), (0.1, 0, 1.1), "mustard", bevel=0.02, segments=1)
    b.box((0.05, 0.02, 0.05), (0.1, -0.06, 1.12), "ink", bevel=0.0)
    b.box((0.42, 0.04, 1.0), (0, 0.15, 2.62), "charcoal", bevel=0.02, segments=1)
    b.box((0.3, 0.26, 0.86), (0, 0, 2.62), "lamp_green", bevel=0.04, segments=1)
    for z in (2.88, 2.62, 2.36):
        b.prism(14, 0.085, 0.03, (0, -0.145, z), "screen", rot_x=math.pi * 0.5, bevel=0.005)
        b.prism(14, 0.1, 0.012, (0, -0.135, z), "charcoal", rot_x=math.pi * 0.5, bevel=0.0)
        b.box((0.22, 0.05, 0.03), (0, -0.155, z + 0.1), "lamp_green", bevel=0.01, segments=1)
        b.box((0.03, 0.05, 0.1), (-0.105, -0.155, z + 0.05), "lamp_green", bevel=0.0)
        b.box((0.03, 0.05, 0.1), (0.105, -0.155, z + 0.05), "lamp_green", bevel=0.0)
    b.cylinder(0.08, 0.02, 0.08, (0, 0, 3.05), "charcoal", segments=10, bevel=0.0)
    mt._centered(b)


TARGETS = {
    "car_red": ("town/car_red.glb", lambda: car("red", "sedan")),
    "car_blue": ("town/car_blue.glb", lambda: car("car_blue", "sedan")),
    "car_yellow": ("town/car_yellow.glb", lambda: car("car_yellow", "hatch")),
    "car_mint": ("town/car_mint.glb", lambda: car("pastel_mint", "hatch")),
    "van_white": ("town/van_white.glb", lambda: car("white_soft", "van")),
    "van_blue": ("town/van_blue.glb", lambda: car("pastel_blue", "van")),
    "trash_bin": ("town/trash_bin.glb", trash_bin),
    "mailbox": ("town/mailbox.glb", mailbox),
    "bus_stop": ("town/bus_stop.glb", bus_stop),
    "traffic_light": ("town/traffic_light.glb", traffic_light),
}
