#!/usr/bin/env python3
"""
Генератор иконки приложения Yoldayım — рисует 1024×1024 PNG.

Концепция (повторяет YoldayimLogo widget):
— Bosphorus Blue градиент rounded-square (squircle)
— Белая курсивная "Y" в центре
— Оранжевая капля-с-сердечком в правом верхнем
— Волна снизу (намёк на Босфор)

После генерации запусти:
    flutter pub run flutter_launcher_icons:main
"""

from PIL import Image, ImageDraw, ImageFont, ImageFilter
from pathlib import Path
import math
import os

PROJECT = Path(__file__).parent.parent
OUT = PROJECT / "assets" / "icon" / "app_icon.png"
OUT.parent.mkdir(parents=True, exist_ok=True)

SIZE = 1024
RADIUS_RATIO = 0.22  # iOS squircle ~22%

# Цвета бренда
PRIMARY = (10, 77, 140)        # #0A4D8C
PRIMARY_LIGHT = (46, 123, 184) # #2E7BB8
ACCENT = (255, 122, 69)        # #FF7A45
WHITE = (255, 255, 255)


def gradient_rounded_square(size, radius, c1, c2):
    """Рисует rounded-square с диагональным градиентом."""
    # Подложка с градиентом
    base = Image.new("RGB", (size, size), c1)
    pixels = base.load()
    diag = math.sqrt(2 * size * size)
    for y in range(size):
        for x in range(size):
            t = (x + y) / (2 * size)  # 0 в left-top, 1 в right-bottom
            r = int(c1[0] + (c2[0] - c1[0]) * t)
            g = int(c1[1] + (c2[1] - c1[1]) * t)
            b = int(c1[2] + (c2[2] - c1[2]) * t)
            pixels[x, y] = (r, g, b)

    # Маска со скруглёнными углами
    mask = Image.new("L", (size, size), 0)
    draw = ImageDraw.Draw(mask)
    draw.rounded_rectangle(
        [(0, 0), (size, size)], radius=int(size * radius), fill=255
    )
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.paste(base, (0, 0), mask)
    return out


def draw_wave(img, color):
    """Прозрачная белая волна в нижней трети — намёк на Босфор."""
    w, h = img.size
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    # Точки для волны (2 sin-горба)
    pts = []
    steps = 60
    for i in range(steps + 1):
        x = i * w / steps
        y = h * 0.70 + math.sin(i / steps * math.pi * 2) * h * 0.04
        pts.append((x, y))
    # Замыкаем вниз
    pts.append((w, h))
    pts.append((0, h))
    d.polygon(pts, fill=color)
    # Маска squircle
    mask = Image.new("L", (w, h), 0)
    md = ImageDraw.Draw(mask)
    md.rounded_rectangle(
        [(0, 0), (w, h)], radius=int(w * RADIUS_RATIO), fill=255
    )
    img.paste(overlay, (0, 0), mask=Image.composite(mask, Image.new("L",(w,h),0), overlay.split()[3]))
    return img


def find_italic_bold_font(size):
    """Ищем italic bold системный шрифт. macOS — Helvetica BoldOblique."""
    candidates = [
        "/System/Library/Fonts/Helvetica.ttc",
        "/System/Library/Fonts/Avenir.ttc",
        "/Library/Fonts/Arial Bold Italic.ttf",
        "/System/Library/Fonts/Supplemental/Arial Bold Italic.ttf",
    ]
    for p in candidates:
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except Exception:
                pass
    # Fallback default
    return ImageFont.load_default()


def draw_letter_y(img):
    """Рисует большую белую курсивную 'Y' в центре."""
    w, h = img.size
    d = ImageDraw.Draw(img)
    font = find_italic_bold_font(int(w * 0.72))
    text = "Y"
    bbox = d.textbbox((0, 0), text, font=font)
    tw = bbox[2] - bbox[0]
    th = bbox[3] - bbox[1]
    # Чуть выше центра
    x = (w - tw) / 2 - bbox[0]
    y = (h - th) / 2 - bbox[1] - h * 0.02
    # Тень
    shadow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.text((x + w*0.005, y + w*0.01), text, font=font, fill=(0, 0, 0, 90))
    shadow = shadow.filter(ImageFilter.GaussianBlur(8))
    img.alpha_composite(shadow)
    # Сама буква
    d.text((x, y), text, font=font, fill=WHITE)
    return img


def draw_heart_dot(img):
    """Оранжевый круг с белым сердечком в правом верхнем углу."""
    w, h = img.size
    dot_size = int(w * 0.22)
    dot_x = int(w * 0.10)
    dot_y = int(w * 0.10)

    d = ImageDraw.Draw(img)
    # Тень
    shadow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.ellipse(
        [(w - dot_x - dot_size, dot_y),
         (w - dot_x, dot_y + dot_size)],
        fill=(255, 122, 69, 130),
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(20))
    img.alpha_composite(shadow)

    # Круг (оранжевый)
    cx1, cy1 = w - dot_x - dot_size, dot_y
    cx2, cy2 = w - dot_x, dot_y + dot_size
    d.ellipse([(cx1, cy1), (cx2, cy2)], fill=ACCENT)

    # Сердечко внутри (упрощённо — 2 круга + треугольник)
    cx = (cx1 + cx2) / 2
    cy = (cy1 + cy2) / 2
    r = dot_size * 0.14
    # Два верхних кружка
    d.ellipse([(cx - r*1.5, cy - r), (cx - r*0.2, cy + r)], fill=WHITE)
    d.ellipse([(cx + r*0.2, cy - r), (cx + r*1.5, cy + r)], fill=WHITE)
    # Треугольник вниз
    d.polygon(
        [(cx - r*1.6, cy + r*0.2),
         (cx + r*1.6, cy + r*0.2),
         (cx, cy + r*2.0)],
        fill=WHITE,
    )
    return img


def main():
    print(f"Generating {SIZE}×{SIZE} icon → {OUT}")
    img = gradient_rounded_square(SIZE, RADIUS_RATIO, PRIMARY, PRIMARY_LIGHT)
    img = draw_wave(img, (255, 255, 255, 46))
    img = draw_letter_y(img)
    img = draw_heart_dot(img)
    img.save(OUT, "PNG")
    print(f"✓ Saved {OUT} ({OUT.stat().st_size // 1024} KB)")


if __name__ == "__main__":
    main()
