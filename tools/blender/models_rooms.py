"""K-168: kat planlarındaki (docs/reference/kat_planlari) odaların sabit eşyaları.

WC (klozet, lavabo), oyun odası (langırt, dart tahtası), resepsiyon bankosu, alçak dolap, merdiven ve asansör; K-169: spor salonu (koşu bandı, bisiklet, ağırlık rafı) ve basket potası.
Ölçüler data/models.json "props" ile aynı (taban x derinlik, boy). Ön yüz -Y (oyunda güneye, turn 0).
"""

import math

from common import Builder


def toilet() -> None:
    """Klozet: beyaz gövde, oval oturak ve kapak, arkada rezervuar ve basma düğmesi. Oturan -Y'ye bakar."""
    b = Builder("toilet", soft=True)
    b.cylinder(0.13, 0.17, 0.36, (0, -0.06, 0), "white_soft", segments=14, bevel=0.02)
    b.cylinder(0.2, 0.2, 0.05, (0, -0.08, 0.36), "white_soft", segments=16, bevel=0.015)
    b.cylinder(0.19, 0.19, 0.025, (0, -0.06, 0.41), "cream", segments=16, bevel=0.008)
    b.box((0.4, 0.17, 0.4), (0, 0.24, 0.6), "white_soft", bevel=0.03)
    b.box((0.42, 0.19, 0.04), (0, 0.24, 0.81), "cream", bevel=0.012, segments=1)
    b.cylinder(0.03, 0.03, 0.015, (0, 0.24, 0.83), "steel", segments=10, bevel=0.004, bevel_segments=1)
    b.box((0.2, 0.2, 0.22), (0, 0.22, 0.2), "white_soft", bevel=0.03)
    b.finish()


def wc_basin() -> None:
    """Duvara asılı lavabo: ayaklı gövde, çanak, musluk, üstünde küçük ayna."""
    b = Builder("wc_basin", soft=True)
    b.cylinder(0.08, 0.06, 0.72, (0, 0.06, 0), "white_soft", segments=12, bevel=0.01)
    b.box((0.5, 0.38, 0.14), (0, 0.0, 0.79), "white_soft", bevel=0.05, segments=3)
    b.box((0.36, 0.24, 0.03), (0, -0.01, 0.865), "water_blue", bevel=0.01, segments=1)
    b.cylinder(0.018, 0.018, 0.16, (0, 0.15, 0.86), "steel", segments=8, bevel=0.0)
    b.box((0.025, 0.1, 0.025), (0, 0.11, 1.02), "steel", bevel=0.008, segments=1)
    b.box((0.42, 0.03, 0.5), (0, 0.18, 1.32), "steel", bevel=0.012, segments=1)
    b.box((0.38, 0.02, 0.46), (0, 0.165, 1.32), "glass", bevel=0.006, segments=1)
    b.finish()


def foosball() -> None:
    """Langırt: ayaklı yeşil sahalı kasa, iki yanda kollar ve çubuklarda renkli oyuncular. Uzun kenar x."""
    b = Builder("foosball", soft=True)
    w, d, h = 1.4, 0.75, 0.9
    for x in (-w / 2 + 0.1, w / 2 - 0.1):
        for y in (-d / 2 + 0.08, d / 2 - 0.08):
            b.box((0.08, 0.08, h - 0.2), (x, y, (h - 0.2) / 2), "wood_dark", bevel=0.015)
    b.box((w, d, 0.22), (0, 0, h - 0.11), "wood", bevel=0.025)
    b.box((w - 0.12, d - 0.12, 0.02), (0, 0, h - 0.04), "leaf_dark", bevel=0.005, segments=1)
    b.box((0.02, d - 0.14, 0.022), (0, 0, h - 0.035), "white_soft", bevel=0.0, segments=1)
    rods = 8
    for i in range(rods):
        x = -w / 2 + 0.14 + i * (w - 0.28) / (rods - 1)
        b.box((0.024, d + 0.36, 0.024), (x, 0, h - 0.02), "steel", bevel=0.006, segments=1)
        col = "red" if i % 2 == 0 else "pastel_blue"
        for k in range(3 if i % 3 else 2):
            y = -d / 2 + 0.2 + k * (d - 0.4) / max(1, (2 if i % 3 else 1))
            b.box((0.05, 0.04, 0.12), (x, y, h - 0.05), col, bevel=0.012, segments=1)
        for side in (-1, 1):
            if (i % 2 == 0) == (side < 0):
                b.box((0.05, 0.1, 0.05), (x, side * (d / 2 + 0.2), h - 0.02), "charcoal", bevel=0.015, segments=1)
    b.finish()


def dartboard() -> None:
    """Dart tahtası: ahşap arka pano, siyah-krem dilimli yuvarlak tahta, kırmızı-yeşil halkalar. Yüzü -Y."""
    b = Builder("dartboard", soft=True)
    b.box((0.62, 0.04, 0.62), (0, 0.02, 0.31), "wood_dark", bevel=0.02)
    b.prism(20, 0.23, 0.03, (0, -0.015, 0.31), "charcoal", rot_x=math.pi / 2, bevel=0.006)
    b.prism(20, 0.2, 0.034, (0, -0.017, 0.31), "cream", rot_x=math.pi / 2, bevel=0.004)
    b.prism(20, 0.15, 0.038, (0, -0.019, 0.31), "red", rot_x=math.pi / 2, bevel=0.004)
    b.prism(20, 0.13, 0.04, (0, -0.02, 0.31), "charcoal", rot_x=math.pi / 2, bevel=0.004)
    b.prism(16, 0.07, 0.042, (0, -0.021, 0.31), "leaf", rot_x=math.pi / 2, bevel=0.003)
    b.prism(12, 0.025, 0.046, (0, -0.023, 0.31), "red", rot_x=math.pi / 2, bevel=0.003)
    b.finish()


def reception() -> None:
    """Resepsiyon bankosu: önde yüksek ahşap panel (ziyaretçi -Y), arkada alçak çalışma tablası, üstte ekran."""
    b = Builder("reception", soft=True)
    w, d = 2.4, 0.8
    b.box((w, 0.12, 1.1), (0, -d / 2 + 0.06, 0.55), "wood", bevel=0.02)
    for i in range(5):
        b.box((0.03, 0.02, 0.9), (-w / 2 + 0.3 + i * (w - 0.6) / 4, -d / 2 - 0.005, 0.5), "wood_dark", bevel=0.005, segments=1)
    b.box((w + 0.06, 0.3, 0.04), (0, -d / 2 + 0.12, 1.12), "cream", bevel=0.012)
    b.box((w - 0.1, d - 0.15, 0.04), (0, 0.06, 0.74), "wood_light", bevel=0.012)
    for x in (-w / 2 + 0.08, w / 2 - 0.08):
        b.box((0.08, d - 0.15, 0.74), (x, 0.06, 0.37), "wood_dark", bevel=0.015)
    b.box((0.5, 0.04, 0.32), (0.5, 0.15, 0.98), "charcoal", bevel=0.012, segments=1)
    b.box((0.46, 0.01, 0.28), (0.5, 0.128, 0.98), "screen_glow", bevel=0.0, segments=1)
    b.box((0.06, 0.06, 0.18), (0.5, 0.18, 0.82), "charcoal", bevel=0.01, segments=1)
    b.cylinder(0.08, 0.1, 0.12, (-0.7, -0.25, 1.14), "pot_sage", segments=12)
    b.blob(0.13, (-0.7, -0.25, 1.36), "leaf", subdiv=1)
    b.finish()


def sideboard() -> None:
    """Alçak dolap (konsol): krem kapaklar, ahşap üst, pirinç kulplar, üstünde kitaplar ve vazo."""
    b = Builder("sideboard", soft=True)
    w, d, h = 2.0, 0.45, 0.75
    b.box((w, d - 0.04, h - 0.1), (0, 0.02, (h - 0.1) / 2 + 0.08), "cream", bevel=0.015)
    for x in (-w / 2 + 0.1, w / 2 - 0.1):
        b.box((0.05, 0.05, 0.08), (x, 0, 0.04), "wood_dark", bevel=0.01, segments=1)
    b.box((w + 0.04, d, 0.04), (0, 0, h - 0.02), "wood", bevel=0.012)
    doors = 4
    for i in range(doors):
        x = -w / 2 + (i + 0.5) * w / doors
        b.box((w / doors - 0.04, 0.02, h - 0.22), (x, -d / 2 + 0.01, h / 2 + 0.02), "wall_cream", bevel=0.008)
        b.box((0.02, 0.025, 0.1), (x + (0.18 if i % 2 == 0 else -0.18), -d / 2 - 0.01, h / 2 + 0.05), "brass", bevel=0.005, segments=1)
    for i, col in enumerate(("terracotta", "pastel_blue", "mustard")):
        b.box((0.05, 0.2, 0.24), (-0.6 + i * 0.06, 0.02, h + 0.12), col, bevel=0.006, segments=1)
    b.cylinder(0.06, 0.04, 0.22, (0.55, 0.0, h), "terracotta", segments=12)
    b.finish()


def stairs(width: float = 1.8, length: float = 6.0, rise: float = 3.0, steps: int = 16) -> None:
    """Düz merdiven: -Y'den (alt) +Y'ye (üst) çıkar. Ahşap basamaklar, beton yan kirişler, iki yanda korkuluk."""
    b = Builder("stairs", soft=True)
    tread = length / steps
    step_h = rise / steps
    for i in range(steps):
        y = -length / 2 + tread * (i + 0.5)
        top = step_h * (i + 1)
        b.box((width - 0.12, tread, step_h), (0, y, top - step_h / 2), "wall_cream", bevel=0.008, segments=1)
        b.box((width - 0.1, tread + 0.02, 0.035), (0, y - 0.01, top - 0.017), "wood", bevel=0.008, segments=1)
    angle = math.atan2(rise, length)
    slope = math.hypot(rise, length)
    for x in (-width / 2 + 0.05, width / 2 - 0.05):
        b.box((0.1, slope, 0.3), (x, 0, rise / 2 + 0.14), "steel", bevel=0.015, rot_x=angle)
        # korkuluk: dikmeler ve eğik tutamak
        for k in range(6):
            t = (k + 0.5) / 6
            y = -length / 2 + length * t
            z = rise * t
            b.box((0.035, 0.035, 0.9), (x, y, z + 0.45), "charcoal", bevel=0.008, segments=1)
        b.box((0.06, slope, 0.05), (x, 0, rise / 2 + 0.9), "wood_dark", bevel=0.015, segments=1, rot_x=angle)
    # Altta destek: merdivenin altı boş görünmesin (beton yan duvar).
    for i in range(steps):
        y = -length / 2 + tread * (i + 0.5)
        h = step_h * (i + 1) - step_h
        if h > 0.02:
            b.box((0.12, tread, h), (width / 2 - 0.06, y, h / 2), "steel", bevel=0.0, segments=1)
            b.box((0.12, tread, h), (-width / 2 + 0.06, y, h / 2), "steel", bevel=0.0, segments=1)
    b.finish()


def elevator(width: float = 1.6, depth: float = 1.6, height: float = 2.6) -> None:
    """Asansör: çelik çerçeveli kuyu, önde (-Y) iki kanatlı kapı, yanda çağırma düğmesi, üstte kat göstergesi."""
    b = Builder("elevator", soft=True)
    b.box((width, depth, height), (0, 0.04, height / 2), "steel", bevel=0.02)
    b.box((width - 0.24, 0.04, height - 0.4), (0, -depth / 2 + 0.03, (height - 0.4) / 2), "charcoal", bevel=0.01, segments=1)
    for side in (-1, 1):
        b.box(((width - 0.3) / 2 - 0.01, 0.03, height - 0.46), (side * ((width - 0.3) / 4 + 0.005), -depth / 2 + 0.005,
              (height - 0.46) / 2 + 0.02), "white_soft", bevel=0.008, segments=1)
    b.box((width - 0.08, 0.06, 0.08), (0, -depth / 2, height - 0.36), "charcoal", bevel=0.01, segments=1)
    b.box((0.34, 0.03, 0.12), (0, -depth / 2 - 0.01, height - 0.2), "ink", bevel=0.01, segments=1)
    b.box((0.2, 0.01, 0.06), (0, -depth / 2 - 0.025, height - 0.2), "mustard", bevel=0.0, segments=1)
    b.box((0.09, 0.03, 0.2), (width / 2 - 0.06, -depth / 2 - 0.01, 1.1), "charcoal", bevel=0.01, segments=1)
    for k in (-1, 1):
        b.cylinder(0.022, 0.022, 0.02, (width / 2 - 0.06, -depth / 2 - 0.03, 1.1 + k * 0.05), "brass", segments=10,
                   bevel=0.004, bevel_segments=1)
    b.finish()


def treadmill() -> None:
    """Koşu bandı: siyah bant, gri gövde, önde (-Y) iki dikme ve ekranlı konsol. Koşan -Y'ye bakar."""
    b = Builder("treadmill", soft=True)
    w, d = 0.8, 1.9
    b.box((w, d, 0.18), (0, 0.05, 0.09), "steel", bevel=0.03)
    b.box((w - 0.16, d - 0.25, 0.03), (0, 0.12, 0.19), "charcoal", bevel=0.008, segments=1)
    for x in (-w / 2 + 0.05, w / 2 - 0.05):
        b.box((0.05, 0.08, 1.1), (x, -d / 2 + 0.15, 0.68), "steel", bevel=0.015, rot_x=0.15)
        b.box((0.04, 0.5, 0.04), (x, -d / 2 + 0.4, 1.0), "charcoal", bevel=0.012, segments=1)
    b.box((w, 0.16, 0.26), (0, -d / 2 + 0.06, 1.24), "charcoal", bevel=0.03)
    b.box((0.36, 0.02, 0.14), (0, -d / 2 + 0.15, 1.27), "screen_glow", bevel=0.004, segments=1, rot_x=0.5)
    b.finish()


def exercise_bike() -> None:
    """Kondisyon bisikleti: yere basan iki ayak, eğik gövde, sele, gidon ve volan. Süren -Y'ye bakar."""
    b = Builder("exercise_bike", soft=True)
    for y in (-0.45, 0.45):
        b.box((0.55, 0.08, 0.05), (0, y, 0.025), "charcoal", bevel=0.015)
    b.box((0.08, 0.95, 0.08), (0, 0, 0.1), "steel", bevel=0.02)
    b.prism(16, 0.22, 0.06, (0, -0.32, 0.3), "red", rot_x=0.0, bevel=0.01, start_angle=0.0)
    b.box((0.07, 0.07, 0.75), (0, 0.22, 0.45), "steel", bevel=0.015, rot_x=-0.25)
    b.box((0.24, 0.3, 0.08), (0, 0.32, 0.86), "charcoal", bevel=0.03)
    b.box((0.06, 0.06, 0.8), (0, -0.33, 0.6), "steel", bevel=0.015, rot_x=0.2)
    b.box((0.5, 0.05, 0.05), (0, -0.42, 1.02), "charcoal", bevel=0.015)
    b.box((0.2, 0.03, 0.12), (0, -0.4, 1.12), "screen", bevel=0.01, segments=1, rot_x=0.4)
    b.finish()


def weight_rack() -> None:
    """Ağırlık rafı: duvar önünde iki katlı raf, üstünde renkli dambıllar; önde minderli sehpa."""
    b = Builder("weight_rack")  # K-179: 36 dambıl; yumuşatma üçgen sınırını aşıyor
    w, d = 3.0, 0.5
    for x in (-w / 2 + 0.05, w / 2 - 0.05):
        b.box((0.06, d, 0.7), (x, 0, 0.35), "charcoal", bevel=0.015)
    for z in (0.25, 0.6):
        b.box((w, d - 0.1, 0.04), (0, 0.0, z), "steel", bevel=0.01, segments=1)
        for i in range(9):
            x = -w / 2 + 0.25 + i * (w - 0.5) / 8
            col = ("red", "pastel_blue", "mustard", "charcoal")[i % 4]
            b.cylinder(0.05 + 0.01 * (i % 3), 0.05 + 0.01 * (i % 3), 0.06, (x - 0.1, 0, z + 0.02), col, segments=8, bevel=0.0)
            b.cylinder(0.05 + 0.01 * (i % 3), 0.05 + 0.01 * (i % 3), 0.06, (x + 0.1, 0, z + 0.02), col, segments=8, bevel=0.0)
            b.box((0.2, 0.025, 0.025), (x, 0, z + 0.05), "steel", bevel=0.005, segments=1)
    b.finish()


def basket_hoop() -> None:
    """Basket potası: zemine oturan ayaklı direk, önde (-Y) beyaz pano, turuncu çember ve file."""
    b = Builder("basket_hoop", soft=True)
    b.box((0.9, 1.0, 0.12), (0, 0.3, 0.06), "charcoal", bevel=0.03)
    b.box((0.14, 0.14, 2.9), (0, 0.45, 1.45), "steel", bevel=0.02)
    b.box((0.12, 0.7, 0.12), (0, 0.15, 2.85), "steel", bevel=0.02)
    b.box((1.2, 0.06, 0.8), (0, -0.2, 3.0), "white_soft", bevel=0.02)
    b.box((0.5, 0.065, 0.38), (0, -0.2, 2.92), "red", bevel=0.0, segments=1)
    b.box((0.44, 0.07, 0.32), (0, -0.2, 2.94), "white_soft", bevel=0.0, segments=1)
    for k in range(12):
        a = math.tau * k / 12
        b.box((0.06, 0.02, 0.02), (math.cos(a) * 0.22, -0.48 + math.sin(a) * 0.22, 2.75), "terracotta", bevel=0.0,
              segments=1, rot_z=a + math.pi / 2)
        b.box((0.012, 0.012, 0.35), (math.cos(a) * 0.18, -0.48 + math.sin(a) * 0.18, 2.58), "white_soft", bevel=0.0, segments=1)
    b.finish()


def coffee_table() -> None:
    """Orta sehpa: alçak ahşap tabla, alt raf, dört ayak; üstünde dergiler ve kupa."""
    b = Builder("coffee_table", soft=True)
    w, d, h = 1.2, 0.6, 0.42
    b.box((w, d, 0.05), (0, 0, h - 0.025), "wood", bevel=0.02, segments=2)
    b.box((w - 0.12, d - 0.12, 0.03), (0, 0, 0.12), "wood_dark", bevel=0.01, segments=1)
    for x in (-w / 2 + 0.06, w / 2 - 0.06):
        for y in (-d / 2 + 0.06, d / 2 - 0.06):
            b.box((0.05, 0.05, h - 0.05), (x, y, (h - 0.05) / 2), "wood_dark", bevel=0.01, segments=1)
    b.box((0.3, 0.22, 0.02), (-0.25, 0.02, h + 0.01), "pastel_blue", bevel=0.004, segments=1, rot_z=0.2)
    b.box((0.28, 0.2, 0.02), (-0.2, 0.0, h + 0.03), "mustard", bevel=0.004, segments=1, rot_z=-0.1)
    b.cylinder(0.04, 0.04, 0.09, (0.3, 0.05, h), "cream", segments=10, bevel=0.008)
    b.finish()


def stall_partition() -> None:
    """Tuvalet bölmesi: yerden biraz yukarıda krem panel, üstte ve altta ince metal ayak."""
    b = Builder("stall_partition", soft=True)
    length, t, h = 1.3, 0.05, 1.8
    b.box((length, t, h - 0.15), (0, 0, 0.15 + (h - 0.15) / 2), "wall_cream", bevel=0.01, segments=1)
    for x in (-length / 2 + 0.08, length / 2 - 0.08):
        b.cylinder(0.02, 0.02, 0.15, (x, 0, 0), "steel", segments=8, bevel=0.0)
    b.box((length, t + 0.01, 0.03), (0, 0, h), "steel", bevel=0.005, segments=1)
    b.finish()


def wall_art(variant: str = "a") -> None:
    """Çerçeveli tablo (duvara asılı, yüzü -Y): ahşap çerçeve, krem paspartu, üç türlü resim (manzara, soyut, bitki)."""
    b = Builder("wall_art_" + variant, soft=True)
    w, h, d = 0.9, 0.65, 0.04
    b.box((w, d, h), (0, 0, h / 2), "wood_dark", bevel=0.01, segments=1)
    b.box((w - 0.08, d + 0.004, h - 0.08), (0, -0.002, h / 2), "cream", bevel=0.0, segments=1)
    iw, ih = w - 0.2, h - 0.2
    y = -d / 2 - 0.006
    if variant == "a":  # manzara: gökyüzü, tepeler, güneş
        b.box((iw, 0.004, ih), (0, y, h / 2), "pastel_yellow", bevel=0.0, segments=1)
        b.box((iw, 0.006, ih * 0.45), (0, y - 0.002, h / 2 - ih * 0.275), "sage", bevel=0.0, segments=1)
        b.box((iw * 0.6, 0.008, ih * 0.25), (-iw * 0.2, y - 0.004, h / 2 - ih * 0.2), "leaf_dark", bevel=0.0, segments=1, rot_y=0.25)
        b.cylinder(0.06, 0.06, 0.01, (iw * 0.25, y - 0.004, h / 2 + ih * 0.2), "terracotta", segments=12, bevel=0.0)
    elif variant == "b":  # soyut: renkli bloklar
        b.box((iw, 0.004, ih), (0, y, h / 2), "white_soft", bevel=0.0, segments=1)
        for i, (col, x, z, sw, sh) in enumerate([("terracotta", -0.15, 0.08, 0.28, 0.22), ("mustard", 0.12, -0.05, 0.22, 0.3),
                                                ("pastel_blue", -0.05, -0.12, 0.3, 0.12), ("sage", 0.2, 0.12, 0.14, 0.12)]):
            b.box((sw, 0.006, sh), (x, y - 0.002 - i * 0.001, h / 2 + z), col, bevel=0.0, segments=1)
    else:  # bitki: yeşil zeminde yapraklar
        b.box((iw, 0.004, ih), (0, y, h / 2), "pastel_mint", bevel=0.0, segments=1)
        b.box((0.02, 0.006, ih * 0.7), (0, y - 0.002, h / 2 - 0.02), "leaf_dark", bevel=0.0, segments=1)
        for k in range(5):
            z = h / 2 - ih * 0.25 + k * ih * 0.13
            s = -1 if k % 2 else 1
            b.box((0.16, 0.006, 0.06), (s * 0.08, y - 0.003, z), "leaf", bevel=0.0, segments=1, rot_y=s * 0.5)
    b.finish()


def runner() -> None:
    """Dikdörtgen kilim (yolluk ve masa altı halısı): sıcak bej zemin, iki kenar şeridi, uçlarda püskül. 1 x 3 m."""
    b = Builder("runner", soft=True)
    w, l = 1.0, 3.0
    b.box((w, l, 0.02), (0, 0, 0.01), "pot_cream", bevel=0.005, segments=1)
    for x in (-w / 2 + 0.08, w / 2 - 0.08):
        b.box((0.05, l - 0.1, 0.022), (x, 0, 0.011), "terracotta", bevel=0.0, segments=1)
    for i in range(6):
        y = -l / 2 + 0.4 + i * (l - 0.8) / 5
        b.box((w * 0.5, 0.06, 0.022), (0, y, 0.011), "sage", bevel=0.0, segments=1)
    for y in (-l / 2 - 0.02, l / 2 + 0.02):
        b.box((w - 0.04, 0.04, 0.012), (0, y, 0.006), "cream", bevel=0.0, segments=1)
    b.finish()


def window() -> None:
    """Dış cephe penceresi (yüzü -Y, dışa): koyu yeşil kasa, dört bölmeli cam, altta denizlik. 1.4 x 1.2 m."""
    b = Builder("window", soft=True)
    w, h = 1.4, 1.2
    b.box((w + 0.1, 0.06, h + 0.1), (0, 0, h / 2), "lamp_green", bevel=0.01, segments=1)
    b.box((w - 0.04, 0.07, h - 0.04), (0, -0.005, h / 2), "glass", bevel=0.0, segments=1)
    b.box((0.05, 0.08, h - 0.04), (0, -0.01, h / 2), "lamp_green", bevel=0.0, segments=1)
    b.box((w - 0.04, 0.08, 0.05), (0, -0.01, h * 0.55), "lamp_green", bevel=0.0, segments=1)
    b.box((w + 0.2, 0.14, 0.05), (0, -0.05, 0.025), "wall_cream", bevel=0.01, segments=1)
    b.finish()


def awning() -> None:
    """Tente: yeşil-krem çizgili eğik bez, önde dalgalı saçak, iki demir kol. 1.6 m genişlik, 0.7 m çıkıntı."""
    b = Builder("awning", soft=True)
    w, depth = 1.6, 0.7
    stripes = 8
    for i in range(stripes):
        x = -w / 2 + (i + 0.5) * w / stripes
        col = "sage" if i % 2 == 0 else "cream"
        b.box((w / stripes, depth, 0.025), (x, 0.0, 0.31), col, bevel=0.0, segments=1, rot_x=-0.55)
        b.box((w / stripes, 0.025, 0.12), (x, -depth / 2 + 0.02, 0.06), col, bevel=0.0, segments=1)
    for x in (-w / 2 + 0.05, w / 2 - 0.05):
        b.box((0.02, depth, 0.02), (x, 0.0, 0.21), "charcoal", bevel=0.0, segments=1, rot_x=0.35)
    b.finish()


def rug_rect() -> None:
    """Dikdörtgen halı (masa altı): sıcak bej zemin, adaçayı ve kiremit iki ince kenar çizgisi. 2 x 2 m (gerilir)."""
    b = Builder("rug_rect", soft=True)
    s = 2.0
    b.box((s, s, 0.02), (0, 0, 0.01), "pot_cream", bevel=0.005, segments=1)
    for inset, col in ((0.12, "sage"), (0.2, "terracotta")):
        k = s - inset * 2
        for x in (-k / 2, k / 2):
            b.box((0.03, k, 0.022), (x, 0, 0.011), col, bevel=0.0, segments=1)
        for y in (-k / 2, k / 2):
            b.box((k, 0.03, 0.022), (0, y, 0.011), col, bevel=0.0, segments=1)
    b.finish()


# ad → (göreli .glb yolu, kurucu)
TARGETS = {
    "toilet": ("props/toilet.glb", toilet),
    "wc_basin": ("props/wc_basin.glb", wc_basin),
    "foosball": ("props/foosball.glb", foosball),
    "dartboard": ("props/dartboard.glb", dartboard),
    "reception": ("props/reception.glb", reception),
    "sideboard": ("props/sideboard.glb", sideboard),
    "stairs": ("props/stairs.glb", stairs),
    "elevator": ("props/elevator.glb", elevator),
    "treadmill": ("props/treadmill.glb", treadmill),
    "exercise_bike": ("props/exercise_bike.glb", exercise_bike),
    "weight_rack": ("props/weight_rack.glb", weight_rack),
    "basket_hoop": ("props/basket_hoop.glb", basket_hoop),
    "coffee_table": ("props/coffee_table.glb", coffee_table),
    "stall_partition": ("props/stall_partition.glb", stall_partition),
    "wall_art_a": ("decor/wall_art_a.glb", lambda: wall_art("a")),
    "wall_art_b": ("decor/wall_art_b.glb", lambda: wall_art("b")),
    "wall_art_c": ("decor/wall_art_c.glb", lambda: wall_art("c")),
    "runner": ("props/runner.glb", runner),
    "rug_rect": ("props/rug_rect.glb", rug_rect),
    "window": ("decor/window.glb", window),
    "awning": ("decor/awning.glb", awning),
}
