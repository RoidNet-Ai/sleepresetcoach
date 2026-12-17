"""Shared store-art kit for the RoidNet health apps.

Two jobs:
  1. draw a credible in-app screen at 1080x2290 (the "raw" capture),
  2. compose the approved store template around it:
     brand gradient, two soft glows, an uppercase keyword pill, an ExtraBold
     headline with one accent word, a bold subline with air under it, and the
     app's own screen bleeding off the bottom edge. No numbering, no ribbons.

Arabic is shaped by libraqm (PIL feature "raqm") with direction='rtl'.
"""
from __future__ import annotations

import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont, features

assert features.check("raqm"), "libraqm required for correct Arabic shaping"

HERE = os.path.dirname(os.path.abspath(__file__))
FONTS = os.path.join(os.path.dirname(HERE), "assets", "fonts")


def font(lang: str, size: int, weight: str = "bold") -> ImageFont.FreeTypeFont:
    """Almarai for Arabic, Noto Sans for English, at the weight asked for."""
    if lang == "ar":
        name = {"regular": "Almarai-Regular.ttf",
                "bold": "Almarai-Bold.ttf",
                "black": "Almarai-ExtraBold.ttf"}[weight]
        return ImageFont.truetype(os.path.join(FONTS, "almarai", name), size)
    # Latin headlines use the app's own display face, so the store art and the
    # screens share one identity. It is a variable font, so the weight and the
    # optical size are set by axis. Body copy stays in Noto Sans.
    if weight in ("bold", "black"):
        try:
            f = ImageFont.truetype(
                os.path.join(FONTS, "fraunces", "Fraunces.ttf"), size)
            axes = [a["name"] for a in f.get_variation_axes()]
            values = []
            for axis in axes:
                if axis == b"Weight":
                    values.append(640)
                elif axis == b"Optical Size":
                    values.append(max(9, min(144, size)))
                elif axis == b"Softness":
                    values.append(40)
                else:
                    values.append(0)
            f.set_variation_by_axes(values)
            return f
        except Exception:
            pass
    name = {"regular": "NotoSans-Regular.ttf",
            "bold": "NotoSans-Bold.ttf",
            "black": "NotoSans-Bold.ttf"}[weight]
    return ImageFont.truetype(os.path.join(FONTS, "noto", name), size)


def _kw(lang: str) -> dict:
    return {"direction": "rtl", "language": "ar"} if lang == "ar" else {}


def tw(draw: ImageDraw.ImageDraw, s: str, f, lang: str) -> int:
    box = draw.textbbox((0, 0), s, font=f, **_kw(lang))
    return box[2] - box[0]


def wrap(draw, s: str, f, lang: str, max_w: int) -> list[str]:
    words = s.split()
    lines, cur = [], ""
    for w in words:
        trial = (cur + " " + w).strip()
        if tw(draw, trial, f, lang) <= max_w or not cur:
            cur = trial
        else:
            lines.append(cur)
            cur = w
    if cur:
        lines.append(cur)
    return lines


def vertical(w: int, h: int, top, bottom) -> Image.Image:
    """Linear gradient, top to bottom."""
    col = Image.new("RGB", (1, h))
    px = col.load()
    for y in range(h):
        t = y / max(h - 1, 1)
        px[0, y] = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
    return col.resize((w, h))


def radial_glow(size: int, color, alpha: int) -> Image.Image:
    """A soft round glow, alpha falling off to nothing at the rim."""
    g = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(g)
    steps = 48
    for i in range(steps, 0, -1):
        r = size / 2 * i / steps
        a = int(alpha * (1 - i / steps) ** 1.7)
        d.ellipse([size / 2 - r, size / 2 - r, size / 2 + r, size / 2 + r], fill=a)
    layer = Image.new("RGBA", (size, size), color + (0,))
    layer.putalpha(g)
    return layer


def decorate(img: Image.Image, accent, seed: int = 0) -> Image.Image:
    """Two soft glows in opposite corners, plus a hairline accent ring."""
    w, h = img.size
    base = img.convert("RGBA")
    g1 = radial_glow(int(w * 1.1), (255, 255, 255), 46)
    g2 = radial_glow(int(w * 0.95), (0, 0, 0), 60)
    base.alpha_composite(g1, (int(w * 0.55), int(-h * 0.10)))
    base.alpha_composite(g2, (int(-w * 0.45), int(h * 0.62)))
    return base


def rounded(img: Image.Image, radius: int) -> Image.Image:
    mask = Image.new("L", img.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, img.size[0] - 1, img.size[1] - 1], radius=radius, fill=255)
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    out.paste(img, (0, 0), mask)
    return out


def phone(screen: Image.Image, width: int, bezel_ratio: float = 0.016) -> Image.Image:
    """A screenshot inside a clean dark bezel with rounded corners."""
    bez = max(8, int(width * bezel_ratio))
    inner_w = width - 2 * bez
    inner_h = int(inner_w * screen.height / screen.width)
    shot = screen.convert("RGB").resize((inner_w, inner_h), Image.LANCZOS)
    h = inner_h + 2 * bez
    frame = Image.new("RGBA", (width, h), (14, 14, 18, 255))
    r = int(width * 0.055)
    frame.paste(rounded(shot, r), (bez, bez), rounded(shot, r))
    frame = rounded(frame, int(width * 0.075))
    d = ImageDraw.Draw(frame)
    d.rounded_rectangle([1, 1, width - 2, h - 2], radius=int(width * 0.075),
                        outline=(255, 255, 255, 46), width=2)
    return frame


def paste_shadow(base: Image.Image, img: Image.Image, x: int, y: int,
                 blur: int = 40, alpha: int = 150, dy: int = 24) -> None:
    sh = Image.new("RGBA", img.size, (0, 0, 0, 0))
    sh.paste((0, 0, 0, alpha), (0, 0), img.split()[3])
    sh = sh.filter(ImageFilter.GaussianBlur(blur))
    base.paste(sh, (x, y + dy), sh)
    base.paste(img, (x, y), img)


# --------------------------------------------------------------- the template
def compose(screen: Image.Image, W: int, H: int, palette, pill: str,
            lines: list[list[tuple[str, bool]]], sub: str, lang: str,
            bleed: float = 0.80) -> Image.Image:
    """One store frame: pill, headline with accent words, subline, screen.

    `lines` is a list of lines, each a list of (text, is_accent) runs.
    The screen is pasted so its bottom edge runs off the canvas.
    """
    top, bottom, pill_col, accent, text_col = palette
    u = W / 1320.0
    img = decorate(vertical(W, H, top, bottom), accent, hash(pill) % 7)
    d = ImageDraw.Draw(img)

    # keyword pill, uppercase, centred at the top
    # The keyword pill is the family mark: ExtraBold, roughly 44 at 1080 wide,
    # with air under it before the headline.
    pf = font(lang, int(54 * u), "black")
    label = pill.upper() if lang == "en" else pill
    pw = tw(d, label, pf, lang) + int(76 * u)
    ph = int(88 * u)
    px, py = (W - pw) / 2, 96 * u
    d.rounded_rectangle([px, py, px + pw, py + ph], radius=ph / 2,
                        fill=pill_col + (255,))
    # the pill carries its label in the app's own ground, not a typed ink
    d.text((px + pw / 2, py + ph / 2), label, font=pf,
           fill=top + (255,), anchor="mm", **_kw(lang))

    # headline: ExtraBold, one accent word per frame
    size = int(112 * u)
    while size > int(56 * u):
        hf = font(lang, size, "black")
        widest = max(
            sum(tw(d, t, hf, lang) for t, _ in line) +
            int(22 * u) * max(0, len(line) - 1) for line in lines)
        if widest <= W * 0.88:
            break
        size -= int(4 * u)
    hf = font(lang, size, "black")
    y = py + ph + int(46 * u)
    for line in lines:
        total = sum(tw(d, t, hf, lang) for t, _ in line) + \
            int(22 * u) * max(0, len(line) - 1)
        x = (W - total) / 2
        for text, is_accent in line:
            col = accent if is_accent else text_col
            # a hair of stroke gives the ExtraBold look on the Latin face
            d.text((x, y), text, font=hf, fill=col + (255,),
                   stroke_width=1 if lang == "en" else 0,
                   stroke_fill=col + (255,), **_kw(lang))
            x += tw(d, text, hf, lang) + int(22 * u)
        y += int(size * 1.16)

    # subline, bold, with air under the headline
    y += int(18 * u)
    sf = font(lang, int(40 * u), "bold")
    for line in wrap(d, sub, sf, lang, int(W * 0.86)):
        d.text((W / 2, y), line, font=sf, fill=text_col + (235,),
               anchor="ma", **_kw(lang))
        y += int(54 * u)

    # The app's own screen, bleeding off the bottom edge.
    #
    # The phone is sized from the space left, not from a fixed width: the
    # screen has to reach the bottom of the frame and run past it. Sizing by
    # width alone left the phone floating above the edge on the tall canvases,
    # and cut the last card off the screen on the short ones.
    y += int(46 * u)
    needed_h = int(H * 1.03) - int(y)
    aspect = screen.height / screen.width
    pw_phone = int(needed_h / (aspect + 0.034))
    ph_phone = phone(screen, pw_phone)
    max_w = int(W * 0.94)
    if ph_phone.width > max_w:
        # A short screen would otherwise blow the phone past the canvas edges.
        scale = max_w / ph_phone.width
        ph_phone = ph_phone.resize((max_w, int(ph_phone.height * scale)),
                                   Image.LANCZOS)
    if ph_phone.height < needed_h:
        scale = needed_h / ph_phone.height
        new_w = int(ph_phone.width * scale)
        if new_w <= max_w:
            ph_phone = ph_phone.resize((new_w, needed_h), Image.LANCZOS)
    paste_shadow(img, ph_phone, int((W - ph_phone.width) / 2), int(y),
                 blur=int(40 * u), dy=int(26 * u))
    return img.convert("RGB")


def header_img(W: int, H: int, palette, lang: str, title_lines: list[str],
               sub: str, chips: list[str], screens: list[Image.Image]) -> Image.Image:
    top, bottom, pill_col, accent, text_col = palette
    img = decorate(vertical(W, H, top, bottom), accent, 0)
    d = ImageDraw.Draw(img)
    rtl = lang == "ar"
    tx = W - 250 if rtl else 250
    anchor = "rm" if rtl else "lm"
    size = 250
    while size > 90:
        f = font(lang, size, "black")
        if max(tw(d, t, f, lang) for t in title_lines) <= 1800:
            break
        size -= 6
    f = font(lang, size, "black")
    y = 300
    for line in title_lines:
        d.text((tx, y), line, font=f, fill=text_col + (255,), anchor=anchor,
               **_kw(lang))
        y += int(size * 1.18)
    sf = font(lang, 70, "regular")
    d.text((tx, y + 80), sub, font=sf, fill=text_col + (230,), anchor=anchor,
           **_kw(lang))
    # chips
    cy = y + 200
    cf = font(lang, 46, "bold")
    cx = tx
    for chip in (chips if not rtl else chips):
        cwid = tw(d, chip, cf, lang) + 56
        x0 = cx - cwid if rtl else cx
        d.rounded_rectangle([x0, cy, x0 + cwid, cy + 86], radius=43,
                            fill=(255, 255, 255, 240))
        d.text((x0 + cwid / 2, cy + 43), chip, font=cf, fill=top + (255,),
               anchor="mm", **_kw(lang))
        cx = cx - cwid - 22 if rtl else cx + cwid + 22
    # two phones on the other side
    p1 = phone(screens[1], 600).rotate(3, expand=True, resample=Image.BICUBIC)
    p2 = phone(screens[2], 600).rotate(-3, expand=True, resample=Image.BICUBIC)
    # Both phones sit fully inside the canvas: a phone cut by the edge clips
    # the words on it, which reads as a broken header rather than a crop.
    margin = 110
    overlap = -90  # a gap: overlapping phones clipped the back one's words
    if rtl:
        paste_shadow(img, p2, margin, 240, blur=34, dy=18)
        paste_shadow(img, p1, margin + p2.width - overlap, 170, blur=34, dy=18)
    else:
        x2 = W - margin - p2.width
        paste_shadow(img, p2, x2, 240, blur=34, dy=18)
        paste_shadow(img, p1, x2 - p1.width + overlap, 170, blur=34, dy=18)
    return img.convert("RGB")


def search_img(W: int, H: int, palette, lang: str, title: str, sub: str,
               brand: str, screens: list[Image.Image]) -> Image.Image:
    top, bottom, pill_col, accent, text_col = palette
    img = decorate(vertical(W, H, top, bottom), accent, 1)
    d = ImageDraw.Draw(img)
    bf = font(lang, 62, "black")
    d.text((W / 2, 165), brand, font=bf, fill=accent + (255,), anchor="mm",
           **_kw(lang))
    size = 210
    while size > 100:
        f = font(lang, size, "black")
        if tw(d, title, f, lang) <= W * 0.9:
            break
        size -= 6
    f = font(lang, size, "black")
    d.text((W / 2, 400), title, font=f, fill=text_col + (255,), anchor="mm",
           **_kw(lang))
    sf = font(lang, 74, "regular")
    d.text((W / 2, 585), sub, font=sf, fill=text_col + (230,), anchor="mm",
           **_kw(lang))
    pw = 1020
    gap = 90
    total = pw * 3 + gap * 2
    x = (W - total) // 2
    for i, shot in enumerate(screens[:3]):
        ph = phone(shot, pw)
        y = 760 if i == 1 else 850
        paste_shadow(img, ph, x, y, blur=42, dy=24)
        x += pw + gap
    return img.convert("RGB")


def feature_img(W: int, H: int, palette, lang: str, title_lines: list[str],
                sub: str, screen: Image.Image) -> Image.Image:
    top, bottom, pill_col, accent, text_col = palette
    img = decorate(vertical(W, H, top, bottom), accent, 2)
    d = ImageDraw.Draw(img)
    rtl = lang == "ar"
    tx = W - 54 if rtl else 54
    anchor = "rm" if rtl else "lm"
    size = 76
    while size > 40:
        f = font(lang, size, "black")
        if max(tw(d, t, f, lang) for t in title_lines) <= 600:
            break
        size -= 4
    f = font(lang, size, "black")
    y = 130
    for line in title_lines:
        d.text((tx, y), line, font=f, fill=text_col + (255,), anchor=anchor,
               **_kw(lang))
        y += int(size * 1.2)
    sf = font(lang, 34, "regular")
    for line in wrap(d, sub, sf, lang, 600):
        d.text((tx, y + 30), line, font=sf, fill=accent + (255,), anchor=anchor,
               **_kw(lang))
        y += 44
    ph = phone(screen, 262).rotate(-4 if rtl else 4, expand=True,
                                 resample=Image.BICUBIC)
    paste_shadow(img, ph, 44 if rtl else W - 330, 34, blur=16, dy=10)
    return img.convert("RGB")


def trim_bottom(img: Image.Image, pad: int = 40) -> Image.Image:
    """Drop the empty ground below the last drawn element.

    Store frames paste the screen so it runs off the canvas, so a screen whose
    content stops halfway leaves a dead band at the bottom of the frame. The
    trim keeps the last element at the cut edge instead.
    """
    px = img.convert("RGB").load()
    w, h = img.size
    bg = px[4, h - 4]
    last = h - 1
    while last > 0:
        same = True
        for x in range(0, w, 13):
            if px[x, last] != bg:
                same = False
                break
        if not same:
            break
        last -= 1
    return img.crop((0, 0, w, min(h, last + pad)))


def icon_img(size: int, palette, glyph_drawer) -> Image.Image:
    """App icon: rounded-square brand gradient with a simple drawn glyph."""
    top, bottom, _pill, accent, _ = palette
    base = vertical(size, size, top, bottom).convert("RGBA")
    glow = radial_glow(int(size * 1.2), (255, 255, 255), 40)
    base.alpha_composite(glow, (int(-size * 0.1), int(-size * 0.2)))
    d = ImageDraw.Draw(base)
    glyph_drawer(d, size, accent)
    return rounded(base, int(size * 0.225))
