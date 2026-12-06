"""K-176: ofis eşyalarının daha ayrıntılı ikinci sürümleri (Orgo: "modelleri tekrar elden geçir daha detaylı yap").

Aynı adla build_all.py TARGETS'a eklenir ve eski sürümlerin yerine geçer. Taban ve boy data/models.json ile aynı
(model denetimi oranlara bakar). Ön yüz -Y (oyunda güney, turn 0).
"""

import math
import random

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
    b = Builder("meeting_table", soft=True)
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
    b = Builder("reception", soft=True)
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
    b = Builder("sideboard", soft=True)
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
    b = Builder("foosball")  # K-179: yüzlerce küçük parça; yumuşatma üçgen sınırını aşıyor, gövdede elle pah var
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
    b = Builder("toilet", soft=True)
    b.cylinder(0.12, 0.15, 0.3, (0, -0.05, 0), "white_soft", segments=16, bevel=0.03)
    b.cylinder(0.2, 0.17, 0.1, (0, -0.07, 0.28), "white_soft", segments=18, bevel=0.03)
    # Oturak: düz krem disk, ortası açık (içinden su görünür). Eskiden kısa kutulardan halkaydı, boncuk gibi duruyordu.
    b.cylinder(0.195, 0.195, 0.022, (0, -0.07, 0.38), "cream", segments=28, bevel=0.006, bevel_segments=2)
    b.cylinder(0.128, 0.128, 0.004, (0, -0.07, 0.4), "water_blue", segments=28, bevel=0.0)
    b.box((0.34, 0.025, 0.36), (0, 0.13, 0.58), "cream", bevel=0.008, rot_x=-0.12)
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
    b = Builder("wc_basin", soft=True)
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
    b = Builder("treadmill", soft=True)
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
    b = Builder("exercise_bike", soft=True)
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
    b = Builder("basket_hoop", soft=True)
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
    b = Builder("stall_partition", soft=True)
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


# --- K-176 ikinci grup: satın alınan mobilyalar -------------------------------------------------

def _cabinet2(b: Builder, width: float = 0.48, depth: float = 0.46, height: float = 0.7) -> float:
    """İçecek dolabı: süpürgelik, iki çerçeveli kapak ve kulp, taşkın tezgâh; üst yüzeyin yüksekliğini döndürür."""
    b.box((width - 0.04, depth - 0.06, 0.06), (0, 0.01, 0.03), "wood_dark", bevel=0.008, segments=1)
    b.box((width, depth - 0.02, height - 0.1), (0, 0.01, 0.06 + (height - 0.1) / 2), "wood", bevel=0.012)
    for s in (-1, 1):
        x = s * width / 4
        b.box((width / 2 - 0.025, 0.02, height - 0.18), (x, -depth / 2 + 0.005, 0.06 + (height - 0.1) / 2), "wood_light",
              bevel=0.006, segments=1)
        b.box((width / 2 - 0.08, 0.022, height - 0.3), (x, -depth / 2 + 0.003, 0.06 + (height - 0.1) / 2), "wood",
              bevel=0.003, segments=1)
        b.box((0.018, 0.025, 0.08), (x - s * (width / 4 - 0.05), -depth / 2 - 0.012, height - 0.2), "brass", bevel=0.005,
              segments=1)
    b.box((width + 0.03, depth + 0.02, 0.04), (0, 0, height - 0.02), "white_soft", bevel=0.01)
    b.box((width + 0.03, 0.02, 0.3), (0, depth / 2 - 0.01, height + 0.15), "wall_cream", bevel=0.005, segments=1)
    for k in range(4):
        for j in range(3):
            b.box((width / 4 - 0.01, 0.022, 0.09), (-width / 2 + (k + 0.5) * width / 4 + 0.01, depth / 2 - 0.012,
                  height + 0.05 + j * 0.1), "pastel_mint" if (k + j) % 2 else "white_soft", bevel=0.0, segments=1)
    return height


def tea_urn() -> None:
    """Semaver: kulplu pirinç gövde, kapak topuzu, ön musluk, üstte demlik; yanda tepside tabaklı ince belli çay
    bardakları, şekerlik ve kaşık."""
    b = Builder("tea_urn", soft=True)
    top = _cabinet2(b)
    b.cylinder(0.07, 0.09, 0.04, (0, 0.06, top), "brass", segments=14)
    b.cylinder(0.12, 0.1, 0.18, (0, 0.06, top + 0.04), "brass", segments=18, bevel=0.02)
    b.cylinder(0.1, 0.06, 0.03, (0, 0.06, top + 0.22), "brass", segments=16)
    for s in (-1, 1):
        b.box((0.03, 0.02, 0.07), (s * 0.135, 0.06, top + 0.15), "wood_dark", bevel=0.008, segments=1)
    b.box((0.03, 0.06, 0.02), (0, -0.07, top + 0.08), "brass", bevel=0.006, segments=1)
    b.cylinder(0.012, 0.012, 0.03, (0, -0.1, top + 0.055), "brass", segments=8, bevel=0.0)
    b.cylinder(0.065, 0.05, 0.08, (0, 0.06, top + 0.25), "terracotta", segments=14, bevel=0.01)
    b.box((0.06, 0.02, 0.025), (0.07, 0.06, top + 0.29), "terracotta", bevel=0.006, segments=1)
    b.blob(0.022, (0, 0.06, top + 0.345), "terracotta_dark")
    b.box((0.24, 0.13, 0.012), (0.08, -0.15, top + 0.006), "brass", bevel=0.004, segments=1)
    for i in range(3):
        x = -0.0 + i * 0.07
        b.cylinder(0.03, 0.03, 0.006, (x, -0.15, top + 0.012), "white_soft", segments=12, bevel=0.0)
        b.cylinder(0.02, 0.016, 0.03, (x, -0.15, top + 0.018), "glass", segments=10, bevel=0.0)
        b.cylinder(0.016, 0.022, 0.035, (x, -0.15, top + 0.048), "terracotta_dark", segments=10, bevel=0.003)
    b.cylinder(0.035, 0.03, 0.05, (-0.15, -0.13, top), "white_soft", segments=12, bevel=0.008)
    b.cylinder(0.02, 0.02, 0.01, (-0.15, -0.13, top + 0.05), "mustard", segments=10, bevel=0.0)
    b.finish()


def filter_coffee() -> None:
    """Filtre kahve: su haznesi pencereli kömür gövde, yeşil ışıklı düğme, kulplu cam sürahi ve kahve, ısıtıcı
    plaka; yanında kupa askısı, kupalar ve kahve paketi."""
    b = Builder("filter_coffee", soft=True)
    top = _cabinet2(b)
    x0 = -0.07
    b.box((0.2, 0.2, 0.03), (x0, 0.03, top + 0.015), "charcoal", bevel=0.01)
    b.box((0.2, 0.09, 0.32), (x0, 0.085, top + 0.16), "charcoal", bevel=0.02)
    b.box((0.05, 0.01, 0.16), (x0 + 0.06, 0.038, top + 0.18), "water_blue", bevel=0.0, segments=1)
    b.box((0.2, 0.2, 0.07), (x0, 0.03, top + 0.31), "charcoal", bevel=0.02)
    b.cylinder(0.07, 0.06, 0.05, (x0, -0.01, top + 0.25), "ink", segments=12, bevel=0.008)
    b.cylinder(0.06, 0.06, 0.006, (x0, -0.01, top + 0.03), "steel", segments=14, bevel=0.0)
    b.cylinder(0.058, 0.052, 0.13, (x0, -0.01, top + 0.036), "glass", segments=14, bevel=0.012)
    b.cylinder(0.054, 0.05, 0.07, (x0, -0.01, top + 0.04), "soil", segments=14, bevel=0.0)
    b.box((0.02, 0.04, 0.08), (x0 + 0.07, -0.01, top + 0.1), "charcoal", bevel=0.006, segments=1)
    b.cylinder(0.01, 0.01, 0.01, (x0 - 0.07, -0.08, top + 0.08), "leaf_light", segments=8, bevel=0.0)
    b.cylinder(0.012, 0.012, 0.18, (0.15, 0.05, top), "wood_dark", segments=8, bevel=0.0)
    for i, (col, z) in enumerate((("cream", 0.15), ("terracotta", 0.1))):
        b.cylinder(0.032, 0.03, 0.075, (0.11 + i * 0.08, -0.1, top), col, segments=12, bevel=0.006)
        b.box((0.012, 0.035, 0.04), (0.145 + i * 0.08, -0.1, top + 0.04), col, bevel=0.004, segments=1)
    b.box((0.08, 0.05, 0.12), (0.17, 0.12, top + 0.06), "wood_light", bevel=0.01, segments=1)
    b.box((0.082, 0.052, 0.03), (0.17, 0.12, top + 0.13), "terracotta", bevel=0.005, segments=1)
    b.finish()


def espresso() -> None:
    """Espresso: kırmızı bantlı paslanmaz gövde, iki grup başlığı ve kollu portafiltre, çift manometre, buhar çubuğu,
    ızgaralı damlama tepsisi, üstte fincan ısıtıcıda fincanlar; yanında hazneli değirmen."""
    b = Builder("espresso", soft=True)
    top = _cabinet2(b)
    b.box((0.32, 0.26, 0.24), (-0.04, 0.07, top + 0.12), "steel", bevel=0.03, segments=3)
    b.box((0.33, 0.02, 0.05), (-0.04, -0.065, top + 0.2), "red", bevel=0.012)
    for x in (-0.11, 0.03):
        b.cylinder(0.035, 0.03, 0.04, (x, -0.045, top + 0.1), "charcoal", segments=10, bevel=0.006)
        b.box((0.022, 0.1, 0.02), (x, -0.11, top + 0.11), "ink", bevel=0.006, segments=1)
        b.cylinder(0.018, 0.018, 0.014, (x - 0.04 if x < 0 else x + 0.04, -0.07, top + 0.21), "cream", segments=10,
                   bevel=0.0)
    b.box((0.012, 0.012, 0.14), (0.1, -0.06, top + 0.08), "steel", bevel=0.0, segments=1, rot_y=0.2)
    b.box((0.3, 0.12, 0.016), (-0.04, -0.12, top + 0.008), "charcoal", bevel=0.004, segments=1)
    for k in range(8):
        b.box((0.004, 0.1, 0.018), (-0.17 + k * 0.035, -0.12, top + 0.01), "steel", bevel=0.0, segments=1)
    for i in range(4):
        b.cylinder(0.022, 0.017, 0.035, (-0.15 + i * 0.07, 0.11, top + 0.24), "cream", segments=10, bevel=0.004)
    b.box((0.08, 0.09, 0.1), (0.18, 0.08, top + 0.05), "charcoal", bevel=0.012, segments=1)
    b.cylinder(0.045, 0.03, 0.1, (0.18, 0.08, top + 0.1), "glass", segments=12, bevel=0.005)
    b.cylinder(0.04, 0.03, 0.05, (0.18, 0.08, top + 0.11), "soil", segments=12, bevel=0.0)
    b.finish()


def water_cooler() -> None:
    """Su sebili: panelli beyaz gövde, girintili musluk yuvası ve sıcak/soğuk musluk, ızgaralı damlama tepsisi,
    yanda bardak tüpü, üstte kapaklı mavi damacana (bilezikli)."""
    b = Builder("water_cooler", soft=True)
    b.box((0.32, 0.32, 0.86), (0, 0, 0.43), "white_soft", bevel=0.04, segments=3)
    b.box((0.26, 0.02, 0.3), (0, -0.162, 0.28), "cream", bevel=0.01, segments=1)
    for k in range(5):
        b.box((0.2, 0.022, 0.012), (0, -0.165, 0.18 + k * 0.05), "steel", bevel=0.0, segments=1)
    b.box((0.24, 0.04, 0.22), (0, -0.15, 0.66), "steel", bevel=0.012)
    b.box((0.2, 0.02, 0.18), (0, -0.168, 0.66), "ink", bevel=0.004, segments=1)
    for x, col in ((-0.05, "red"), (0.05, "water_blue")):
        b.box((0.035, 0.05, 0.04), (x, -0.185, 0.7), col, bevel=0.01, segments=1)
        b.box((0.02, 0.02, 0.03), (x, -0.19, 0.67), "steel", bevel=0.005, segments=1)
    b.box((0.2, 0.08, 0.02), (0, -0.18, 0.58), "charcoal", bevel=0.006, segments=1)
    b.cylinder(0.035, 0.035, 0.3, (0.19, -0.05, 0.45), "white_soft", segments=10, bevel=0.0)
    b.cylinder(0.04, 0.035, 0.03, (0.19, -0.05, 0.42), "cream", segments=10, bevel=0.0)
    b.cylinder(0.05, 0.05, 0.04, (0, 0, 0.86), "white_soft", segments=12, bevel=0.0)
    b.cylinder(0.04, 0.14, 0.08, (0, 0, 0.9), "water_blue", segments=18, bevel=0.0)
    b.cylinder(0.14, 0.14, 0.26, (0, 0, 0.98), "water_blue", segments=18, bevel=0.03)
    for z in (1.04, 1.13):
        b.cylinder(0.143, 0.143, 0.015, (0, 0, z), "pastel_blue", segments=18, bevel=0.0)
    b.cylinder(0.12, 0.08, 0.05, (0, 0, 1.24), "water_blue", segments=16, bevel=0.015)
    b.cylinder(0.04, 0.04, 0.025, (0, 0, 1.28), "red", segments=10, bevel=0.005)
    b.finish()


def _board_stand2(b: Builder, width: float, board_color: str, frame_color: str) -> tuple:
    """Tekerlekli pano ayağı (ayak, teker, dikme, ara bağlantı) ve çerçeveli pano."""
    for x in (-width / 2 + 0.05, width / 2 - 0.05):
        b.box((0.06, 0.46, 0.05), (x, 0, 0.08), "charcoal", bevel=0.015)
        for y in (-0.19, 0.19):
            b.cylinder(0.03, 0.03, 0.04, (x, y, 0.01), "ink", segments=10, bevel=0.008, bevel_segments=1)
            b.box((0.04, 0.03, 0.04), (x, y, 0.05), "steel", bevel=0.005, segments=1)
        b.box((0.045, 0.045, 1.5), (x, 0, 0.08 + 0.75), "steel", bevel=0.012)
        b.box((0.07, 0.05, 0.05), (x, 0, 1.0), "charcoal", bevel=0.01, segments=1)
    b.box((width - 0.12, 0.03, 0.03), (0, 0, 0.3), "steel", bevel=0.008, segments=1)
    z0, z1 = 0.62, 1.52
    b.box((width - 0.14, 0.05, z1 - z0 + 0.08), (0, 0, (z0 + z1) / 2), frame_color, bevel=0.015)
    b.box((width - 0.2, 0.054, z1 - z0), (0, 0, (z0 + z1) / 2), board_color, bevel=0.005, segments=1)
    return -0.027, z0, z1


def whiteboard() -> None:
    """Beyaz tahta: alüminyum çerçeve, çubuk grafik ve ok çizimi, karalama satırları, mıknatıslar, yapışkan notlar;
    altta kalem rafında kalemler ve silgi."""
    b = Builder("whiteboard", soft=True)
    y, z0, z1 = _board_stand2(b, 1.5, "white_soft", "steel")
    for i, hgt in enumerate((0.12, 0.2, 0.16, 0.28)):
        b.box((0.07, 0.006, hgt), (-0.45 + i * 0.1, y, z0 + 0.12 + hgt / 2), ("water_blue", "sage", "terracotta", "mustard")[i],
              bevel=0.0, segments=1)
    b.box((0.45, 0.006, 0.012), (-0.3, y, z0 + 0.11), "ink", bevel=0.0, segments=1)
    b.box((0.012, 0.006, 0.36), (-0.52, y, z0 + 0.28), "ink", bevel=0.0, segments=1)
    for i in range(4):
        b.box((0.32 - i * 0.05, 0.006, 0.014), (-0.25, y, z1 - 0.1 - i * 0.07), ("red", "water_blue", "ink", "sage")[i],
              bevel=0.0, segments=1, rot_y=0.03 * (i - 1))
    b.box((0.3, 0.006, 0.016), (0.08, y, z0 + 0.4), "red", bevel=0.0, segments=1, rot_y=-0.5)
    for i, col in enumerate(["pastel_yellow", "pastel_pink", "pastel_mint", "pastel_yellow", "pastel_blue", "pastel_pink"]):
        b.box((0.1, 0.008, 0.1), (0.32 + (i % 3) * 0.12, y, z1 - 0.14 - (i // 3) * 0.13), col, bevel=0.003, segments=1,
              rot_y=0.08 * ((i % 2) - 0.5))
    for x in (0.05, 0.2, -0.05):
        b.cylinder(0.014, 0.014, 0.012, (x, y - 0.004, z1 - 0.06), "red", segments=8, bevel=0.0)
    b.box((1.0, 0.07, 0.025), (0, -0.045, z0 - 0.025), "steel", bevel=0.008, segments=1)
    for i, col in enumerate(["red", "water_blue", "ink", "sage"]):
        b.box((0.1, 0.018, 0.018), (-0.25 + i * 0.12, -0.055, z0 - 0.005), col, bevel=0.006, segments=1)
    b.box((0.12, 0.04, 0.03), (0.32, -0.055, z0 - 0.0), "charcoal", bevel=0.008, segments=1)
    b.finish()


def mood_board() -> None:
    """İlham panosu: ahşap çerçeveli mantar, beyaz kenarlı polaroidler, dergi kesikleri, renk kartelası, iple bağlı
    iğneler, köşede kurutulmuş çiçek."""
    b = Builder("mood_board", soft=True)
    y, z0, z1 = _board_stand2(b, 1.5, "cork", "wood")
    rng = random.Random(9)
    cols = ["pastel_blue", "pastel_pink", "pastel_mint", "pastel_yellow", "sage", "terracotta"]
    pins = []
    for i in range(8):
        x = -0.52 + (i % 4) * 0.3 + rng.uniform(-0.03, 0.03)
        z = z1 - 0.2 - (i // 4) * 0.34 + rng.uniform(-0.03, 0.03)
        r = rng.uniform(-0.15, 0.15)
        b.box((0.17, 0.008, 0.2), (x, y, z), "white_soft", bevel=0.002, segments=1, rot_y=r)
        b.box((0.14, 0.01, 0.14), (x, y - 0.001, z + 0.02), rng.choice(cols), bevel=0.0, segments=1, rot_y=r)
        b.blob(0.013, (x, y - 0.01, z + 0.09), "red" if i % 2 else "mustard", subdiv=1)
        pins.append((x, z + 0.09))
    for (x0, z0p), (x1, z1p) in zip(pins[:3], pins[1:4]):
        mx, mz = (x0 + x1) / 2, (z0p + z1p) / 2
        ln = math.hypot(x1 - x0, z1p - z0p)
        b.box((ln, 0.004, 0.005), (mx, y - 0.012, mz - 0.02), "red", bevel=0.0, segments=1,
              rot_y=-math.atan2(z1p - z0p, x1 - x0))
    for i, col in enumerate(["terracotta", "mustard", "sage", "wall_deep", "pastel_pink", "pastel_blue"]):
        b.box((0.07, 0.008, 0.1), (0.12 + i * 0.075, y, z0 + 0.1), col, bevel=0.002, segments=1)
    b.box((0.012, 0.012, 0.22), (0.6, y - 0.01, z0 + 0.15), "leaf_dark", bevel=0.0, segments=1, rot_y=0.3)
    for k in range(3):
        b.blob(0.025, (0.6 + 0.03 * k - 0.03, y - 0.015, z0 + 0.26 + 0.02 * k), "pastel_pink", subdiv=1)
    b.finish()


def record_player() -> None:
    """Pikap dolabı: konik ayaklı ahşap dolap, önde iki hoparlör ızgarası, ortada plak bölmesi ve plaklar, üstte
    pikap (döner tabla, plak, ton kolu, düğmeler) ve yanında plak kapağı."""
    b = Builder("record_player", soft=True)
    w, d, h = 1.0, 0.46, 0.66
    for x in (-w / 2 + 0.08, w / 2 - 0.08):
        for y in (-d / 2 + 0.08, d / 2 - 0.08):
            b.cylinder(0.03, 0.018, 0.18, (x, y, 0), "wood_dark", segments=8, bevel=0.0)
    b.box((w, d, h - 0.18), (0, 0, 0.18 + (h - 0.18) / 2), "wood", bevel=0.02)
    for x in (-0.33, 0.33):
        b.box((0.26, 0.02, 0.36), (x, -d / 2 - 0.005, 0.42), "wood_dark", bevel=0.008, segments=1)
        b.box((0.22, 0.022, 0.32), (x, -d / 2 - 0.007, 0.42), "charcoal", bevel=0.0, segments=1)
        for k in range(6):
            b.box((0.2, 0.024, 0.008), (x, -d / 2 - 0.008, 0.29 + k * 0.05), "ink", bevel=0.0, segments=1)
    b.box((0.36, 0.02, 0.36), (0, -d / 2 + 0.01, 0.42), "wood_dark", bevel=0.006, segments=1)
    rng = random.Random(4)
    for i in range(9):
        col = rng.choice(["charcoal", "terracotta", "mustard", "sage", "pastel_blue", "cream"])
        b.box((0.015, 0.34, 0.3), (-0.13 + i * 0.03, 0.0, 0.42), col, bevel=0.003, segments=1)
    b.box((0.5, 0.38, 0.07), (-0.12, 0, h + 0.035), "wood_dark", bevel=0.02)
    b.cylinder(0.15, 0.15, 0.02, (-0.18, 0.0, h + 0.07), "steel", segments=24, bevel=0.005)
    b.cylinder(0.145, 0.145, 0.006, (-0.18, 0.0, h + 0.09), "charcoal", segments=24, bevel=0.0)
    b.cylinder(0.045, 0.045, 0.004, (-0.18, 0.0, h + 0.096), "mustard", segments=14, bevel=0.0)
    b.cylinder(0.025, 0.025, 0.05, (0.06, 0.12, h + 0.07), "steel", segments=8, bevel=0.0)
    b.box((0.22, 0.012, 0.012), (-0.03, 0.08, h + 0.12), "steel", bevel=0.004, segments=1, rot_z=0.45)
    b.box((0.03, 0.02, 0.015), (-0.13, 0.03, h + 0.115), "ink", bevel=0.004, segments=1, rot_z=0.45)
    for k in range(2):
        b.cylinder(0.015, 0.015, 0.015, (0.03 + k * 0.05, -0.13, h + 0.07), "cream", segments=8, bevel=0.0)
    b.box((0.3, 0.3, 0.01), (0.3, 0.02, h + 0.005), "pastel_pink", bevel=0.003, segments=1, rot_z=0.15)
    b.cylinder(0.08, 0.08, 0.012, (0.3, 0.02, h + 0.01), "mustard", segments=14, bevel=0.0)
    b.finish()


def award_case() -> None:
    """Ödül vitrini: koyu ahşap kasa, cam kapak çerçevesi ve pirinç kulp, raf altı ışık bantları, pirinç raf kenarları;
    çeşitli kupalar (çift kulplu, yıldızlı), plaketler ve madalya."""
    b = Builder("award_case", soft=True)
    w, d, h = 1.0, 0.45, 1.8
    b.box((w, d, 0.12), (0, 0, 0.06), "wood_dark", bevel=0.02)
    b.box((w + 0.04, d + 0.03, 0.08), (0, 0, h - 0.04), "wood_dark", bevel=0.02)
    for x in (-w / 2 + 0.03, w / 2 - 0.03):
        b.box((0.06, d, h - 0.16), (x, 0, h / 2), "wood_dark", bevel=0.012)
    b.box((w - 0.08, 0.02, h - 0.16), (0, d / 2 - 0.02, h / 2), "wall_deep", bevel=0.004, segments=1)
    shelves = [0.12, 0.62, 1.12]
    for z in shelves[1:]:
        b.box((w - 0.1, d - 0.06, 0.025), (0, 0, z), "wood", bevel=0.008, segments=1)
        b.box((w - 0.1, 0.012, 0.03), (0, -d / 2 + 0.035, z), "brass", bevel=0.0, segments=1)
    for z in (0.6, 1.1, h - 0.1):
        b.box((w - 0.14, 0.03, 0.012), (0, 0.05, z), "pastel_yellow", bevel=0.0, segments=1)
    for row, z in enumerate(shelves):
        for i, x in enumerate((-0.28, 0.0, 0.28)):
            kind = (row + i) % 3
            if kind == 2:
                b.box((0.16, 0.03, 0.2), (x, 0.1, z + 0.12), "wood", bevel=0.01, segments=1, rot_x=-0.15)
                b.box((0.11, 0.006, 0.09), (x, 0.08, z + 0.14), "brass", bevel=0.002, segments=1, rot_x=-0.15)
                b.box((0.08, 0.008, 0.02), (x, 0.075, z + 0.1), "ink", bevel=0.0, segments=1, rot_x=-0.15)
                continue
            s = 0.8 + 0.2 * ((row + i) % 2)
            b.box((0.11 * s, 0.11 * s, 0.05), (x, 0, z + 0.04), "wood_dark", bevel=0.01, segments=1)
            b.box((0.08 * s, 0.006, 0.025), (x, -0.06 * s, z + 0.04), "brass", bevel=0.0, segments=1)
            b.cylinder(0.015, 0.015, 0.1 * s, (x, 0, z + 0.065), "mustard", segments=8, bevel=0.0)
            if kind == 0:
                b.cylinder(0.035 * s, 0.075 * s, 0.13 * s, (x, 0, z + 0.065 + 0.1 * s), "mustard", segments=14, bevel=0.01)
                for side in (-1, 1):
                    b.box((0.03, 0.012, 0.07 * s), (x + side * 0.088 * s, 0, z + 0.065 + 0.17 * s), "mustard",
                          bevel=0.005, segments=1)
            else:
                b.prism(5, 0.06 * s, 0.02, (x, 0, z + 0.065 + 0.17 * s), "mustard", rot_x=math.pi / 2, bevel=0.003,
                        start_angle=math.pi / 2)
    # Cam kapak çerçevesi (cam saydam çizilemiyor: palet opak; yalnız çerçeve ve kulp).
    fz0, fz1 = 0.13, h - 0.09
    for x in (-w / 2 + 0.07, w / 2 - 0.07):
        b.box((0.03, 0.02, fz1 - fz0), (x, -d / 2 + 0.01, (fz0 + fz1) / 2), "wood_dark", bevel=0.004, segments=1)
    for z in (fz0, fz1):
        b.box((w - 0.14, 0.02, 0.03), (0, -d / 2 + 0.01, z), "wood_dark", bevel=0.004, segments=1)
    b.box((0.03, 0.02, 0.18), (w / 2 - 0.1, -d / 2 - 0.01, 0.95), "brass", bevel=0.005, segments=1)
    b.finish()


def neon_sign() -> None:
    """Neon tabela: ayaklı ahşap kaide, koyu yeşil pano ve çerçevesi, mesafe vidalarıyla takılı pembe ampul biçimli
    neon tüp, arka kablo ve güç kutusu."""
    b = Builder("neon_sign", soft=True)
    b.box((0.9, 0.4, 0.06), (0, 0, 0.03), "wood_light", bevel=0.02)
    b.box((0.86, 0.36, 0.02), (0, 0, 0.065), "wood", bevel=0.005, segments=1)
    for x in (-0.3, 0.3):
        b.box((0.04, 0.04, 0.4), (x, 0.06, 0.26), "charcoal", bevel=0.01, segments=1)
    b.box((0.98, 0.05, 0.76), (0, 0.06, 0.46 + 0.36), "wood_dark", bevel=0.02)
    b.box((0.92, 0.054, 0.7), (0, 0.06, 0.46 + 0.36), "lamp_green", bevel=0.01, segments=1)
    tube, y = 0.03, 0.0
    cx, cz, r = 0.0, 0.92, 0.2
    n = 16
    for k in range(n):
        a0 = math.radians(-50) + (math.radians(280) / n) * (k + 0.5)
        seg = 2 * r * math.sin(math.radians(280) / n / 2) + 0.012
        b.box((seg, tube, tube), (cx + math.cos(a0) * r, y, cz + math.sin(a0) * r), "neon_pink", bevel=0.012,
              segments=1, rot_y=-(a0 + math.pi / 2))
    for x in (-0.1, 0.1):
        b.box((tube, tube, 0.16), (x, y, cz - r * 0.8 - 0.06), "neon_pink", bevel=0.012, segments=1)
    for i in range(3):
        b.box((0.22 - i * 0.03, tube, tube), (0, y, 0.6 - i * 0.05), "neon_pink", bevel=0.012, segments=1)
    b.box((tube, tube, 0.14), (0, y, cz - 0.02), "neon_pink", bevel=0.012, segments=2, rot_y=0.4)
    for (x, z) in ((-0.2, 0.92), (0.2, 0.92), (0, 1.12), (0, 0.55)):
        b.cylinder(0.01, 0.01, 0.03, (x, 0.02, z), "steel", segments=6, bevel=0.0)
    b.box((0.1, 0.06, 0.06), (0.35, 0.11, 0.5), "charcoal", bevel=0.01, segments=1)
    b.box((0.012, 0.012, 0.42), (0.35, 0.13, 0.25), "ink", bevel=0.0, segments=1)
    b.finish()


# --- K-176 üçüncü grup: bilgisayar ve süsler ------------------------------------------------------

def imak() -> None:
    """2010'lar hepsi-bir-arada: alüminyum ayak, ince beyaz ekran ve alt çene, kamera noktası, ekranda masaüstü
    pencereleri; önde ince klavye, fare ve mantar fare altlığı."""
    b = Builder("imak", soft=True)
    b.box((0.2, 0.16, 0.012), (0, 0.02, 0.006), "steel", bevel=0.004, segments=1)
    b.box((0.08, 0.02, 0.16), (0, 0.06, 0.09), "steel", bevel=0.006, rot_x=0.15)
    b.box((0.55, 0.03, 0.33), (0, 0.02, 0.12 + 0.165), "white_soft", bevel=0.012)
    b.box((0.51, 0.006, 0.25), (0, 0.004, 0.31), "screen", bevel=0.002, segments=1)
    for (x, z, w, h, col) in ((-0.12, 0.33, 0.2, 0.14, "screen_glow"), (0.1, 0.29, 0.18, 0.12, "pastel_blue"),
                              (0.0, 0.41, 0.5, 0.02, "white_soft")):
        b.box((w, 0.007, h), (x, 0.002, z), col, bevel=0.0, segments=1)
    b.box((0.55, 0.031, 0.06), (0, 0.02, 0.15), "white_soft", bevel=0.01)
    b.cylinder(0.005, 0.005, 0.004, (0, 0.003, 0.445), "ink", segments=8, bevel=0.0)
    b.box((0.36, 0.11, 0.012), (-0.03, -0.13, 0.006), "white_soft", bevel=0.004, segments=1)
    for r in range(4):
        b.box((0.33, 0.018, 0.004), (-0.03, -0.165 + r * 0.023, 0.014), "steel", bevel=0.0, segments=1)
    b.box((0.16, 0.13, 0.004), (0.24, -0.12, 0.002), "cork", bevel=0.002, segments=1)
    b.box((0.045, 0.07, 0.018), (0.24, -0.12, 0.013), "white_soft", bevel=0.009, segments=1)
    b.finish()


POT2 = {
    "small": {"height": 0.7, "radius": 0.17, "pot_h": 0.26, "clusters": 5, "color": "terracotta", "band": "cream"},
    "medium": {"height": 1.1, "radius": 0.24, "pot_h": 0.36, "clusters": 7, "color": "pot_sage", "band": "white_soft"},
}


def pot(size: str = "small", seed: int = 3) -> None:
    """Saksıda bitki: tabaklı konik saksı, ağız bileziği ve süs bandı, toprakta çakıllar, gövde ve kümelere uzanan dallar,
    tombul yaprak kümeleri."""
    p = POT2[size]
    b = Builder("plant_" + size, soft=True)
    rng = random.Random(seed + len(size))
    r = p["radius"]
    ph = p["pot_h"]
    b.cylinder(r * 0.95, r * 0.9, 0.03, (0, 0, 0), p["color"], segments=20, bevel=0.01)
    b.cylinder(r * 0.72, r, ph, (0, 0, 0.02), p["color"], segments=20, bevel=0.015)
    b.cylinder(r * 0.86, r * 0.9, ph * 0.1, (0, 0, 0.02 + ph * 0.45), p["band"], segments=20, bevel=0.0)
    b.cylinder(r * 1.08, r * 1.08, ph * 0.16, (0, 0, ph * 0.9), p["color"], segments=20, bevel=0.02)
    b.cylinder(r * 0.98, r * 0.98, 0.02, (0, 0, ph * 0.98), "soil", segments=20, bevel=0.0)
    for k in range(5):
        a = k * 1.3
        b.blob(0.018, (math.cos(a) * r * 0.6, math.sin(a) * r * 0.6, ph + 0.005), "steel" if k % 2 else "pot_cream",
               subdiv=1, rng=rng)
    foliage_h = p["height"] - ph
    trunk_h = foliage_h * 0.3
    b.cylinder(r * 0.12, r * 0.08, trunk_h + 0.05, (0, 0, ph * 0.95), "wood_dark", segments=8, bevel=0.0)
    top = p["height"]
    shades = ["leaf", "leaf_light", "leaf_dark"]
    n = p["clusters"]
    spread = r * (1.5 if size != "small" else 1.25)
    for i in range(n):
        a = i / n * math.tau + rng.uniform(-0.3, 0.3)
        ring = 0.0 if i == 0 else rng.uniform(0.35, 0.75)
        rad = foliage_h * (0.3 if i == 0 else rng.uniform(0.18, 0.25))
        z_lo = ph + trunk_h * 0.8 + rad * 0.6
        z = top - rad if i == 0 else rng.uniform(z_lo, top - rad * 1.1)
        x, y = math.cos(a) * spread * ring, math.sin(a) * spread * ring
        b.blob(rad, (x, y, z), shades[i % 3], subdiv=2, squash=(1.0, 1.0, 0.85), rng=rng)
        if i > 0:
            b.box((0.012, 0.012, z - ph), (x * 0.5, y * 0.5, ph + (z - ph) / 2), "leaf_dark", bevel=0.0, segments=1,
                  rot_x=-y * 1.2, rot_y=x * 1.2)
    b.finish()


def hex_shelf(cell: float = 0.32, depth: float = 0.16, seed: int = 11) -> None:
    """Petek duvar rafı: üç altıgen ahşap çerçeve, açık renk arka panolar; içlerinde saksı, kitaplar ve kitap desteği,
    mum ve çerçeveli küçük fotoğraf, pirinç vazoda kuru dal. Arka yüz +Y (duvara)."""
    b = Builder("hex_shelf", soft=True)
    rng = random.Random(seed)
    t = 0.035
    w = cell * math.sqrt(3) / 2
    lift = cell
    centers = [(-w, lift), (w, lift), (0.0, lift + cell * 1.5)]
    for cx, cz in centers:
        for k in range(6):
            a = math.radians(60 * k)
            mx = cx + math.cos(a) * (w - t / 2)
            mz = cz + math.sin(a) * (w - t / 2)
            b.box((t, depth, cell + t * 0.6), (mx, 0, mz), "wood", bevel=0.008, rot_y=-a)
        b.prism(6, cell - t, 0.012, (cx, depth / 2 - 0.006, cz), "wood_light", rot_x=math.pi / 2,
                bevel=0.0, start_angle=math.radians(30))
    floor = lambda c: c[1] - w + t * 1.2
    c0, c1, c2 = centers
    b.cylinder(0.05, 0.06, 0.08, (c0[0] - 0.03, -0.01, floor(c0)), "terracotta", segments=10)
    b.blob(0.07, (c0[0] - 0.03, -0.01, floor(c0) + 0.13), "leaf_light", rng=rng)
    b.blob(0.045, (c0[0] + 0.0, -0.02, floor(c0) + 0.19), "leaf", rng=rng)
    b.cylinder(0.022, 0.022, 0.06, (c0[0] + 0.1, -0.01, floor(c0)), "cream", segments=8, bevel=0.004)
    b.box((0.005, 0.005, 0.015), (c0[0] + 0.1, -0.01, floor(c0) + 0.068), "ink", bevel=0.0, segments=1)
    for i, col in enumerate(["mustard", "sage", "pastel_pink", "pastel_blue"]):
        hb = 0.17 - (i % 2) * 0.03
        b.box((0.03, depth * 0.7, hb), (c1[0] - 0.08 + i * 0.035, -0.005, floor(c1) + hb / 2), col, bevel=0.005, segments=1)
    b.box((0.02, depth * 0.6, 0.11), (c1[0] + 0.07, -0.005, floor(c1) + 0.055), "brass", bevel=0.004, segments=1)
    b.cylinder(0.035, 0.05, 0.12, (c2[0] - 0.06, -0.01, floor(c2)), "brass", segments=10)
    for k in range(3):
        b.box((0.008, 0.008, 0.18), (c2[0] - 0.06 + (k - 1) * 0.02, -0.01, floor(c2) + 0.2), "wood_dark", bevel=0.0,
              segments=1, rot_y=(k - 1) * 0.3)
    b.box((0.1, 0.02, 0.12), (c2[0] + 0.06, 0.0, floor(c2) + 0.06), "wood_dark", bevel=0.004, segments=1, rot_x=0.15)
    b.box((0.075, 0.022, 0.09), (c2[0] + 0.06, -0.003, floor(c2) + 0.062), "pastel_blue", bevel=0.0, segments=1, rot_x=0.15)
    b.finish()


def wall_panel(width: float = 1.2, height: float = 1.0, depth: float = 0.05, slats: int = 9) -> None:
    """Akustik duvar paneli: keçe zemin üstünde yuvarlak uçlu ahşap çıtalar, alt ve üst koyu çıta, pirinç köşe
    başlıkları ve panelin önünde küçük asılı raf ile saksı."""
    b = Builder("wall_panel", soft=True)
    b.box((width, 0.02, height), (0, depth / 2 - 0.01, height / 2), "wall_deep", bevel=0.008)
    gap = width / slats
    sw = gap * 0.62
    for i in range(slats):
        x = -width / 2 + gap * (i + 0.5)
        b.box((sw, depth - 0.02, height - 0.04), (x, -0.01, height / 2), "wood" if i % 3 else "wood_light",
              bevel=min(0.02, sw * 0.4), segments=3)
    for z in (0.02, height - 0.02):
        b.box((width + 0.04, depth + 0.01, 0.04), (0, -0.005, z), "wood_dark", bevel=0.012)
        for x in (-width / 2 - 0.01, width / 2 + 0.01):
            b.box((0.03, depth + 0.02, 0.05), (x, -0.005, z), "brass", bevel=0.006, segments=1)
    b.box((0.4, 0.14, 0.025), (0.2, -depth / 2 - 0.06, height * 0.45), "wood_dark", bevel=0.006, segments=1)
    b.cylinder(0.04, 0.035, 0.07, (0.3, -depth / 2 - 0.06, height * 0.45 + 0.0125), "pot_sage", segments=10, bevel=0.005)
    b.blob(0.05, (0.3, -depth / 2 - 0.06, height * 0.45 + 0.12), "leaf", subdiv=1)
    b.box((0.03, 0.1, 0.12), (0.1, -depth / 2 - 0.06, height * 0.45 + 0.07), "terracotta", bevel=0.004, segments=1)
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
    "tea_urn": ("furniture/tea_urn.glb", tea_urn),
    "filter_coffee": ("furniture/filter_coffee.glb", filter_coffee),
    "espresso": ("furniture/espresso.glb", espresso),
    "water_cooler": ("furniture/water_cooler.glb", water_cooler),
    "whiteboard": ("furniture/whiteboard.glb", whiteboard),
    "mood_board": ("furniture/mood_board.glb", mood_board),
    "record_player": ("furniture/record_player.glb", record_player),
    "award_case": ("furniture/award_case.glb", award_case),
    "neon_sign": ("furniture/neon_sign.glb", neon_sign),
    "imak": ("equipment/imak.glb", imak),
    "plant_small": ("furniture/plant_small.glb", lambda: pot("small")),
    "plant_medium": ("decor/plant_medium.glb", lambda: pot("medium")),
    "hex_shelf": ("decor/hex_shelf.glb", hex_shelf),
    "wall_panel": ("decor/wall_panel.glb", wall_panel),
}
