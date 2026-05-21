from __future__ import annotations

import math
import shutil
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parents[1]
PLAY_DIR = ROOT / "store_assets" / "play"
SCREEN_DIR = PLAY_DIR / "phone_screenshots"
MARKETING_DIR = ROOT / "store_assets" / "marketing"
META_IMAGES = ROOT / "android" / "fastlane" / "metadata" / "android" / "en-US" / "images"
META_SCREEN_DIR = META_IMAGES / "phoneScreenshots"

PURPLE = "#6609B8"
PURPLE_2 = "#6F42C1"
LAVENDER = "#E9D9F8"
LAVENDER_2 = "#F7F1FC"
ORANGE = "#FF8A3D"
GREEN = "#15803D"
DARK = "#1A1A1A"
INK = "#2D1E35"
MUTED = "#725E7E"
WHITE = "#FFFFFF"
LINE = "#E7DDEC"
GOLD = "#FFB84D"
BLUE = "#2563EB"


def font(size: int, weight: str = "regular") -> ImageFont.FreeTypeFont:
    candidates = {
        "regular": [
            "C:/Windows/Fonts/segoeui.ttf",
            "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        ],
        "semibold": [
            "C:/Windows/Fonts/seguisb.ttf",
            "C:/Windows/Fonts/segoeuib.ttf",
            "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
        ],
        "bold": [
            "C:/Windows/Fonts/segoeuib.ttf",
            "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
        ],
    }
    for path in candidates[weight]:
        if Path(path).exists():
            return ImageFont.truetype(path, size=size)
    return ImageFont.load_default()


def rgb(hex_color: str) -> tuple[int, int, int]:
    value = hex_color.lstrip("#")
    return tuple(int(value[i : i + 2], 16) for i in (0, 2, 4))


def blend(a: str, b: str, t: float) -> tuple[int, int, int]:
    ar, ag, ab = rgb(a)
    br, bg, bb = rgb(b)
    return (
        int(ar + (br - ar) * t),
        int(ag + (bg - ag) * t),
        int(ab + (bb - ab) * t),
    )


def canvas(width: int, height: int, scale: int = 2) -> tuple[Image.Image, ImageDraw.ImageDraw, int]:
    img = Image.new("RGB", (width * scale, height * scale), rgb(LAVENDER_2))
    return img, ImageDraw.Draw(img), scale


def save(img: Image.Image, path: Path, width: int, height: int, scale: int) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    if scale != 1:
        img = img.resize((width, height), Image.Resampling.LANCZOS)
    if img.mode != "RGB":
        img = img.convert("RGB")
    img.save(path, "PNG", optimize=True)


def xy(box: tuple[int, int, int, int], scale: int) -> tuple[int, int, int, int]:
    return tuple(v * scale for v in box)


def point(x: int, y: int, scale: int) -> tuple[int, int]:
    return x * scale, y * scale


def draw_text(
    draw: ImageDraw.ImageDraw,
    xy_pos: tuple[int, int],
    text: str,
    size: int,
    fill: str = DARK,
    weight: str = "regular",
    scale: int = 1,
    anchor: str | None = None,
) -> None:
    draw.text(point(*xy_pos, scale), text, font=font(size * scale, weight), fill=rgb(fill), anchor=anchor)


def text_size(text: str, size: int, weight: str = "regular", scale: int = 1) -> tuple[int, int]:
    f = font(size * scale, weight)
    box = ImageDraw.Draw(Image.new("RGB", (1, 1))).textbbox((0, 0), text, font=f)
    return int((box[2] - box[0]) / scale), int((box[3] - box[1]) / scale)


def shadow(draw: ImageDraw.ImageDraw, box: tuple[int, int, int, int], radius: int, scale: int, level: int = 1) -> None:
    x1, y1, x2, y2 = box
    layers = [(14, 18, 5), (8, 10, 10)] if level == 1 else [(24, 32, 9), (10, 14, 16)]
    for alpha, spread, offset in layers:
        fill = (76, 38, 105)
        draw.rounded_rectangle(
            xy((x1 - spread, y1 + offset, x2 + spread, y2 + offset + spread), scale),
            radius=(radius + spread) * scale,
            fill=tuple(int(c * alpha / 255 + 255 * (1 - alpha / 255)) for c in fill),
        )


def card(
    draw: ImageDraw.ImageDraw,
    box: tuple[int, int, int, int],
    scale: int,
    fill: str = WHITE,
    outline: str | None = LINE,
    radius: int = 24,
    with_shadow: bool = True,
) -> None:
    if with_shadow:
        shadow(draw, box, radius, scale)
    draw.rounded_rectangle(xy(box, scale), radius=radius * scale, fill=rgb(fill), outline=rgb(outline) if outline else None, width=1 * scale)


def pill(draw: ImageDraw.ImageDraw, box: tuple[int, int, int, int], label: str, scale: int, fill: str, text_fill: str = DARK, size: int = 24) -> None:
    draw.rounded_rectangle(xy(box, scale), radius=((box[3] - box[1]) // 2) * scale, fill=rgb(fill))
    draw_text(draw, ((box[0] + box[2]) // 2, (box[1] + box[3]) // 2 - 3), label, size, text_fill, "semibold", scale, anchor="mm")


def draw_logo(draw: ImageDraw.ImageDraw, x: int, y: int, size: int, scale: int, label: bool = False) -> None:
    draw.rounded_rectangle(xy((x, y, x + size, y + size), scale), radius=int(size * 0.22) * scale, fill=rgb(PURPLE))
    draw.ellipse(xy((x + int(size * 0.62), y + int(size * 0.08), x + int(size * 0.9), y + int(size * 0.36)), scale), fill=blend(PURPLE, WHITE, 0.45))
    pad = int(size * 0.23)
    draw.rounded_rectangle(xy((x + pad, y + pad, x + size - pad, y + size - pad), scale), radius=int(size * 0.08) * scale, fill=rgb(WHITE))
    cx, cy = x + size // 2, y + int(size * 0.48)
    star_points = []
    for i in range(10):
        angle = -math.pi / 2 + i * math.pi / 5
        r = size * (0.155 if i % 2 == 0 else 0.065)
        star_points.append((int((cx + math.cos(angle) * r) * scale), int((cy + math.sin(angle) * r) * scale)))
    draw.polygon(star_points, fill=rgb(ORANGE))
    draw.line(
        [point(x + int(size * 0.41), y + int(size * 0.68), scale), point(x + int(size * 0.49), y + int(size * 0.76), scale), point(x + int(size * 0.66), y + int(size * 0.58), scale)],
        fill=rgb(GREEN),
        width=max(3, int(size * 0.055)) * scale,
        joint="curve",
    )
    if label:
        draw_text(draw, (x + size + 22, y + size // 2 - 2), "PayByChance", 30, DARK, "bold", scale, anchor="lm")


def draw_icon(draw: ImageDraw.ImageDraw, kind: str, cx: int, cy: int, size: int, scale: int, color: str = PURPLE) -> None:
    stroke = max(3, size // 12) * scale
    c = rgb(color)
    if kind == "wallet":
        draw.rounded_rectangle(xy((cx - size // 2, cy - size // 3, cx + size // 2, cy + size // 3), scale), radius=size // 8 * scale, outline=c, width=stroke)
        draw.ellipse(xy((cx + size // 8, cy - size // 10, cx + size // 3, cy + size // 10), scale), fill=c)
    elif kind == "bell":
        draw.arc(xy((cx - size // 3, cy - size // 3, cx + size // 3, cy + size // 3), scale), 180, 360, fill=c, width=stroke)
        draw.line([point(cx - size // 3, cy, scale), point(cx - size // 3, cy + size // 4, scale), point(cx + size // 3, cy + size // 4, scale), point(cx + size // 3, cy, scale)], fill=c, width=stroke)
        draw.ellipse(xy((cx - size // 12, cy + size // 3, cx + size // 12, cy + size // 2), scale), fill=c)
    elif kind == "ticket":
        draw.rounded_rectangle(xy((cx - size // 2, cy - size // 3, cx + size // 2, cy + size // 3), scale), radius=size // 10 * scale, outline=c, width=stroke)
        draw.line([point(cx, cy - size // 3, scale), point(cx, cy + size // 3, scale)], fill=c, width=stroke)
    elif kind == "store":
        draw.line([point(cx - size // 2, cy - size // 6, scale), point(cx, cy - size // 2, scale), point(cx + size // 2, cy - size // 6, scale)], fill=c, width=stroke)
        draw.rounded_rectangle(xy((cx - size // 3, cy - size // 8, cx + size // 3, cy + size // 2), scale), radius=size // 10 * scale, outline=c, width=stroke)
    elif kind == "shield":
        pts = [
            point(cx, cy - size // 2, scale),
            point(cx + size // 2, cy - size // 4, scale),
            point(cx + size // 3, cy + size // 3, scale),
            point(cx, cy + size // 2, scale),
            point(cx - size // 3, cy + size // 3, scale),
            point(cx - size // 2, cy - size // 4, scale),
        ]
        draw.line(pts + [pts[0]], fill=c, width=stroke, joint="curve")
        draw.line([point(cx - size // 5, cy, scale), point(cx - size // 16, cy + size // 6, scale), point(cx + size // 4, cy - size // 5, scale)], fill=rgb(GREEN), width=stroke, joint="curve")


def draw_wheel(draw: ImageDraw.ImageDraw, cx: int, cy: int, radius: int, scale: int, stop: str = "27") -> None:
    colors = [PURPLE, ORANGE, GREEN, GOLD, PURPLE_2, BLUE]
    start = -90
    for i, color in enumerate(colors):
        draw.pieslice(xy((cx - radius, cy - radius, cx + radius, cy + radius), scale), start + i * 60, start + (i + 1) * 60, fill=rgb(color))
    draw.ellipse(xy((cx - radius, cy - radius, cx + radius, cy + radius), scale), outline=rgb(WHITE), width=8 * scale)
    draw.ellipse(xy((cx - radius // 3, cy - radius // 3, cx + radius // 3, cy + radius // 3), scale), fill=rgb(WHITE))
    draw_text(draw, (cx, cy - 5), stop, max(26, radius // 3), PURPLE, "bold", scale, anchor="mm")
    pointer = [
        point(cx + radius + 6, cy, scale),
        point(cx + radius + 48, cy - 24, scale),
        point(cx + radius + 48, cy + 24, scale),
    ]
    draw.polygon(pointer, fill=rgb(DARK))


def draw_progress(draw: ImageDraw.ImageDraw, box: tuple[int, int, int, int], value: float, scale: int, fill: str = ORANGE) -> None:
    draw.rounded_rectangle(xy(box, scale), radius=((box[3] - box[1]) // 2) * scale, fill=rgb("#EFE6F4"))
    w = int((box[2] - box[0]) * value)
    draw.rounded_rectangle(xy((box[0], box[1], box[0] + w, box[3]), scale), radius=((box[3] - box[1]) // 2) * scale, fill=rgb(fill))


def app_header(draw: ImageDraw.ImageDraw, title: str, subtitle: str, scale: int) -> None:
    draw_logo(draw, 56, 54, 58, scale)
    draw_text(draw, (132, 61), title, 38, DARK, "bold", scale)
    draw_text(draw, (132, 105), subtitle, 23, MUTED, "regular", scale)


def screen_base(title: str, subtitle: str) -> tuple[Image.Image, ImageDraw.ImageDraw, int]:
    width, height, scale = 1080, 1920, 2
    img, draw, scale = canvas(width, height, scale)
    for y in range(height * scale):
        t = y / (height * scale)
        draw.line([(0, y), (width * scale, y)], fill=blend(LAVENDER_2, WHITE, t))
    draw.ellipse(xy((-260, -220, 420, 460), scale), fill=blend(LAVENDER, WHITE, 0.35))
    draw.ellipse(xy((760, 1140, 1290, 1710), scale), fill=blend(LAVENDER, WHITE, 0.5))
    app_header(draw, title, subtitle, scale)
    return img, draw, scale


def screenshot_start() -> Image.Image:
    img, draw, s = screen_base("Start", "Three easy steps")
    card(draw, (56, 180, 1024, 600), s, PURPLE, outline=None, radius=34, with_shadow=True)
    draw_text(draw, (106, 250), "Join with your phone", 48, WHITE, "bold", s)
    draw_text(draw, (106, 318), "Then add money and pick tickets.", 30, LAVENDER, "regular", s)
    pill(draw, (106, 430, 320, 500), "18+ only", s, WHITE, PURPLE, 25)
    pill(draw, (344, 430, 610, 500), "No sure win", s, "#F4EAFE", PURPLE, 25)
    pill(draw, (634, 430, 900, 500), "Receipts kept", s, ORANGE, WHITE, 25)

    steps = [("1", "Sign up", "Use your phone number"), ("2", "Add money", "See your receipt"), ("3", "Buy ticket", "Follow the draw")]
    y = 690
    for index, (n, title, body) in enumerate(steps):
        card(draw, (76, y, 1004, y + 210), s, WHITE, radius=28)
        draw.ellipse(xy((116, y + 58, 216, y + 158), s), fill=rgb([PURPLE, ORANGE, GREEN][index]))
        draw_text(draw, (166, y + 108), n, 42, WHITE, "bold", s, anchor="mm")
        draw_text(draw, (252, y + 62), title, 38, DARK, "bold", s)
        draw_text(draw, (252, y + 116), body, 28, MUTED, "regular", s)
        y += 244

    card(draw, (76, 1544, 1004, 1750), s, "#FFF8F2", "#F6D8C4", radius=30)
    draw_icon(draw, "shield", 160, 1646, 74, s, GREEN)
    draw_text(draw, (226, 1594), "Clear rules first", 35, DARK, "bold", s)
    draw_text(draw, (226, 1646), "You see cost, tickets, draw time, and claim steps before paying.", 25, MUTED, "regular", s)
    return img


def screenshot_wallet() -> Image.Image:
    img, draw, s = screen_base("Add money", "Your balance is always shown")
    card(draw, (56, 180, 1024, 462), s, PURPLE, outline=None, radius=34)
    draw_text(draw, (104, 244), "Wallet balance", 30, LAVENDER, "semibold", s)
    draw_text(draw, (104, 305), "NGN 12,500", 70, WHITE, "bold", s)
    draw_icon(draw, "wallet", 895, 322, 110, s, WHITE)

    draw_text(draw, (76, 548), "Choose amount", 38, DARK, "bold", s)
    amounts = ["NGN 1,000", "NGN 2,000", "NGN 5,000", "NGN 10,000"]
    boxes = [(76, 620, 504, 750), (576, 620, 1004, 750), (76, 790, 504, 920), (576, 790, 1004, 920)]
    for i, amount in enumerate(amounts):
        card(draw, boxes[i], s, WHITE, radius=26)
        draw_text(draw, ((boxes[i][0] + boxes[i][2]) // 2, boxes[i][1] + 66), amount, 34, PURPLE if i == 2 else DARK, "bold", s, anchor="mm")
    pill(draw, (76, 986, 1004, 1070), "Add money", s, ORANGE, WHITE, 30)

    card(draw, (76, 1150, 1004, 1610), s, WHITE, radius=30)
    draw_text(draw, (122, 1208), "Receipt", 38, DARK, "bold", s)
    rows = [("Status", "Paid"), ("Reference", "PBC-8429"), ("Time", "Today, 10:42 AM")]
    y = 1290
    for label, value in rows:
        draw_text(draw, (122, y), label, 28, MUTED, "regular", s)
        draw_text(draw, (900, y), value, 30, GREEN if value == "Paid" else DARK, "bold", s, anchor="ra")
        y += 82
    draw_progress(draw, (122, 1530, 900, 1550), 1.0, s, GREEN)
    return img


def screenshot_explore() -> Image.Image:
    img, draw, s = screen_base("Explore", "Pick what matters first")
    filters = [("Near me", PURPLE), ("NGN 250", ORANGE), ("Ending soon", "#EDE4F8")]
    x = 56
    for label, color in filters:
        w = text_size(label, 26, "semibold")[0] + 64
        pill(draw, (x, 184, x + w, 250), label, s, color, WHITE if color != "#EDE4F8" else PURPLE, 25)
        x += w + 18

    card(draw, (56, 300, 1024, 780), s, WHITE, radius=34)
    draw_text(draw, (106, 360), "Jara Market reward", 42, DARK, "bold", s)
    draw_text(draw, (106, 416), "12 Allen Avenue, Ikeja", 27, MUTED, "regular", s)
    draw_text(draw, (106, 500), "Win shopping worth", 28, MUTED, "regular", s)
    draw_text(draw, (106, 554), "NGN 50,000", 56, PURPLE, "bold", s)
    draw_progress(draw, (106, 666, 740, 694), 0.72, s, ORANGE)
    draw_text(draw, (106, 722), "720 of 1,000 tickets", 25, MUTED, "regular", s)
    draw_icon(draw, "store", 884, 542, 150, s, PURPLE)

    card(draw, (56, 858, 1024, 1318), s, "#FFF8F2", "#F1D9C8", radius=34)
    draw_text(draw, (106, 920), "Buy tickets", 42, DARK, "bold", s)
    draw_text(draw, (106, 984), "Ticket price", 26, MUTED, "regular", s)
    draw_text(draw, (868, 984), "NGN 250", 34, DARK, "bold", s, anchor="ra")
    draw_text(draw, (106, 1080), "Tickets", 26, MUTED, "regular", s)
    pill(draw, (632, 1034, 738, 1100), "-", s, WHITE, PURPLE, 34)
    draw_text(draw, (790, 1066), "4", 42, DARK, "bold", s, anchor="mm")
    pill(draw, (844, 1034, 950, 1100), "+", s, PURPLE, WHITE, 34)
    draw_text(draw, (106, 1162), "Total", 28, MUTED, "regular", s)
    draw_text(draw, (868, 1162), "NGN 1,000", 40, PURPLE, "bold", s, anchor="ra")
    pill(draw, (106, 1238, 950, 1308), "Pay from wallet", s, ORANGE, WHITE, 28)

    card(draw, (76, 1420, 1004, 1682), s, WHITE, radius=30)
    draw_icon(draw, "ticket", 160, 1518, 86, s, GREEN)
    draw_text(draw, (228, 1470), "You will see", 34, DARK, "bold", s)
    draw_text(draw, (228, 1522), "Ticket numbers, payment status, draw time, and receipt.", 26, MUTED, "regular", s)
    return img


def screenshot_draw() -> Image.Image:
    img, draw, s = screen_base("Live draw", "Watch the wheel stop")
    card(draw, (56, 190, 1024, 1010), s, WHITE, radius=36)
    draw_wheel(draw, 520, 575, 250, s, "27")
    draw_text(draw, (110, 910), "Lucky number: 27", 42, DARK, "bold", s)
    pill(draw, (690, 880, 948, 950), "Matched", s, GREEN, WHITE, 28)

    metrics = [("Speed", "Fast"), ("Turns", "8 to 10"), ("Stop", "27")]
    y = 1110
    for label, value in metrics:
        card(draw, (76, y, 1004, y + 130), s, WHITE, radius=26)
        draw_text(draw, (128, y + 48), label, 28, MUTED, "regular", s)
        draw_text(draw, (920, y + 64), value, 34, PURPLE, "bold", s, anchor="ra")
        y += 158

    card(draw, (76, 1634, 1004, 1782), s, "#F2FFF6", "#CBECD4", radius=30)
    draw_text(draw, (128, 1688), "See it yourself", 34, DARK, "bold", s)
    draw_text(draw, (128, 1734), "The draw result is visual, simple, and easy to replay.", 25, MUTED, "regular", s)
    return img


def screenshot_win() -> Image.Image:
    img, draw, s = screen_base("Use your win", "Claim steps are clear")
    for x, y, c in [(130, 210, ORANGE), (890, 270, GREEN), (760, 440, GOLD), (230, 520, PURPLE)]:
        draw.ellipse(xy((x, y, x + 18, y + 18), s), fill=rgb(c))
    card(draw, (56, 210, 1024, 760), s, PURPLE, outline=None, radius=36)
    draw_text(draw, (112, 292), "You won", 40, LAVENDER, "semibold", s)
    draw_text(draw, (112, 372), "NGN 50,000", 74, WHITE, "bold", s)
    draw_text(draw, (112, 454), "Jara Market shopping reward", 30, LAVENDER, "regular", s)
    draw_logo(draw, 796, 316, 140, s)
    pill(draw, (112, 610, 450, 684), "Claim pass ready", s, GREEN, WHITE, 27)

    card(draw, (76, 850, 1004, 1260), s, WHITE, radius=30)
    draw_text(draw, (126, 910), "Merchant address", 36, DARK, "bold", s)
    draw_text(draw, (126, 972), "12 Allen Avenue, Ikeja", 31, PURPLE, "bold", s)
    draw_text(draw, (126, 1034), "Open 9 AM to 7 PM", 26, MUTED, "regular", s)
    draw_text(draw, (126, 1130), "Show code", 28, MUTED, "regular", s)
    draw_text(draw, (920, 1130), "PBC-27-9Q", 34, DARK, "bold", s, anchor="ra")

    steps = [("1", "Show pass"), ("2", "Merchant checks"), ("3", "Reward marked used")]
    x = 76
    for n, label in steps:
        card(draw, (x, 1370, x + 288, 1608), s, WHITE, radius=26)
        draw.ellipse(xy((x + 94, 1416, x + 194, 1516), s), fill=rgb(ORANGE if n == "1" else PURPLE if n == "2" else GREEN))
        draw_text(draw, (x + 144, 1466), n, 38, WHITE, "bold", s, anchor="mm")
        draw_text(draw, (x + 144, 1562), label, 24, DARK, "semibold", s, anchor="mm")
        x += 322
    return img


def screenshot_support() -> Image.Image:
    img, draw, s = screen_base("Tickets & wallet", "Every action leaves a trail")
    card(draw, (56, 184, 1024, 548), s, WHITE, radius=34)
    draw_text(draw, (106, 252), "Active ticket", 40, DARK, "bold", s)
    draw_text(draw, (106, 314), "Ticket 27 of 1,000", 31, PURPLE, "bold", s)
    draw_progress(draw, (106, 410, 854, 438), 0.72, s, ORANGE)
    draw_text(draw, (106, 476), "Paid • In draw • Receipt saved", 27, GREEN, "semibold", s)

    card(draw, (56, 640, 1024, 1160), s, WHITE, radius=34)
    draw_text(draw, (106, 710), "Wallet trail", 40, DARK, "bold", s)
    rows = [("+ NGN 5,000", "Top up paid"), ("- NGN 1,000", "4 tickets"), ("+ NGN 50,000", "Win reward")]
    y = 808
    for amount, label in rows:
        draw_text(draw, (106, y), amount, 34, GREEN if amount.startswith("+") else ORANGE, "bold", s)
        draw_text(draw, (900, y), label, 27, MUTED, "regular", s, anchor="ra")
        y += 96

    card(draw, (76, 1280, 1004, 1640), s, "#FFF8F2", "#F1D9C8", radius=30)
    draw_icon(draw, "bell", 160, 1402, 86, s, ORANGE)
    draw_text(draw, (228, 1340), "Need help?", 36, DARK, "bold", s)
    draw_text(draw, (228, 1396), "Send the receipt reference. Support can see the same trail.", 26, MUTED, "regular", s)
    pill(draw, (228, 1504, 662, 1582), "Contact support", s, PURPLE, WHITE, 27)
    return img


def feature_graphic() -> Image.Image:
    width, height, s = 1024, 500, 2
    img, draw, s = canvas(width, height, s)
    for x in range(width * s):
        t = x / (width * s)
        draw.line([(x, 0), (x, height * s)], fill=blend(PURPLE, "#8A33D6", t))
    draw.ellipse(xy((-160, -180, 340, 320), s), fill=blend(PURPLE, LAVENDER, 0.35))
    draw.ellipse(xy((790, 240, 1160, 620), s), fill=blend(PURPLE, ORANGE, 0.25))
    draw_logo(draw, 84, 76, 78, s, label=True)
    draw_text(draw, (84, 208), "Simple tickets.", 54, WHITE, "bold", s)
    draw_text(draw, (84, 272), "Clear proof.", 54, WHITE, "bold", s)
    draw_text(draw, (86, 356), "Pay, follow the draw, claim with confidence.", 26, LAVENDER, "regular", s)
    pill(draw, (86, 408, 292, 460), "18+ only", s, WHITE, PURPLE, 20)
    pill(draw, (312, 408, 548, 460), "No sure win", s, ORANGE, WHITE, 20)

    card(draw, (612, 62, 930, 438), s, WHITE, radius=34)
    draw_text(draw, (652, 112), "Live draw", 27, DARK, "bold", s)
    draw_wheel(draw, 770, 250, 98, s, "27")
    draw_text(draw, (652, 364), "Speed: Fast", 20, MUTED, "regular", s)
    draw_text(draw, (652, 398), "Turns: 8-10", 20, MUTED, "regular", s)
    return img


def icon_512() -> Image.Image:
    width, height, s = 512, 512, 3
    img = Image.new("RGBA", (width * s, height * s), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw_logo(draw, 0, 0, width, s)
    return img.resize((width, height), Image.Resampling.LANCZOS)


def social_square() -> Image.Image:
    width, height, s = 1080, 1080, 2
    img, draw, s = canvas(width, height, s)
    for y in range(height * s):
        draw.line([(0, y), (width * s, y)], fill=blend(WHITE, LAVENDER, y / (height * s)))
    draw_logo(draw, 80, 80, 88, s, label=True)
    draw_text(draw, (80, 250), "Follow every ticket", 70, DARK, "bold", s)
    draw_text(draw, (80, 342), "from payment to draw to claim.", 38, MUTED, "regular", s)
    card(draw, (120, 470, 960, 920), s, WHITE, radius=42)
    draw_wheel(draw, 330, 695, 145, s, "27")
    draw_text(draw, (540, 600), "Draw result", 42, DARK, "bold", s)
    draw_text(draw, (540, 668), "Speed and turns shown", 30, MUTED, "regular", s)
    pill(draw, (540, 750, 840, 826), "Claim ready", s, GREEN, WHITE, 28)
    return img


def launch_banner() -> Image.Image:
    width, height, s = 1600, 900, 2
    img, draw, s = canvas(width, height, s)
    for x in range(width * s):
        draw.line([(x, 0), (x, height * s)], fill=blend("#FDF8FF", LAVENDER, x / (width * s)))
    draw_logo(draw, 104, 92, 92, s, label=True)
    draw_text(draw, (104, 264), "Buy tickets with", 80, DARK, "bold", s)
    draw_text(draw, (104, 360), "clear proof.", 80, PURPLE, "bold", s)
    draw_text(draw, (108, 476), "A calmer way to follow payments, draws, wins, and claim steps.", 38, MUTED, "regular", s)
    pill(draw, (108, 620, 360, 704), "Wallet", s, PURPLE, WHITE, 30)
    pill(draw, (390, 620, 642, 704), "Tickets", s, ORANGE, WHITE, 30)
    pill(draw, (672, 620, 924, 704), "Claims", s, GREEN, WHITE, 30)
    card(draw, (1050, 120, 1454, 780), s, WHITE, radius=48)
    draw_text(draw, (1110, 190), "PayByChance", 42, DARK, "bold", s)
    draw_wheel(draw, 1252, 430, 155, s, "27")
    draw_progress(draw, (1110, 650, 1388, 680), 0.72, s, ORANGE)
    draw_text(draw, (1110, 720), "720 of 1,000 tickets", 28, MUTED, "regular", s)
    return img


def copy_to_metadata() -> None:
    META_IMAGES.mkdir(parents=True, exist_ok=True)
    META_SCREEN_DIR.mkdir(parents=True, exist_ok=True)
    shutil.copy2(PLAY_DIR / "feature_graphic.png", META_IMAGES / "featureGraphic.png")
    shutil.copy2(PLAY_DIR / "icon.png", META_IMAGES / "icon.png")
    for src in sorted(SCREEN_DIR.glob("*.png")):
        shutil.copy2(src, META_SCREEN_DIR / src.name)


def main() -> None:
    for directory in [PLAY_DIR, SCREEN_DIR, MARKETING_DIR, META_IMAGES, META_SCREEN_DIR]:
        directory.mkdir(parents=True, exist_ok=True)

    assets = [
        (feature_graphic(), PLAY_DIR / "feature_graphic.png", 1024, 500, 2),
        (screenshot_start(), SCREEN_DIR / "01_start.png", 1080, 1920, 2),
        (screenshot_wallet(), SCREEN_DIR / "02_add_money.png", 1080, 1920, 2),
        (screenshot_explore(), SCREEN_DIR / "03_explore_buy_ticket.png", 1080, 1920, 2),
        (screenshot_draw(), SCREEN_DIR / "04_live_draw.png", 1080, 1920, 2),
        (screenshot_win(), SCREEN_DIR / "05_use_win.png", 1080, 1920, 2),
        (screenshot_support(), SCREEN_DIR / "06_wallet_support.png", 1080, 1920, 2),
        (social_square(), MARKETING_DIR / "social_square_1080.png", 1080, 1080, 2),
        (launch_banner(), MARKETING_DIR / "launch_banner_1600x900.png", 1600, 900, 2),
    ]

    for img, path, width, height, scale in assets:
        save(img, path, width, height, scale)

    icon = icon_512()
    icon.save(PLAY_DIR / "icon.png", "PNG", optimize=True)
    copy_to_metadata()

    print("Generated PayByChance Play Store and marketing assets.")


if __name__ == "__main__":
    main()
