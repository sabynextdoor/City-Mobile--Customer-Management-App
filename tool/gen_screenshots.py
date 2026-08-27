from PIL import Image, ImageDraw, ImageFont
import math, os

W, H = 420, 880
OUT = 'screenshots'

INDIGO   = (79, 70, 229)
VIOLET   = (124, 58, 237)
TEAL     = (20, 184, 166)
BG       = (246, 247, 251)   # light background
SURFACE  = (255, 255, 255)
TEXT     = (15, 23, 42)
MUTED    = (100, 116, 139)
BORDER   = (226, 232, 240)
GREEN    = (22, 163, 74)
AMBER    = (245, 158, 11)

def vlerp(a, b, t):
    return tuple(int(a[i] + (b[i]-a[i])*t) for i in range(3))

def grad_img(w, h, a, b, diag=True):
    im = Image.new('RGB', (w, h))
    px = im.load()
    for y in range(h):
        for x in range(w):
            t = (x+y)/(w+h) if diag else x/w
            px[x, y] = vlerp(a, b, t)
    return im

def round_corner(im, rad):
    mask = Image.new('L', im.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0,0,im.size[0]-1, im.size[1]-1], radius=rad, fill=255)
    out = Image.new('RGBA', im.size, (0,0,0,0))
    out.paste(im, (0,0), mask)
    return out

def load_font(size):
    for p in [r"C:\Windows\Fonts\Inter-SemiBold.ttf",
              r"C:\Windows\Fonts\segoeuib.ttf",
              r"C:\Windows\Fonts\arialbd.ttf",
              r"C:\Windows\Fonts\arial.ttf"]:
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except Exception:
                pass
    return ImageFont.load_default()

def load_font_bold(size):
    for p in [r"C:\Windows\Fonts\Inter-Bold.ttf",
              r"C:\Windows\Fonts\segoeuib.ttf",
              r"C:\Windows\Fonts\arialbd.ttf"]:
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except Exception:
                pass
    return load_font(size)

def rounded_rect(d, box, rad, fill=None, outline=None, width=1):
    d.rounded_rectangle(box, radius=rad, fill=fill, outline=outline, width=width)

def draw_status_bar(d, dark=False):
    col = (255,255,255,255) if dark else (255,255,255,255)
    tcol = (255,255,255) if dark else TEXT
    d.text((30, 22), "9:41", font=load_font_bold(16), fill=tcol)
    d.rounded_rectangle([W-90, 24, W-34, 42], radius=9, outline=tcol, width=1)
    d.rectangle([W-86, 27, W-86+34, 39], fill=tcol)
    d.ellipse([W-40, 26, W-30, 40], fill=tcol)

def mark_centered(im, cx, cy, size):
    # Pulse skyline mark on a badge
    badge_r = int(size*0.32)
    d = ImageDraw.Draw(im, 'RGBA')
    d.ellipse([cx-badge_r, cy-badge_r, cx+badge_r, cy+badge_r], fill=INDIGO+(255,))
    # towers
    base = int(size*0.30)
    g = cy
    tw = int(size*0.09)
    for fx, hf in [(0.40, 0.5), (0.62, 0.8), (0.84, 0.62)]:
        x = cx + (fx-0.62)*int(size*0.5)
        h = base*hf
        taper = tw*0.4
        d.polygon([(x-tw, g),(x+tw, g),(x+tw-taper, g-h),(x-tw+taper, g-h)], fill=(255,255,255,255))
    return

def splash():
    im = grad_img(W, H, INDIGO, VIOLET)
    d = ImageDraw.Draw(im, 'RGBA')
    draw_status_bar(d, dark=True)
    cx, cy = W//2, H//2 - 40
    # badge + glow
    glow_r = int(150)
    for i in range(glow_r, 20, -8):
        a = int(20 * (1 - i/glow_r))
        d.ellipse([cx-i, cy-i, cx+i, cy+i], fill=(255,255,255,int(a)))
    mark_centered(im, cx, cy, 120)
    # loading pills
    y = cy + 120
    for i, x0 in enumerate(range(cx-70, cx+50, 40)):
        d.rounded_rectangle([x0, y, x0+30, y+4], radius=2, fill=(255,255,255,70))
    tt = load_font_bold(24)
    d.text((cx, cy+170), "City Mobile", font=tt, fill=(255,255,255,255), anchor="mm")
    return im

def header(d, dark_title=False):
    # badge small + title + subtitle
    col = TEXT if not dark_title else (255,255,255,255)
    d.rounded_rectangle([28, 64, 72, 108], radius=12, fill=INDIGO)
    d.rounded_rectangle([40, 74, 60, 98], radius=6, fill=(255,255,255,255))
    d.polygon([(42,96),(46,96),(47,86),(51,96),(54,96),(55,84),(51,84)], fill=(255,255,255,255))
    d.text((84, 66), "City Mobile", font=load_font_bold(22), fill=col)
    d.text((84, 96), "Good morning · Aug 27", font=load_font(14), fill=MUTED)

def searchbar(d, y):
    d.rounded_rectangle([28, y, W-28, y+48], radius=14, fill=(241,245,249), outline=BORDER)
    d.ellipse([44, y+15, 58, y+29], outline=MUTED, width=2)
    d.text((68, y+15), "Search customers, repairs, recharges...", font=load_font(14), fill=MUTED)

def statcard(d, x, y):
    d.rounded_rectangle([x, y, x+168, y+118], radius=16, fill=SURFACE, outline=BORDER)
    d.rounded_rectangle([x+14, y+14, x+48, y+48], radius=10, fill=INDIGO+(30,) if 0 else (237,233,254))
    d.rounded_rectangle([x+18, y+18, x+44, y+44], radius=8, fill=(237,233,254))
    d.ellipse([x+22, y+22, x+40, y+40], outline=INDIGO, width=2)
    d.ellipse([x+22, y+22, x+40, y+34], outline=INDIGO, width=2)
    d.text((x+14, y+58), "132", font=load_font_bold(22), fill=TEXT)
    d.text((x+14, y+86), "Customers", font=load_font(13), fill=MUTED)

def phone_frame(im):
    # outer dark frame
    frame = Image.new('RGB', (W, H), (15,23,42))
    inner = round_corner(im, 40)
    frame.paste(inner, (0,0), inner)
    return frame

def get_canvas():
    return Image.new('RGB', (W, H), BG)

def dashboard():
    im = get_canvas()
    d = ImageDraw.Draw(im)
    draw_status_bar(d)
    header(d)
    searchbar(d, 150)
    statcard(d, 28, 214)
    statcard(d, 228, 214)   # right
    statcard(d, 28, 348)
    statcard(d, 228, 348)
    d.rounded_rectangle([28, 482, W-28, 554], radius=14, fill=(255,247,230), outline=(254,226,186))
    d.rounded_rectangle([44, 500, 76, 532], radius=10, fill=AMBER)
    d.text((44, 506), "₹", font=load_font_bold(18), fill=(255,255,255))
    d.text((90, 492), "Pending Payments", font=load_font_bold(14), fill=AMBER)
    d.text((90, 518), "₹ 4,250", font=load_font_bold(18), fill=TEXT)
    d.text((28, 580), "Recent Repairs", font=load_font_bold(17), fill=TEXT)
    d.text((W-140, 580), "View All  ›", font=load_font(14), fill=INDIGO)
    # a few repair rows
    y = 620
    for name, device, price, col in [("Rahul Sharma", "iPhone 13 · Screen", "₹ 800", GREEN),
                                     ("Priya Patel", "Realme 9 · Battery", "₹ 650", INDIGO),
                                     ("Amit Verma", "Samsung M31 · Port", "₹ 450", AMBER)]:
        d.rounded_rectangle([28, y, W-28, y+92], radius=14, fill=SURFACE, outline=BORDER)
        d.rounded_rectangle([44, y+24, 84, y+64], radius=12, fill=(col[0],col[1],col[2],30) if len(col)>3 else col)
        d.text((48, y+34), name[0], font=load_font_bold(18), fill=col)
        d.text((96, y+20), name, font=load_font_bold(15), fill=TEXT)
        d.text((96, y+46), device, font=load_font(13), fill=MUTED)
        d.text((W-150, y+22), price, font=load_font_bold(15), fill=TEXT)
        d.rounded_rectangle([W-150, y+56, W-92, y+72], radius=8, fill=(236,253,245))
        d.text((W-148, y+57), "Testing", font=load_font(11), fill=GREEN)
        y += 108
    return im

def repair_detail():
    im = get_canvas()
    d = ImageDraw.Draw(im)
    draw_status_bar(d)
    d.rounded_rectangle([28, 64, W-28, 96], radius=12, fill=(237,233,254))
    d.text((44, 76), "‹  Back", font=load_font_bold(16), fill=INDIGO)
    d.text((W-160, 76), "CM-2026-00421", font=load_font_bold(16), fill=INDIGO)
    # device card
    card = grad_img(W-56, 180, INDIGO, VIOLET)
    im.paste(card, (28, 120))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([28, 120, W-28, 300], radius=18, outline=(255,255,255))
    d.rounded_rectangle([44, 140, 108, 180], radius=14, fill=(255,255,255,40))
    d.rounded_rectangle([52, 148, 100, 172], radius=12, fill=(255,255,255,255))
    d.text((58, 152), "13", font=load_font_bold(14), fill=INDIGO)
    d.text((124, 140), "iPhone 13", font=load_font_bold(22), fill=(255,255,255,255))
    d.text((124, 172), "Screen replacement", font=load_font(14), fill=(255,255,255,220))
    d.rounded_rectangle([44, 208, 170, 224], radius=8, fill=(255,255,255,30))
    d.text((52, 210), "● Ready for Pickup", font=load_font_bold(12), fill=(255,255,255,255))
    d.text((44, 246), "Estimated ₹ 800", font=load_font_bold(15), fill=(255,255,255,255))
    d.text((44, 268), "Balance due ₹ 200", font=load_font(13), fill=(255,255,255,220))
    # payment sheet
    d.rounded_rectangle([28, 330, W-28, 478], radius=16, fill=SURFACE, outline=BORDER)
    d.text((44, 346), "Record Payment", font=load_font_bold(17), fill=TEXT)
    d.rounded_rectangle([44, 384, W-44, 432], radius=12, fill=(241,245,249), outline=BORDER)
    d.line([(44, 408), (W-44, 408)], fill=BORDER)
    d.text((56, 394), "Amount (₹)", font=load_font(13), fill=MUTED)
    d.text((W-110, 388), "200", font=load_font_bold(20), fill=TEXT)
    # method chips
    for i, m in enumerate(["Cash", "UPI", "Card"]):
        x = 44 + i*118
        d.rounded_rectangle([x, 452, x+100, 520], radius=12, fill=SURFACE, outline=INDIGO, width=2 if i==0 else 1)
        d.text((x+34, 470), m, font=load_font_bold(14), fill=INDIGO)
    # timeline
    d.text((28, 552), "Status Timeline", font=load_font_bold(17), fill=TEXT)
    y = 590
    steps = [("Received", True, GREEN), ("Diagnosing", True, GREEN), ("Waiting for Parts", True, AMBER), ("Repairing", True, INDIGO), ("Testing", True, INDIGO), ("Ready", True, INDIGO)]
    for name, done, col in steps:
        d.ellipse([48, y, 72, y+24], fill=GREEN if done else BORDER)
        if done:
            d.line([(52, y+12),(58, y+18),(68, y+6)], fill=(255,255,255), width=3)
        d.text((84, y+1), name, font=load_font_bold(15), fill=TEXT if done else MUTED)
        d.text((W-140, y+1), "Complete", font=load_font(13), fill=GREEN)
        y += 42
    return im

def reports():
    im = get_canvas()
    d = ImageDraw.Draw(im)
    draw_status_bar(d)
    header(d)
    d.text((28, 150), "Revenue Analytics", font=load_font_bold(18), fill=TEXT)
    # revenue big card
    rev = grad_img(W-56, 80, INDIGO, VIOLET)
    im.paste(rev, (28, 180))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([28, 180, W-28, 260], radius=18, outline=(255,255,255))
    d.text((48, 200), "Total Revenue", font=load_font(14), fill=(255,255,255,220))
    d.text((48, 226), "₹ 1,86,400", font=load_font_bold(34), fill=(255,255,255,255))
    # bar chart
    d.text((28, 296), "Monthly", font=load_font_bold(17), fill=TEXT)
    bars = [0.4, 0.55, 0.5, 0.7, 0.62, 0.85, 0.75, 1.0]
    for i, hgt in enumerate(bars):
        x = 40 + i*52
        top = 500 - int(hgt*160)
        d.rounded_rectangle([x, top, x+34, 500], radius=8, fill=vlerp(INDIGO, VIOLET, i/len(bars)))
    for i, m in enumerate(["Feb","Mar","Apr","May","Jun","Jul"]):
        d.text((40+i*52, 512), m, font=load_font(12), fill=MUTED)
    # export buttons
    d.rounded_rectangle([28, 580, W-28, 656], radius=16, fill=SURFACE, outline=BORDER)
    d.text((48, 606), "B  Export PDF Business Report", font=load_font_bold(15), fill=INDIGO)
    d.text((W-60, 606), ">", font=load_font_bold(20), fill=INDIGO)
    d.rounded_rectangle([28, 660, W-28, 736], radius=16, fill=SURFACE, outline=BORDER)
    d.text((48, 686), "B  Export CSV / JSON", font=load_font_bold(15), fill=INDIGO)
    d.text((W-60, 686), ">", font=load_font_bold(20), fill=INDIGO)
    return im

if not os.path.exists(OUT):
    os.makedirs(OUT)

for name, fn in [("splash", splash), ("dashboard", dashboard),
                 ("repair-detail", repair_detail), ("reports", reports)]:
    im = fn()
    frame = phone_frame(im)
    frame.save(os.path.join(OUT, name + ".png"))
    print("wrote", name)
