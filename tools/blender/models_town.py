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
    # K-163 cephe: ön pencerelerin altında çiçek kutusu, kapının yanında lamba, basamakta paspas
    for x in (-W / 3.0, W / 3.0):
        _window_box(b, x, -D * 0.5, 1.0)
    _door_lamp(b, 0.85, -D * 0.5, 2.3)
    b.box((0.9, 0.42, 0.02), (0, -D * 0.5 - 0.35, 0.15), "terracotta", bevel=0.0)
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
    # K-163 cephe: üst kat pencerelerinin altında çiçek kutusu, kapı yanında lamba, paspas
    for x in (-2.0, 2.0):
        _window_box(b, x, -D * 0.5, F + 0.9)
    _door_lamp(b, -0.75, -D * 0.5, 2.3)
    b.box((0.9, 0.42, 0.02), (-1.6, -D * 0.5 - 0.35, 0.15), "terracotta", bevel=0.0)
    _centered(b)


def shop(kind: str = "") -> None:
    """Köşe dükkânı: zemin katta geniş vitrin ve tenteli giriş, üstte bir kat konut, düz çatı ve korkuluk. 10 × 8 m.
    kind (K-163): "bakery" fırın, "barber" berber, "florist" çiçekçi — tabela rengi, tente rengi ve ikonu; boş: eski düz dükkân."""
    b = Builder("shop")
    sign, stripe = {"bakery": ("mustard", "red"), "barber": ("car_blue", "car_blue"), "florist": ("pastel_pink", "sage")}.get(kind, ("cream", "red"))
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
    b.box((W - 1.0, 0.16, 0.6), (0, -D * 0.5 - 0.08, F + 0.05), sign, bevel=0.03, segments=1)
    _shop_icon(b, kind, -D * 0.5 - 0.2, F + 0.05)
    # Vitrinin arkasında ürünler (renkli kutular), K-163
    for i, x in enumerate((-3.8, -3.0, -2.2, -1.5, 1.5, 2.2, 3.0, 3.8)):
        c = ("mustard", "pastel_pink", "pastel_mint", "terracotta")[i % 4]
        b.box((0.5, 0.4, 0.35 + 0.15 * (i % 2)), (x, -D * 0.5 + 0.35, 0.75), c, bevel=0.02, segments=1)
    for i in range(7):
        x = -W * 0.5 + 0.6 + (i + 0.5) * (W - 1.2) / 7
        b.box(((W - 1.2) / 7, 1.2, 0.08), (x, -D * 0.5 - 0.6, 2.75), stripe if i % 2 == 0 else "white_soft",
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
    # K-163 cephe: balkonlarda saksılar, yan duvarda klima dış üniteleri
    import random
    rng = random.Random(3)
    for k in range(1, N):
        for x in (-3.6, 3.6):
            for dx in (-0.8, 0.0, 0.8):
                if rng.random() < 0.6:
                    zb = 0.3 + k * F + 0.16
                    b.cylinder(0.14, 0.11, 0.25, (x + dx, -D * 0.5 - 0.75, zb), "terracotta", segments=8, bevel=0.0)
                    b.blob(0.2, (x + dx, -D * 0.5 - 0.75, zb + 0.4), "leaf", subdiv=1, rng=rng)
    for k in range(N):
        for y in (-2.0, 2.0):
            if (k + int(y)) % 2 == 0:
                b.box((0.3, 0.8, 0.55), (W * 0.5 + 0.15, y, 0.3 + k * F + 0.8), "white_soft", bevel=0.03, segments=1)
                b.prism(12, 0.2, 0.04, (W * 0.5 + 0.31, y, 0.3 + k * F + 0.8), "charcoal", bevel=0.0)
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
    "shop_bakery": ("town/shop_bakery.glb", lambda: shop("bakery")),
    "shop_barber": ("town/shop_barber.glb", lambda: shop("barber")),
    "shop_florist": ("town/shop_florist.glb", lambda: shop("florist")),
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



# --- sokak eşyaları ve park ayrıntıları (K-163) -------------------------------------------

def trash_bin() -> None:
    """Çöp kutusu: koyu yeşil gövde, kapak, ayak. Çap 0.5 m."""
    b = Builder("trash_bin")
    b.cylinder(0.22, 0.25, 0.8, (0, 0, 0.05), "lamp_green", segments=14, bevel=0.02)
    b.cylinder(0.27, 0.27, 0.06, (0, 0, 0.85), "charcoal", segments=14, bevel=0.02)
    b.cylinder(0.12, 0.12, 0.05, (0, 0, 0.0), "charcoal", segments=10, bevel=0.0)
    b.box((0.2, 0.04, 0.12), (0, -0.24, 0.6), "white_soft", bevel=0.01, segments=1)
    _centered(b)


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


def mailbox() -> None:
    """Posta kutusu: direk üstünde sarı kutu, ağzı önde."""
    b = Builder("mailbox")
    b.box((0.08, 0.08, 0.8), (0, 0, 0.4), "charcoal", bevel=0.0)
    b.box((0.45, 0.35, 0.55), (0, 0, 1.08), "mustard", bevel=0.04, segments=1)
    b.box((0.25, 0.04, 0.05), (0, -0.18, 1.2), "charcoal", bevel=0.0)
    b.box((0.47, 0.37, 0.05), (0, 0, 1.38), "charcoal", bevel=0.02, segments=1)
    _centered(b)


def bike_rack() -> None:
    """Bisiklet park yeri: üç ters U demir. 1.3 × 0.6 m."""
    b = Builder("bike_rack")
    for x in (-0.6, 0.0, 0.6):
        for y in (-0.25, 0.25):
            b.box((0.05, 0.05, 0.7), (x, y, 0.35), "steel", bevel=0.0)
        b.box((0.05, 0.55, 0.05), (x, 0, 0.7), "steel", bevel=0.0)
    _centered(b)


def bus_stop() -> None:
    """Otobüs durağı: çatı, arka ve yan cam, arkada bank, yanında yuvarlak durak levhalı direk. Ön yüz -Y (yola).
    3.2 × 1.4 m; bankın oturma yeri ortadan 0.3 m arkada (models.json neighborhood.bus_stop.seat_back)."""
    b = Builder("bus_stop")
    for x in (-1.5, 1.5):
        for y in (-0.6, 0.6):
            b.box((0.08, 0.08, 2.4), (x, y, 1.2), "charcoal", bevel=0.0)
    b.box((3.3, 1.5, 0.1), (0, 0, 2.45), "lamp_green", bevel=0.03, segments=1)
    b.box((3.0, 0.04, 1.8), (0, 0.6, 1.2), "glass", bevel=0.0)
    for x in (-1.5, 1.5):
        b.box((0.04, 1.1, 1.8), (x, 0.0, 1.2), "glass", bevel=0.0)
    b.box((2.2, 0.4, 0.06), (0, 0.3, 0.45), "wood", bevel=0.01, segments=1)
    for x in (-0.9, 0.9):
        b.box((0.06, 0.3, 0.42), (x, 0.3, 0.21), "charcoal", bevel=0.0)
    b.box((1.0, 0.03, 1.4), (-0.9, 0.57, 1.3), "pastel_blue", bevel=0.0)  # reklam panosu
    b.box((0.06, 0.06, 2.6), (1.8, -0.5, 1.3), "steel", bevel=0.0)
    b.prism(16, 0.22, 0.04, (1.8, -0.5, 2.5), "lamp_green", rot_x=math.pi * 0.5, bevel=0.0)
    b.prism(16, 0.16, 0.05, (1.8, -0.5, 2.5), "white_soft", rot_x=math.pi * 0.5, bevel=0.0)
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


for _n, _f in (("trash_bin", trash_bin), ("planter", planter), ("hydrant", hydrant), ("mailbox", mailbox),
               ("bike_rack", bike_rack), ("bus_stop", bus_stop), ("street_sign", street_sign), ("seesaw", seesaw),
               ("pond", pond)):
    TARGETS[_n] = ("town/%s.glb" % _n, _f)
