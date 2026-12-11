"""Generate DarumaLookAround.json — Lottie for the floating Daru tab button.

Built straight from the `daruma-front` pose (Daru standing upright, facing the screen):
the script splits the PNG into layers — body (brows erased, irises painted over with eye white), eyelid mattes,
irises and brows — so frame 0 looks exactly like the still image. Then a slow 20 s loop: Daru mostly just looks at
the screen and blinks now and then; only near the end of the loop does he glance around once
  (left → up-left → up → right → down-right → back to centre) with long holds; the iris is never
  clipped by the eye shape (it touches the inner eye edge in the art, so clipping made the eye look smaller),
  four blinks (one double) while the gaze is in the middle (an eyelid shape slides down, clipped by the eye shape),
  brows follow the gaze (lift when looking up, tilt toward the side looked at).

Pure Python (no Pillow). Usage: python3 tools/dev/gen_daru_look_around.py [--preview DIR]
  --preview DIR  also writes the split layers + a few composited frames as PNG for checking.
"""
import base64
import json
import struct
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "MyDaru/Resources/Assets.xcassets/Daruma/daruma-front.imageset/daruma-front.png"
DST = ROOT / "MyDaru/Resources/Animations/DarumaLookAround.json"

FPS = 30
END = 600  # 20 s — phần lớn thời gian chỉ chớp mắt, cuối vòng mới liếc quanh một lượt

# ---------------------------------------------------------------------------------------------------------------
# Minimal PNG codec (8-bit RGBA / RGB, non-interlaced)
# ---------------------------------------------------------------------------------------------------------------


def png_read(path):
    data = Path(path).read_bytes()
    i, idat = 8, b""
    while i < len(data):
        n, = struct.unpack(">I", data[i:i + 4])
        kind, chunk = data[i + 4:i + 8], data[i + 8:i + 8 + n]
        i += 12 + n
        if kind == b"IHDR":
            w, h, depth, color, _, _, interlace = struct.unpack(">IIBBBBB", chunk)
        elif kind == b"IDAT":
            idat += chunk
    assert depth == 8 and interlace == 0 and color in (2, 6), "unsupported PNG"
    bpp = 4 if color == 6 else 3
    raw, stride, pos = zlib.decompress(idat), w * bpp, 0
    prev, pixels = bytearray(stride), []
    for _ in range(h):
        f, row = raw[pos], bytearray(raw[pos + 1:pos + 1 + stride])
        pos += 1 + stride
        for x in range(stride):
            a = row[x - bpp] if x >= bpp else 0
            b, c = prev[x], (prev[x - bpp] if x >= bpp else 0)
            if f == 1:
                row[x] = (row[x] + a) & 255
            elif f == 2:
                row[x] = (row[x] + b) & 255
            elif f == 3:
                row[x] = (row[x] + ((a + b) >> 1)) & 255
            elif f == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                row[x] = (row[x] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        prev = row
        pixels.append([tuple(row[x * bpp:x * bpp + bpp]) + ((255,) if bpp == 3 else ()) for x in range(w)])
    return pixels


def png_bytes(pixels):
    h, w = len(pixels), len(pixels[0])
    raw = b"".join(b"\x00" + bytes(v for p in row for v in p) for row in pixels)

    def chunk(kind, body):
        return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body) & 0xFFFFFFFF)

    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


# ---------------------------------------------------------------------------------------------------------------
# Split the still image into layers
# ---------------------------------------------------------------------------------------------------------------


def clamp01(v):
    return 0.0 if v < 0 else 1.0 if v > 1 else v


def is_ink(p):
    """Dark brown ink (brows, irises, mustache, mouth)."""
    r, g, b, a = p
    return a > 200 and r < 130 and g < 90 and b < 80 and r > g


def components(img, test):
    h, w = len(img), len(img[0])
    seen = [[False] * w for _ in range(h)]
    out = []
    for y in range(h):
        for x in range(w):
            if seen[y][x] or not test(img[y][x]):
                continue
            stack, pts = [(x, y)], []
            seen[y][x] = True
            while stack:
                cx, cy = stack.pop()
                pts.append((cx, cy))
                for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                    if 0 <= nx < w and 0 <= ny < h and not seen[ny][nx] and test(img[ny][nx]):
                        seen[ny][nx] = True
                        stack.append((nx, ny))
            out.append(pts)
    return out


def bbox(pts):
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    return min(xs), min(ys), max(xs), max(ys)


def dilate(mask, r):
    out = set(mask)
    for x, y in mask:
        for dx in range(-r, r + 1):
            for dy in range(-r, r + 1):
                if dx * dx + dy * dy <= r * r:
                    out.add((x + dx, y + dy))
    return out


def fill_holes(mask):
    x0, y0, x1, y1 = bbox(mask)
    outside, stack = set(), [(x0 - 1, y0 - 1)]
    while stack:
        x, y = stack.pop()
        if (x, y) in outside or (x, y) in mask or not (x0 - 1 <= x <= x1 + 1 and y0 - 1 <= y <= y1 + 1):
            continue
        outside.add((x, y))
        stack += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    return {(x, y) for x in range(x0, x1 + 1) for y in range(y0, y1 + 1) if (x, y) not in outside}


def split_layers(img):
    h, w = len(img), len(img[0])
    inks = [c for c in components(img, is_ink) if len(c) > 300]
    face_top = [c for c in inks if bbox(c)[3] < h * 0.55]
    # 4 mảng mực trên mặt: 2 lông mày (cao hơn) + 2 tròng mắt (thấp hơn, tròn).
    face_top.sort(key=lambda c: bbox(c)[1])
    brows, irises = face_top[:2], face_top[2:4]
    brows.sort(key=lambda c: bbox(c)[0])
    irises.sort(key=lambda c: bbox(c)[0])

    skin_samples = [img[y][x] for c in brows for (x, y) in [((bbox(c)[0] + bbox(c)[2]) // 2, bbox(c)[1] - 4)]]
    skin = tuple(sum(p[i] for p in skin_samples) // len(skin_samples) for i in range(3)) + (255,)
    ink = tuple(sum(img[y][x][i] for c in brows for (x, y) in c) // sum(len(c) for c in brows) for i in range(3))
    white = (255, 254, 251, 255)

    def whiteness(p):
        """0 = skin / ink, 1 = eye white (blue channel separates white from skin)."""
        return clamp01((p[2] - 222) / (244 - 222)) if p[3] > 200 and min(p[:3]) > 150 else 0.0

    def darkness(p, against):
        return clamp01((against[0] - p[0]) / (against[0] - ink[0]))

    layers = {}
    base = [list(row) for row in img]

    for side, brow, iris in zip("LR", brows, irises):
        iris_core = fill_holes(set(iris))
        # Mắt = lòng trắng quanh tròng ∪ tròng.
        ix0, iy0, ix1, iy1 = bbox(iris)
        region = [(x, y) for x in range(ix0 - 30, ix1 + 31) for y in range(iy0 - 8, iy1 + 12)
                  if 0 <= x < w and 0 <= y < h]
        eye_alpha = {}
        for x, y in region:
            a = 1.0 if (x, y) in iris_core else whiteness(img[y][x])
            if a > 0:
                eye_alpha[(x, y)] = a
        eye_set = {k for k, a in eye_alpha.items() if a > 0.5}
        # Chỉ giữ mảng lòng trắng dính với tròng.
        keep, stack = set(), [next(iter(iris_core))]
        while stack:
            pt = stack.pop()
            if pt in keep or pt not in eye_set:
                continue
            keep.add(pt)
            x, y = pt
            stack += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
        # Phía trong, tròng chạm thẳng vào da: mép mắt ở đó = mép tròng.
        keep = fill_holes(keep | dilate(iris_core, 1))
        ring = dilate(keep, 1) - keep
        eye_alpha = {k: (1.0 if k in keep else eye_alpha.get(k, 0)) for k in keep | ring}
        layers[f"eye{side}"] = eye_alpha
        # Matte cho mí: mắt nở 3px (tròng nhích lên khi chớp lúc nhìn lên), đặc — mí phủ kín cả viền chống răng cưa của lòng trắng.
        layers[f"lid{side}"] = {k: 1.0 for k in dilate(keep, 3)}

        # Tròng: lõi + viền 1px chống răng cưa (độ đậm so với nền trắng).
        iris_alpha = {k: 1.0 for k in iris_core}
        for x, y in dilate(iris_core, 1) - iris_core:
            if 0 <= x < w and 0 <= y < h:
                iris_alpha[(x, y)] = darkness(img[y][x], white) * 0.9
        layers[f"iris{side}"] = {k: (img[k[1]][k[0]][:3] if a == 1.0 else ink, a) for k, a in iris_alpha.items()}

        # Lông mày: lõi + viền 2px (độ đậm so với da).
        brow_core = fill_holes(set(brow))
        brow_alpha = {k: (img[k[1]][k[0]][:3], 1.0) for k in brow_core}
        for x, y in dilate(brow_core, 2) - brow_core:
            if 0 <= x < w and 0 <= y < h:
                a = darkness(img[y][x], skin)
                if a > 0.02 and (x, y) not in keep:
                    brow_alpha[(x, y)] = (ink, a)
        layers[f"brow{side}"] = brow_alpha

        # Nền: xoá lông mày → màu da; tròng → lòng trắng.
        for x, y in dilate(brow_core, 3):
            if 0 <= x < w and 0 <= y < h and (x, y) not in keep:
                base[y][x] = skin
        for x, y in dilate(iris_core, 2):
            if 0 <= x < w and 0 <= y < h:
                base[y][x] = white if (x, y) in keep else skin

    return base, layers, skin, ink


def sprite(layer, w, h):
    """Crop a {(x,y): alpha | (rgb, alpha)} layer → (pixels, x0, y0)."""
    x0, y0, x1, y1 = bbox(list(layer))
    x0, y0, x1, y1 = max(0, x0 - 1), max(0, y0 - 1), min(w - 1, x1 + 1), min(h - 1, y1 + 1)
    pixels = []
    for y in range(y0, y1 + 1):
        row = []
        for x in range(x0, x1 + 1):
            v = layer.get((x, y))
            if v is None:
                row.append((0, 0, 0, 0))
            elif isinstance(v, tuple):
                row.append(tuple(v[0]) + (round(v[1] * 255),))
            else:
                row.append((255, 255, 255, round(v * 255)))
        pixels.append(row)
    return pixels, x0, y0


# ---------------------------------------------------------------------------------------------------------------
# Animation
# ---------------------------------------------------------------------------------------------------------------

# Ánh nhìn: độ lệch tròng so với ảnh gốc (px ảnh 300×273). Tròng không bị khung mắt cắt → mắt luôn tròn.
CENTER = (0, 0)
LEFT, UP_LEFT, UP, RIGHT, DOWN_RIGHT = (-7, 0.5), (-4, -3), (0, -3), (7, 0), (4, 2)
# Nhìn thẳng 10s (chỉ chớp mắt), rồi mới liếc quanh một lượt (~9s), về giữa.
LOOK = 300
GAZE = [
    (0, CENTER), (LOOK, CENTER),
    (LOOK + 24, LEFT), (LOOK + 52, LEFT),
    (LOOK + 76, UP_LEFT), (LOOK + 96, UP_LEFT),
    (LOOK + 120, UP), (LOOK + 142, UP),
    (LOOK + 166, RIGHT), (LOOK + 194, RIGHT),
    (LOOK + 218, DOWN_RIGHT), (LOOK + 236, DOWN_RIGHT),
    (LOOK + 260, CENTER), (END, CENTER),
]
# Chớp mắt thưa (~4s một lần, có một lần chớp đôi): khung bắt đầu — nhắm 5f, giữ 2f, mở 6f.
# Chỉ chớp khi mắt ở giữa (tròng nằm trong mí).
BLINKS = [60, 170, 186, 270, LOOK + 126, 578]
# Lông mày: (khung, dy, độ xoay lông mày trái; lông mày phải xoay ngược lại) — chỉ động khi liếc.
BROWS = [
    (0, 0, 0), (LOOK, 0, 0),
    (LOOK + 24, 0, -3), (LOOK + 52, 0, -3),
    (LOOK + 76, -3, -2), (LOOK + 96, -3, -2),
    (LOOK + 120, -4, 0), (LOOK + 142, -4, 0),
    (LOOK + 166, -1, 3), (LOOK + 194, -1, 3),
    (LOOK + 218, 1, 1), (LOOK + 236, 1, 1),
    (LOOK + 260, 0, 0), (END, 0, 0),
]


def static(v):
    return {"a": 0, "k": v}


def animated(keys):
    dim = len(keys[0][1])
    out = []
    for n, (t, v) in enumerate(keys):
        k = {"t": t, "s": v}
        if n < len(keys) - 1:  # ease in-out, mềm
            k["o"] = {"x": [0.42] * dim, "y": [0] * dim}
            k["i"] = {"x": [0.58] * dim, "y": [1] * dim}
        out.append(k)
    return {"a": 1, "k": out}


def blink_keys(open_y, closed_y):
    keys = [(0, [open_y])]
    for b in BLINKS:
        keys += [(b, [open_y]), (b + 5, [closed_y]), (b + 7, [closed_y]), (b + 13, [open_y])]
    return keys + [(END, [open_y])]


def image_layer(ind, name, ref, size, pos, parent=1, **extra):
    w, h = size
    return {
        "ddd": 0, "ind": ind, "ty": 2, "nm": name, "refId": ref, "sr": 1, "ao": 0, "ip": 0, "op": END, "st": 0,
        "bm": 0, **({"parent": parent} if parent else {}), **extra,
        "ks": {"o": static(100), "r": static(0), "a": static([w / 2, h / 2, 0]), "s": static([100, 100, 100]),
               "p": pos},
    }


def rect(nm, size, pos, color):
    return {"ty": "gr", "nm": nm, "it": [
        {"ty": "rc", "d": 1, "nm": "box", "s": static(size), "p": static(pos), "r": static(0)},
        {"ty": "fl", "nm": "fill", "c": static(color), "o": static(100), "r": 1},
        {"ty": "tr", "p": static([0, 0]), "a": static([0, 0]), "s": static([100, 100]), "r": static(0),
         "o": static(100), "sk": static(0), "sa": static(0)},
    ]}


def build(path_preview=None):
    img = png_read(SRC)
    h, w = len(img), len(img[0])
    base, layers, skin, ink = split_layers(img)

    assets, sprites = [], {}
    for name, pixels, x0, y0 in [("base", base, 0, 0)] + [
            (k, *sprite(v, w, h)) for k, v in layers.items()]:
        sw, sh = len(pixels[0]), len(pixels)
        sprites[name] = (pixels, x0, y0, sw, sh)
        if name.startswith("eye"):  # chỉ dùng để đo vị trí mắt, không đưa vào Lottie
            continue
        data = base64.b64encode(png_bytes(pixels)).decode()
        assets.append({"id": name, "w": sw, "h": sh, "u": "", "p": f"data:image/png;base64,{data}", "e": 1})

    def center(name):
        _, x0, y0, sw, sh = sprites[name]
        return x0 + sw / 2, y0 + sh / 2

    skin_c = [v / 255 for v in skin[:3]] + [1]
    ink_c = [v / 255 for v in ink] + [1]

    out_layers, ind = [], 10
    for side, sign in (("L", 1), ("R", -1)):
        bx, by = center(f"brow{side}")
        out_layers.append(image_layer(ind, f"brow {side}", f"brow{side}", sprites[f"brow{side}"][3:], animated(
            [(t, [bx, by + dy, 0]) for t, dy, _ in BROWS])))
        out_layers[-1]["ks"]["r"] = animated([(t, [r * sign]) for t, _, r in BROWS])
        ind += 1
    for side in "LR":
        ex, ey = center(f"eye{side}")
        size = sprites[f"eye{side}"][3:]
        top, bottom = sprites[f"eye{side}"][2], sprites[f"eye{side}"][2] + size[1]
        lid_w, lid_h = size[0] + 8, size[1] + 8
        lx, ly = center(f"lid{side}")
        out_layers.append(
            image_layer(ind, f"lid matte {side}", f"lid{side}", sprites[f"lid{side}"][3:], static([lx, ly, 0]), td=1))
        out_layers.append({
            "ddd": 0, "ind": ind + 1, "ty": 4, "nm": f"lid {side}", "sr": 1, "ao": 0, "ip": 0, "op": END,
            "st": 0, "bm": 0, "parent": 1, "tt": 1,
            "ks": {"o": static(100), "r": static(0), "a": static([0, 0, 0]), "s": static([100, 100, 100]),
                   # Mép dưới mí (đường mi) ở trên đỉnh mắt khi mở → đáy mắt khi nhắm.
                   "p": animated([(t, [ex, v[0], 0]) for t, v in blink_keys(top - 4, bottom + 4)])},
            "shapes": [rect("lash", [lid_w, 6], [0, -3], ink_c),
                       rect("lid", [lid_w, lid_h], [0, -lid_h / 2 - 3], skin_c)],
        })
        ix, iy = center(f"iris{side}")
        out_layers.append(image_layer(ind + 3, f"iris {side}", f"iris{side}", sprites[f"iris{side}"][3:], animated(
            [(t, [ix + dx, iy + dy, 0]) for t, (dx, dy) in GAZE])))
        ind += 4
    out_layers.append(image_layer(1, "body", "base", (w, h), static([w / 2, h / 2, 0]), parent=None))

    DST.write_text(json.dumps({
        "v": "5.7.4", "fr": FPS, "ip": 0, "op": END, "w": w, "h": h, "nm": "DarumaLookAround", "ddd": 0,
        "assets": assets, "layers": out_layers,
    }, separators=(",", ":")))
    print(f"wrote {DST.relative_to(ROOT)} ({w}×{h}, {DST.stat().st_size // 1024} KB)")

    if path_preview:
        preview(Path(path_preview), sprites, w, h)


def preview(folder, sprites, w, h):
    """Composite a few poses (no easing) to eyeball the split: rest, left, up, right, half-blink, closed."""
    folder.mkdir(parents=True, exist_ok=True)
    for name, (pixels, *_rest) in sprites.items():
        (folder / f"{name}.png").write_bytes(png_bytes(pixels))

    def over(dst, src, x0, y0, mask=None):
        for y, row in enumerate(src):
            for x, p in enumerate(row):
                X, Y = x0 + x, y0 + y
                if not (0 <= X < w and 0 <= Y < h) or p[3] == 0:
                    continue
                a = p[3] / 255 * (mask(X, Y) if mask else 1)
                d = dst[Y][X]
                dst[Y][X] = tuple(round(p[i] * a + d[i] * (1 - a)) for i in range(3)) + (max(d[3], round(a * 255)),)

    poses = {"rest": (CENTER, 0, 0, 0), "left": (LEFT, 0, -3, 0), "up_left": (UP_LEFT, -3, 0, 0),
             "up": (UP, -4, 0, 0), "right": (RIGHT, -1, 3, 0), "down_right": (DOWN_RIGHT, 1, 0, 0),
             "blink_half": (CENTER, 0, 0, 0.5), "blink_closed": (CENTER, 0, 0, 1)}
    for pose, ((dx, dy), bdy, _rot, lid) in poses.items():
        canvas = [list(r) for r in sprites["base"][0]]
        for side in "LR":
            pixels, x0, y0, *_ = sprites[f"iris{side}"]
            over(canvas, pixels, x0 + round(dx), y0 + round(dy))
            if lid:
                _, ex0, ey0, ew, eh = sprites[f"eye{side}"]
                edge = ey0 - 1 + (eh + 3) * lid
                lp, lx0, ly0, *_ = sprites[f"lid{side}"]
                m = lambda X, Y, lp=lp, lx0=lx0, ly0=ly0: (
                    lp[Y - ly0][X - lx0][3] / 255 if 0 <= Y - ly0 < len(lp) and 0 <= X - lx0 < len(lp[0]) else 0)
                for Y in range(ey0, ey0 + eh):
                    for X in range(ex0, ex0 + ew):
                        if Y < edge and m(X, Y) > 0:
                            col = sprites["base"][0][ey0 - 6][X] if Y < edge - 5 else (72, 35, 23, 255)
                            canvas[Y][X] = col
            pixels, x0, y0, *_ = sprites[f"brow{side}"]
            over(canvas, pixels, x0, y0 + bdy)
        big = [[p for p in row for _ in range(2)] for row in canvas for _ in range(2)]
        (folder / f"pose_{pose}.png").write_bytes(png_bytes(big))
    print(f"preview → {folder}")


if __name__ == "__main__":
    args = sys.argv[1:]
    build(args[args.index("--preview") + 1] if "--preview" in args else None)
