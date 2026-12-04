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


def _roof(b: Builder, width: float, depth: float, wall_h: float, pitch_deg: float, color: str,
          overhang: float = 0.35, thick: float = 0.16) -> float:
    """Beşik çatı: iki eğik levha + alınlıklar. Dönüş: mahya yüksekliği."""
    a = math.radians(pitch_deg)
    rise = depth * 0.5 * math.tan(a)
    _gable(b, width - 0.02, depth - 0.02, wall_h, rise, "plaster")
    span = depth * 0.5 + overhang
    slab = span / math.cos(a)
    for side in (-1.0, 1.0):
        cy = side * (span * 0.5)
        cz = wall_h + (depth * 0.5 - span * 0.5) * math.tan(a) + thick * 0.5 / math.cos(a)
        b.box((width + overhang * 2.0, slab, thick), (0, cy, cz), color, bevel=0.03, segments=1,
              rot_x=-side * a)
    return wall_h + rise


def _window(b: Builder, center, facing: str, w: float = 0.9, h: float = 1.1, frame: str = "white_soft",
            glass: str = "glass") -> None:
    """Pencere: duvardan hafif taşan çerçeve + cam + denizlik. facing: duvarın dış normali (-y, +y, -x, +x)."""
    x, y, z = center
    if facing in ("-y", "+y"):
        s = -1.0 if facing == "-y" else 1.0
        b.box((w + 0.14, 0.08, h + 0.14), (x, y + s * 0.03, z), frame, bevel=0.02, segments=1)
        b.box((w, 0.06, h), (x, y + s * 0.06, z), glass, bevel=0.0)
        b.box((w * 0.06, 0.07, h), (x, y + s * 0.08, z), frame, bevel=0.0)
        b.box((w + 0.24, 0.16, 0.06), (x, y + s * 0.08, z - h * 0.5 - 0.06), frame, bevel=0.0)
    else:
        s = -1.0 if facing == "-x" else 1.0
        b.box((0.08, w + 0.14, h + 0.14), (x + s * 0.03, y, z), frame, bevel=0.02, segments=1)
        b.box((0.06, w, h), (x + s * 0.06, y, z), glass, bevel=0.0)
        b.box((0.07, w * 0.06, h), (x + s * 0.08, y, z), frame, bevel=0.0)
        b.box((0.16, w + 0.24, 0.06), (x + s * 0.08, y, z - h * 0.5 - 0.06), frame, bevel=0.0)


def _windows_around(b: Builder, width: float, depth: float, z: float, front_skip: float = 0.0, step: float = 2.2,
                    w: float = 0.9, h: float = 1.1, frame: str = "white_soft") -> None:
    """Bir kattaki bütün pencereler: dört yüzde eşit aralıkla. front_skip: ön yüzün ortasında kapıya bırakılan genişlik."""
    for facing, length, fixed in (("-y", width, -depth * 0.5), ("+y", width, depth * 0.5),
                                  ("-x", depth, -width * 0.5), ("+x", depth, width * 0.5)):
        n = max(1, int((length - 0.8) / step))
        for i in range(n):
            t = -length * 0.5 + (i + 0.5) * length / n
            if facing == "-y" and abs(t) < front_skip * 0.5:
                continue
            pos = (t, fixed, z) if facing in ("-y", "+y") else (fixed, t, z)
            _window(b, pos, facing, w, h, frame)


def _door(b: Builder, x: float, front_y: float, color: str, w: float = 1.0, h: float = 2.1) -> None:
    b.box((w + 0.2, 0.1, h + 0.12), (x, front_y - 0.03, h * 0.5 + 0.06), "white_soft", bevel=0.02, segments=1)
    b.box((w, 0.1, h), (x, front_y - 0.07, h * 0.5 + 0.02), color, bevel=0.02, segments=1)
    b.box((0.06, 0.06, 0.06), (x + w * 0.35, front_y - 0.14, h * 0.5), "brass", bevel=0.01, segments=1)
    b.box((w + 0.6, 0.6, 0.14), (x, front_y - 0.3, 0.07), "steel", bevel=0.03, segments=1)


# --- binalar -----------------------------------------------------------------------

def house_small(wall: str = "cream", roof: str = "terracotta", door: str = "sage") -> None:
    """Tek katlı ev: beşik çatı, ortada kapı, baca. 8 × 7 m."""
    b = Builder("house_small")
    W, D, H = 8.0, 7.0, 3.0
    b.box((W + 0.1, D + 0.1, 0.4), (0, 0, 0.2), "steel", bevel=0.04, segments=1)  # subasman
    b.box((W, D, H), (0, 0, H * 0.5 + 0.2), wall, bevel=0.06, segments=1)
    _door(b, 0.0, -D * 0.5, door)
    _windows_around(b, W, D, 1.75, front_skip=2.0)
    top = _roof(b, W, D, H + 0.2, 32.0, roof)
    b.box((0.6, 0.6, 1.4), (W * 0.25, D * 0.15, top - 0.3), "brick", bevel=0.04, segments=1)
    _centered(b)


def house_two(wall: str = "pastel_blue", roof: str = "roof_slate", door: str = "terracotta") -> None:
    """İki katlı ev: beşik çatı, kapı üstünde küçük saçak, iki kat pencere. 8 × 8 m."""
    b = Builder("house_two")
    W, D, F = 8.0, 8.0, 2.9
    b.box((W + 0.1, D + 0.1, 0.4), (0, 0, 0.2), "steel", bevel=0.04, segments=1)
    b.box((W, D, F * 2), (0, 0, F + 0.2), wall, bevel=0.06, segments=1)
    b.box((W + 0.08, D + 0.08, 0.14), (0, 0, F + 0.2), "white_soft", bevel=0.03, segments=1)  # kat silmesi
    _door(b, -1.6, -D * 0.5, door)
    b.box((1.8, 0.9, 0.12), (-1.6, -D * 0.5 - 0.45, 2.55), roof, bevel=0.03, segments=1)
    _windows_around(b, W, D, 1.75, front_skip=0.0, step=2.6)
    _windows_around(b, W, D, F + 1.65, step=2.6)
    _roof(b, W, D, F * 2 + 0.2, 30.0, roof)
    _centered(b)


def shop() -> None:
    """Köşe dükkânı: zemin katta geniş vitrin ve tenteli giriş, üstte bir kat konut, düz çatı ve korkuluk. 10 × 8 m."""
    b = Builder("shop")
    W, D, F = 10.0, 8.0, 3.2
    b.box((W, D, F * 2 + 0.4), (0, 0, F + 0.2), "plaster", bevel=0.06, segments=1)
    b.box((W + 0.2, D + 0.2, 0.5), (0, 0, F * 2 + 0.6), "white_soft", bevel=0.05, segments=1)  # korkuluk
    b.box((W - 0.6, D - 0.6, 0.1), (0, 0, F * 2 + 0.62), "charcoal", bevel=0.02, segments=1)
    # Vitrin ve kapı
    b.box((W - 1.2, 0.12, 2.3), (0, -D * 0.5 - 0.02, 1.45), "lamp_green", bevel=0.03, segments=1)
    for x in (-2.6, 2.6):
        b.box((3.4, 0.1, 1.9), (x, -D * 0.5 - 0.08, 1.45), "glass", bevel=0.01, segments=1)
    b.box((1.2, 0.1, 2.1), (0, -D * 0.5 - 0.08, 1.25), "wood_dark", bevel=0.02, segments=1)
    # Tabela ve tente
    b.box((W - 1.0, 0.16, 0.6), (0, -D * 0.5 - 0.08, F + 0.05), "cream", bevel=0.03, segments=1)
    for i in range(7):
        x = -W * 0.5 + 0.6 + (i + 0.5) * (W - 1.2) / 7
        b.box(((W - 1.2) / 7, 1.2, 0.08), (x, -D * 0.5 - 0.6, 2.75), "red" if i % 2 == 0 else "white_soft",
              bevel=0.01, segments=1, rot_x=-0.35)
    # Üst kat: dört yüzde pencere; zemin katın yanlarında ve arkasında da
    _windows_around(b, W, D, F + 1.8, step=2.4)
    for facing, length, fixed in (("+y", W, D * 0.5), ("-x", D, -W * 0.5), ("+x", D, W * 0.5)):
        n = max(1, int(length / 3.0))
        for i in range(n):
            t = -length * 0.5 + (i + 0.5) * length / n
            pos = (t, fixed, 1.7) if facing == "+y" else (fixed, t, 1.7)
            _window(b, pos, facing)
    _centered(b)


def apartment(wall: str = "pastel_yellow") -> None:
    """Dört katlı apartman: kat silmeleri, ön yüzde balkonlar, düz çatı, giriş saçağı. 12 × 10 m."""
    b = Builder("apartment")
    W, D, F, N = 12.0, 10.0, 3.0, 4
    H = F * N
    b.box((W + 0.1, D + 0.1, 0.5), (0, 0, 0.25), "steel", bevel=0.04, segments=1)
    b.box((W, D, H), (0, 0, H * 0.5 + 0.3), wall, bevel=0.08, segments=1)
    b.box((W + 0.3, D + 0.3, 0.4), (0, 0, H + 0.5), "white_soft", bevel=0.05, segments=1)
    for k in range(1, N):
        b.box((W + 0.08, D + 0.08, 0.12), (0, 0, 0.3 + k * F), "white_soft", bevel=0.03, segments=1)
    _door(b, 0.0, -D * 0.5, "wood_dark", w=1.4, h=2.3)
    b.box((2.6, 1.2, 0.15), (0, -D * 0.5 - 0.6, 2.75), "charcoal", bevel=0.03, segments=1)
    for k in range(N):
        z = 0.3 + k * F + 1.55
        _windows_around(b, W, D, z, front_skip=2.4 if k == 0 else 0.0, step=2.8, w=1.0, h=1.3)
        if k > 0:
            for x in (-3.6, 3.6):
                b.box((2.4, 1.0, 0.12), (x, -D * 0.5 - 0.5, 0.3 + k * F + 0.1), "white_soft", bevel=0.03, segments=1)
                b.box((2.4, 0.06, 0.9), (x, -D * 0.5 - 0.98, 0.3 + k * F + 0.6), "charcoal", bevel=0.01, segments=1)
    b.box((1.6, 1.6, 1.2), (W * 0.25, D * 0.2, H + 1.2), "steel", bevel=0.05, segments=1)  # çatı kulübesi
    _centered(b)


def office_block() -> None:
    """Altı katlı iş binası: her katta yüzü saran cam bant, beton silmeler, giriş saçağı. 14 × 12 m."""
    b = Builder("office_block")
    W, D, F, N = 14.0, 12.0, 3.4, 6
    H = F * N
    b.box((W, D, H), (0, 0, H * 0.5 + 0.3), "white_soft", bevel=0.08, segments=1)
    b.box((W + 0.2, D + 0.2, 0.3), (0, 0, 0.15), "charcoal", bevel=0.04, segments=1)
    for k in range(N):
        z = 0.3 + k * F + 1.7
        b.box((W - 1.2, D + 0.06, 1.9), (0, 0, z), "glass", bevel=0.02, segments=1)
        b.box((W + 0.06, D - 1.2, 1.9), (0, 0, z), "glass", bevel=0.02, segments=1)
        for x in range(-3, 4):
            b.box((0.12, D + 0.12, 1.9), (x * 2.0, 0, z), "steel", bevel=0.01, segments=1)
        for y in range(-2, 3):
            b.box((W + 0.12, 0.12, 1.9), (0, y * 2.2, z), "steel", bevel=0.01, segments=1)
    b.box((4.0, 2.0, 0.2), (0, -D * 0.5 - 1.0, 3.2), "charcoal", bevel=0.04, segments=1)
    b.box((2.4, 0.1, 2.6), (0, -D * 0.5 - 0.04, 1.6), "screen", bevel=0.02, segments=1)
    b.box((W + 0.3, D + 0.3, 0.5), (0, 0, H + 0.55), "steel", bevel=0.05, segments=1)
    b.box((3.0, 2.4, 1.6), (-W * 0.2, D * 0.15, H + 1.5), "steel", bevel=0.06, segments=1)
    _centered(b)


def car(body: str = "red") -> None:
    """Park etmiş küçük araba: yuvarlak hatlı gövde, camlı kabin, dört tekerlek, farlar. 3.8 × 1.7 m, ön yüz -Y."""
    b = Builder("car")
    L, Wd = 3.8, 1.7
    # Araba yolun kenarına paralel durur: uzun ekseni X.
    b.box((L, Wd, 0.7), (0, 0, 0.6), body, bevel=0.2, segments=3)
    b.box((L * 0.55, Wd - 0.12, 0.6), (-0.15, 0, 1.15), body, bevel=0.18, segments=3)
    b.box((L * 0.5, Wd - 0.06, 0.42), (-0.15, 0, 1.15), "screen", bevel=0.12, segments=2)
    for x in (-L * 0.32, L * 0.32):
        for y in (-Wd * 0.5 + 0.12, Wd * 0.5 - 0.12):
            b.prism(14, 0.32, 0.22, (x, y, 0.32), "charcoal", rot_x=math.pi * 0.5, bevel=0.04)
    for y in (-0.55, 0.55):
        b.box((0.06, 0.3, 0.16), (L * 0.5, y, 0.72), "pastel_yellow", bevel=0.03, segments=1)
        b.box((0.06, 0.3, 0.14), (-L * 0.5, y, 0.72), "red", bevel=0.03, segments=1)
    _centered(b)


# build_all.py hedefleri: ad → (göreli .glb yolu, kurucu)
TARGETS = {
    "house_small_a": ("town/house_small_a.glb", lambda: house_small("cream", "terracotta", "sage")),
    "house_small_b": ("town/house_small_b.glb", lambda: house_small("pastel_pink", "roof_slate", "lamp_green")),
    "house_two_a": ("town/house_two_a.glb", lambda: house_two("pastel_blue", "roof_slate", "terracotta")),
    "house_two_b": ("town/house_two_b.glb", lambda: house_two("pastel_mint", "terracotta_dark", "wood_dark")),
    "shop": ("town/shop.glb", shop),
    "apartment_a": ("town/apartment_a.glb", lambda: apartment("pastel_yellow")),
    "apartment_b": ("town/apartment_b.glb", lambda: apartment("brick")),
    "office_block": ("town/office_block.glb", office_block),
    "car_red": ("town/car_red.glb", lambda: car("red")),
    "car_blue": ("town/car_blue.glb", lambda: car("car_blue")),
    "car_yellow": ("town/car_yellow.glb", lambda: car("car_yellow")),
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


def flower_bed() -> None:
    """Çiçek tarhı: alçak taş kenarlı toprak, üstünde renkli çiçek kümeleri. 2.0 × 0.8 m."""
    import random
    b = Builder("flower_bed")
    rng = random.Random(5)
    b.box((2.0, 0.8, 0.22), (0, 0, 0.11), "steel", bevel=0.04, segments=1)
    b.box((1.86, 0.66, 0.05), (0, 0, 0.21), "soil", bevel=0.01, segments=1)
    colors = ["pastel_pink", "pastel_yellow", "red", "white_soft", "neon_pink", "mustard"]
    for i in range(9):
        x = -0.78 + i * 0.195
        for y in (-0.15, 0.15):
            c = colors[(i * 2 + (1 if y > 0 else 0)) % len(colors)]
            b.blob(0.07, (x, y, 0.36), "leaf_dark", subdiv=1, rng=rng, squash=(1.3, 1.3, 1.6))
            b.blob(0.075, (x + rng.uniform(-0.03, 0.03), y + rng.uniform(-0.03, 0.03), 0.47), c, subdiv=1, rng=rng)
    _centered(b)


TARGETS["flower_bed"] = ("town/flower_bed.glb", flower_bed)


# --- sokak donanımı (K-162) ------------------------------------------------------------

def traffic_light() -> None:
    """Trafik ışığı: kaide, direk, üç gözlü kafa. Gözler koyu; oyun yanan gözü kendisi çizer (models.json
    neighborhood.life.lenses: yükseklik ve öne uzaklık). Taban ve kafa simetrik: ortalanınca direk eksende kalır."""
    b = Builder("traffic_light")
    b.box((0.4, 0.4, 0.08), (0, 0, 0.04), "charcoal", bevel=0.02, segments=1)
    b.cylinder(0.06, 0.05, 2.3, (0, 0, 0.08), "charcoal", segments=10, bevel=0.0)
    b.box((0.3, 0.26, 0.86), (0, 0, 2.62), "lamp_green", bevel=0.04, segments=1)
    # Gözler (ön ve arka): ön -Y yüzünde koyu disk + güneşlik; arkada aynı derinlikte kapak (simetri için).
    for z in (2.88, 2.62, 2.36):
        b.prism(14, 0.085, 0.03, (0, -0.145, z), "screen", rot_x=math.pi * 0.5, bevel=0.005)
        b.box((0.22, 0.05, 0.03), (0, -0.155, z + 0.1), "lamp_green", bevel=0.01, segments=1)
        b.box((0.22, 0.05, 0.03), (0, 0.155, z + 0.1), "lamp_green", bevel=0.01, segments=1)
    _centered(b)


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


TARGETS["traffic_light"] = ("town/traffic_light.glb", traffic_light)
TARGETS["crossing_sign"] = ("town/crossing_sign.glb", crossing_sign)
