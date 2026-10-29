# TEAM OUTLIERS — Theme 08 CivicTech deck (6 slides, hackathon proposal)
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE, MSO_CONNECTOR
from pptx.dml.color import RGBColor
from pptx.oxml.ns import qn
from PIL import Image

NAVY=RGBColor(14,43,82); BLUE=RGBColor(46,98,181); SKY=RGBColor(222,234,249)
PALE=RGBColor(245,248,252); INK=RGBColor(33,43,58); MID=RGBColor(100,112,130)
GREEN=RGBColor(23,117,77); LGREEN=RGBColor(227,243,235)
GOLD=RGBColor(196,138,15); LGOLD=RGBColor(251,244,224)
RED=RGBColor(178,46,56); LRED=RGBColor(251,235,236)
PURPLE=RGBColor(92,70,168); LPURPLE=RGBColor(236,232,248)
WHITE=RGBColor(255,255,255); GREY=RGBColor(214,220,230); DARKGREY=RGBColor(176,184,198)
SHADOW=RGBColor(203,210,222); DNAVY=RGBColor(8,26,52); GOLD2=RGBColor(245,179,1)
FONT='Calibri'; MONO='Courier New'

prs=Presentation(); prs.slide_width=Inches(13.333); prs.slide_height=Inches(7.5)
BLANK=prs.slide_layouts[6]
def slide(): return prs.slides.add_slide(BLANK)
def txt(s,x,y,w,h,text,size=12,color=INK,bold=False,align=PP_ALIGN.LEFT,anchor=MSO_ANCHOR.TOP,italic=False,font=FONT,spacing=None):
    b=s.shapes.add_textbox(Inches(x),Inches(y),Inches(w),Inches(h))
    tf=b.text_frame; tf.word_wrap=True
    tf.margin_left=tf.margin_right=Inches(.03); tf.margin_top=tf.margin_bottom=Inches(.02)
    tf.vertical_anchor=anchor
    p=tf.paragraphs[0]; p.alignment=align
    r=p.add_run(); r.text=text; f=r.font
    f.name=font; f.size=Pt(size); f.bold=bold; f.italic=italic; f.color.rgb=color
    return b
def rich(s,x,y,w,h,items,size=10.5,color=INK,bullet=True,gap=2.5,lh=1.04,font=FONT):
    b=s.shapes.add_textbox(Inches(x),Inches(y),Inches(w),Inches(h))
    tf=b.text_frame; tf.word_wrap=True
    tf.margin_left=tf.margin_right=Inches(.05); tf.margin_top=tf.margin_bottom=Inches(.03)
    for i,it in enumerate(items):
        if isinstance(it,tuple): t,bd,c=it
        else: t,bd,c=it,False,color
        p=tf.paragraphs[0] if i==0 else tf.add_paragraph()
        p.text=('•  ' if bullet else '')+t; p.space_after=Pt(gap); p.line_spacing=lh
        p.font.name=font; p.font.size=Pt(size); p.font.bold=bd; p.font.color.rgb=c
    return b
def box(s,x,y,w,h,fill=WHITE,line=GREY,round_=True,lw=1.0):
    sh=s.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE if round_ else MSO_SHAPE.RECTANGLE,Inches(x),Inches(y),Inches(w),Inches(h))
    try: sh.adjustments[0]=0.08
    except Exception: pass
    sh.fill.solid(); sh.fill.fore_color.rgb=fill; sh.line.color.rgb=line; sh.line.width=Pt(lw)
    sh.shadow.inherit=False
    return sh
def box3d(s,x,y,w,h,fill=WHITE,line=GREY,lw=1.25,off=.05,shadow=SHADOW):
    box(s,x+off,y+off,w,h,shadow,shadow)
    return box(s,x,y,w,h,fill,line,True,lw)
def hcard(s,x,y,w,h,head,items,c=BLUE,hs=11,bs=8.5,off=.05,hh=.34,num=None):
    box(s,x+off,y+off,w,h,SHADOW,SHADOW)
    box(s,x,y,w,h,WHITE,c,True,1.25)
    hb=s.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE,Inches(x),Inches(y),Inches(w),Inches(hh))
    try: hb.adjustments[0]=0.18
    except Exception: pass
    hb.fill.solid(); hb.fill.fore_color.rgb=c; hb.line.color.rgb=c; hb.shadow.inherit=False
    tf=hb.text_frame; tf.word_wrap=False; tf.vertical_anchor=MSO_ANCHOR.MIDDLE
    tf.margin_left=Inches(.12); tf.margin_top=tf.margin_bottom=0
    p=tf.paragraphs[0]; p.alignment=PP_ALIGN.LEFT
    r=p.add_run(); r.text=(f'{num}  ' if num else '')+head
    r.font.name=FONT; r.font.size=Pt(hs); r.font.bold=True; r.font.color.rgb=WHITE
    if items: rich(s,x+.10,y+hh+.05,w-.20,h-hh-.12,items,bs)
def chip(s,x,y,w,text,fill=NAVY,fg=WHITE,size=9.5,h=.27):
    sh=box(s,x,y,w,h,fill,fill)
    tf=sh.text_frame; tf.word_wrap=False; tf.margin_left=tf.margin_right=Inches(.02)
    tf.margin_top=tf.margin_bottom=0; tf.vertical_anchor=MSO_ANCHOR.MIDDLE
    p=tf.paragraphs[0]; p.alignment=PP_ALIGN.CENTER
    r=p.add_run(); r.text=text; r.font.name=FONT; r.font.size=Pt(size); r.font.bold=True; r.font.color.rgb=fg
    return sh
def arrow(s,x1,y1,x2,y2,color=MID,w=1.75,dash=False):
    ln=s.shapes.add_connector(MSO_CONNECTOR.STRAIGHT,Inches(x1),Inches(y1),Inches(x2),Inches(y2))
    ln.line.color.rgb=color; ln.line.width=Pt(w)
    le=ln.line._get_or_add_ln()
    he=le.makeelement(qn('a:tailEnd'),{'type':'triangle','w':'med','len':'med'}); le.append(he)
    if dash:
        d=le.makeelement(qn('a:prstDash'),{'val':'dash'}); le.insert(0,d)
    return ln
def code_panel(s,x,y,w,h,lines,fs=10):
    box3d(s,x,y,w,h,NAVY,NAVY)
    b=s.shapes.add_textbox(Inches(x+.12),Inches(y+.08),Inches(w-.24),Inches(h-.16))
    tf=b.text_frame; tf.word_wrap=True
    for i,l in enumerate(lines):
        p=tf.paragraphs[0] if i==0 else tf.add_paragraph()
        p.text=l; p.space_after=Pt(1.5)
        p.font.name=MONO; p.font.size=Pt(fs); p.font.bold=True
        p.font.color.rgb=RGBColor(170,220,255) if '=' in l else WHITE
def title_bar(s,text,kicker):
    txt(s,.58,.28,9.5,.28,kicker,10.5,GOLD,True)
    txt(s,.56,.56,11.6,.55,text,24,NAVY,True)
    b=box(s,.58,1.14,1.05,.045,GOLD,GOLD,False)
    chip(s,11.1,.30,1.85,'TEAM OUTLIERS',BLUE,WHITE,9,.28)
def footer(s,n):
    txt(s,8.6,7.18,4.2,.2,'TEAM OUTLIERS • THEME 08 • CIVICTECH & SMART GOVERNANCE',7.5,MID,False,PP_ALIGN.RIGHT)
    chip(s,.3,7.16,.35,str(n),NAVY,WHITE,8.5,.22)

# ============ SLIDE 1 — TITLE (white, creative scan-frame cover) ============
s=slide()
def para(x,y,w,h,fill,adj=.18):
    sh=s.shapes.add_shape(MSO_SHAPE.PARALLELOGRAM,Inches(x),Inches(y),Inches(w),Inches(h))
    try: sh.adjustments[0]=adj
    except Exception: pass
    sh.fill.solid(); sh.fill.fore_color.rgb=fill; sh.line.fill.background(); sh.shadow.inherit=False
    return sh
# SEVA frame
box(s,0,0,13.333,.30,NAVY,NAVY,False)
box(s,0,.30,13.333,.055,GOLD,GOLD,False)
box(s,0,7.2,13.333,.30,NAVY,NAVY,False)
box(s,0,7.145,13.333,.055,GOLD,GOLD,False)
# pastel corner bands
para(-2.4,6.62,5.4,.40,SKY)
para(-1.8,6.14,3.6,.40,LGOLD)
para(9.6,.50,6.2,.40,SKY)
para(11.2,.98,4.6,.40,LPURPLE)
# corner ornaments: double L-brackets + colour dots
box(s,.5,.62,1.2,.055,GOLD,GOLD,False); box(s,.5,.62,.055,1.2,GOLD,GOLD,False)
box(s,.66,.78,.85,.04,NAVY,NAVY,False); box(s,.66,.78,.04,.85,NAVY,NAVY,False)
box(s,11.63,6.83,1.2,.055,GOLD,GOLD,False); box(s,12.78,5.68,.055,1.2,GOLD,GOLD,False)
box(s,11.93,6.67,.85,.04,NAVY,NAVY,False); box(s,12.62,5.98,.04,.73,NAVY,NAVY,False)
for j,c in enumerate([BLUE,GOLD,GREEN]):
    d=s.shapes.add_shape(MSO_SHAPE.OVAL,Inches(.62+j*.22),Inches(2.05),Inches(.11),Inches(.11))
    d.fill.solid(); d.fill.fore_color.rgb=c; d.line.fill.background(); d.shadow.inherit=False
    d2=s.shapes.add_shape(MSO_SHAPE.OVAL,Inches(12.47),Inches(4.35+j*.22),Inches(.11),Inches(.11))
    d2.fill.solid(); d2.fill.fore_color.rgb=c; d2.line.fill.background(); d2.shadow.inherit=False
# proposal chip + theme line
chip(s,4.92,.70,3.5,'HACKATHON BUILD PROPOSAL',GOLD,WHITE,10,.34)
txt(s,1.17,1.22,11.0,.34,'THEME 08  •  CIVICTECH, PUBLIC TRANSPARENCY & SMART GOVERNANCE',13,BLUE,True,PP_ALIGN.CENTER)
# ---- centrepiece: the coin inside a camera scan-frame ----
box3d(s,5.47,1.66,2.40,1.98,WHITE,SKY)
fb=[(5.63,1.82),(7.51,1.82),(5.63,3.30),(7.51,3.30)]
L=.30; T=.035
box(s,fb[0][0],fb[0][1],L,T,GOLD,GOLD,False); box(s,fb[0][0],fb[0][1],T,L,GOLD,GOLD,False)
box(s,fb[1][0]-L+.2,fb[1][1],L,T,GOLD,GOLD,False); box(s,fb[1][0]+.2-T,fb[1][1],T,L,GOLD,GOLD,False)
box(s,fb[2][0],fb[2][1]+.2-T,L,T,GOLD,GOLD,False); box(s,fb[2][0],fb[2][1]-L+.2,T,L,GOLD,GOLD,False)
box(s,fb[3][0]-L+.2,fb[3][1]+.2-T,L,T,GOLD,GOLD,False); box(s,fb[3][0]+.2-T,fb[3][1]-L+.2,T,L,GOLD,GOLD,False)
try:
    s.shapes.add_picture('/home/user/assets/coin10_t.png',Inches(6.195),Inches(2.06),Inches(.95),Inches(.95))
except Exception: pass
chip(s,6.02,3.16,1.30,'Ø 27.00 mm',LGOLD,GOLD,8.5,.26)
# story chips either side of the frame
chip(s,2.47,2.46,2.15,'ANY PHONE CAMERA',BLUE,WHITE,9.5,.40)
arrow(s,4.72,2.66,5.40,2.66,NAVY,2.5)
arrow(s,7.94,2.66,8.62,2.66,NAVY,2.5)
chip(s,8.68,2.46,2.30,'MILLIMETRE VERDICT',GREEN,WHITE,9.5,.40)
# wordmark with gold 08
wb=s.shapes.add_textbox(Inches(1.17),Inches(3.82),Inches(11.0),Inches(.95))
wtf=wb.text_frame; wtf.word_wrap=True
wp=wtf.paragraphs[0]; wp.alignment=PP_ALIGN.CENTER
r1=wp.add_run(); r1.text='TEAM OUTLIERS'; r1.font.name=FONT; r1.font.size=Pt(50); r1.font.bold=True; r1.font.color.rgb=NAVY
# millimetre-ruler motif
box(s,4.67,4.92,4.0,.022,NAVY,NAVY,False)
for i in range(17):
    tx=4.67+i*0.25
    th=.15 if i%4==0 else .08
    box(s,tx,4.92-th,.022,th,GOLD if i%4==0 else NAVY,GOLD if i%4==0 else NAVY,False)
txt(s,4.17,4.96,.5,.2,'0',7.5,MID,False,PP_ALIGN.RIGHT)
txt(s,8.72,4.96,.8,.2,'27 mm',7.5,MID,False)
# tagline
txt(s,.97,5.18,11.4,.4,'PakkaCheck — tamper-proof Legal-Metrology enforcement for a government that wins',15.5,BLUE,True,PP_ALIGN.CENTER)
txt(s,1.67,5.62,10.0,.3,'A ₹10 coin + one phone camera = millimetre-accurate, court-defensible consumer protection',11.5,MID,False,PP_ALIGN.CENTER)
# focus-area chips
fa=[('PROJECT TRACKING',BLUE),('WELFARE ACCESS',PURPLE),('ACCOUNTABILITY',GREEN),('PUBLIC UTILITIES',GOLD),('CITIZEN TRUST',RED)]
tot=sum((.32+len(t)*.082) for t,_ in fa)+4*.22
cx=(13.333-tot)/2
for t,c in fa:
    w=.32+len(t)*.082
    chip(s,cx,6.08,w,t,c,WHITE,9,.34); cx+=w+.22
txt(s,1.67,6.64,10.0,.3,'J.C. Bose University of Science & Technology, YMCA • Faridabad',11.5,NAVY,True,PP_ALIGN.CENTER)

# ============ SLIDE 2 — PROBLEM ============
s=slide()
title_bar(s,'The problem — slow, manual checks that fail in court','01 • PROBLEM')
rr=s.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE,Inches(.58),Inches(1.46),Inches(12.2),Inches(.92))
try: rr.adjustments[0]=.14
except Exception: pass
rr.fill.solid(); rr.fill.fore_color.rgb=LRED; rr.line.color.rgb=RED; rr.line.width=Pt(1.5); rr.shadow.inherit=False
chip(s,.82,1.30,1.95,'THE REAL PROBLEM',RED,WHITE,9,.30)
txt(s,.86,1.60,11.7,.72,'Legal Metrology officers are the government inspectors who check the MRP, weight and dates printed on packets. Checking one packet takes them 8–10 minutes by hand — a single shop holds thousands — so most packets are never checked at all, and the few cases filed take months and still fall in court.',11,INK,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
# officer case timeline — six slow steps
txt(s,.58,2.46,8.0,.26,'HOW ONE CASE MOVES TODAY — SIX SLOW STEPS',11,RED,True)
steps=[('Complaint arrives','a consumer complains; the officer travels to the shop with papers','DAYS LOST',RED),
       ('Check by hand','each packet is measured with a steel ruler, matched against the law book','8–10 MIN / PACKET',GOLD),
       ('Paper notes','readings and photos are recorded in a notebook by hand','EASY TO DISPUTE',PURPLE),
       ('Re-typed at office','the same notes are typed again into government registers','DAYS LATER',BLUE),
       ('Case file built','evidence is gathered and assembled manually for the court',' TAKES WEEKS',NAVY),
       ('Challenged in court','the seller\u2019s lawyer questions the photos and the method','CASE OFTEN LOST',RED)]
CW=1.92; GAP=.14
for i,(hh,d,t,c) in enumerate(steps):
    x=.58+i*(CW+GAP)
    box3d(s,x,2.72,CW,1.40,WHITE,c)
    chip(s,x+.08,2.82,.34,str(i+1),c,WHITE,9,.26)
    txt(s,x+.47,2.79,CW-.5,.4,hh,9.5,c,True)
    txt(s,x+.09,3.20,CW-.18,.56,d,7.5,INK)
    chip(s,x+.08,3.76,CW-.16,t,PALE,c,7,.24)
    if i<5: arrow(s,x+CW+.005,3.42,x+CW+GAP-.005,3.42,NAVY,2)
# three systemic gaps
g=[('CITIZENS PAY THE PRICE',['Undersized MRP & missing declarations mislead shoppers daily','Charging above printed MRP is routine in small retail','Expiry & origin facts printed too small to read — or absent','No way for a citizen to verify a pack or challenge a verdict'],RED),
   ('OFFICERS ARE OUTNUMBERED',['One officer covers thousands of retail points','Minutes per pack means most shelves are never checked','Skill & method vary officer to officer — so do outcomes','Only tool in hand is a steel ruler — trust, not proof'],GOLD),
   ('THE STATE CANNOT PROVE IT',['Paper evidence breaks chain-of-custody in court','No measurement traceability behind any reading','Weak case files collapse — compounding revenue leaks away','Violators walk; honest sellers lose faith in the system'],NAVY)]
for i,(hh,itms,c) in enumerate(g):
    hcard(s,.58+i*4.12,4.28,3.95,1.90,hh,itms,c,10.5,9.5)
box(s,.58,6.34,12.2,.64,SKY,NAVY)
txt(s,.78,6.42,11.8,.48,'The gap (Theme 08): the government has no fast, tamper-proof way to check shops and prove violations — so enforcement cannot be tracked, audited or trusted.',11.5,NAVY,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
footer(s,2)

# ============ SLIDE 3 — SOLUTION ============
s=slide()
title_bar(s,'The solution — one photo does the whole job','02 • SOLUTION')
box(s,.58,1.36,12.2,.86,LGREEN,GREEN)
txt(s,.78,1.43,11.8,.74,'PakkaCheck is the mobile app we will build at the hackathon. The officer keeps any ₹10 coin beside the packet and takes one photo — the app uses the coin\u2019s fixed 27 mm size to measure the printed text in millimetres, checks it against the law automatically, and produces a sealed, court-ready report on the spot.',11,INK,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
txt(s,.58,2.32,12.0,.26,'WHAT THE APP DOES IN ONE SCAN — FIVE AUTOMATIC STEPS',11,GREEN,True)
sol=[('1','SCAN','take one photo of the packet with a ₹10 coin beside it',BLUE),
     ('2','MEASURE','the coin\u2019s known 27 mm size turns the photo into exact millimetre readings',PURPLE),
     ('3','VERDICT','the app checks every reading against the legal size rules — pass or fail',GOLD),
     ('4','SEAL','the photo is locked with time, place & a digital fingerprint — cannot be edited',RED),
     ('5','ACT','the report files itself and appears on the department dashboard instantly',GREEN)]
CW=2.30; GAP=.16
for i,(n,hh,d,c) in enumerate(sol):
    x=.58+i*(CW+GAP)
    box3d(s,x,2.60,CW,1.22,WHITE,c)
    chip(s,x+.09,2.70,.36,n,c,WHITE,10,.28)
    txt(s,x+.52,2.67,CW-.6,.3,hh,12,c,True)
    txt(s,x+.10,3.06,CW-.2,.66,d,8,INK)
    if i<4: arrow(s,x+CW+.005,3.21,x+CW+GAP-.005,3.21,NAVY,2.25)
# before/after speed table
txt(s,.58,3.92,8.0,.26,'BEFORE vs AFTER — HOW FAST GOVERNMENT WORK BECOMES',11,NAVY,True)
rows=[('Checking one packet','8–10 minutes by hand','under 2 minutes, measured & cited',None),
      ('Evidence record','notebook + loose photos','tamper-proof digital report, auto-filed',None),
      ('Case preparation','weeks of manual assembly','ready the moment the scan ends',None),
      ('Supervision','monthly paper registers','live dashboard — every check visible instantly',None),
      ('Citizen visibility','none','public verdict lookup builds trust',None)]
yb=4.18
box(s,.58,yb,12.2,.40,NAVY,NAVY,False)
txt(s,.78,yb+.06,3.1,.3,'GOVERNMENT TASK',10,WHITE,True)
txt(s,3.98,yb+.06,4.2,.3,'TODAY',10,RGBColor(255,170,170),True)
txt(s,8.48,yb+.06,4.2,.3,'WITH PAKKACHECK',10,RGBColor(150,230,180),True)
for i,(a,bq,c,_) in enumerate(rows):
    y=yb+.40+i*.43
    box(s,.58,y,12.2,.43,WHITE if i%2 else PALE,GREY,False,.75)
    txt(s,.78,y+.07,3.1,.3,a,9.5,NAVY,True)
    txt(s,3.98,y+.07,4.3,.3,bq,9.5,RED)
    txt(s,8.48,y+.07,4.2,.3,c,9.5,GREEN,True)
arrow(s,8.18,yb+.84,8.44,yb+.84,GREEN,2.5)
arrow(s,8.18,yb+1.70,8.44,yb+1.70,GREEN,2.5)
box(s,.58,6.76,12.2,.38,LGREEN,GREEN)
txt(s,.78,6.80,11.8,.3,'Design target: an officer checks 4–5× more shops in a day — and every verdict is strong enough to stand in court.',10.5,GREEN,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
footer(s,3)

# ============ SLIDE 3B — INNOVATION ============
s=slide()
title_bar(s,'Why has no one done this? — the innovation','03 • INNOVATION')
# head-to-head table
txt(s,.58,1.40,12.1,.3,'A packet can be checked three ways today — by hand, with an ordinary scanner app, or with PakkaCheck. Here is what each one can actually do:',10.5,MID,False)
rows=[('Can it measure?','steel ruler, reading noted on paper','no — it only reads text','measures in millimetres using the coin — maths saved'),
      ('Does it know the law?','rules remembered by the officer','no legal rules inside','legal size rules applied automatically'),
      ('Is the proof tamper-proof?','loose photos, easy to question','gallery images, easy to edit','digital fingerprint + GPS + time on every photo'),
      ('Does it survive court?','often collapses on method','never designed for court','built for India\u2019s digital-evidence law (BSA 2023)'),
      ('What does it cost?','manpower-bound','—','zero — any phone + any ₹10 coin')]
yb=1.80
box(s,.58,yb,12.2,.42,NAVY,NAVY,False)
txt(s,.78,yb+.07,2.6,.3,'CAPABILITY',10,WHITE,True)
txt(s,3.46,yb+.07,2.9,.3,'MANUAL INSPECTION',10,RGBColor(255,170,170),True)
txt(s,6.54,yb+.07,2.7,.3,'GENERIC SCANNER APPS',10,RGBColor(214,220,230),True)
txt(s,9.42,yb+.07,3.2,.3,'PAKKACHECK',10,RGBColor(150,230,180),True)
for i,(a,b,c,d) in enumerate(rows):
    y=yb+.42+i*.47
    box(s,.58,y,12.2,.47,WHITE if i%2 else PALE,GREY,False,.75)
    txt(s,.78,y+.09,2.6,.3,a,9.5,NAVY,True)
    txt(s,3.46,y+.09,2.9,.3,b,9,RED)
    txt(s,6.54,y+.09,2.7,.3,c,9,MID)
    txt(s,9.42,y+.09,3.2,.3,d,9,GREEN,True)
# why nobody built it
txt(s,.58,4.66,8.0,.26,'WHY THIS WAS LEFT ON THE TABLE',11,NAVY,True)
wn=[('THE MISSING TRICK',['Everyone chased depth sensors, AR kits & lab gear for measurement','Nobody noticed a statutory-specification coin is a certified ruler','The reference object was already in every pocket — for ₹10'],BLUE),
    ('TWO WORLDS APART',['People who build CV apps never read the Legal Metrology rulebook','Inspectors who know Rule 7 by heart don\u2019t build apps','The innovation lives exactly in the gap between the two domains'],PURPLE),
    ('EVIDENCE AS AN AFTERTHOUGHT',['Scanner apps stop at reading the label text','Surviving a courtroom was never their design goal','PakkaCheck starts from the courtroom and works backwards'],GREEN)]
for i,(hh,itms,c) in enumerate(wn):
    hcard(s,.58+i*4.12,4.92,3.95,1.62,hh,itms,c,10,8.5)
box(s,.58,6.64,12.2,.48,LGOLD,GOLD)
txt(s,.78,6.69,11.8,.38,'Three ordinary things — a coin, a camera and a hash — combined where nobody was looking: inside the evidence rules of the courtroom.',11,NAVY,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
footer(s,4)

# ============ SLIDE 4 — ARCHITECTURE ============
s=slide()
title_bar(s,'Conceptual architecture — three trust zones','04 • ARCHITECTURE')
def para2(x,y,w,h,fill,line,adj=.10,lw=1.4):
    sh=s.shapes.add_shape(MSO_SHAPE.PARALLELOGRAM,Inches(x),Inches(y),Inches(w),Inches(h))
    try: sh.adjustments[0]=adj
    except Exception: pass
    sh.fill.solid(); sh.fill.fore_color.rgb=fill; sh.line.color.rgb=line; sh.line.width=Pt(lw)
    sh.shadow.inherit=False
def platform(y,name,c,fillc,edgec,nodes,tech):
    para2(1.00,y+.13,7.85,1.30,edgec,edgec)
    para2(.90,y,7.85,1.30,fillc,c)
    chip(s,1.52,y+.08,2.60,name,c,WHITE,8.5,.26)
    txt(s,4.45,y+.095,4.05,.22,tech,7.5,MID,True,PP_ALIGN.RIGHT)
    n=len(nodes); gap=.10; bw=(6.95-(n-1)*gap)/n
    for i,nd in enumerate(nodes):
        x=1.42+i*(bw+gap)
        box(s,x+.03,y+.47+.03,bw,.66,edgec,edgec)
        bx=box(s,x,y+.47,bw,.66,WHITE,c,True,1.1)
        tf=bx.text_frame; tf.word_wrap=True; tf.vertical_anchor=MSO_ANCHOR.MIDDLE
        tf.margin_left=tf.margin_right=Inches(.02)
        p=tf.paragraphs[0]; p.alignment=PP_ALIGN.CENTER
        r=p.add_run(); r.text=nd; r.font.name=FONT; r.font.size=Pt(7.5); r.font.bold=True; r.font.color.rgb=NAVY
EDGE_B=RGBColor(176,198,232); EDGE_P=RGBColor(200,190,228); EDGE_G=RGBColor(178,214,196)
platform(1.50,'1 · FIELD — OFFICER PHONE',BLUE,SKY,EDGE_B,
         ['Guided capture','On-device detector','OCR Lat+Dev','₹10 calibration','Rule engine','Offline queue'],
         'works with ZERO network — by design')
platform(3.28,'2 · TRUSTED GOV EDGE',PURPLE,LPURPLE,EDGE_P,
         ['Auth & roles','Signed uploads','Idempotent sync','Hash verification','Task dispatch'],
         'serverless edge — no procurement to pilot')
platform(5.06,'3 · TRANSPARENCY LAYER',GREEN,LGREEN,EDGE_G,
         ['Sealed audit store','Control-room dashboard','GPS compliance map','Citizen verify portal','Open statistics'],
         'accountability visible to state AND citizen')
def flow(x,y1,y2,n,lab):
    arrow(s,x,y1,x,y2,NAVY,2)
    chip(s,x-.33,(y1+y2)/2-.11,.24,n,GOLD,WHITE,8,.22)
    txt(s,x+.10,(y1+y2)/2-.115,2.4,.22,lab,7.5,INK,True)
flow(2.60,2.93,3.26,'1','sealed audit JSON')
flow(5.60,2.93,3.26,'2','hash-locked photos')
flow(2.60,4.71,5.04,'3','verified case record')
flow(5.60,4.71,5.04,'4','map pin + public stats')
arrow(s,8.42,5.04,8.42,4.73,GREEN,2,True)
chip(s,8.09,4.80,.24,'5',GOLD,WHITE,8,.22)
txt(s,6.92,4.56,2.05,.2,'tasks back to field officers',7,GREEN,True,PP_ALIGN.RIGHT)
hcard(s,9.30,1.50,3.48,2.30,'ARCHITECTURE GUARANTEES',[
 'Offline-first — a scan never needs signal',
 'Tamper-evident — hash chain lens → court',
 'Transparent — citizens see what the state sees',
 'Serverless — pilot to district with no new hardware',
 'Open formats — no vendor lock-in, ever'],NAVY,10.5,8.5)
hcard(s,9.30,3.96,3.48,1.42,'THEME-08 FIT',[
 'Accountability: every verdict auditable',
 'Citizen trust: public verification portal',
 'Public utilities: honest retail infrastructure'],GREEN,10.5,8.5)
hcard(s,9.30,5.54,3.48,1.14,'HACKATHON SCOPE',[
 'Zones 1 & 2 fully working MVP',
 'Zone 3: dashboard + verify-portal demo'],GOLD,10.5,8.5)
txt(s,.90,6.52,8.0,.24,'Arrows are signed, versioned data contracts — not decoration. Every hop is logged and auditable.',8.5,MID,True)
footer(s,5)

# ============ SLIDE 5 — WORKING + COIN MATHS ============
s=slide()
title_bar(s,'Working principle — the ₹10-coin ruler','05 • HOW IT WORKS')
steps6=[('1','Frame the pack','any ₹10 coin placed beside the declaration face',BLUE),
        ('2','Detect & lock','AI finds coin + MRP + net-qty text regions',PURPLE),
        ('3','Calibrate','27.00 mm coin diameter → exact mm-per-pixel scale',GOLD),
        ('4','Measure','every statutory letter-height read in millimetres',GREEN),
        ('5','Judge','observed vs required — rulebook applied per section',RED),
        ('6','Seal & file','hash + GPS + timestamp → dossier ready for court',NAVY)]
CW=1.92; GAP=.14
for i,(n,h,d,c) in enumerate(steps6):
    x=.58+i*(CW+GAP)
    box3d(s,x,1.42,CW,1.30,WHITE,c)
    chip(s,x+.08,1.52,.34,n,c,WHITE,9,.26)
    txt(s,x+.47,1.49,CW-.5,.3,h,9.5,c,True)
    txt(s,x+.09,1.88,CW-.18,.76,d,8,INK)
    if i<5: arrow(s,x+CW+.005,2.07,x+CW+GAP-.005,2.07,NAVY,2)
# coin math
txt(s,.58,2.94,4.2,.26,'THE COIN MATHS — WHY IT IS COURT-PROOF',11,NAVY,True)
code_panel(s,.58,3.22,4.05,1.95,[
 'D_ref   = 27.00 mm  (RBI spec)',
 'd_coin  = 193.3 px  (detected)',
 'scale   = 27.00 / 193.3',
 '        = 0.13968 mm/px',
 'h_mm    = h_px x scale',
 'ex: 21.0 px -> 2.93 mm'],10)
try:
    s.shapes.add_picture('/home/user/assets/coin10_t.png',Inches(11.33),Inches(4.42),Inches(.72),Inches(.72))
except Exception: pass
# measurement trace
txt(s,4.95,2.94,5.2,.26,'MEASUREMENT TRACE — PIXELS TO LEGAL VERDICT',11,NAVY,True)
tr=[('Coin ROI','193.3 px',BLUE),('Scale','0.1397 mm/px',PURPLE),('MRP text','21.0 px',GOLD),('Height','2.93 mm',GREEN),('Verdict','vs Table-I',RED)]
for i,(a,b,c) in enumerate(tr):
    x=4.95+i*1.10
    box3d(s,x,3.26,1.00,.86,WHITE,c)
    txt(s,x+.03,3.33,.94,.24,a,7.5,c,True,PP_ALIGN.CENTER)
    txt(s,x+.03,3.58,.94,.48,b,8,NAVY,True,PP_ALIGN.CENTER)
    if i<4: arrow(s,x+1.005,3.69,x+1.095,3.69,NAVY,1.75)
# decision band
txt(s,4.95,4.30,5.0,.24,'BOUNDARY-HONEST VERDICTS',10,GOLD,True)
gx,gy,gw=4.95,4.58,5.4
seg=[(0,.38,RED,'FAIL'),(.38,.24,GOLD,'OFFICER REVIEW'),(.62,.38,GREEN,'PASS')]
for a2,wd,c,lab in seg:
    box(s,gx+a2*gw,gy,wd*gw,.34,c,c,False)
    txt(s,gx+a2*gw,gy+.06,wd*gw,.22,lab,8,WHITE,True,PP_ALIGN.CENTER)
txt(s,gx,gy+.40,5.4,.22,'±0.30 mm guard band at the legal limit → no unstable verdicts, no lawyer attacks on borderline readings',8,MID)
hcard(s,10.62,2.94,2.16,2.30,'ANY ₹10 COIN — FREE',[
 'Bimetallic Ø 27.00 mm — RBI standard',
 'In every pocket in India',
 'Zero hardware cost',
 'Ring-ratio check rejects wrong coins'],GOLD,9.5,8)
# worked legal example — maths meets the rulebook
box3d(s,.58,5.34,6.0,.94,WHITE,GREEN)
txt(s,.70,5.42,5.8,.22,'WORKED EXAMPLE — ONE MRP READING, START TO VERDICT',9.5,GREEN,True)
txt(s,.70,5.66,5.78,.58,'The law (Rule 7, Table-I) says: on packets weighing 200 grams or less, printed digits must be at least 2.00 mm tall. PakkaCheck measured 2.93 mm → PASS, with a +0.93 mm margin written into the dossier.',8.5,INK)
# what the sealed record stores
box3d(s,6.74,5.34,6.04,.94,WHITE,PURPLE)
txt(s,6.86,5.42,5.8,.22,'SEALED EVIDENCE RECORD — WHAT TRAVELS TO COURT',9.5,PURPLE,True)
rec=['coin px','scale','mm readings','rule refs','GPS','UTC time','device','SHA-256']
rx=6.88
for t in rec:
    w=.16+len(t)*.062
    chip(s,rx,5.72,w,t,LPURPLE,PURPLE,7.5,.26); rx+=w+.08
txt(s,6.86,6.02,5.8,.2,'One record = photo + maths + law + location + integrity seal, generated in a single tap.',7.5,MID)
box(s,.58,6.42,12.2,.60,LGOLD,GOLD)
txt(s,.78,6.49,11.8,.46,'Hackathon demo plan: live scan on stage → millimetre read-out → instant rulebook verdict → sealed dossier on the dashboard. Built start-to-finish during the event.',10.5,INK,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
footer(s,6)

# ============ SLIDE 6 — LOSE→WIN + IMPACT ============
s=slide()
title_bar(s,'From losing cases to winning them','06 • IMPACT')
hcard(s,.58,1.38,5.65,2.30,'WHY THE STATE LOSES TODAY',[
 'No measurement traceability — \u201chow was 2.9 mm read?\u201d goes unanswered',
 'Paper chain-of-custody breaks between shelf and courtroom',
 'Photos challenged as edited, undated or unlocated',
 'Method varies officer to officer — defence exploits inconsistency',
 'Delays: by the hearing, the stock, shelf and witnesses are gone','Each collapsed case teaches violators that the odds favour them'],RED,11,10)
hcard(s,7.10,1.38,5.65,2.30,'HOW PAKKACHECK MAKES THE STATE WIN',[
 'Every reading carries its full maths: coin px → scale → mm, in the record',
 'SHA-256 hash chain: any edited pixel breaks the seal — provably',
 'GPS + timestamp + device ID bound into each photograph',
 'One standard method for every officer — same pack, same verdict',
 'Case file exists the moment the scan ends — zero decay of evidence','Every verdict publicly checkable — accountability by default'],GREEN,11,10)
arrow(s,6.33,2.40,7.00,2.40,GOLD,4)
chip(s,6.23,2.59,.9,'FLIP',GOLD,WHITE,9,.3)
box(s,.58,3.84,12.2,.52,LGOLD,GOLD)
txt(s,.78,3.90,11.8,.4,'The courtroom question changes from \u201ccan the officer prove it?\u201d to \u201ccan the violator disprove mathematics?\u201d',11.5,NAVY,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
# who wins what
txt(s,.58,4.50,8.0,.26,'WHO WINS WHEN EVIDENCE BECOMES MATHEMATICS',11,NAVY,True)
imp=[('CITIZEN',['Scans any pack, sees the verdict','Complaints backed by data, not anger','No more silent overcharging at MRP','Trust in the shelf returns'],BLUE),
     ('FIELD OFFICER',['2-minute audits, zero paperwork','Walks into court with sealed maths','Judged by coverage, not luck','Reputation backed by sealed records'],PURPLE),
     ('THE STATE',['Cases that stick — penalties & compounding actually collected','Live district-wise enforcement map','Deterrence rises with the win-rate','Policy built on real shelf data'],GREEN),
     ('HONEST SELLER',['Compliant shelf proven in minutes','Cheating competitors lose their edge','Verified-compliant status wins customers','One fair standard for everyone'],GOLD)]
for i,(hh,itms,c) in enumerate(imp):
    hcard(s,.58+i*3.10,4.76,2.95,1.76,hh,itms,c,9.5,8.5)
box(s,.58,6.64,12.2,.46,SKY,NAVY)
txt(s,.78,6.69,11.8,.36,'Scale path (design projection): one pilot district at the hackathon demo → every inspector in the state → open national verdict data.',10,NAVY,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
footer(s,7)

# ============ SLIDE 7 — SOURCES & STANDARDS ============
s=slide()
title_bar(s,'Sources & standards — every claim traceable','07 • REFERENCES')
srcs=[('LAW',['Legal Metrology Act, 2009 — offences, penalties & powers of inspection; §36 compounding of offences (indiacode.nic.in)',
              'Legal Metrology (Packaged Commodities) Rules, 2011 — Rule 6 mandatory declarations; Rule 7 + Table-I minimum letter-heights; Rule 9 manner of declaration; Rule 18(2) MRP overcharging (consumeraffairs.nic.in)',
              'Bharatiya Sakshya Adhiniyam, 2023 — §61–63: admissibility & certification of electronic records, the legal doorway for sealed digital evidence'],NAVY),
      ('STANDARDS',['Reserve Bank of India — ₹10 bimetallic coin specification: Ø 27.00 mm, the fixed physical reference (rbi.org.in)',
              'GS1 General Specifications — GTIN / EAN-13 barcode identity for product lookup (gs1.org)',
              'NIST FIPS 180-4 — SHA-256 Secure Hash Standard used for tamper-evident evidence seals (nist.gov)','OIML R 87 — international guidance on quantity of product in prepackages (oiml.org)'],BLUE),
      ('TECHNOLOGY',['Google ML Kit Text Recognition v2 — on-device OCR, Latin + Devanagari scripts (developers.google.com/ml-kit)',
              'Ultralytics YOLO + TensorFlow Lite — real-time on-device coin & label detection (docs.ultralytics.com)',
              'Serverless edge compute + key-value storage — pilot infrastructure with zero hardware procurement','OpenStreetMap — base layer for the public district compliance map (openstreetmap.org)'],GREEN),
      ('CONTEXT',['Department of Consumer Affairs — Legal Metrology enforcement & compounding framework (doca.gov.in)',
              '\u201cJago Grahak Jago\u201d — national consumer-awareness programme (consumeraffairs.nic.in)',
              'Open Food Facts — open GTIN product reference database for pack lookup (openfoodfacts.org)','National Consumer Helpline — citizen complaint channel the verify portal can feed (consumerhelpline.gov.in)'],GOLD)]
for i,(hh,itms,c) in enumerate(srcs):
    x=.58+(i%2)*6.2; y=1.44+(i//2)*2.46
    box3d(s,x,y,6.0,2.30,WHITE,c)
    chip(s,x+.12,y+.14,1.42,hh,c,WHITE,9,.30)
    rich(s,x+.14,y+.54,5.72,1.70,itms,9,INK,True,2.5,1.04)
box(s,.58,6.46,12.2,.50,LGOLD,GOLD)
txt(s,.78,6.52,11.8,.38,'Every number and rule cited in this proposal traces to a public, citable source — the same discipline PakkaCheck will bring to every piece of evidence it seals.',10.5,NAVY,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
footer(s,8)

prs.save('/home/user/civictech/TeamOutliers_Theme08_CivicTech.pptx')
print('saved')
