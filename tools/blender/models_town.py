"""Mahalle modelleri (K-160): ofisin çevresindeki komşu binalar ve park etmiş arabalar.

Hepsi kodla, ortak paletle (common.Builder) kurulur; ön yüz -Y (Godot'da +Z), taban Z = 0, X/Y'de ortalı.
Binaların dört yüzünde de pencere var (arka sıradaki evlerin arkası ofisten görünür).
Ölçüler data/models.json "town" ile aynı olmalı (oyun modeli bu kutuya sığdırır).
"""

import math

from common import Builder


# --- yardımcılar -----------------------------------------------------------------

def _centered(b: Builder):
    """Kapı saçağı, tente gibi önde taşan parçalar modeli kaydırmasın: taban X/Y'de ortalanır (model_check kuralı)."""
    xs = [v.co.x for v in b.bm.verts]
    ys = [v.co.y for v in b.bm.verts]
    cx = (min(xs) + max(xs)) * 0.5
    cy = (min(ys) + max(ys)) * 0.5
    for v in b.bm.verts:
        v.co.x -= cx
        v.co.y -= cy
    return b.finish()


def _gable(b: Builder, width: float, depth: float, base_z: float, rise: float, color: str) -> None:
    """Üçgen alınlık: X boyunca uzanan üçgen prizma (taban y = ±depth/2, z = base_z; tepe z = base_z + rise)."""
    bm = b.bm
    hx = width * 0.5
    hy = depth * 0.5
    vs = []
    for x in (-hx, hx):
        vs.append(bm.verts.new((x, -hy, base_z)))
        vs.append(bm.verts.new((x, hy, base_z)))
        vs.append(bm.verts.new((x, 0.0, base_z + rise)))
    l0, l1, l2, r0, r1, r2 = vs
    faces = [
        bm.faces.new((l0, l2, l1)), bm.faces.new((r0, r1, r2)),
        bm.faces.new((l0, r0, r2, l2)), bm.faces.new((l1, l2, r2, r1)), bm.faces.new((l0, l1, r1, r0)),
    ]
    b._paint(faces, color)


def _window_box(b: Builder, x: float, front_y: float, z: float) -> None:
    """Pencere altında çiçek kutusu (K-163): ahşap kutu, yeşillik ve renkli çiçekler."""
    import random
    rng = random.Random(int(x * 10) + int(z * 10))
    b.box((1.1, 0.26, 0.22), (x, front_y - 0.16, z), "wood", bevel=0.02, segments=1)
    for i in range(4):
        px = x - 0.39 + i * 0.26
        b.blob(0.1, (px, front_y - 0.16, z + 0.17), "leaf_dark", subdiv=1, rng=rng)
        b.blob(0.07, (px, front_y - 0.2, z + 0.26), ("pastel_pink", "red", "pastel_yellow", "white_soft")[i % 4], subdiv=1, rng=rng)


def _door_lamp(b: Builder, x: float, front_y: float, z: float) -> None:
    """Kapı lambası: duvar ayağı ve sarı fener."""
    b.box((0.06, 0.12, 0.06), (x, front_y - 0.06, z), "charcoal", bevel=0.0)
    b.box((0.16, 0.16, 0.24), (x, front_y - 0.16, z - 0.05), "pastel_yellow", bevel=0.02, segments=1)
    b.box((0.2, 0.2, 0.04), (x, front_y - 0.16, z + 0.09), "charcoal", bevel=0.01, segments=1)


def _shop_icon(b: Builder, kind: str, y: float, z: float) -> None:
    """Dükkân tabelasının ortasında yazısız ikon: fırında ekmek, berberde makas ve direk, çiçekçide çiçek."""
    if kind == "bakery":
        b.blob(0.28, (0, y, z), "wood", subdiv=2, squash=(1.6, 0.5, 0.7))
        for dx in (-0.2, 0.0, 0.2):
            b.box((0.04, 0.05, 0.2), (dx, y - 0.12, z + 0.02), "wood_light", bevel=0.0, rot_y=0.4)
    elif kind == "barber":
        for s in (-1.0, 1.0):
            b.box((0.05, 0.04, 0.42), (0, y, z), "white_soft", bevel=0.0, rot_y=0.5 * s)
            b.prism(10, 0.08, 0.04, (0.12 * s, y, z - 0.2), "white_soft", rot_x=math.pi * 0.5, bevel=0.0)
        for i in range(6):
            b.cylinder(0.07, 0.07, 0.2, (-4.9, y + 0.15, 0.9 + i * 0.2), "red" if i % 2 == 0 else "white_soft", segments=10, bevel=0.0)
        b.blob(0.09, (-4.9, y + 0.15, 2.15), "car_blue", subdiv=1)
    elif kind == "florist":
        for i, c in enumerate(("red", "pastel_yellow", "neon_pink")):
            px = -0.3 + i * 0.3
            b.box((0.03, 0.03, 0.3), (px, y, z - 0.1), "leaf_dark", bevel=0.0)
            b.blob(0.11, (px, y - 0.03, z + 0.08), c, subdiv=1)
        # Kapı önünde çiçek kovaları
        for i, x in enumerate((-4.2, -3.6, 3.6, 4.2)):
            b.cylinder(0.18, 0.16, 0.35, (x, y - 0.3, 0.0), "steel", segments=10, bevel=0.0)
            b.blob(0.24, (x, y - 0.3, 0.55), ("pastel_pink", "red", "pastel_yellow", "white_soft")[i], subdiv=1)


# --- binalar -----------------------------------------------------------------------

# build_all.py hedefleri: ad → (göreli .glb yolu, kurucu)
TARGETS = {
}


# --- park ----------------------------------------------------------------------------

def fountain() -> None:
    """Park çeşmesi: alçak yuvarlak havuz, su, ortada iki katlı kâse. Çap 3 m."""
    b = Builder("fountain")
    b.cylinder(1.5, 1.5, 0.45, (0, 0, 0), "steel", segments=24, bevel=0.06)
    b.cylinder(1.3, 1.3, 0.05, (0, 0, 0.36), "water_blue", segments=24, bevel=0.0)
    b.cylinder(0.18, 0.14, 1.1, (0, 0, 0.4), "steel", segments=12, bevel=0.02)
    b.cylinder(0.25, 0.7, 0.18, (0, 0, 1.0), "steel", segments=16, bevel=0.03)
    b.cylinder(0.62, 0.62, 0.04, (0, 0, 1.15), "water_blue", segments=16, bevel=0.0)
    b.cylinder(0.1, 0.08, 0.5, (0, 0, 1.18), "steel", segments=10, bevel=0.01)
    b.cylinder(0.12, 0.35, 0.12, (0, 0, 1.6), "steel", segments=12, bevel=0.02)
    b.blob(0.12, (0, 0, 1.82), "water_blue", subdiv=1, wobble=0.05)
    _centered(b)


def playground() -> None:
    """Oyun alanı: kum havuzu zemini, kaydırak (merdiven + eğik yüzey), iki salıncaklı çerçeve. 6 × 4 m."""
    b = Builder("playground")
    b.box((6.0, 4.0, 0.08), (0, 0, 0.04), "pastel_yellow", bevel=0.03, segments=1)
    b.box((6.1, 4.1, 0.14), (0, 0, 0.07), "wood_dark", bevel=0.03, segments=1)
    b.box((5.9, 3.9, 0.15), (0, 0, 0.08), "pastel_yellow", bevel=0.02, segments=1)
    # Kaydırak: kule, merdiven, eğik yüzey
    x0 = -1.6
    for dx in (-0.45, 0.45):
        for dy in (-0.45, 0.45):
            b.box((0.1, 0.1, 1.9), (x0 + dx, dy, 0.95), "red", bevel=0.02, segments=1)
    b.box((1.0, 1.0, 0.1), (x0, 0, 1.3), "wood", bevel=0.02, segments=1)
    b.box((1.1, 1.1, 0.12), (x0, 0, 1.95), "red", bevel=0.04, segments=1)
    for k in range(5):
        b.box((0.6, 0.06, 0.05), (x0, -0.6 - k * 0.18, 0.25 + k * 0.25), "wood_dark", bevel=0.01, segments=1, rot_x=0.0)
    b.box((0.06, 0.06, 1.6), (x0 - 0.3, -0.95, 0.75), "wood_dark", bevel=0.01, segments=1, rot_x=-0.55)
    b.box((0.06, 0.06, 1.6), (x0 + 0.3, -0.95, 0.75), "wood_dark", bevel=0.01, segments=1, rot_x=-0.55)
    b.box((0.7, 2.2, 0.06), (x0, 1.4, 0.72), "pastel_blue", bevel=0.02, segments=1, rot_x=-0.6)
    # Salıncak: A çerçeve, üst kiriş, iki oturak ve zincirler
    x1 = 1.4
    for dx in (-1.2, 1.2):
        b.box((0.08, 0.08, 2.3), (x1 + dx, -0.45, 1.05), "lamp_green", bevel=0.02, segments=1, rot_x=0.22)
        b.box((0.08, 0.08, 2.3), (x1 + dx, 0.45, 1.05), "lamp_green", bevel=0.02, segments=1, rot_x=-0.22)
    b.box((2.6, 0.1, 0.1), (x1, 0, 2.15), "lamp_green", bevel=0.02, segments=1)
    for dx in (-0.5, 0.5):
        for dy in (-0.18, 0.18):
            b.box((0.02, 0.02, 1.6), (x1 + dx, dy, 1.35), "steel", bevel=0.0)
        b.box((0.5, 0.45, 0.05), (x1 + dx, 0, 0.55), "terracotta", bevel=0.02, segments=1)
    _centered(b)


TARGETS["fountain"] = ("town/fountain.glb", fountain)
TARGETS["playground"] = ("town/playground.glb", playground)


def flower_bed(colors: tuple = ("pastel_pink", "pastel_yellow", "red", "white_soft", "neon_pink", "mustard")) -> None:
    """Çiçek tarhı: alçak taş kenarlı toprak, üstünde renkli çiçek kümeleri. 2.0 × 0.8 m."""
    import random
    b = Builder("flower_bed")
    rng = random.Random(5)
    b.box((2.0, 0.8, 0.22), (0, 0, 0.11), "steel", bevel=0.04, segments=1)
    b.box((1.86, 0.66, 0.05), (0, 0, 0.21), "soil", bevel=0.01, segments=1)
    for i in range(9):
        x = -0.78 + i * 0.195
        for y in (-0.15, 0.15):
            c = colors[(i * 2 + (1 if y > 0 else 0)) % len(colors)]
            b.blob(0.07, (x, y, 0.36), "leaf_dark", subdiv=1, rng=rng, squash=(1.3, 1.3, 1.6))
            b.blob(0.075, (x + rng.uniform(-0.03, 0.03), y + rng.uniform(-0.03, 0.03), 0.47), c, subdiv=1, rng=rng)
    _centered(b)


TARGETS["flower_bed"] = ("town/flower_bed.glb", flower_bed)
TARGETS["flower_bed_b"] = ("town/flower_bed_b.glb", lambda: flower_bed(("pastel_blue", "white_soft", "car_blue", "pastel_mint", "pastel_yellow", "white_soft")))


# --- sokak donanımı (K-162) ------------------------------------------------------------

def crossing_sign() -> None:
    """Yaya geçidi levhası: direk, mavi kare levha, beyaz üçgen, üçgenin içinde koyu yürüyen adam (kutularla)."""
    b = Builder("crossing_sign")
    b.cylinder(0.04, 0.04, 2.2, (0, 0, 0), "steel", segments=10, bevel=0.0)
    b.box((0.55, 0.04, 0.55), (0, -0.05, 2.2), "car_blue", bevel=0.03, segments=1)
    b.prism(3, 0.24, 0.02, (0, -0.075, 2.17), "white_soft", rot_x=math.pi * 0.5, bevel=0.0, start_angle=math.pi * 0.5)
    b.box((0.04, 0.02, 0.12), (0, -0.09, 2.18), "ink", bevel=0.0)
    b.box((0.035, 0.02, 0.035), (0, -0.09, 2.27), "ink", bevel=0.0)
    b.box((0.03, 0.02, 0.1), (-0.035, -0.09, 2.1), "ink", bevel=0.0, rot_y=0.4)
    b.box((0.03, 0.02, 0.1), (0.035, -0.09, 2.1), "ink", bevel=0.0, rot_y=-0.4)
    b.box((0.55, 0.04, 0.55), (0, 0.05, 2.2), "steel", bevel=0.03, segments=1)
    _centered(b)


TARGETS["crossing_sign"] = ("town/crossing_sign.glb", crossing_sign)



# --- sokak eşyaları ve park ayrıntıları (K-163) -------------------------------------------

def planter() -> None:
    """Büyük beton saksı: kare saksı, toprak, tombul çalı ve çiçekler. 1.0 × 1.0 m."""
    import random
    rng = random.Random(9)
    b = Builder("planter")
    b.box((1.0, 1.0, 0.55), (0, 0, 0.275), "steel", bevel=0.05, segments=1)
    b.box((0.86, 0.86, 0.05), (0, 0, 0.53), "soil", bevel=0.0)
    b.blob(0.38, (0, 0, 0.85), "leaf", subdiv=2, rng=rng)
    for k in range(5):
        a = math.tau * k / 5
        b.blob(0.1, (math.cos(a) * 0.3, math.sin(a) * 0.3, 0.98), ("pastel_pink", "pastel_yellow", "red", "white_soft", "neon_pink")[k], subdiv=1, rng=rng)
    _centered(b)


def hydrant() -> None:
    """Yangın musluğu: kırmızı gövde, kubbe başlık, iki yan ağız."""
    b = Builder("hydrant")
    b.cylinder(0.16, 0.16, 0.06, (0, 0, 0), "red", segments=12, bevel=0.01)
    b.cylinder(0.12, 0.11, 0.55, (0, 0, 0.06), "red", segments=12, bevel=0.0)
    b.blob(0.13, (0, 0, 0.64), "red", subdiv=1, squash=(1, 1, 0.8), wobble=0.0)
    for s in (-1.0, 1.0):
        b.cylinder(0.05, 0.05, 0.1, (0, 0, 0), "brass", segments=8, bevel=0.0)
        b.prism(8, 0.05, 0.12, (s * 0.15, 0, 0.45), "brass", rot_x=0.0, bevel=0.0)
    _centered(b)


def bike_rack() -> None:
    """Bisiklet park yeri: üç ters U demir. 1.3 × 0.6 m."""
    b = Builder("bike_rack")
    for x in (-0.6, 0.0, 0.6):
        for y in (-0.25, 0.25):
            b.box((0.05, 0.05, 0.7), (x, y, 0.35), "steel", bevel=0.0)
        b.box((0.05, 0.55, 0.05), (x, 0, 0.7), "steel", bevel=0.0)
    _centered(b)


def street_sign() -> None:
    """Sokak adı levhası: direk ve birbirine dik, direğe ortalı iki yeşil levha (üstteki yerel X, alttaki Y boyunca;
    yazıyı oyun koyar, yükseklikler models.json neighborhood.street_sign)."""
    b = Builder("street_sign")
    b.cylinder(0.04, 0.04, 2.9, (0, 0, 0), "steel", segments=10, bevel=0.0)
    b.box((1.2, 0.04, 0.22), (0, 0, 2.62), "lamp_green", bevel=0.02, segments=1)
    b.box((0.04, 1.2, 0.22), (0, 0, 2.36), "lamp_green", bevel=0.02, segments=1)
    b.box((0.04, 0.04, 0.04), (0, 0, 2.92), "steel", bevel=0.0)
    _centered(b)


def seesaw() -> None:
    """Tahterevalli: kum zemin, orta ayak, uzun tahta, iki tutamak. 3.0 × 1.0 m."""
    b = Builder("seesaw")
    b.box((3.2, 1.2, 0.08), (0, 0, 0.04), "pastel_yellow", bevel=0.03, segments=1)
    b.box((0.3, 0.4, 0.45), (0, 0, 0.3), "red", bevel=0.04, segments=1)
    b.box((2.9, 0.3, 0.06), (0, 0, 0.55), "car_blue", bevel=0.02, segments=1, rot_y=0.15)
    for x in (-1.2, 1.2):
        b.box((0.04, 0.3, 0.25), (x, 0, 0.55 + (0.18 if x < 0 else -0.18) + 0.15), "charcoal", bevel=0.0)
    _centered(b)


def pond() -> None:
    """Küçük göl: taş kenar, su, nilüfer yaprakları ve kamışlar. Çap 4.4 m."""
    import random
    rng = random.Random(4)
    b = Builder("pond")
    b.cylinder(2.2, 2.2, 0.22, (0, 0, 0), "steel", segments=28, bevel=0.06)
    b.cylinder(1.95, 1.95, 0.05, (0, 0, 0.16), "water_blue", segments=28, bevel=0.0)
    for k in range(6):
        a = rng.uniform(0, math.tau)
        r = rng.uniform(0.4, 1.5)
        b.cylinder(0.2, 0.2, 0.02, (math.cos(a) * r, math.sin(a) * r, 0.21), "leaf_light", segments=10, bevel=0.0)
        if k % 2 == 0:
            b.blob(0.06, (math.cos(a) * r, math.sin(a) * r, 0.26), "pastel_pink", subdiv=1, rng=rng)
    for k in range(7):
        a = 2.3 + k * 0.12
        b.box((0.03, 0.03, 0.7 + 0.1 * (k % 3)), (math.cos(a) * 1.8, math.sin(a) * 1.8, 0.5), "leaf_dark", bevel=0.0)
    _centered(b)


for _n, _f in (("planter", planter), ("hydrant", hydrant),
               ("bike_rack", bike_rack), ("street_sign", street_sign), ("seesaw", seesaw),
               ("pond", pond)):
    TARGETS[_n] = ("town/%s.glb" % _n, _f)


# K-164: ayrıntılı binalar, arabalar ve küçük eşyalar models_town_detail.py'de (eskilerin yerine).
import models_town_detail as _detail  # noqa: E402

TARGETS.update(_detail.TARGETS)
