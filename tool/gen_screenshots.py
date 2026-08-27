from PIL import Image, ImageDraw, ImageFont
import math, os

W, H = 420, 880
OUT = 'screenshots'

INDIGO   = (79, 70, 229)
INDIGO_D = (67, 56, 202)
VIOLET   = (124, 58, 237)
PURPLE   = (168, 85, 247)
TEAL     = (20, 184, 166)
BG       = (246, 247, 251)
SURFACE  = (255, 255, 255)
TEXT     = (15, 23, 42)
MUTED    = (100, 116, 139)
BORDER   = (226, 232, 240)
GREEN    = (22, 163, 74)
AMBER    = (245, 158, 11)
RED      = (220, 38, 38)
INFO     = (14, 165, 233)

def vlerp(a, b, t):
    return tuple(int(a[i] + (b[i]-a[i])*t) for i in range(3))

def grad(w, h, a, b, diag=True):
    im = Image.new('RGB', (w, h))
    px = im.load()
    for y in range(h):
        for x in range(w):
            t = (x+y)/(w+h) if diag else x/w
            px[x, y] = vlerp(a, b, t)
    return im

def _font(size):
    for p in [r"C:\Windows\Fonts\Inter-SemiBold.ttf",
              r"C:\Windows\Fonts\segoeuib.ttf", r"C:\Windows\Fonts\arialbd.ttf",
              r"C:\Windows\Fonts\arial.ttf", r"C:\Windows\Fonts\segoeui.ttf"]:
        if os.path.exists(p):
            try: return ImageFont.truetype(p, size)
            except Exception: pass
    return ImageFont.load_default()
_cache = {}
def F(size, bold=False):
    key=(size,bold)
    if key not in _cache:
        if bold:
            for p in [r"C:\Windows\Fonts\Inter-Bold.ttf", r"C:\Windows\Fonts\segoeuib.ttf",
                      r"C:\Windows\Fonts\arialbd.ttf"]:
                if os.path.exists(p):
                    try:
                        _cache[key]=ImageFont.truetype(p,size); return _cache[key]
                    except Exception: pass
        _cache[key]=_font(size)
    return _cache[key]

def rr(d, box, rad, fill=None, outline=None, width=1):
    d.rounded_rectangle(box, radius=rad, fill=fill, outline=outline, width=width)

def status_bar(d, dark=False):
    tcol = (255,255,255) if dark else TEXT
    d.text((32, 22), "9:41", font=F(16, True), fill=tcol)
    d.rounded_rectangle([W-92, 24, W-34, 42], radius=9, outline=tcol, width=1)
    d.rounded_rectangle([W-88, 28, W-56, 38], radius=4, fill=tcol)
    d.ellipse([W-40, 25, W-29, 41], fill=tcol)

def navbar(d):
    y = 796
    d.line([(0,y),(W,y)], fill=BORDER, width=1)
    items = [("Home",0),("Customers",1),("+",2),("Reports",3),("Settings",4)]
    # order: home, customers, [FAB], reports, settings
    labels = ["Home","Customers","Repairs","Reports","Settings"]
    active = 0
    for i, label in enumerate(labels):
        cx = int(W*(i+0.5)/5)
        cy = 828
        col = INDIGO if i == active else MUTED
        # simple glyphs as dots/icons
        d.ellipse([cx-9, cy-14, cx+9, cy+4], outline=col, width=2)
        d.text((cx-len(label)*4, cy+14), label, font=F(12, i==active), fill=col, anchor="ma")
    # FAB
    d.rounded_rectangle([W//2-30, 760, W//2+30, 820], radius=20, fill=INDIGO)
    d.text((W//2, 782), "+", font=F(30, True), fill=(255,255,255,255), anchor="mm")

def bar_chart(im, d, x0, y0, w, h, data, labels, base=BG, card=False):
    if card:
        rr(d, [x0,y0,x0+w,y0+h], 16, fill=SURFACE, outline=BORDER)
        d.text((x0+18, y0+14), "Monthly Revenue", font=F(15, True), fill=TEXT)
    bx, by, bw = x0+20, y0+52, w-40
    maxv = max(data)
    for i, v in enumerate(data):
        bh = int((v/maxv)*(h-80))
        x = bx + i*(bw/len(data))
        rr(d, [x, by+bh, x+ (bw/len(data))*0.55, by+h-40], 8, fill=vlerp(INDIGO, VIOLET, i/len(data)))
    for i, lab in enumerate(labels):
        x = bx + i*(bw/len(data))
        d.text((x+ (bw/len(data))*0.27, by+h-34), lab, font=F(11), fill=MUTED, anchor="ma")

def logotile(im, d, cx, cy, s):
    rr(d, [cx-s//2, cy-s//2, cx+s//2, cy+s//2], int(s*0.28), fill=INDIGO)
    # mini skyline
    base = cy + int(s*0.28)
    tw = int(s*0.10)
    for fx, hf in [(0.36,0.5),(0.58,0.85),(0.80,0.65)]:
        x = cx + (fx-0.58)*s*0.62
        h = int(s*0.5)*hf*0.7
        taper = tw*0.4
        d.polygon([(x-tw,base),(x+tw,base),(x+tw-taper,base-h),(x-tw+taper,base-h)], fill=(255,255,255,255))

# ---------- screens ----------

def splash():
    im = grad(W, H, INDIGO_D, VIOLET)
    d = ImageDraw.Draw(im, 'RGBA')
    status_bar(d, dark=True)
    cx, cy = W//2, H//2 - 40
    glow = 170
    for i in range(glow, 10, -6):
        a = int(28*(1-i/glow))
        d.ellipse([cx-i,cy-i,cx+i,cy+i], fill=(255,255,255,a))
    logotile(im, d, cx, cy, 132)
    d.text((cx, cy+210), "City Mobile", font=F(30, True), fill=(255,255,255,255), anchor="mm")
    d.text((cx, cy+244), "Premium Shop Manager", font=F(16), fill=(255,255,255,220), anchor="mm")
    for i in range(3):
        d.rounded_rectangle([cx-46+i*26, cy+278, cx-46+i*26+18, cy+282], 5, fill=(255,255,255,120))
    return im

def onboarding():
    im = Image.new('RGB', (W, H), BG)
    d = ImageDraw.Draw(im, 'RGBA')
    status_bar(d)
    logotile(im, d, W//2, 190, 110)
    d.text((W//2, 300), "Welcome to City Mobile", font=F(24, True), fill=TEXT, anchor="mm")
    d.text((W//2, 340), "Set up your shop to get started", font=F(15), fill=MUTED, anchor="mm")
    # form-ish
    id=0
    for i,(label,val) in enumerate([("Owner Name","Saby"),("Shop Name","City Mobile"),("Phone","+91 98765 43210"),("Address","MG Road, Bengaluru")]):
        y = 400 + i*74
        rr(d, [40,y, W-40,y+58], 12, fill=SURFACE, outline=BORDER)
        d.text((56, y+6), label, font=F(11), fill=MUTED)
        d.text((56, y+24), val, font=F(16, True), fill=TEXT)
    d.text((W//2, 566), "•  •  o", font=F(13), fill=INDIGO, anchor="mm")
    rr(d, [40, 620, W-40, 676], 14, fill=INDIGO)
    d.text((W//2, 646), "Get Started", font=F(17, True), fill=(255,255,255,255), anchor="mm")
    return im

def dashboard():
    im = Image.new('RGB', (W, H), BG)
    d = ImageDraw.Draw(im, 'RGBA')
    status_bar(d)
    logotile(im, d, 56, 90, 52)
    d.text((90, 70), "City Mobile", font=F(20, True), fill=TEXT)
    d.text((90, 100), "Good morning · Aug 27", font=F(13), fill=MUTED)
    # search
    rr(d, [28, 140, W-28, 188], 14, fill=SURFACE, outline=BORDER)
    d.ellipse([48, 156, 62, 170], outline=MUTED, width=2)
    d.text((72, 154), "Search repairs, customers...", font=F(14), fill=MUTED)
    # quick actions
    acts=[("Repair",INDIGO),("Customer",TEAL),("Recharge",GREEN)]
    for i,(lab,col) in enumerate(acts):
        x=28+i*128
        rr(d,[x,206,x+112,268],14,fill=(col[0],col[1],col[2],25),outline=(col[0],col[1],col[2],90))
        d.text((x+56,222), lab[0], font=F(20,True), fill=col, anchor="mm")
        d.text((x+56,248), lab, font=F(13,True), fill=col, anchor="mm")
    # stats
    stats=[("132","Customers"),("37","Active"),("91","Completed"),("Rs 1.9L","Revenue")]
    cols=[INDIGO,AMBER,GREEN,PURPLE]
    for i,(v,l) in enumerate(stats):
        x=28+(i%2)*184; y=296+(i//2)*118
        rr(d,[x,y,x+180,y+106],16,fill=SURFACE,outline=BORDER)
        rr(d,[x+14,y+14,x+48,y+48],10,fill=(cols[i][0],cols[i][1],cols[i][2],28))
        d.text((x+14,y+56), v, font=F(22,True), fill=TEXT)
        d.text((x+14,y+84), l, font=F(13), fill=MUTED)
    # alerts
    rr(d,[28,548,W-28,612],14,fill=(255,247,230),outline=(254,226,186))
    rr(d,[44,566,72,594],10,fill=AMBER)
    d.text((50,572),"!",font=F(18,True),fill=(255,255,255,255))
    d.text((86,556),"Pending Payments",font=F(14,True),fill=AMBER)
    d.text((86,580),"Rs 4,250",font=F(17,True),fill=TEXT)
    d.text((28,640),"Recent Repairs",font=F(17,True),fill=TEXT)
    d.text((W-150,640),"View All  >",font=F(14,True),fill=INDIGO)
    y=676
    for name,dev,price,col in [("Rahul Sharma","iPhone 13 · Screen","Rs 800",GREEN),
                               ("Priya Patel","Realme 9 · Battery","Rs 650",INDIGO),
                               ("Amit Verma","M31 · Charging Port","Rs 450",AMBER)]:
        rr(d,[28,y,W-28,y+78],14,fill=SURFACE,outline=BORDER)
        rr(d,[44,y+18,82,y+58],12,fill=col+(30,) if isinstance(col,tuple) and len(col)==4 else (col[0],col[1],col[2],30))
        d.text((50,y+27),name[0],font=F(16,True),fill=col)
        d.text((92,y+20),name,font=F(14,True),fill=TEXT)
        d.text((92,y+46),dev,font=F(12),fill=MUTED)
        d.text((W-150,y+22),price,font=F(14,True),fill=TEXT)
        y+=90
    return im

def customers():
    im = Image.new('RGB', (W, H), BG)
    d = ImageDraw.Draw(im, 'RGBA')
    status_bar(d)
    d.text((28,70),"Customers",font=F(24,True),fill=TEXT)
    rr(d,[28,120,W-28,168],14,fill=SURFACE,outline=BORDER)
    d.ellipse([48,136,62,150],outline=MUTED,width=2)
    d.text((74,134),"Search customers...",font=F(14),fill=MUTED)
    rows=[("Rahul Sharma","+91 98765 00001","Rs 800",GREEN),
          ("Priya Patel","+91 98765 00002","Rs 650",INDIGO),
          ("Amit Verma","+91 98765 00003","Rs 0",TEAL),
          ("Sneha Iyer","+91 98765 00004","Rs 1,200",AMBER),
          ("Vikram Rao","+91 98765 00005","Rs 450",PURPLE)]
    y=196
    for idx,(name,ph,bal,col) in enumerate(rows):
        rr(d,[28,y,W-28,y+86],14,fill=SURFACE,outline=BORDER)
        rr(d,[44,y+16,84,y+56],12,fill=(col[0],col[1],col[2],28))
        d.text((50,y+25),name[0],font=F(16,True),fill=col)
        d.text((96,y+20),name,font=F(14,True),fill=TEXT)
        d.text((96,y+46),ph,font=F(12),fill=MUTED)
        d.text((W-160,y+20),"Bal "+bal,font=F(13,True),fill=TEXT)
        rr(d,[W-150,y+48,W-84,y+66],8,fill=(236,253,245))
        d.text((W-146,y+49),"CM-00"+str(200+idx),font=F(10),fill=GREEN)
        y+=98
    return im

def search():
    im = Image.new('RGB', (W, H), BG)
    d = ImageDraw.Draw(im, 'RGBA')
    status_bar(d)
    rr(d,[28,64,W-28,112],14,fill=SURFACE,outline=INDIGO,width=2)
    d.ellipse([48,80,62,94],outline=INDIGO,width=2)
    d.text((74,76),"iPhone",font=F(15,True),fill=TEXT)
    rr(d,[W-70,72,W-40,102],10,fill=(237,233,254))
    d.text((W-55,84),"x",font=F(15,True),fill=INDIGO,anchor="mm")
    d.text((28,140),"Customers",font=F(14,True),fill=MUTED)
    rr(d,[28,162,W-28,236],14,fill=SURFACE,outline=BORDER)
    rr(d,[44,182,82,218],12,fill=(237,233,254))
    d.text((52,190),"S",font=F(16,True),fill=INDIGO)
    d.text((94,182),"Sahil Khan",font=F(15,True),fill=TEXT)
    d.text((94,212),"+91 98765 00231",font=F(12),fill=MUTED)
    d.text((W-120,192),"CM-00231",font=F(11),fill=MUTED)
    d.text((28,258),"Repairs (3)",font=F(14,True),fill=MUTED)
    rr(d,[28,280,W-28,360],14,fill=SURFACE,outline=BORDER)
    rr(d,[44,300,80,336],12,fill=(236,253,245))
    d.text((52,308),"R",font=F(16,True),fill=GREEN)
    d.text((94,298),"Rohit iPhone",font=F(15,True),fill=TEXT)
    d.text((94,326),"CM-2026-00421",font=F(12),fill=MUTED)
    rr(d,[W-120,310,W-64,328],8,fill=(236,253,245))
    d.text((W-116,311),"Testing",font=F(10),fill=GREEN)
    d.text((W-56,312),"Rs 800",font=F(13,True),fill=TEXT)
    rr(d,[28,382,W-28,462],14,fill=SURFACE,outline=BORDER)
    rr(d,[44,402,80,438],12,fill=(236,253,245))
    d.text((52,410),"V",font=F(16,True),fill=TEAL)
    d.text((94,400),"Vivo V27 · Screen",font=F(15,True),fill=TEXT)
    d.text((94,428),"CM-2026-00418",font=F(12),fill=MUTED)
    rr(d,[W-120,412,W-64,430],8,fill=(254,243,199))
    d.text((W-116,413),"Waiting",font=F(10),fill=AMBER)
    d.text((W-56,414),"Rs 700",font=F(13,True),fill=TEXT)
    d.text((28,484),"Recharges",font=F(14,True),fill=MUTED)
    rr(d,[28,506,W-28,578],14,fill=SURFACE,outline=BORDER)
    rr(d,[44,522,82,558],12,fill=(236,253,245))
    d.text((52,530),"N",font=F(16,True),fill=TEAL)
    d.text((94,520),"Neha · Jio Prepaid",font=F(15,True),fill=TEXT)
    d.text((94,548),"+91 98765 00998",font=F(12),fill=MUTED)
    d.text((W-120,534),"Rs 299",font=F(13,True),fill=TEXT)
    return im

def repair_detail():
    im = Image.new('RGB', (W, H), BG)
    d = ImageDraw.Draw(im, 'RGBA')
    status_bar(d)
    d.text((28,68),"<  Back",font=F(16,True),fill=INDIGO)
    d.text((W-180,68),"CM-2026-00421",font=F(16,True),fill=INDIGO)
    # device gradient card
    card = grad(W-56, 210, INDIGO, VIOLET); im.paste(card,(28,112))
    d=ImageDraw.Draw(im,'RGBA')
    rr(d,[28,112,W-28,322],18,outline=(255,255,255))
    rr(d,[46,136,106,176],14,fill=(255,255,255,40))
    rr(d,[54,144,98,168],12,fill=(255,255,255,255))
    d.text((62,149),"13",font=F(15,True),fill=INDIGO)
    d.text((120,132),"iPhone 13",font=F(21,True),fill=(255,255,255,255))
    d.text((120,166),"Screen replacement",font=F(14),fill=(255,255,255,235))
    rr(d,[46,204,196,222],8,fill=(255,255,255,30))
    d.text((54,206),"●  Ready for Pickup",font=F(12,True),fill=(255,255,255,255))
    d.text((46,244),"Estimated Cost   Rs 800",font=F(15,True),fill=(255,255,255,255))
    d.text((46,270),"Balance due      Rs 200",font=F(13),fill=(255,255,255,220))
    d.text((46,296),"Taken Aug 22  ·  Due Aug 29",font=F(12),fill=(255,255,255,190))
    # payment card
    rr(d,[28,346,W-28,470],16,fill=SURFACE,outline=BORDER)
    d.text((44,362),"Record Payment",font=F(17,True),fill=TEXT)
    rr(d,[44,396,W-44,440],12,fill=(241,245,249),outline=BORDER)
    d.text((58,404),"Amount (Rs)",font=F(13),fill=MUTED)
    d.text((W-180,400),"200",font=F(22,True),fill=TEXT)
    rr(d,[W-150,410,W-64,428],8,fill=(236,253,245))
    d.text((W-144,411),"Rs 200",font=F(10),fill=GREEN)
    for i,m in enumerate(["Cash","UPI","Card"]):
        x=44+i*118
        rr(d,[x,462,x+100,528],12,fill=(INDIGO[0],INDIGO[1],INDIGO[2],18) if i==0 else SURFACE,
           outline=INDIGO,width=2 if i==0 else 1)
        d.text((x+34,480),m,font=F(14,True),fill=INDIGO if i==0 else MUTED)
    d.text((28,556),"Status Timeline",font=F(17,True),fill=TEXT)
    y=596
    steps=[("Received",GREEN,True),("Diagnosing",GREEN,True),("Waiting for Parts",AMBER,True),
           ("Repairing",INDIGO,True),("Testing",INDIGO,True),("Ready for Pickup",INDIGO,True),
           ("Delivered",MUTED,False)]
    for name,col,done in steps:
        d.ellipse([46,y,72,y+26],fill=col if done else BORDER)
        if done: d.line([(51,y+13),(57,y+19),(68,y+7)],fill=(255,255,255,255),width=3)
        d.text((84,y+1),name,font=F(14,True),fill=TEXT if done else MUTED)
        d.text((W-100,y+1),"Done" if done else "Now",font=F(12,True),fill=col if done else MUTED)
        y+=40
    return im

def recharge():
    im = Image.new('RGB', (W, H), BG)
    d=ImageDraw.Draw(im,'RGBA')
    status_bar(d)
    d.text((28,70),"Recharge",font=F(24,True),fill=TEXT)
    d.text((W-140,78),"+ New",font=F(15,True),fill=INDIGO)
    rr(d,[28,124,W-28,198],16,fill=SURFACE,outline=BORDER)
    d.text((44,140),"Recharge Revenue",font=F(13),fill=MUTED)
    d.text((44,164),"Rs 18,450",font=F(28,True),fill=TEXT)
    d.text((W-140,142),"This month",font=F(12),fill=GREEN)
    rr(d,[28,214,W-28,256],14,fill=SURFACE,outline=BORDER)
    for i,(col,lab,val) in enumerate([(INDIGO,"Success","142"),(AMBER,"Pending","7"),(RED,"Failed","3")]):
        x=40+i*124
        d.ellipse([x,y if False else 226,x+26,252],fill=(col[0],col[1],col[2],30))
        d.text((x+34,228),lab,font=F(12),fill=MUTED)
        d.text((x+34,246),val,font=F(15,True),fill=col)
    d.text((28,288),"Recent Transactions",font=F(17,True),fill=TEXT)
    y=322
    for name,prov,amt,st,col in [("Neha Sharma","Jio · Prepaid","Rs 299","Success",GREEN),
                                 ("Karan Mehta","Airtel · Postpaid","Rs 599","Success",GREEN),
                                 ("Pooja Nair","Vi · Data","Rs 349","Pending",AMBER),
                                 ("Ravi Kumar","BSNL · Talktime","Rs 100","Success",GREEN)]:
        rr(d,[28,y,W-28,y+92],14,fill=SURFACE,outline=BORDER)
        rr(d,[44,y+20,86,y+62],12,fill=(TEAL[0],TEAL[1],TEAL[2],28))
        d.text((50,y+32),"SIM",font=F(12,True),fill=TEAL)
        d.text((98,y+18),name,font=F(14,True),fill=TEXT)
        d.text((98,y+44),prov,font=F(12),fill=MUTED)
        d.text((W-150,y+18),amt,font=F(14,True),fill=TEXT)
        rr(d,[W-150,y+46,W-88,y+64],8,fill=(col[0],col[1],col[2],20))
        d.text((W-146,y+47),st,font=F(11,True),fill=col)
        y+=104
    return im

def reports():
    im=Image.new('RGB',(W,H),BG); d=ImageDraw.Draw(im,'RGBA')
    status_bar(d)
    logotile(im,d,56,90,52)
    d.text((90,70),"Reports & Analytics",font=F(18,True),fill=TEXT)
    d.text((90,100),"Business overview",font=F(13),fill=MUTED)
    card=grad(W-56,90,INDIGO,VIOLET); im.paste(card,(28,140)); d=ImageDraw.Draw(im,'RGBA')
    rr(d,[28,140,W-28,230],18,outline=(255,255,255))
    d.text((46,158),"Total Revenue",font=F(14),fill=(255,255,255,220))
    d.text((46,184),"Rs 1,86,400",font=F(32,True),fill=(255,255,255,255))
    d.text((46,214),"+12.4% vs last month",font=F(12),fill=(255,255,255,200))
    # donut + stat
    rr(d,[28,246,W-28,330],16,fill=SURFACE,outline=BORDER)
    d.arc([46,266,118,338],0,360,fill=BORDER,width=14)
    rr(d,[64,276,78,290],4,fill=INDIGO)
    d.text((140,258),"Active Repairs",font=F(14,True),fill=TEXT)
    d.text((140,286),"37",font=F(26,True),fill=INDIGO)
    d.text((140,318),"7 ready to pickup",font=F(12),fill=MUTED)
    rr(d,[28,346,W-28,436],16,fill=SURFACE,outline=BORDER)
    d.text((46,362),"GST / Charges",font=F(14,True),fill=TEXT)
    d.text((46,390),"Outstanding",font=F(13),fill=MUTED)
    d.text((W-180,388),"Rs 12,600",font=F(18,True),fill=AMBER)
    d.text((46,414),"Paid this month",font=F(13),fill=MUTED)
    d.text((W-180,412),"Rs 74,200",font=F(18,True),fill=GREEN)
    bar_chart(im,d,28,452,W-56,150,[0.4,0.55,0.5,0.72,0.65,0.9,0.8,1.0],["Feb","Mar","Apr","May","Jun","Jul","Aug","Sep"],card=True)
    rr(d,[28,626,W-28,700],16,fill=SURFACE,outline=BORDER)
    d.text((48,649),"B  Export Business Report (PDF)",font=F(15,True),fill=INDIGO)
    d.text((W-58,650),">",font=F(20,True),fill=INDIGO)
    rr(d,[28,714,W-28,788],16,fill=SURFACE,outline=BORDER)
    d.text((48,737),"B  Export CSV / JSON / Backup",font=F(15,True),fill=INDIGO)
    d.text((W-58,738),">",font=F(20,True),fill=INDIGO)
    return im

def settings():
    im=Image.new('RGB',(W,H),BG); d=ImageDraw.Draw(im,'RGBA')
    status_bar(d)
    d.text((28,70),"Settings",font=F(24,True),fill=TEXT)
    rr(d,[28,120,W-28,284],18,fill=SURFACE,outline=BORDER)
    rr(d,[44,140,96,192],14,fill=(237,233,254))
    d.text((56,155),"S",font=F(20,True),fill=INDIGO)
    d.text((110,148),"Saby",font=F(18,True),fill=TEXT)
    d.text((110,178),"City Mobile · +91 98765",font=F(13),fill=MUTED)
    d.line([(44,204),(W-44,204)],fill=BORDER)
    d.text((44,214),"Shop Name",font=F(13),fill=MUTED)
    d.text((W-120,212),"City Mobile",font=F(14,True),fill=TEXT)
    d.text((44,248),"Theme",font=F(13),fill=MUTED)
    d.text((W-120,246),"Dark",font=F(14,True),fill=TEXT)
    rr(d,[28,300,W-28,368],16,fill=SURFACE,outline=BORDER)
    d.text((44,326),"Data & Backup",font=F(15,True),fill=TEXT)
    d.text((W-80,326),">",font=F(18,True),fill=MUTED)
    rr(d,[28,384,W-28,452],16,fill=SURFACE,outline=BORDER)
    d.text((44,410),"Exports",font=F(15,True),fill=TEXT)
    d.text((W-80,410),">",font=F(18,True),fill=MUTED)
    rr(d,[28,468,W-28,536],16,fill=SURFACE,outline=BORDER)
    d.text((44,494),"About & Version",font=F(15,True),fill=TEXT)
    d.text((W-150,492),"v1.0.0",font=F(13,True),fill=MUTED)
    rr(d,[28,552,W-28,620],16,fill=(255,245,245),outline=(254,202,202))
    d.text((44,578),"Danger Zone",font=F(15,True),fill=RED)
    d.text((W-80,578),">",font=F(18,True),fill=RED)
    d.text((28,652),"City Mobile  v1.0.0",font=F(13),fill=MUTED)
    d.text((28,676),"© 2026 Saby · Proprietary License",font=F(12),fill=MUTED)
    return im

def hero():
    # wide banner
    w,h = 1600,500
    im=grad(w,h,INDIGO_D,VIOLET)
    d=ImageDraw.Draw(im,'RGBA')
    # subtle glow circles
    d.ellipse([-150,-150,450,450],fill=(255,255,255,12))
    d.ellipse([1150,150,1750,750],fill=(255,255,255,10))
    logotile(im,d,240,250,180)
    d.text((420,200),"City Mobile",font=F(66,True),fill=(255,255,255,255))
    d.text((424,302),"Premium Mobile Shop Manager",font=F(34),fill=(255,255,255,230))
    d.text((424,380),"Repair · Payment · Recharge · Analytics — all offline-first.",font=F(26),fill=(255,255,255,200))
    rr(d,[424,470,724,560],16,fill=(255,255,255,255))
    d.text((514,515),"Download APK",font=F(26,True),fill=INDIGO_D,anchor="mm")
    rr(d,[748,470,1010,560],16,fill=(255,255,255,30),outline=(255,255,255,120),width=2)
    d.text((882,515),"View Docs",font=F(26,True),fill=(255,255,255,255),anchor="mm")
    # phone mockup
    phx, phy = 1180, 60
    rr(d,[phx-16,phy-16,phx+196,phy+460],36,fill=(15,23,42))
    return im

def commit_screens():
    if not os.path.exists(OUT): os.makedirs(OUT)
    for name,fn in [("splash",splash),("onboarding",onboarding),("dashboard",dashboard),
                    ("customers",customers),("search",search),("repair-detail",repair_detail),
                    ("recharge",recharge),("reports",reports),("settings",settings),("hero",hero)]:
        im=fn()
        if name=="hero":
            im.save(os.path.join(OUT,name+".png")); print("wrote",name); continue
        frame=Image.new('RGB',(W,H+18),(15,23,42))
        # add a home indicator
        inner=im
        frame.paste(inner,(0,4))
        dtoo=ImageDraw.Draw(frame,'RGBA')
        rr(dtoo,[W//2-40,H-16,W//2+40,H-4],8,fill=(255,255,255,255))
        frame.save(os.path.join(OUT,name+".png")); print("wrote",name)

commit_screens()
