"""Mahalle binalarının ayrıntılı hâli (K-164): evler, apartmanlar, dükkânlar, iş binası (arabalar ve küçük eşyalar
models_street_detail.py).

models_town.py'deki eski kutu modellerin yerine geçer (TARGETS burada güncellenir). Aynı kurallar: ortak palet, ön yüz
-Y (Godot'da +Z), taban Z = 0, X/Y'de ortalı; arabaların önü +X. Bina üçgeni en çok 8.000, küçük eşya 3.000.
Ayrıntılar: içeri gömük çerçeveli pencereler (kayıt, denizlik, lento, evlerde panjur), panelli kapılar ve saçaklar,
köşe taşları, korniş, oluk ve yağmur borusu, kiremit sıraları ve mahya; dükkânda bölmeli vitrin, kıvrık tente ve
saçağı, çatıda klima ve depo; arabada jantlı lastik, tampon, ızgara, far, plaka, ayna, kapı çizgisi, eğik camlar.
"""

import math
import random

import models_town as mt
from common import Builder

_FACES = {"-y": ((1.0, 0.0), (0.0, -1.0)), "+y": ((-1.0, 0.0), (0.0, 1.0)),
          "-x": ((0.0, 1.0), (-1.0, 0.0)), "+x": ((0.0, -1.0), (1.0, 0.0))}


def _fb(b: Builder, facing: str, base, a: float, o: float, z: float, sa: float, so: float, sz: float, color: str,
        bevel: float = 0.0, segments: int = 1) -> None:
    """Duvara göre kutu: base duvar yüzeyindeki nokta (x, y); a duvar boyunca, o dışarı, z yukarı."""
    (ax, ay), (ox, oy) = _FACES[facing]
    pos = (base[0] + ax * a + ox * o, base[1] + ay * a + oy * o, z)
    size = (sa, so, sz) if abs(ax) > 0.5 else (so, sa, sz)
    b.box(size, pos, color, bevel=bevel, segments=segments)


def window(b: Builder, center, facing: str, w: float = 0.9, h: float = 1.1, frame: str = "white_soft",
           shutters: str = "", detail: bool = True) -> None:
    """İçeri gömük pencere: koyu iç kenar, cam, dört kenar kasa, kayıt (dikey + üst yatay), denizlik, lento;
    shutters renk adı verilirse iki yanda panjur. detail=False: arka/yan yüzler için sade (kasa + cam + denizlik)."""
    x, y, z = center
    p = (x, y)
    _fb(b, facing, p, 0, 0.005, z, w + 0.04, 0.03, h + 0.04, "ink")
    _fb(b, facing, p, 0, 0.02, z, w, 0.02, h, "glass")
    for s in (-1.0, 1.0):
        _fb(b, facing, p, 0, 0.04, z + s * (h * 0.5 + 0.04), w + 0.2, 0.07, 0.08, frame)
        _fb(b, facing, p, s * (w * 0.5 + 0.06), 0.04, z, 0.08, 0.07, h + 0.16, frame)
    _fb(b, facing, p, 0, 0.09, z - h * 0.5 - 0.11, w + 0.3, 0.16, 0.06, frame)
    if not detail:
        return
    _fb(b, facing, p, 0, 0.035, z, 0.05, 0.03, h, frame)
    _fb(b, facing, p, 0, 0.035, z + h * 0.18, w, 0.03, 0.05, frame)
    _fb(b, facing, p, 0, 0.03, z + h * 0.5 + 0.14, w + 0.34, 0.06, 0.1, frame)
    if shutters:
        for s in (-1.0, 1.0):
            _fb(b, facing, p, s * (w * 0.5 + 0.12 + w * 0.25), 0.03, z, w * 0.5, 0.04, h + 0.1, shutters)
            for k in (-1.0, 0.0, 1.0):
                _fb(b, facing, p, s * (w * 0.5 + 0.12 + w * 0.25), 0.055, z + k * h * 0.3, w * 0.44, 0.01, 0.03, "ink")


def windows_around(b: Builder, width: float, depth: float, z: float, front_skip: float = 0.0, step: float = 2.2,
                   w: float = 0.9, h: float = 1.1, frame: str = "white_soft", shutters: str = "",
                   side_detail: bool = True) -> None:
    """Bir kattaki pencereler: ön yüz ayrıntılı (panjurlu olabilir), yan ve arka yüz side_detail kadar."""
    for facing, length, fixed in (("-y", width, -depth * 0.5), ("+y", width, depth * 0.5),
                                  ("-x", depth, -width * 0.5), ("+x", depth, width * 0.5)):
        n = max(1, int((length - 0.8) / step))
        for i in range(n):
            t = -length * 0.5 + (i + 0.5) * length / n
            if facing == "-y" and abs(t) < front_skip * 0.5:
                continue
            pos = (t, fixed, z) if facing in ("-y", "+y") else (fixed, t, z)
            front = facing == "-y"
            window(b, pos, facing, w, h, frame, shutters if front else "", detail=front or side_detail)


def door(b: Builder, x: float, front_y: float, color: str, w: float = 1.0, h: float = 2.1, glass: bool = False,
         canopy: str = "", step: bool = True) -> None:
    """Panelli kapı: kasa, koyu iç kenar, kanat, dört panel (ya da üstte cam), kol; basamak; canopy renk verilirse
    üstte konsollu küçük saçak."""
    p = (x, front_y)
    f = "-y"
    _fb(b, f, p, 0, 0.005, h * 0.5 + 0.02, w + 0.06, 0.03, h + 0.04, "ink")
    for s in (-1.0, 1.0):
        _fb(b, f, p, s * (w * 0.5 + 0.08), 0.05, h * 0.5 + 0.06, 0.12, 0.08, h + 0.12, "white_soft")
    _fb(b, f, p, 0, 0.05, h + 0.14, w + 0.4, 0.08, 0.14, "white_soft")
    _fb(b, f, p, 0, 0.03, h * 0.5 + 0.02, w, 0.04, h, color)
    if glass:
        _fb(b, f, p, 0, 0.055, h * 0.68, w * 0.7, 0.02, h * 0.42, "glass")
        _fb(b, f, p, 0, 0.065, h * 0.68, 0.04, 0.02, h * 0.42, color)
    else:
        for zz in (h * 0.3, h * 0.72):
            for s in (-1.0, 1.0):
                _fb(b, f, p, s * w * 0.21, 0.055, zz, w * 0.34, 0.02, h * 0.32, color, bevel=0.01, segments=1)
    _fb(b, f, p, w * 0.36, 0.09, h * 0.48, 0.06, 0.06, 0.06, "brass")
    if step:
        _fb(b, f, p, 0, 0.32, 0.08, w + 0.7, 0.62, 0.16, "steel", bevel=0.03)
        _fb(b, f, p, 0, 0.22, 0.17, w * 0.9, 0.4, 0.02, "terracotta")
    if canopy:
        _fb(b, f, p, 0, 0.45, h + 0.45, w + 0.8, 0.9, 0.08, canopy, bevel=0.02)
        for s in (-1.0, 1.0):
            _fb(b, f, p, s * (w * 0.5 + 0.25), 0.25, h + 0.3, 0.06, 0.5, 0.25, "white_soft")


def quoins(b: Builder, width: float, depth: float, z0: float, z1: float, color: str) -> None:
    """Köşe taşları: dört dikey köşede sırayla uzun-kısa taşlar (iki yüzde)."""
    n = int((z1 - z0) / 0.42)
    for cx in (-1.0, 1.0):
        for cy in (-1.0, 1.0):
            for i in range(n):
                z = z0 + 0.21 + i * 0.42
                long_x = i % 2 == 0
                lx, ly = (0.55, 0.3) if long_x else (0.3, 0.55)
                b.box((lx, 0.05, 0.34), (cx * (width * 0.5 - lx * 0.5), cy * (depth * 0.5 + 0.02), z), color, bevel=0.0)
                b.box((0.05, ly, 0.34), (cx * (width * 0.5 + 0.02), cy * (depth * 0.5 - ly * 0.5), z), color, bevel=0.0)


def cornice(b: Builder, width: float, depth: float, z: float, color: str = "white_soft") -> None:
    """Basamaklı korniş: üstte geniş, altında dar iki bant."""
    b.box((width + 0.36, depth + 0.36, 0.14), (0, 0, z + 0.07), color, bevel=0.03, segments=1)
    b.box((width + 0.2, depth + 0.2, 0.1), (0, 0, z - 0.05), color, bevel=0.02, segments=1)


def roof(b: Builder, width: float, depth: float, wall_h: float, pitch_deg: float, color: str, ridge: str,
         overhang: float = 0.4, thick: float = 0.16, rows: int = 7) -> float:
    """Beşik çatı: alınlık, iki eğik levha, kiremit sıraları, mahya, saçak altı tahtası, oluk ve iki yağmur borusu.
    Dönüş: mahya yüksekliği."""
    a = math.radians(pitch_deg)
    rise = depth * 0.5 * math.tan(a)
    mt._gable(b, width - 0.02, depth - 0.02, wall_h, rise, "plaster")
    span = depth * 0.5 + overhang
    slab = span / math.cos(a)
    eave_z = wall_h - overhang * math.tan(a)
    for side in (-1.0, 1.0):
        cy = side * (span * 0.5)
        cz = wall_h + (depth * 0.5 - span * 0.5) * math.tan(a) + thick * 0.5 / math.cos(a)
        b.box((width + overhang * 2.0, slab, thick), (0, cy, cz), color, bevel=0.03, segments=1, rot_x=-side * a)
        # Kiremit sıraları: levhanın üstünde eşit aralıklı çıtalar.
        nrm = (side * math.sin(a), math.cos(a))
        for i in range(rows):
            t = (i + 0.5) / rows
            y = side * span * (1.0 - t)
            z = eave_z + span * t * math.tan(a)
            b.box((width + overhang * 2.0 + 0.02, 0.07, 0.035),
                  (0, y + nrm[0] * (thick + 0.01), z + nrm[1] * (thick + 0.01)), ridge, bevel=0.0, rot_x=-side * a)
        # Saçak altı tahtası, oluk, yağmur borusu.
        b.box((width + overhang * 2.0, 0.04, 0.18), (0, side * (span - 0.02), eave_z - 0.02), "white_soft", bevel=0.0)
        b.box((width + overhang * 2.0, 0.14, 0.1), (0, side * (span + 0.05), eave_z - 0.04), "steel", bevel=0.02, segments=1)
        for sx in (-1.0, 1.0):
            px = sx * (width * 0.5 - 0.2)
            b.box((0.09, 0.09, eave_z - 0.1), (px, side * (depth * 0.5 + 0.07), (eave_z - 0.1) * 0.5), "steel", bevel=0.0)
            b.box((0.09, span - depth * 0.5 + 0.1, 0.09), (px, side * (depth * 0.5 + (span - depth * 0.5) * 0.5 + 0.05),
                  eave_z - 0.12), "steel", bevel=0.0)
    b.box((width + overhang * 2.0 + 0.06, 0.24, 0.14), (0, 0, wall_h + rise + thick * 0.9), ridge, bevel=0.04, segments=1)
    return wall_h + rise


# --- binalar -------------------------------------------------------------------------

def house_small(wall: str = "cream", roof_color: str = "terracotta", door_color: str = "sage", shutters: str = "sage") -> None:
    """Tek katlı ev: köşe taşları, panjurlu pencereler, kiremitli beşik çatı, oluk ve borular, saçaklı panelli kapı,
    baca, çiçek kutuları, kapı lambası. 8 × 7 m."""
    b = Builder("house_small")
    W, D, H = 8.0, 7.0, 3.0
    b.box((W + 0.12, D + 0.12, 0.4), (0, 0, 0.2), "steel", bevel=0.04, segments=1)
    b.box((W, D, H), (0, 0, H * 0.5 + 0.2), wall, bevel=0.03, segments=1)
    quoins(b, W, D, 0.4, H + 0.2, "white_soft")
    door(b, 0.0, -D * 0.5, door_color, canopy=roof_color)
    windows_around(b, W, D, 1.75, front_skip=2.0, shutters=shutters, side_detail=False)
    top = roof(b, W, D, H + 0.2, 32.0, roof_color, "terracotta_dark" if roof_color == "terracotta" else "charcoal")
    b.box((0.62, 0.62, 1.4), (W * 0.25, D * 0.15, top - 0.3), "brick", bevel=0.03, segments=1)
    b.box((0.74, 0.74, 0.1), (W * 0.25, D * 0.15, top + 0.42), "steel", bevel=0.02, segments=1)
    for x in (-W / 3.0, W / 3.0):
        mt._window_box(b, x, -D * 0.5 - 0.05, 0.95)
    mt._door_lamp(b, 0.9, -D * 0.5, 2.3)
    mt._centered(b)


def house_two(wall: str = "pastel_blue", roof_color: str = "roof_slate", door_color: str = "terracotta",
              shutters: str = "white_soft") -> None:
    """İki katlı ev: köşe taşları, kat silmesi, iki kat panjurlu pencere, kiremitli çatı, oluk, saçaklı kapı. 8 × 8 m."""
    b = Builder("house_two")
    W, D, F = 8.0, 8.0, 2.9
    b.box((W + 0.12, D + 0.12, 0.4), (0, 0, 0.2), "steel", bevel=0.04, segments=1)
    b.box((W, D, F * 2), (0, 0, F + 0.2), wall, bevel=0.03, segments=1)
    b.box((W + 0.1, D + 0.1, 0.14), (0, 0, F + 0.2), "white_soft", bevel=0.02, segments=1)
    quoins(b, W, D, 0.4, F * 2 + 0.2, "white_soft")
    door(b, -1.6, -D * 0.5, door_color, glass=True, canopy=roof_color)
    windows_around(b, W, D, 1.75, step=2.6, shutters=shutters, side_detail=False)
    windows_around(b, W, D, F + 1.65, step=2.6, shutters=shutters, side_detail=False)
    roof(b, W, D, F * 2 + 0.2, 30.0, roof_color, "charcoal" if roof_color == "roof_slate" else "terracotta_dark")
    for x in (-2.0, 2.0):
        mt._window_box(b, x, -D * 0.5 - 0.05, F + 0.88)
    mt._door_lamp(b, -0.7, -D * 0.5, 2.3)
    mt._centered(b)


def _awning(b: Builder, x0: float, x1: float, front_y: float, z: float, stripe: str, n: int = 7) -> None:
    """Kıvrık tente: duvardan dışarı ve aşağı inen, giderek dikleşen üç dilim (kumaş kavisi), önde dalgalı saçak,
    iki yanda duvardan tente ucuna uzanan demir kol."""
    width = (x1 - x0) / n
    segs = ((0.5, 0.3), (0.45, 0.55), (0.3, 0.95))  # (dilim boyu, yataydan aşağı açı)
    end_y, end_z = front_y, z
    for i in range(n):
        x = x0 + (i + 0.5) * width
        color = stripe if i % 2 == 0 else "white_soft"
        y, zz = front_y, z
        for length, ang in segs:
            dy, dz = -math.cos(ang) * length, -math.sin(ang) * length
            b.box((width + 0.01, length, 0.04), (x, y + dy * 0.5, zz + dz * 0.5), color, bevel=0.0, rot_x=ang)
            y += dy
            zz += dz
        end_y, end_z = y, zz
        for k in range(2):
            b.box((width * 0.5, 0.03, 0.14), (x - width * 0.25 + k * width * 0.5, y, zz - 0.07),
                  color if k == 0 else "white_soft", bevel=0.0)
    arm_z0 = z - 0.7
    dy, dz = end_y - front_y, end_z - arm_z0
    length = math.hypot(dy, dz)
    for x in (x0 + 0.05, x1 - 0.05):
        b.box((0.03, length, 0.03), (x, front_y + dy * 0.5, arm_z0 + dz * 0.5), "charcoal", bevel=0.0,
              rot_x=math.atan2(-dz, -dy))


def shop(kind: str = "") -> None:
    """Köşe dükkânı: pilastrlar, alt kaplama, bölmeli vitrin, camlı kapı, çerçeveli tabela ve ikon, kıvrık tente,
    üst katta ayrıntılı pencereler, korniş ve korkuluk, çatıda klima ve su deposu. 10 × 8 m."""
    b = Builder("shop")
    sign, stripe = {"bakery": ("mustard", "red"), "barber": ("car_blue", "car_blue"),
                    "florist": ("pastel_pink", "sage")}.get(kind, ("cream", "red"))
    W, D, F = 10.0, 8.0, 3.2
    fy = -D * 0.5
    b.box((W, D, F * 2 + 0.4), (0, 0, F + 0.2), "plaster", bevel=0.03, segments=1)
    cornice(b, W, D, F * 2 + 0.45)
    b.box((W + 0.2, D + 0.2, 0.5), (0, 0, F * 2 + 0.85), "white_soft", bevel=0.04, segments=1)
    b.box((W - 0.6, D - 0.6, 0.1), (0, 0, F * 2 + 0.87), "charcoal", bevel=0.02, segments=1)
    # Zemin kat cephesi: pilastrlar, alt kaplama, bölmeli vitrinler, camlı kapı.
    for x in (-W * 0.5 + 0.2, -0.85, 0.85, W * 0.5 - 0.2):
        b.box((0.36, 0.14, 2.9), (x, fy - 0.07, 1.45), "white_soft", bevel=0.02, segments=1)
    for s in (-1.0, 1.0):
        cx = s * 2.75
        b.box((3.6, 0.12, 0.5), (cx, fy - 0.06, 0.25), "lamp_green", bevel=0.02, segments=1)
        b.box((3.6, 0.04, 1.9), (cx, fy - 0.01, 1.5), "ink", bevel=0.0)
        b.box((3.5, 0.03, 1.8), (cx, fy - 0.03, 1.5), "glass", bevel=0.0)
        for k in (-1, 0, 1, 2):
            b.box((0.06, 0.08, 1.9), (cx - 1.75 + (k + 1) * 3.5 / 3.0, fy - 0.05, 1.5), "lamp_green", bevel=0.0)
        b.box((3.6, 0.08, 0.08), (cx, fy - 0.05, 2.47), "lamp_green", bevel=0.0)
        b.box((3.6, 0.08, 0.06), (cx, fy - 0.05, 1.95), "lamp_green", bevel=0.0)
    b.box((1.3, 0.04, 2.3), (0, fy - 0.01, 1.15), "ink", bevel=0.0)
    b.box((1.2, 0.06, 2.2), (0, fy - 0.04, 1.12), "lamp_green", bevel=0.01, segments=1)
    b.box((0.9, 0.03, 1.6), (0, fy - 0.07, 1.25), "glass", bevel=0.0)
    b.box((0.6, 0.06, 0.05), (0, fy - 0.11, 1.05), "steel", bevel=0.0)
    b.box((1.8, 0.7, 0.12), (0, fy - 0.35, 0.06), "steel", bevel=0.02, segments=1)
    # Vitrinin arkasında ürünler (K-163).
    for i, x in enumerate((-3.8, -3.0, -2.2, -1.5, 1.5, 2.2, 3.0, 3.8)):
        c = ("mustard", "pastel_pink", "pastel_mint", "terracotta")[i % 4]
        b.box((0.5, 0.4, 0.35 + 0.15 * (i % 2)), (x, fy + 0.35, 0.75), c, bevel=0.02, segments=1)
    # Çerçeveli tabela ve ikon, tente.
    b.box((W - 0.8, 0.12, 0.72), (0, fy - 0.06, F + 0.05), "lamp_green", bevel=0.02, segments=1)
    b.box((W - 1.0, 0.16, 0.6), (0, fy - 0.1, F + 0.05), sign, bevel=0.03, segments=1)
    mt._shop_icon(b, kind, fy - 0.22, F + 0.05)
    _awning(b, -W * 0.5 + 0.6, W * 0.5 - 0.6, fy - 0.1, 2.82, stripe)
    # Üst kat.
    windows_around(b, W, D, F + 1.8, step=2.4, side_detail=False)
    for facing, length, fixed in (("+y", W, D * 0.5), ("-x", D, -W * 0.5), ("+x", D, W * 0.5)):
        n = max(1, int(length / 3.0))
        for i in range(n):
            t = -length * 0.5 + (i + 0.5) * length / n
            pos = (t, fixed, 1.7) if facing == "+y" else (fixed, t, 1.7)
            window(b, pos, facing, detail=False)
    # Çatı: klima, su deposu, kapak.
    top = F * 2 + 0.92
    b.box((1.0, 0.7, 0.6), (-2.5, 1.5, top + 0.3), "white_soft", bevel=0.03, segments=1)
    b.prism(14, 0.25, 0.03, (-2.5, 1.5, top + 0.62), "charcoal", bevel=0.0)
    b.cylinder(0.5, 0.5, 0.9, (2.4, 1.2, top), "steel", segments=14, bevel=0.03)
    b.box((0.8, 0.8, 0.25), (0.5, -1.5, top + 0.12), "charcoal", bevel=0.02, segments=1)
    mt._centered(b)


def apartment(wall: str = "pastel_yellow") -> None:
    """Dört katlı apartman: köşe pilastrları, kat silmeleri, ayrıntılı ön pencereler, çubuk korkuluklu balkonlar ve
    saksılar, camlı giriş kapısı, saçak, basamaklar, korniş, yan duvarda klimalar, çatı kulübesi. 12 × 10 m."""
    b = Builder("apartment")
    W, D, F, N = 12.0, 10.0, 3.0, 4
    H = F * N
    rng = random.Random(3)
    b.box((W + 0.12, D + 0.12, 0.5), (0, 0, 0.25), "steel", bevel=0.04, segments=1)
    b.box((W, D, H), (0, 0, H * 0.5 + 0.3), wall, bevel=0.03, segments=1)
    for cx in (-1.0, 1.0):  # köşe pilastrları (köşe taşı yerine: üçgen sınırı)
        for cy in (-1.0, 1.0):
            b.box((0.36, 0.36, H), (cx * (W * 0.5 - 0.12), cy * (D * 0.5 - 0.12), H * 0.5 + 0.3), "white_soft", bevel=0.02, segments=1)
    cornice(b, W, D, H + 0.35)
    b.box((W + 0.3, D + 0.3, 0.3), (0, 0, H + 0.7), "white_soft", bevel=0.04, segments=1)
    for k in range(1, N):
        b.box((W + 0.08, D + 0.08, 0.12), (0, 0, 0.3 + k * F), "white_soft", bevel=0.02, segments=1)
    door(b, 0.0, -D * 0.5, "wood_dark", w=1.4, h=2.3, glass=True, step=False)
    for i, (dy, dz) in enumerate(((0.35, 0.1), (0.65, 0.22), (0.95, 0.34))):
        b.box((2.6 - i * 0.2, 0.32, 0.12), (0, -D * 0.5 - 1.1 + dy, 0.06 + i * 0.12), "steel", bevel=0.02, segments=1)
    b.box((2.8, 1.3, 0.14), (0, -D * 0.5 - 0.65, 2.85), "charcoal", bevel=0.03, segments=1)
    for s in (-1.0, 1.0):
        b.box((0.08, 0.08, 2.6), (s * 1.2, -D * 0.5 - 1.2, 1.4), "charcoal", bevel=0.0)
    for k in range(N):
        z = 0.3 + k * F + 1.55
        windows_around(b, W, D, z, front_skip=2.4 if k == 0 else 0.0, step=2.8, w=1.0, h=1.3, side_detail=False)
        if k == 0:
            continue
        for x in (-3.6, 3.6):
            zb = 0.3 + k * F
            b.box((2.4, 1.0, 0.12), (x, -D * 0.5 - 0.5, zb + 0.1), "white_soft", bevel=0.02, segments=1)
            b.box((2.4, 0.05, 0.05), (x, -D * 0.5 - 0.98, zb + 1.05), "charcoal", bevel=0.0)
            for s in (-1.0, 1.0):
                b.box((0.05, 1.0, 0.05), (x + s * 1.18, -D * 0.5 - 0.5, zb + 1.05), "charcoal", bevel=0.0)
            for j in range(7):
                b.box((0.025, 0.025, 0.9), (x - 1.05 + j * 0.35, -D * 0.5 - 0.98, zb + 0.6), "charcoal", bevel=0.0)
            for dx in (-0.8, 0.0, 0.8):
                if rng.random() < 0.6:
                    b.cylinder(0.14, 0.11, 0.25, (x + dx, -D * 0.5 - 0.7, zb + 0.16), "terracotta", segments=8, bevel=0.0)
                    b.blob(0.2, (x + dx, -D * 0.5 - 0.7, zb + 0.56), "leaf", subdiv=1, rng=rng)
    for k in range(N):
        for y in (-2.0, 2.0):
            if (k + int(y)) % 2 == 0:
                b.box((0.3, 0.8, 0.55), (W * 0.5 + 0.15, y, 0.3 + k * F + 0.8), "white_soft", bevel=0.03, segments=1)
                b.prism(12, 0.2, 0.04, (W * 0.5 + 0.31, y, 0.3 + k * F + 0.8), "charcoal", bevel=0.0)
    b.box((1.6, 1.6, 1.2), (W * 0.25, D * 0.2, H + 1.45), "steel", bevel=0.04, segments=1)
    b.box((1.8, 1.8, 0.1), (W * 0.25, D * 0.2, H + 2.1), "charcoal", bevel=0.02, segments=1)
    mt._centered(b)


def office_block() -> None:
    """Altı katlı iş binası: köşe kolonları, her katta parapet bandı + cam şerit, dikey cam kayıtları, kat döşeme
    çizgileri, sütunlu ve saçaklı cam giriş, çatıda korkuluk, makine dairesi ve anten. 14 × 12 m."""
    b = Builder("office_block")
    W, D, F, N = 14.0, 12.0, 3.4, 6
    H = F * N
    b.box((W, D, H), (0, 0, H * 0.5 + 0.3), "white_soft", bevel=0.04, segments=1)
    b.box((W + 0.3, D + 0.3, 0.3), (0, 0, 0.15), "charcoal", bevel=0.03, segments=1)
    for cx in (-1.0, 1.0):
        for cy in (-1.0, 1.0):
            b.box((0.5, 0.5, H + 0.3), (cx * (W * 0.5 - 0.15), cy * (D * 0.5 - 0.15), (H + 0.3) * 0.5 + 0.15),
                  "steel", bevel=0.03, segments=1)
    for k in range(N):
        zb = 0.3 + k * F
        z = zb + 1.75
        b.box((W - 1.0, D + 0.06, 2.1), (0, 0, z), "glass", bevel=0.0)
        b.box((W + 0.06, D - 1.0, 2.1), (0, 0, z), "glass", bevel=0.0)
        b.box((W + 0.1, D + 0.1, 0.1), (0, 0, zb + 0.08), "steel", bevel=0.0)
        for i in range(-3, 4):
            b.box((0.1, D + 0.12, 2.1), (i * 1.9, 0, z), "steel", bevel=0.0)
        for j in range(-2, 3):
            b.box((W + 0.12, 0.1, 2.1), (0, j * 2.3, z), "steel", bevel=0.0)
        b.box((W - 1.0, D + 0.1, 0.08), (0, 0, z + 0.3), "steel", bevel=0.0)
    # Giriş: koyu lobi camı, iki sütun, saçak, cam kapılar.
    b.box((4.4, 0.06, 2.6), (0, -D * 0.5 - 0.04, 1.6), "screen", bevel=0.0)
    for x in (-0.6, 0.6):
        b.box((1.0, 0.04, 2.3), (x, -D * 0.5 - 0.08, 1.45), "glass", bevel=0.0)
        b.box((0.05, 0.05, 2.3), (x, -D * 0.5 - 0.1, 1.45), "steel", bevel=0.0)
    b.box((4.6, 2.2, 0.22), (0, -D * 0.5 - 1.1, 3.25), "charcoal", bevel=0.04, segments=1)
    for x in (-1.9, 1.9):
        b.cylinder(0.12, 0.12, 3.15, (x, -D * 0.5 - 1.9, 0.0), "steel", segments=12, bevel=0.0)
    b.box((2.2, 0.06, 0.4), (0, -D * 0.5 - 2.2, 3.25), "white_soft", bevel=0.0)
    # Çatı: parapet, korkuluk, makine dairesi, anten.
    b.box((W + 0.3, D + 0.3, 0.5), (0, 0, H + 0.55), "steel", bevel=0.04, segments=1)
    b.box((3.0, 2.4, 1.6), (-W * 0.2, D * 0.15, H + 1.6), "steel", bevel=0.04, segments=1)
    b.box((1.2, 0.08, 1.0), (-W * 0.2, D * 0.15 - 1.24, H + 1.5), "charcoal", bevel=0.0)
    b.cylinder(0.05, 0.03, 3.0, (W * 0.25, -D * 0.2, H + 0.8), "charcoal", segments=6, bevel=0.0)
    b.box((1.4, 1.0, 0.7), (W * 0.2, D * 0.25, H + 1.15), "white_soft", bevel=0.03, segments=1)
    mt._centered(b)


TARGETS = {
    "house_small_a": ("town/house_small_a.glb", lambda: house_small("cream", "terracotta", "sage", "sage")),
    "house_small_b": ("town/house_small_b.glb", lambda: house_small("pastel_pink", "roof_slate", "lamp_green", "white_soft")),
    "house_two_a": ("town/house_two_a.glb", lambda: house_two("pastel_blue", "roof_slate", "terracotta", "white_soft")),
    "house_two_b": ("town/house_two_b.glb", lambda: house_two("pastel_mint", "terracotta", "wood_dark", "wood_dark")),
    "shop": ("town/shop.glb", shop),
    "shop_bakery": ("town/shop_bakery.glb", lambda: shop("bakery")),
    "shop_barber": ("town/shop_barber.glb", lambda: shop("barber")),
    "shop_florist": ("town/shop_florist.glb", lambda: shop("florist")),
    "apartment_a": ("town/apartment_a.glb", lambda: apartment("pastel_yellow")),
    "apartment_b": ("town/apartment_b.glb", lambda: apartment("brick")),
    "office_block": ("town/office_block.glb", office_block),
}

# Arabalar ve küçük sokak eşyaları models_street_detail.py'de.
import models_street_detail as _street  # noqa: E402

TARGETS.update(_street.TARGETS)
