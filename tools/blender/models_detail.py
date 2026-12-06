"""K-176: ofis eşyalarının daha ayrıntılı ikinci sürümleri (Orgo: "modelleri tekrar elden geçir daha detaylı yap").

Aynı adla build_all.py TARGETS'a eklenir ve eski sürümlerin yerine geçer. Taban ve boy data/models.json ile aynı
(model denetimi oranlara bakar). Ön yüz -Y (oyunda güney, turn 0).
"""

import math

from common import Builder


def _ring(b: Builder, radius: float, thick: float, center, color: str, segments: int = 16, axis: str = "z") -> None:
    """Halka: kısa kutulardan (Builder'da simit yok)."""
    cx, cy, cz = center
    for k in range(segments):
        a = math.tau * (k + 0.5) / segments
        seg = math.tau * radius / segments * 1.05
        if axis == "z":
            b.box((seg, thick, thick), (cx + math.cos(a) * radius, cy + math.sin(a) * radius, cz), color, bevel=0.0,
                  segments=1, rot_z=a + math.pi / 2)
        else:  # y ekseni etrafında (dik halka, xz düzleminde)
            b.box((seg, thick, thick), (cx + math.cos(a) * radius, cy, cz + math.sin(a) * radius), color, bevel=0.0,
                  segments=1, rot_y=-(a + math.pi / 2))


def meeting_table(width: float = 2.4, depth: float = 1.2, height: float = 0.75) -> None:
    """Toplantı masası: koyu kenar bantlı açık meşe tabla, ortada keçe şerit ve priz kutusu, iki sehpa ayak ve ayak
    bağlantısı; üstünde dizüstü bilgisayar, defterler, kalem, su sürahisi ve bardaklar, küçük saksı."""
    b = Builder("meeting_table")
    top = 0.06
    b.box((width, depth, top), (0, 0, height - top / 2), "wood_dark", bevel=0.03, segments=3)
    b.box((width - 0.06, depth - 0.06, top + 0.004), (0, 0, height - top / 2), "wood_light", bevel=0.02, segments=2)
    b.box((width * 0.55, 0.24, 0.006), (0, 0, height + 0.004), "sage", bevel=0.0, segments=1)
    b.box((0.22, 0.1, 0.02), (0, 0, height + 0.012), "charcoal", bevel=0.005, segments=1)
    leg_h = height - top
    for x in (-width / 2 + 0.32, width / 2 - 0.32):
        b.box((0.08, depth - 0.22, 0.06), (x, 0, 0.03), "wood_dark", bevel=0.02)
        for y in (-0.22, 0.22):
            b.box((0.07, 0.07, leg_h), (x, y, leg_h / 2), "wood_dark", bevel=0.015, segments=1)
        b.box((0.06, depth - 0.3, 0.06), (x, 0, leg_h - 0.05), "wood_dark", bevel=0.015, segments=1)
    b.box((width - 0.64, 0.05, 0.05), (0, 0, 0.22), "wood_dark", bevel=0.012, segments=1)
    # dizüstü
    b.box((0.34, 0.24, 0.015), (-0.55, -0.3, height + 0.008), "steel", bevel=0.005, segments=1)
    b.box((0.34, 0.015, 0.22), (-0.55, -0.19, height + 0.12), "steel", bevel=0.005, segments=1, rot_x=-0.25)
    b.box((0.3, 0.01, 0.18), (-0.55, -0.2, height + 0.12), "screen_glow", bevel=0.0, segments=1, rot_x=-0.25)
    for i, (x, y, col, r) in enumerate([(0.45, -0.33, "pastel_blue", 0.2), (0.8, 0.32, "cream", -0.1),
                                        (-0.9, 0.3, "mustard", 0.3), (0.1, 0.34, "pastel_pink", -0.2)]):
        b.box((0.21, 0.28, 0.015), (x, y, height + 0.008), col, bevel=0.004, segments=1, rot_z=r)
        b.box((0.012, 0.13, 0.012), (x + 0.05, y, height + 0.02), "ink", bevel=0.0, segments=1, rot_z=r + 0.4)
    b.cylinder(0.06, 0.055, 0.2, (0.2, -0.05, height), "glass", segments=12, bevel=0.01)
    for x in (0.35, 0.5, -0.25):
        b.cylinder(0.03, 0.035, 0.09, (x, 0.08, height), "glass", segments=10, bevel=0.005)
    b.cylinder(0.06, 0.05, 0.08, (-0.15, 0.05, height), "terracotta", segments=12, bevel=0.01)
    b.blob(0.07, (-0.15, 0.05, height + 0.13), "leaf", subdiv=1)
    b.finish()


def reception() -> None:
    """Resepsiyon bankosu: önde (-Y, ziyaretçi) ahşap çıtalı panel ve krem taş üst tabla, kaide; arkada çalışma
    tablası, ekran, klavye, telefon, zil, evrak tepsisi, kalemlik ve saksı; önde pirinç logo plakası."""
    b = Builder("reception")
    w, d = 2.4, 0.8
    b.box((w, 0.14, 0.1), (0, -d / 2 + 0.07, 0.05), "wood_dark", bevel=0.01, segments=1)
    b.box((w, 0.1, 1.0), (0, -d / 2 + 0.07, 0.6), "wood", bevel=0.015)
    slats = 14
    for i in range(slats):
        x = -w / 2 + 0.1 + i * (w - 0.2) / (slats - 1)
        b.box((0.05, 0.03, 0.88), (x, -d / 2 + 0.01, 0.58), "wood_light", bevel=0.008, segments=1)
    b.box((0.5, 0.012, 0.14), (0, -d / 2 - 0.01, 0.78), "brass", bevel=0.004, segments=1)
    b.box((0.4, 0.014, 0.05), (0, -d / 2 - 0.016, 0.78), "ink", bevel=0.0, segments=1)
    b.box((w + 0.08, 0.32, 0.05), (0, -d / 2 + 0.12, 1.12), "white_soft", bevel=0.015)
    b.box((w + 0.08, 0.02, 0.03), (0, -d / 2 - 0.02, 1.1), "brass", bevel=0.0, segments=1)
    b.box((w - 0.1, d - 0.2, 0.04), (0, 0.08, 0.74), "wood_light", bevel=0.012)
    for x in (-w / 2 + 0.06, w / 2 - 0.06):
        b.box((0.06, d - 0.2, 0.74), (x, 0.08, 0.37), "wood_dark", bevel=0.015)
    b.box((0.4, d - 0.25, 0.6), (w / 2 - 0.3, 0.1, 0.33), "cream", bevel=0.015)
    for k in range(3):
        b.box((0.36, 0.02, 0.15), (w / 2 - 0.3, -0.03, 0.15 + k * 0.19), "wall_cream", bevel=0.005, segments=1)
        b.box((0.08, 0.025, 0.015), (w / 2 - 0.3, -0.045, 0.2 + k * 0.19), "brass", bevel=0.0, segments=1)
    # ekran, klavye, telefon
    b.box((0.08, 0.06, 0.02), (0.4, 0.2, 0.76), "charcoal", bevel=0.005, segments=1)
    b.box((0.03, 0.03, 0.16), (0.4, 0.2, 0.84), "charcoal", bevel=0.005, segments=1)
    b.box((0.52, 0.03, 0.32), (0.4, 0.19, 1.0), "charcoal", bevel=0.012, segments=1)
    b.box((0.48, 0.01, 0.28), (0.4, 0.172, 1.0), "screen_glow", bevel=0.0, segments=1)
    b.box((0.42, 0.13, 0.015), (0.4, -0.02, 0.765), "white_soft", bevel=0.004, segments=1)
    b.box((0.18, 0.14, 0.05), (-0.25, 0.05, 0.785), "ink", bevel=0.01, segments=1)
    b.box((0.16, 0.04, 0.03), (-0.25, 0.05, 0.825), "ink", bevel=0.01, segments=1)
    # tabla üstü (ziyaretçi tarafı): zil, kartvizitlik, saksı
    b.cylinder(0.04, 0.035, 0.04, (0.7, -0.3, 1.145), "brass", segments=12, bevel=0.01)
    b.box((0.1, 0.06, 0.03), (-0.5, -0.32, 1.16), "wood_dark", bevel=0.005, segments=1)
    b.cylinder(0.08, 0.1, 0.12, (-0.95, -0.27, 1.145), "pot_sage", segments=12)
    b.blob(0.14, (-0.95, -0.27, 1.37), "leaf", subdiv=1)
    b.blob(0.09, (-0.88, -0.22, 1.47), "leaf_light", subdiv=1)
    b.box((0.24, 0.18, 0.04), (-0.6, 0.15, 0.78), "steel", bevel=0.005, segments=1)
    b.box((0.21, 0.15, 0.015), (-0.6, 0.15, 0.81), "cream", bevel=0.0, segments=1)
    b.finish()


def sideboard() -> None:
    """Alçak dolap: ince sivri ayaklar, koyu ahşap gövde, dört çerçeveli kapak ve yuvarlak pirinç topuz; üstünde
    kitap sırası, iki kitap arası destek, çiçekli vazo ve çerçeveli fotoğraf."""
    b = Builder("sideboard")
    w, d, h = 2.0, 0.45, 0.75
    leg = 0.14
    for x in (-w / 2 + 0.1, w / 2 - 0.1):
        for y in (-d / 2 + 0.08, d / 2 - 0.08):
            b.cylinder(0.025, 0.015, leg, (x, y, 0), "wood_dark", segments=8, bevel=0.0)
    body = h - leg - 0.03
    b.box((w, d - 0.03, body), (0, 0.015, leg + body / 2), "wood", bevel=0.015)
    b.box((w + 0.03, d, 0.03), (0, 0, h - 0.015), "wood_dark", bevel=0.01)
    doors = 4
    dw = w / doors
    for i in range(doors):
        x = -w / 2 + (i + 0.5) * dw
        b.box((dw - 0.03, 0.02, body - 0.06), (x, -d / 2 + 0.005, leg + body / 2), "wall_cream", bevel=0.008)
        b.box((dw - 0.12, 0.022, body - 0.16), (x, -d / 2 + 0.002, leg + body / 2), "cream", bevel=0.004, segments=1)
        b.cylinder(0.018, 0.018, 0.03, (x + (dw * 0.32 if i % 2 == 0 else -dw * 0.32), -d / 2 - 0.02, leg + body / 2),
                   "brass", segments=10, bevel=0.006)
    for i, col in enumerate(("terracotta", "pastel_blue", "mustard", "sage", "cream", "pastel_pink")):
        hh = 0.2 + 0.03 * (i % 3)
        b.box((0.045, 0.2, hh), (-0.75 + i * 0.05, 0.02, h + hh / 2), col, bevel=0.005, segments=1)
    b.box((0.03, 0.15, 0.16), (-0.45, 0.02, h + 0.08), "brass", bevel=0.005, segments=1)
    b.cylinder(0.07, 0.05, 0.24, (0.45, 0.0, h), "terracotta", segments=12)
    for k in range(5):
        a = k * math.tau / 5
        b.blob(0.05, (0.45 + math.cos(a) * 0.06, math.sin(a) * 0.05, h + 0.3 + (k % 2) * 0.03),
               "pastel_pink" if k % 2 else "pastel_yellow", subdiv=1)
    b.blob(0.06, (0.45, 0.0, h + 0.36), "leaf", subdiv=1)
    b.box((0.18, 0.02, 0.22), (0.75, 0.08, h + 0.11), "wood_dark", bevel=0.005, segments=1, rot_x=0.15)
    b.box((0.14, 0.022, 0.17), (0.75, 0.072, h + 0.115), "pastel_blue", bevel=0.0, segments=1, rot_x=0.15)
    b.finish()


def foosball() -> None:
    """Langırt: kalın yan panelli ahşap kasa, çizgili yeşil saha, iki kale, çapraz bağlantılı dört ayak, sekiz çubukta
    başlı oyuncular, iki yanda kauçuk saplar, ortada top ve iki yanda sayı boncukları. Uzun kenar x."""
    b = Builder("foosball")
    w, d, h = 1.4, 0.75, 0.9
    for x in (-w / 2 + 0.09, w / 2 - 0.09):
        for y in (-d / 2 + 0.09, d / 2 - 0.09):
            b.box((0.08, 0.08, h - 0.22), (x, y, (h - 0.22) / 2), "wood_dark", bevel=0.015)
            b.box((0.12, 0.12, 0.03), (x, y, 0.015), "charcoal", bevel=0.01, segments=1)
        b.box((0.05, d - 0.2, 0.05), (x, 0, 0.18), "wood_dark", bevel=0.012, segments=1)
    b.box((w - 0.2, 0.05, 0.05), (0, 0, 0.18), "wood_dark", bevel=0.012, segments=1)
    b.box((w, d, 0.06), (0, 0, h - 0.23), "wood", bevel=0.015)
    for y in (-d / 2 + 0.03, d / 2 - 0.03):
        b.box((w, 0.06, 0.22), (0, y, h - 0.11), "wood", bevel=0.02)
    for x in (-w / 2 + 0.03, w / 2 - 0.03):
        b.box((0.06, d, 0.22), (x, 0, h - 0.11), "wood", bevel=0.02)
        b.box((0.03, 0.2, 0.08), (x - 0.01 * (1 if x > 0 else -1), 0, h - 0.14), "charcoal", bevel=0.0, segments=1)
    fy = d - 0.12
    b.box((w - 0.12, fy, 0.02), (0, 0, h - 0.19), "leaf_dark", bevel=0.0, segments=1)
    for k in range(7):
        b.box(((w - 0.12) / 7, fy, 0.021), (-w / 2 + 0.06 + (k + 0.5) * (w - 0.12) / 7, 0, h - 0.19),
              "leaf" if k % 2 else "leaf_dark", bevel=0.0, segments=1)
    b.box((0.01, fy, 0.024), (0, 0, h - 0.19), "white_soft", bevel=0.0, segments=1)
    _ring(b, 0.07, 0.008, (0, 0, h - 0.177), "white_soft", segments=12)
    b.box((w - 0.12, 0.01, 0.024), (0, fy / 2 - 0.005, h - 0.19), "white_soft", bevel=0.0, segments=1)
    b.box((w - 0.12, 0.01, 0.024), (0, -fy / 2 + 0.005, h - 0.19), "white_soft", bevel=0.0, segments=1)
    b.cylinder(0.018, 0.018, 0.036, (0.05, 0.02, h - 0.18), "white_soft", segments=10, bevel=0.006)
    rods = 8
    layout = (1, 2, 3, 5, 5, 3, 2, 1)
    for i in range(rods):
        x = -w / 2 + 0.14 + i * (w - 0.28) / (rods - 1)
        b.box((0.022, d + 0.34, 0.022), (x, 0, h - 0.04), "steel", bevel=0.0, segments=1)
        col = "red" if i in (0, 1, 3, 5) else "pastel_blue"
        n = layout[i]
        for k in range(n):
            y = 0 if n == 1 else -fy / 2 + 0.08 + k * (fy - 0.16) / (n - 1)
            b.box((0.035, 0.05, 0.12), (x, y, h - 0.09), col, bevel=0.0, segments=1)
            b.box((0.035, 0.035, 0.035), (x, y, h - 0.012), "pot_cream", bevel=0.0, segments=1)
        side = -1 if i in (0, 1, 3, 5) else 1
        b.cylinder(0.022, 0.025, 0.12, (x, side * (d / 2 + 0.17), h - 0.062), "charcoal", segments=8, bevel=0.0)
    for side in (-1, 1):
        b.box((0.4, 0.012, 0.012), (0, side * (d / 2 - 0.02), h + 0.02), "steel", bevel=0.0, segments=1)
        for k in range(5):
            b.box((0.025, 0.025, 0.025), (-0.15 + k * 0.07, side * (d / 2 - 0.02), h + 0.02),
                  "mustard" if k < 2 else "cream", bevel=0.0, segments=1)
    b.finish()


def toilet() -> None:
    """Klozet: yuvarlatılmış ayak, oval çanak (gövdeden geniş), krem oturak halkası, açık kapak rezervuara yaslı,
    rezervuar kapağı ve krom çift basmalı düğme, yanda duvar tarafında kâğıt askısı."""
    b = Builder("toilet")
    b.cylinder(0.12, 0.15, 0.3, (0, -0.05, 0), "white_soft", segments=16, bevel=0.03)
    b.cylinder(0.2, 0.17, 0.1, (0, -0.07, 0.28), "white_soft", segments=18, bevel=0.03)
    _ring(b, 0.165, 0.035, (0, -0.07, 0.395), "cream", segments=18)
    b.cylinder(0.13, 0.13, 0.01, (0, -0.07, 0.375), "water_blue", segments=16, bevel=0.0)
    b.box((0.34, 0.03, 0.34), (0, 0.13, 0.57), "cream", bevel=0.03, rot_x=-0.12)
    b.box((0.38, 0.16, 0.36), (0, 0.24, 0.6), "white_soft", bevel=0.035)
    b.box((0.4, 0.18, 0.035), (0, 0.24, 0.795), "white_soft", bevel=0.015)
    b.cylinder(0.035, 0.035, 0.012, (0, 0.24, 0.81), "steel", segments=12, bevel=0.004)
    b.box((0.03, 0.002, 0.03), (0.015, 0.24, 0.823), "white_soft", bevel=0.0, segments=1)
    b.box((0.2, 0.2, 0.2), (0, 0.18, 0.18), "white_soft", bevel=0.04)
    b.box((0.02, 0.06, 0.02), (0.2, 0.27, 0.6), "steel", bevel=0.005, segments=1)
    b.cylinder(0.05, 0.05, 0.1, (0.2, 0.22, 0.555), "white_soft", segments=10, bevel=0.01)
    b.finish()


def wc_basin() -> None:
    """Lavabo: ayaklı porselen gövde, yuvarlatılmış çanak, krom batarya ve kol; üstte ahşap çerçeveli ayna, rafta
    sabunluk ve diş fırçası bardağı, yanda havlu askısı ve havlu."""
    b = Builder("wc_basin")
    b.cylinder(0.09, 0.07, 0.7, (0, 0.05, 0), "white_soft", segments=14, bevel=0.01)
    b.box((0.5, 0.38, 0.14), (0, 0.0, 0.79), "white_soft", bevel=0.06, segments=3)
    b.box((0.38, 0.24, 0.03), (0, -0.01, 0.855), "water_blue", bevel=0.01, segments=1)
    b.cylinder(0.02, 0.016, 0.16, (0, 0.15, 0.86), "steel", segments=10, bevel=0.0)
    b.box((0.025, 0.11, 0.025), (0, 0.105, 1.01), "steel", bevel=0.01, segments=1)
    b.box((0.08, 0.02, 0.015), (0, 0.16, 1.03), "steel", bevel=0.005, segments=1)
    b.box((0.46, 0.04, 0.56), (0, 0.18, 1.32), "wood_dark", bevel=0.015, segments=1)
    b.box((0.4, 0.02, 0.5), (0, 0.165, 1.32), "glass", bevel=0.004, segments=1)
    b.box((0.4, 0.08, 0.02), (0, 0.15, 1.04), "wood", bevel=0.005, segments=1)
    b.cylinder(0.025, 0.025, 0.08, (-0.12, 0.15, 1.05), "pastel_mint", segments=10, bevel=0.006)
    b.cylinder(0.025, 0.022, 0.07, (0.12, 0.15, 1.05), "glass", segments=10, bevel=0.004)
    b.box((0.012, 0.012, 0.1), (0.12, 0.15, 1.12), "pastel_blue", bevel=0.0, segments=1)
    b.box((0.02, 0.2, 0.02), (0.24, 0.05, 0.95), "steel", bevel=0.005, segments=1)
    b.box((0.03, 0.18, 0.28), (0.25, 0.05, 0.82), "pastel_blue", bevel=0.01, segments=1)
    b.finish()


def treadmill() -> None:
    """Koşu bandı: önde kapaklı motor gövdesi, kenar basamaklı kaymaz bant, yan korkuluklar, kavisli dikmeler, ekranlı
    ve düğmeli konsol, bardaklık. Koşan -Y'ye bakar."""
    b = Builder("treadmill")
    w, d = 0.8, 1.9
    b.box((w, d - 0.2, 0.1), (0, 0.12, 0.08), "charcoal", bevel=0.02)
    for x in (-w / 2 + 0.06, w / 2 - 0.06):
        b.box((0.12, d - 0.3, 0.03), (x, 0.15, 0.145), "steel", bevel=0.008, segments=1)
        b.box((0.05, 0.05, 0.05), (x, d / 2 - 0.05, 0.025), "charcoal", bevel=0.01, segments=1)
    b.box((w - 0.26, d - 0.4, 0.02), (0, 0.18, 0.14), "ink", bevel=0.005, segments=1)
    for k in range(10):
        b.box((w - 0.28, 0.01, 0.022), (0, -0.55 + k * 0.15, 0.141), "charcoal", bevel=0.0, segments=1)
    b.box((w, 0.36, 0.22), (0, -d / 2 + 0.2, 0.15), "steel", bevel=0.04)
    b.box((w - 0.08, 0.3, 0.02), (0, -d / 2 + 0.2, 0.265), "charcoal", bevel=0.01, segments=1)
    for x in (-w / 2 + 0.05, w / 2 - 0.05):
        b.box((0.06, 0.08, 1.05), (x, -d / 2 + 0.25, 0.72), "steel", bevel=0.02, rot_x=0.18)
        b.box((0.045, 0.55, 0.045), (x, -d / 2 + 0.5, 1.0), "charcoal", bevel=0.015, segments=1)
        b.box((0.04, 0.12, 0.04), (x, -d / 2 + 0.78, 0.98), "charcoal", bevel=0.01, segments=1)
    b.box((w, 0.18, 0.28), (0, -d / 2 + 0.12, 1.24), "charcoal", bevel=0.04)
    b.box((0.36, 0.02, 0.16), (0, -d / 2 + 0.22, 1.28), "screen_glow", bevel=0.005, segments=1, rot_x=0.45)
    for k in range(6):
        b.cylinder(0.012, 0.012, 0.012, (-0.3 + k * 0.12, -d / 2 + 0.22, 1.17), "red" if k == 0 else "mustard",
                   segments=8, bevel=0.003)
    b.cylinder(0.035, 0.03, 0.06, (w / 2 - 0.1, -d / 2 + 0.2, 1.37), "pastel_blue", segments=10, bevel=0.006)
    b.finish()


def exercise_bike() -> None:
    """Kondisyon bisikleti: tekerlekli ön ayak ve arka ayak, kalın gövde borusu, önde kapaklı volan, krank ve pedallar,
    minderli sele, kavisli gidon ve küçük ekran. Süren -Y'ye bakar."""
    b = Builder("exercise_bike")
    for y, wheels in ((-0.44, True), (0.44, False)):
        b.box((0.55, 0.08, 0.05), (0, y, 0.035), "charcoal", bevel=0.02)
        for x in (-0.25, 0.25):
            b.box((0.05, 0.08, 0.02), (x, y, 0.01), "ink", bevel=0.005, segments=1)
            if wheels:
                b.cylinder(0.025, 0.025, 0.03, (x, y - 0.04, 0.0), "ink", segments=8, bevel=0.0)
    b.box((0.08, 0.9, 0.07), (0, 0, 0.09), "steel", bevel=0.025)
    b.box((0.1, 0.1, 0.5), (0, -0.28, 0.35), "steel", bevel=0.03, rot_x=0.3)
    b.box((0.08, 0.08, 0.55), (0, 0.18, 0.38), "steel", bevel=0.025, rot_x=-0.35)
    b.prism(20, 0.2, 0.06, (0, -0.28, 0.3), "charcoal", rot_x=0.0, bevel=0.01)
    b.box((0.07, 0.44, 0.4), (0, -0.28, 0.3), "red", bevel=0.05)
    b.cylinder(0.05, 0.05, 0.14, (-0.07, -0.05, 0.35), "steel", segments=12, bevel=0.01)
    for s in (-1, 1):
        b.box((0.025, 0.2, 0.03), (s * 0.12, -0.05 + s * 0.06, 0.35 + s * 0.07), "charcoal", bevel=0.008, segments=1, rot_x=s * 0.6)
        b.box((0.12, 0.08, 0.025), (s * 0.18, -0.05 + s * 0.12, 0.35 + s * 0.14), "ink", bevel=0.008, segments=1)
    b.box((0.04, 0.04, 0.36), (0, 0.3, 0.66), "steel", bevel=0.01, segments=1, rot_x=-0.25)
    b.box((0.26, 0.3, 0.07), (0, 0.34, 0.86), "charcoal", bevel=0.035)
    b.box((0.2, 0.18, 0.02), (0, 0.32, 0.9), "ink", bevel=0.005, segments=1)
    b.box((0.04, 0.04, 0.5), (0, -0.4, 0.8), "steel", bevel=0.012, segments=1, rot_x=0.2)
    b.box((0.5, 0.04, 0.04), (0, -0.46, 1.04), "charcoal", bevel=0.015, segments=1)
    for x in (-0.24, 0.24):
        b.box((0.04, 0.16, 0.04), (x, -0.4, 1.06), "charcoal", bevel=0.015, segments=1, rot_x=-0.4)
    b.box((0.2, 0.04, 0.12), (0, -0.44, 1.13), "charcoal", bevel=0.012, segments=1, rot_x=0.4)
    b.box((0.16, 0.01, 0.08), (0, -0.465, 1.14), "screen_glow", bevel=0.0, segments=1, rot_x=0.4)
    b.finish()


def basket_hoop() -> None:
    """Basket potası: ağırlıklı kaide, öne eğilen dirsekli direk ve sünger kaplama, kenarı kırmızı beyaz pano ve iç
    kare, turuncu çember, örgü file, pano altında koruma."""
    b = Builder("basket_hoop")
    b.box((0.9, 1.0, 0.18), (0, 0.3, 0.09), "charcoal", bevel=0.04)
    b.box((0.7, 0.8, 0.04), (0, 0.3, 0.2), "ink", bevel=0.01, segments=1)
    b.box((0.16, 0.16, 2.3), (0, 0.45, 1.33), "steel", bevel=0.025)
    b.box((0.22, 0.22, 1.2), (0, 0.45, 0.78), "pastel_blue", bevel=0.04)
    b.box((0.14, 0.62, 0.14), (0, 0.18, 2.62), "steel", bevel=0.025, rot_x=0.5)
    b.box((0.12, 0.3, 0.12), (0, 0.0, 2.85), "steel", bevel=0.02)
    b.box((1.2, 0.06, 0.8), (0, -0.2, 3.0), "white_soft", bevel=0.025)
    for (sx, sz, x, z) in ((1.2, 0.04, 0, 3.38), (1.2, 0.04, 0, 2.62), (0.04, 0.8, -0.58, 3.0), (0.04, 0.8, 0.58, 3.0)):
        b.box((sx, 0.065, sz), (x, -0.2, z), "red", bevel=0.0, segments=1)
    for (sx, sz, x, z) in ((0.5, 0.03, 0, 3.08), (0.5, 0.03, 0, 2.8), (0.03, 0.31, -0.235, 2.94), (0.03, 0.31, 0.235, 2.94)):
        b.box((sx, 0.07, sz), (x, -0.2, z), "red", bevel=0.0, segments=1)
    b.box((1.2, 0.1, 0.06), (0, -0.2, 2.59), "pastel_blue", bevel=0.02, segments=1)
    b.box((0.06, 0.24, 0.03), (0, -0.33, 2.76), "terracotta", bevel=0.0, segments=1)
    _ring(b, 0.23, 0.022, (0, -0.48, 2.76), "terracotta", segments=16)
    for k in range(12):
        a = math.tau * k / 12
        b.box((0.012, 0.012, 0.38), (math.cos(a) * 0.19, -0.48 + math.sin(a) * 0.19, 2.57), "white_soft", bevel=0.0,
              segments=1, rot_x=math.sin(a) * 0.18, rot_y=-math.cos(a) * 0.18)
    _ring(b, 0.16, 0.01, (0, -0.48, 2.5), "white_soft", segments=12)
    _ring(b, 0.13, 0.01, (0, -0.48, 2.4), "white_soft", segments=12)
    b.finish()


def stall_partition() -> None:
    """Tuvalet bölmesi: krem laminat panel, alüminyum üst ray ve kenar profili, kromlu ayaklar, askılık ve dolu/boş
    göstergesi."""
    b = Builder("stall_partition")
    length, t, h = 1.3, 0.05, 1.8
    b.box((length - 0.04, t, h - 0.17), (0, 0, 0.15 + (h - 0.17) / 2), "wall_cream", bevel=0.012, segments=1)
    b.box((length, t + 0.012, 0.035), (0, 0, h - 0.0175), "steel", bevel=0.005, segments=1)
    b.box((0.03, t + 0.012, h - 0.15), (length / 2 - 0.015, 0, 0.15 + (h - 0.15) / 2), "steel", bevel=0.004, segments=1)
    for x in (-length / 2 + 0.1, length / 2 - 0.1):
        b.cylinder(0.022, 0.018, 0.15, (x, 0, 0), "steel", segments=10, bevel=0.0)
        b.cylinder(0.04, 0.04, 0.012, (x, 0, 0), "steel", segments=10, bevel=0.003)
    b.box((0.03, 0.06, 0.03), (-0.2, -t / 2 - 0.03, 1.55), "steel", bevel=0.008, segments=1)
    b.box((0.06, 0.012, 0.03), (length / 2 - 0.12, -t / 2 - 0.006, 1.0), "red", bevel=0.004, segments=1)
    b.finish()


TARGETS = {
    "meeting_table": ("props/meeting_table.glb", meeting_table),
    "reception": ("props/reception.glb", reception),
    "sideboard": ("props/sideboard.glb", sideboard),
    "foosball": ("props/foosball.glb", foosball),
    "toilet": ("props/toilet.glb", toilet),
    "wc_basin": ("props/wc_basin.glb", wc_basin),
    "treadmill": ("props/treadmill.glb", treadmill),
    "exercise_bike": ("props/exercise_bike.glb", exercise_bike),
    "basket_hoop": ("props/basket_hoop.glb", basket_hoop),
    "stall_partition": ("props/stall_partition.glb", stall_partition),
}
