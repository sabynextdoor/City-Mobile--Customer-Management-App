from PIL import Image, ImageDraw
import math

INDIGO = (79, 70, 229)      # #4F46E5
VIOLET = (124, 58, 237)     # #7C3AED
TEAL   = (20, 184, 166)     # #14B8A6
WHITE  = (255, 255, 255)
WHITE_SOFT = (255, 255, 255)

def vlerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))

def gradient_color(t):
    # t in 0..1 from top-left to bottom-right diag
    return vlerp(INDIGO, VIOLET, t)

def rounded_rect_mask(size, radius):
    mask = Image.new('L', (size, size), 0)
    d = ImageDraw.Draw(mask)
    d.rounded_rectangle([0, 0, size-1, size-1], radius=radius, fill=255)
    return mask

def render(size):
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    px = img.load()
    mask = rounded_rect_mask(size, radius=int(size * 0.22))
    # diagonal gradient
    for y in range(size):
        for x in range(size):
            if mask.getpixel((x, y)) > 0:
                t = (x + y) / (2 * size)
                px[x, y] = gradient_color(t) + (255,)
            else:
                px[x, y] = (0, 0, 0, 0)

    # subtle inner vignette / glow near top
    overlay = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    od = ImageDraw.Draw(overlay)
    # soft light from top-left
    radius = int(size * 0.6)
    cx, cy = int(size*0.3), int(size*0.28)
    for y in range(max(0, cy-radius), min(size, cy+radius)):
        for x in range(max(0, cx-radius), min(size, cx+radius)):
            dist = math.hypot(x-cx, y-cy)
            if dist <= radius:
                a = int(45 * (1 - dist/radius))
                if a > 0:
                    r, g, b, _ = px[x, y]
                    nr = min(255, r + a)
                    ng = min(255, g + a)
                    nb = min(255, b + a)
                    px[x, y] = (nr, ng, nb, 255)
    img.paste(overlay, (0, 0), overlay)

    # ---- Draw the Pulse Skyline mark (symbol only) ----
    d = ImageDraw.Draw(img, 'RGBA')

    # layout
    base_w = int(size * 0.62)
    base_h = int(size * 0.40)
    left = (size - base_w) // 2
    ground = int(size * 0.70)
    top_area = int(size * 0.30)

    # three ascending towers
    towers = [
        (0.18, base_h * 0.45, WHITE_SOFT),   # tallest (left)  -> 0.55 height
        (0.47, base_h * 0.70, WHITE_SOFT),   # middle
        (0.76, base_h * 0.55, WHITE_SOFT),   # right
    ]
    tower_w = int(base_w * 0.14)

    glow = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow, 'RGBA')
    for fx, hfrac, col in towers:
        cx = left + int(base_w * fx)
        th = int(base_h * hfrac)
        x0 = cx - tower_w//2
        x1 = cx + tower_w//2
        y_top = ground - th
        # glow
        gx, gy = cx, ground - th//2
        gr = int(size*0.22)
        for yy in range(max(0, gy-gr), min(size, gy+gr)):
            for xx in range(max(0, gx-gr), min(size, gx+gr)):
                dist = math.hypot(xx-gx, yy-gy)
                if dist <= gr:
                    a = int(50 * (1 - dist/gr))
                    r, g, b, aa = glow.getpixel((xx, yy))
                    glow.putpixel((xx, yy), (r, g, b, max(aa, a)))
        # tapered tower (trapezoid)
        taper = int(tower_w * 0.30)
        d.polygon([
            (x0, ground),
            (x1, ground),
            (x1 - taper, y_top),
            (x0 + taper, y_top),
        ], fill=col + (235,))
    # apply glow (additive-ish under towers)
    img.alpha_composite(glow)
    # re-draw towers on top so they're crisp
    for fx, hfrac, col in towers:
        cx = left + int(base_w * fx)
        th = int(base_h * hfrac)
        x0 = cx - tower_w//2
        x1 = cx + tower_w//2
        y_top = ground - th
        taper = int(tower_w * 0.30)
        d.polygon([
            (x0, ground),
            (x1, ground),
            (x1 - taper, y_top),
            (x0 + taper, y_top),
        ], fill=col + (255,))

    # leading dot (circle) above left tower tip
    dot_cx = left + int(base_w * 0.18) - tower_w//2 - int(base_w*0.02)
    dot_cy = ground - int(base_h * 0.45) - int(size*0.10)
    dot_r = int(size * 0.035)
    d.ellipse([dot_cx-dot_r, dot_cy-dot_r, dot_cx+dot_r, dot_cy+dot_r], fill=TEAL + (255,))

    # energy wave (sine) across
    wave_col = TEAL
    sweep_y = int(size * 0.56)
    amp = int(size * 0.045)
    step = max(1, size // 80)
    pts = []
    for i in range(0, int(size*0.85), step):
        x = int(size*0.10) + i
        phase = (x - int(size*0.10)) / (size*0.7) * (2*math.pi*1.5)
        y = int(sweep_y + amp * math.sin(phase))
        pts.append((x, y))
    if len(pts) > 1:
        width = max(2, int(size * 0.016))
        d.line(pts, fill=wave_col + (255,), width=width, joint='curve')

    # apply rounded corner mask to punch out corners
    out = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    out.paste(img, (0, 0), rounded_rect_mask(size, int(size*0.22)))
    return out

sizes = {
    'mdpi': 48,
    'hdpi': 72,
    'xhdpi': 96,
    'xxhdpi': 144,
    'xxxhdpi': 192,
}
for folder, sz in sizes.items():
    img = render(sz)
    img.save(f'android/app/src/main/res/mipmap-{folder}/ic_launcher.png')
    print('wrote', folder, img.size)

# also write a preview large version
render(512).save('build/icon_preview.png')
print('preview saved to build/icon_preview.png')
