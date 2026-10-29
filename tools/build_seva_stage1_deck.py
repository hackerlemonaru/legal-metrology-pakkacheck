# SEVA FIRST 2026 — Stage-1 deck v3 (deep redesign pass)
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE, MSO_CONNECTOR
from pptx.dml.color import RGBColor
from pptx.oxml.ns import qn
from PIL import Image
from pathlib import Path

ROOT=Path('/home/user'); OUT=ROOT/'seva_submission'; OUT.mkdir(exist_ok=True)
TEMPLATE=ROOT/'official_seva_template.pptx'
PPTX=OUT/'SEVA_FIRST_2026_Team_Outliers_Stage1.pptx'

NAVY=RGBColor(14,43,82); BLUE=RGBColor(46,98,181); SKY=RGBColor(222,234,249)
PALE=RGBColor(245,248,252); INK=RGBColor(33,43,58); MID=RGBColor(100,112,130)
GREEN=RGBColor(23,117,77); LGREEN=RGBColor(227,243,235)
GOLD=RGBColor(196,138,15); LGOLD=RGBColor(251,244,224)
RED=RGBColor(178,46,56); LRED=RGBColor(251,235,236)
PURPLE=RGBColor(92,70,168); LPURPLE=RGBColor(236,232,248)
WHITE=RGBColor(255,255,255); GREY=RGBColor(214,220,230); DARKGREY=RGBColor(176,184,198)
SHADOW=RGBColor(203,210,222)
FONT='Calibri'; MONO='Courier New'
prs=Presentation(str(TEMPLATE))

def rm(shape): shape._element.getparent().remove(shape._element)
def clean(slide):
    for sh in list(slide.shapes):
        if getattr(sh,'is_placeholder',False) and sh.placeholder_format.type in (2,7):
            rm(sh)
def title(slide,text,size=24):
    done=False
    for sh in slide.shapes:
        if getattr(sh,'is_placeholder',False) and sh.placeholder_format.type in (1,3):
            sh.left,sh.top,sh.width,sh.height=Inches(.55),Inches(.92),Inches(12.3),Inches(.52)
            tf=sh.text_frame; tf.clear(); tf.word_wrap=False
            p=tf.paragraphs[0]; r=p.add_run(); r.text=text
            r.font.name=FONT; r.font.size=Pt(size); r.font.bold=True; r.font.color.rgb=NAVY
            done=True; break
    if not done: txt(slide,.55,.92,12.3,.5,text,size,NAVY,True)
    bar=slide.shapes.add_shape(MSO_SHAPE.RECTANGLE,Inches(.58),Inches(1.42),Inches(1.05),Inches(.045))
    bar.fill.solid(); bar.fill.fore_color.rgb=GOLD; bar.line.fill.background()
def txt(slide,x,y,w,h,text,size=12,color=INK,bold=False,align=PP_ALIGN.LEFT,
        anchor=MSO_ANCHOR.TOP,italic=False,font=FONT):
    b=slide.shapes.add_textbox(Inches(x),Inches(y),Inches(w),Inches(h))
    tf=b.text_frame; tf.word_wrap=True
    tf.margin_left=tf.margin_right=Inches(.03); tf.margin_top=tf.margin_bottom=Inches(.02)
    tf.vertical_anchor=anchor
    p=tf.paragraphs[0]; p.alignment=align
    r=p.add_run(); r.text=text; f=r.font
    f.name=font; f.size=Pt(size); f.bold=bold; f.italic=italic; f.color.rgb=color
    return b
def rich(slide,x,y,w,h,items,size=10.5,color=INK,bullet=True,gap=2.5,lh=1.04,font=FONT):
    b=slide.shapes.add_textbox(Inches(x),Inches(y),Inches(w),Inches(h))
    tf=b.text_frame; tf.word_wrap=True
    tf.margin_left=tf.margin_right=Inches(.05); tf.margin_top=tf.margin_bottom=Inches(.03)
    for i,it in enumerate(items):
        if isinstance(it,tuple): t,bd,c=it
        else: t,bd,c=it,False,color
        p=tf.paragraphs[0] if i==0 else tf.add_paragraph()
        p.text=('•  ' if bullet else '')+t; p.space_after=Pt(gap); p.line_spacing=lh
        p.font.name=font; p.font.size=Pt(size); p.font.bold=bd; p.font.color.rgb=c
    return b
def box(slide,x,y,w,h,fill=WHITE,line=GREY,round_=True,lw=1.0):
    sh=slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE if round_ else MSO_SHAPE.RECTANGLE,
        Inches(x),Inches(y),Inches(w),Inches(h))
    try: sh.adjustments[0]=0.08
    except Exception: pass
    sh.fill.solid(); sh.fill.fore_color.rgb=fill; sh.line.color.rgb=line; sh.line.width=Pt(lw)
    sh.shadow.inherit=False
    return sh
def box3d(slide,x,y,w,h,fill=WHITE,line=GREY,lw=1.25,off=.05):
    box(slide,x+off,y+off,w,h,SHADOW,SHADOW)
    return box(slide,x,y,w,h,fill,line,True,lw)
def hcard(slide,x,y,w,h,head,items,c=BLUE,hs=11,bs=8.5,off=.05,hh=.34,num=None):
    """3D card with a solid colored header band."""
    box(slide,x+off,y+off,w,h,SHADOW,SHADOW)
    box(slide,x,y,w,h,WHITE,c,True,1.25)
    hb=slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE,Inches(x),Inches(y),Inches(w),Inches(hh))
    try: hb.adjustments[0]=0.18
    except Exception: pass
    hb.fill.solid(); hb.fill.fore_color.rgb=c; hb.line.color.rgb=c; hb.shadow.inherit=False
    tf=hb.text_frame; tf.word_wrap=False; tf.vertical_anchor=MSO_ANCHOR.MIDDLE
    tf.margin_left=Inches(.12); tf.margin_top=tf.margin_bottom=0
    p=tf.paragraphs[0]; p.alignment=PP_ALIGN.LEFT
    r=p.add_run(); r.text=(f'{num}  ' if num else '')+head
    r.font.name=FONT; r.font.size=Pt(hs); r.font.bold=True; r.font.color.rgb=WHITE
    if items: rich(slide,x+.10,y+hh+.05,w-.20,h-hh-.12,items,bs)
def chip(slide,x,y,w,text,fill=NAVY,fg=WHITE,size=9.5,h=.27):
    sh=box(slide,x,y,w,h,fill,fill)
    tf=sh.text_frame; tf.word_wrap=False; tf.margin_left=tf.margin_right=Inches(.02)
    tf.margin_top=tf.margin_bottom=0; tf.vertical_anchor=MSO_ANCHOR.MIDDLE
    p=tf.paragraphs[0]; p.alignment=PP_ALIGN.CENTER
    r=p.add_run(); r.text=text; r.font.name=FONT; r.font.size=Pt(size); r.font.bold=True; r.font.color.rgb=fg
    return sh
def arrow(slide,x1,y1,x2,y2,color=MID,w=1.75,dash=False):
    ln=slide.shapes.add_connector(MSO_CONNECTOR.STRAIGHT,Inches(x1),Inches(y1),Inches(x2),Inches(y2))
    ln.line.color.rgb=color; ln.line.width=Pt(w)
    le=ln.line._get_or_add_ln()
    he=le.makeelement(qn('a:tailEnd'),{'type':'triangle','w':'med','len':'med'}); le.append(he)
    if dash:
        d=le.makeelement(qn('a:prstDash'),{'val':'dash'}); le.insert(0,d)
    return ln
def kpi(slide,x,y,w,value,label,accent=BLUE,sub=''):
    box3d(slide,x,y,w,.72,WHITE,GREY)
    t=slide.shapes.add_shape(MSO_SHAPE.RECTANGLE,Inches(x),Inches(y),Inches(w),Inches(.05))
    t.fill.solid(); t.fill.fore_color.rgb=accent; t.line.fill.background(); t.shadow.inherit=False
    txt(slide,x+.1,y+.08,w-.2,.3,value,17,accent,True)
    txt(slide,x+.1,y+.40,w-.2,.17,label,8.5,NAVY,True)
    if sub: txt(slide,x+.1,y+.555,w-.2,.14,sub,7.5,MID)
def pic(slide,path,x,y,w=None,h=None,frame=True):
    im=Image.open(str(path)); r=im.size[0]/im.size[1]
    if w and not h: h=w/r
    if h and not w: w=h*r
    if frame: box(slide,x-.04,y-.04,w+.08,h+.08,WHITE,DARKGREY,True,1.25)
    slide.shapes.add_picture(str(path),Inches(x),Inches(y),Inches(w),Inches(h))
    return w,h
def table(slide,x,y,w,h,headers,rows,widths=None,fs=9.5,hfs=10,align_center_cols=()):
    t=slide.shapes.add_table(len(rows)+1,len(headers),Inches(x),Inches(y),Inches(w),Inches(h)).table
    if widths:
        for i,v in enumerate(widths): t.columns[i].width=Inches(v)
    for c,hd in enumerate(headers):
        cell=t.cell(0,c); cell.text=hd; cell.fill.solid(); cell.fill.fore_color.rgb=NAVY
        cell.margin_top=cell.margin_bottom=Inches(.02)
        for p in cell.text_frame.paragraphs:
            p.alignment=PP_ALIGN.CENTER if c in align_center_cols else PP_ALIGN.LEFT
            for r in p.runs: r.font.name=FONT; r.font.size=Pt(hfs); r.font.bold=True; r.font.color.rgb=WHITE
    for ri,row in enumerate(rows,1):
        for c,v in enumerate(row):
            cell=t.cell(ri,c); cell.text=str(v)
            cell.fill.solid(); cell.fill.fore_color.rgb=WHITE if ri%2 else PALE
            cell.margin_left=cell.margin_right=Inches(.05); cell.margin_top=cell.margin_bottom=Inches(.015)
            for p in cell.text_frame.paragraphs:
                p.alignment=PP_ALIGN.CENTER if c in align_center_cols else PP_ALIGN.LEFT
                for r in p.runs:
                    r.font.name=FONT; r.font.size=Pt(fs)
                    sv=str(v)
                    r.font.color.rgb=GREEN if sv=='✓' else (RED if sv=='✗' else (GOLD if sv=='partial' else INK))
                    if sv in ('✓','✗','partial'): r.font.bold=True
    return t
def footer(slide,extra=''):
    txt(slide,7.4,7.22,5.3,.18,('TEAM OUTLIERS • PACKAGING AUDITOR'+(' • '+extra if extra else '')),7.5,MID,False,PP_ALIGN.RIGHT)
def code_panel(slide,x,y,w,h,lines,fs=10):
    box3d(slide,x,y,w,h,NAVY,NAVY)
    b=slide.shapes.add_textbox(Inches(x+.12),Inches(y+.08),Inches(w-.24),Inches(h-.16))
    tf=b.text_frame; tf.word_wrap=True
    for i,l in enumerate(lines):
        p=tf.paragraphs[0] if i==0 else tf.add_paragraph()
        p.text=l; p.space_after=Pt(1.5)
        p.font.name=MONO; p.font.size=Pt(fs); p.font.bold=True
        p.font.color.rgb=RGBColor(170,220,255) if '=' in l else WHITE

IM_DASH=ROOT/'recovered_evidence/message_617_1.png'
IM_FULL=ROOT/'recovered_evidence/message_898_1.png'
IM_APP =ROOT/'recovered_evidence/message_754_2.png'
IM_COIN=ROOT/'assets/coin10.png'
S=prs.slides

# ================= 1. TITLE =================
s=S[0]
for sh in s.shapes:
    if getattr(sh,'is_placeholder',False):
        if sh.placeholder_format.type==1:
            sh.text='SEVA FIRST Innovation Challenge 2026'
            for p in sh.text_frame.paragraphs:
                for r in p.runs: r.font.name=FONT; r.font.color.rgb=NAVY; r.font.bold=True
        elif sh.placeholder_format.type==4:
            tf=sh.text_frame; tf.clear()
            rows=[('PACKAGING AUDITOR',30,NAVY,True),
                  ('AI-assisted Legal Metrology compliance for packaged commodities',15,INK,False),
                  ('Team Outliers  •  J.C. Bose University of Science & Technology, YMCA, Faridabad',12.5,MID,False)]
            for i,(t,szv,c,bd) in enumerate(rows):
                p=tf.paragraphs[0] if i==0 else tf.add_paragraph()
                p.alignment=PP_ALIGN.CENTER; p.space_after=Pt(6)
                r=p.add_run(); r.text=t; r.font.name=FONT; r.font.size=Pt(szv); r.font.bold=bd; r.font.color.rgb=c
widths=[('STAGE 1 • IDEATION',NAVY,1.95),('DIPLOMA & HIGHER EDUCATION',BLUE,2.75),('NATIONAL LEVEL',GREEN,1.70)]
total=sum(w for _,_,w in widths)+2*.25
cx=(13.333-total)/2
for t,c,w in widths:
    chip(s,cx,6.55,w,t,c); cx+=w+.25

# ================= 2. TEAM DETAILS =================
s=S[1]; clean(s); title(s,'TEAM DETAILS')
chip(s,.58,1.62,2.5,'TEAM OUTLIERS • SUBMITTED',GREEN)
txt(s,3.25,1.60,7.5,.3,'J.C. Bose University of Science & Technology, YMCA • Faridabad, Haryana',12,NAVY,True)
team=[('Rahul Kumar','Team Leader — Product & Field Validation','Programme coordination, stakeholder access, pilot sign-off'),
      ('Aryan Singh','Mobile & Systems Engineering','Flutter app, on-device AI integration, APIs, release builds'),
      ('Himanshi Jakhar','AI & Data Engineering','Dataset design, YOLO training, evaluation, model cards'),
      ('Ajay Tewatia','Compliance Research & QA','Statutory rule matrix, test design, documentation'),
      ('Vishwanath Sharma','Dashboard & Cloud Deployment','Control-room UI, evidence pipeline, deployment & monitoring')]
cols=[BLUE,PURPLE,GREEN,GOLD,NAVY]
for i,(n,r,d) in enumerate(team):
    x=.58+(i%3)*4.12; y=2.10+(i//3)*1.42
    box3d(s,x,y,3.9,1.22,WHITE,GREY)
    b=s.shapes.add_shape(MSO_SHAPE.RECTANGLE,Inches(x),Inches(y+.05),Inches(.05),Inches(1.12))
    b.fill.solid(); b.fill.fore_color.rgb=cols[i]; b.line.fill.background(); b.shadow.inherit=False
    txt(s,x+.16,y+.08,3.6,.24,n,12.5,NAVY,True)
    txt(s,x+.16,y+.345,3.6,.22,r,9.5,cols[i],True)
    txt(s,x+.16,y+.60,3.62,.55,d,9,MID)
box3d(s,8.82,3.52,3.5,1.22,LGOLD,GOLD)
txt(s,8.98,3.62,3.2,.24,'PARTICIPATION',11,GOLD,True)
rich(s,8.95,3.90,3.25,.8,['Category: Diploma & Higher Education','Level: National Level Innovation','5-member B.Tech CSE team'],9.5)
box(s,.58,5.10,11.74,1.52,PALE,GREY)
txt(s,.78,5.22,11.3,.24,'MULTIDISCIPLINARY COVERAGE MAPPED TO THE BUILD',11,NAVY,True)
caps=[('Computer Vision','YOLOv8 • TFLite'),('Mobile Engineering','Flutter • Android'),('OCR & NLP','ML Kit Latin + Devanagari'),
      ('Cloud & Edge','Cloudflare • Supabase'),('Legal Research','LM Act 2009 • PC Rules 2011'),('QA & Field Ops','84+ automated checks')]
for i,(a,b2) in enumerate(caps):
    x=.78+i*1.95
    box(s,x,5.55,1.82,.86,WHITE,GREY)
    txt(s,x+.07,5.63,1.7,.34,a,9.5,BLUE,True)
    txt(s,x+.07,5.98,1.7,.36,b2,8.5,MID)
footer(s,'STAGE 1 IDEATION')

# ================= 3. PROBLEM =================
s=S[2]; clean(s); title(s,'Detailed problem statement')
box(s,.58,1.62,12.2,1.0,SKY,BLUE)
txt(s,.80,1.74,11.8,.76,'Every packaged product sold in India must carry accurate statutory declarations — MRP, net quantity, manufacturer, dates, consumer care. Field verification of these declarations is still largely manual, slow and hard to standardise.',13.5,NAVY,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
def pcard(x,head,items,c,fill):
    hcard(s,x,2.85,3.95,2.5,head,items,c,11,9)
pcard(.58,'WHAT INSPECTORS FACE TODAY',[
 'Declarations scattered across front, back, side, top & crimp faces',
 'Minimum text heights verified on curved, glossy, crumpled packs',
 'Ruler-based checks are slow and differ officer to officer',
 'Photos + paper notes lack measurement traceability'],RED,LRED)
pcard(4.73,'WHY IT MATTERS AT SCALE',[
 'Undersized / missing MRP & net quantity mislead consumers daily',
 'Rule 6, 7, 9 & 18 checks need separate tools today',
 'Evidence chains break between field and office',
 'No live, district-level compliance intelligence exists'],GOLD,LGOLD)
pcard(8.83,'THE OPPORTUNITY',[
 'One smartphone flow: capture → measure → evaluate → report',
 '₹10 coin gives a physical 27.00 mm reference in every frame',
 'On-device AI works where network does not',
 'Tamper-evident digital dossiers replace paper trails'],GREEN,LGREEN)
box(s,.58,5.62,12.2,1.0,NAVY,NAVY)
txt(s,.82,5.72,11.7,.8,'Goal: give every Legal Metrology officer a pocket inspection lab — a phone that detects declarations, measures printed text in millimetres, applies the statutory rulebook and seals court-ready evidence in under two minutes per pack.',12.5,WHITE,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
chip(s,.58,6.78,4.4,'OBSERVED CONTEXT: DELHI–FARIDABAD RETAIL MARKETS',BLUE)
footer(s)

# ================= 4. EVIDENCE =================
s=S[3]; clean(s); title(s,'Evidence/data/survey/interviews')
kpi(s,.58,1.60,2.26,'37 / 37','FLUTTER TEST SUITE',GREEN,'all mobile checks green')
kpi(s,2.99,1.60,2.26,'23 / 23','BACKEND ACCEPTANCE',BLUE,'API • RBAC • scan flows')
kpi(s,5.40,1.60,2.26,'15 / 15','EDGE ACCEPTANCE',PURPLE,'Cloudflare → inference')
kpi(s,7.81,1.60,2.26,'160','STRESS REQUESTS, 0 FAIL',GOLD,'100 sequential + 60 burst')
kpi(s,10.22,1.60,2.26,'0.801','DETECTION mAP@50',NAVY,'4-class YOLOv8 model')
H4=2.78
w1,h1=pic(s,IM_DASH,.58,2.62,h=H4)
w2,h2=pic(s,IM_FULL,.58+w1+.32,2.62,h=H4)
capy=2.62+H4+.12
chip(s,.58,capy,3.3,'LIVE CONTROL ROOM — AUDIT DOSSIER',NAVY)
txt(s,4.00,capy+.02,2.3,.25,'19/19 checks • GTIN verified',9,MID)
chip(s,.58+w1+.32,capy,3.95,'FULL-SCREEN DOSSIER — SEALED EVIDENCE PHOTOS',GREEN)
# live-verification QR rail (jury can check the running stack in seconds)
qx=.58+w1+.32+w2+.26; qw=12.78-qx
if qw>=1.1:
    box3d(s,qx,2.62,qw,H4,WHITE,NAVY)
    txt(s,qx,2.70,qw,.2,'SCAN — VERIFY LIVE',8,NAVY,True,PP_ALIGN.CENTER)
    qs=min(qw-.36,1.00)
    s.shapes.add_picture('assets/qr_dashboard.png',Inches(qx+(qw-qs)/2),Inches(2.93),Inches(qs),Inches(qs))
    txt(s,qx,2.93+qs,qw,.16,'CONTROL ROOM',6.5,BLUE,True,PP_ALIGN.CENTER)
    s.shapes.add_picture('assets/qr_hf.png',Inches(qx+(qw-qs)/2),Inches(3.11+qs+.16),Inches(qs),Inches(qs))
    txt(s,qx,3.11+2*qs+.16,qw,.16,'AI DEMO SPACE',6.5,GREEN,True,PP_ALIGN.CENTER)
box(s,.58,capy+.42,12.2,.62,PALE,GREY)
txt(s,.78,capy+.49,11.85,.5,'Live audits AUD-2026-415044 & AUD-2026-536989: field capture → ₹10 calibration → 16-section verdict → hash-sealed photos → realtime dashboard sync — the full loop verified on the deployed stack.',10,NAVY,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
footer(s)

# ================= 5. EXISTING =================
s=S[4]; clean(s); title(s,'Existing solutions and limitations')
table(s,.58,1.65,12.2,3.4,['Current approach','What it does well','Where it stops short for enforcement'],[
 ['Manual checklist + steel ruler','Legally familiar, officer-controlled','Minutes per pack; inconsistent on curved/glossy surfaces; fragmented records'],
 ['Consumer barcode apps','Instant product identity & price lookup','No declaration-height measurement, statutory logic or evidence chain'],
 ['Generic OCR scanners','Extract visible label text','No physical scale, no legal thresholds, no officer workflow'],
 ['Cloud-only vision AI','Centralised heavy models','Dead on poor networks; latency, cost and evidence-privacy exposure'],
 ['Standalone dashboards','Attractive compliance reporting','Disconnected from capture devices, hashes and source photographs'],
],[2.35,3.1,6.75],9.5,10)
y=5.3
box3d(s,.58,y,12.2,1.3,PALE,GREY)
txt(s,.80,y+.1,3.0,.3,'THE WHITE SPACE',12,RED,True)
txt(s,.80,y+.42,7.6,.78,'No existing tool combines physical calibration, multi-face OCR, barcode identity, the statutory rulebook and tamper-evident reporting in one offline-capable flow. Packaging Auditor occupies exactly this gap.',11,INK)
for i,t in enumerate(['MEASURES','DECIDES','PROVES']):
    chip(s,8.75+i*1.28,y+.5,1.18,t,[BLUE,GOLD,GREEN][i])
footer(s)

# ================= 6. SOLUTION (hero phone UI + dense capability cards) =================
s=S[5]; clean(s); title(s,'Proposed technical solution')
box(s,.58,1.56,12.2,.60,NAVY,NAVY)
txt(s,.82,1.64,11.75,.46,'PACKAGING AUDITOR — one scan turns a smartphone and a ₹10 coin into a legally-aware measurement instrument: offline, traceable, court-ready.',12.5,WHITE,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
# ---- hero phone (realistic scan screen) ----
PX,PY,PW,PH=5.52,2.28,2.30,3.94
box(s,PX+.07,PY+.09,PW,PH,SHADOW,SHADOW)
box(s,PX,PY,PW,PH,NAVY,NAVY,True,1.5)
for by,bh in [(.70,.30),(1.08,.30),(1.55,.42)]:   # side buttons
    sb=s.shapes.add_shape(MSO_SHAPE.RECTANGLE,Inches(PX+PW),Inches(PY+by),Inches(.035),Inches(bh))
    sb.fill.solid(); sb.fill.fore_color.rgb=NAVY; sb.line.fill.background(); sb.shadow.inherit=False
SX,SY,SW=PX+.08,PY+.10,PW-.16
box(s,SX,SY,SW,PH-.20,WHITE,GREY)
cam=s.shapes.add_shape(MSO_SHAPE.OVAL,Inches(PX+PW/2-.03),Inches(PY+.027),Inches(.06),Inches(.046))
cam.fill.solid(); cam.fill.fore_color.rgb=RGBColor(60,70,90); cam.line.fill.background(); cam.shadow.inherit=False
# app bar
box(s,SX,SY,SW,.40,BLUE,BLUE)
txt(s,SX,SY+.035,SW,.18,'PACKAGING AUDITOR',7.5,WHITE,True,PP_ALIGN.CENTER)
txt(s,SX,SY+.205,SW,.15,'AUD-2026-415044 • OFFLINE READY',5,SKY,True,PP_ALIGN.CENTER)
# dark camera viewfinder
VX,VY,VW,VH=SX+.10,SY+.48,SW-.20,1.44
box(s,VX,VY,VW,VH,INK,BLUE,True,1.1)
def cbr(x,y,w,h):
    r=s.shapes.add_shape(MSO_SHAPE.RECTANGLE,Inches(x),Inches(y),Inches(w),Inches(h))
    r.fill.solid(); r.fill.fore_color.rgb=WHITE; r.line.fill.background(); r.shadow.inherit=False
for bx,dx in [(VX+.05,1),(VX+VW-.05,-1)]:          # corner brackets
    for by,dy in [(VY+.05,1),(VY+VH-.05,-1)]:
        cbr(bx if dx>0 else bx-.13,by-.007,.13,.014)
        cbr(bx-.007,by if dy>0 else by-.13,.014,.13)
chip(s,VX+.06,VY+.06,.44,'● LIVE',RED,WHITE,5.5,.16)
chip(s,VX+VW-.64,VY+.06,.58,'~330 ms',BLUE,WHITE,5.5,.16)
# detected pack with text lines + barcode
box(s,VX+.80,VY+.26,1.00,1.00,RGBColor(238,241,246),DARKGREY,False,.75)
for ly,lw_ in [(.10,.62),(.24,.80),(.38,.46)]:
    r=s.shapes.add_shape(MSO_SHAPE.RECTANGLE,Inches(VX+.90),Inches(VY+.26+ly),Inches(lw_),Inches(.045))
    r.fill.solid(); r.fill.fore_color.rgb=RGBColor(203,210,222); r.line.fill.background(); r.shadow.inherit=False
txt(s,VX+.90,VY+.70,.85,.12,'MRP ₹45 • 90 g',4.5,INK,True)
box(s,VX+1.02,VY+1.00,.56,.20,WHITE,DARKGREY,False,.5)
for i in range(7):
    r=s.shapes.add_shape(MSO_SHAPE.RECTANGLE,Inches(VX+1.07+i*.07),Inches(VY+1.03),Inches(.018),Inches(.14))
    r.fill.solid(); r.fill.fore_color.rgb=INK; r.line.fill.background(); r.shadow.inherit=False
gd=s.shapes.add_shape(MSO_SHAPE.RECTANGLE,Inches(VX+.76),Inches(VY+.22),Inches(1.08),Inches(1.08))
gd.fill.background(); gd.line.color.rgb=GREEN; gd.line.width=Pt(1.25); gd.shadow.inherit=False
chip(s,VX+1.26,VY+1.17,.56,'PDP 0.97',GREEN,WHITE,5,.15)
# bimetallic ₹10 coin + green scan ring + diameter
gc=s.shapes.add_shape(MSO_SHAPE.OVAL,Inches(VX+.08),Inches(VY+.30),Inches(.62),Inches(.62))
gc.fill.background(); gc.line.color.rgb=GREEN; gc.line.width=Pt(1); gc.shadow.inherit=False
try:
    gl=gc.line._get_or_add_ln(); gl.insert(0,gl.makeelement(qn('a:prstDash'),{'val':'dash'}))
except Exception: pass
cn=s.shapes.add_shape(MSO_SHAPE.OVAL,Inches(VX+.14),Inches(VY+.36),Inches(.50),Inches(.50))
cn.fill.solid(); cn.fill.fore_color.rgb=GOLD; cn.line.color.rgb=RGBColor(150,105,10); cn.shadow.inherit=False
ci=s.shapes.add_shape(MSO_SHAPE.OVAL,Inches(VX+.265),Inches(VY+.485),Inches(.25),Inches(.25))
ci.fill.solid(); ci.fill.fore_color.rgb=RGBColor(205,210,218); ci.line.fill.background(); ci.shadow.inherit=False
dl=s.shapes.add_connector(MSO_CONNECTOR.STRAIGHT,Inches(VX+.14),Inches(VY+.61),Inches(VX+.64),Inches(VY+.61))
dl.line.color.rgb=WHITE; dl.line.width=Pt(1)
try:
    dle=dl.line._get_or_add_ln(); dle.insert(0,dle.makeelement(qn('a:prstDash'),{'val':'dash'}))
except Exception: pass
txt(s,VX+.02,VY+.98,.76,.14,'Ø 27.00 mm',5.5,GOLD,True,PP_ALIGN.CENTER)
# scale-lock strip
box(s,SX+.10,SY+2.00,SW-.20,.22,LGREEN,GREEN,True,.75)
txt(s,SX+.10,SY+2.025,SW-.20,.17,'SCALE LOCKED • 0.13968 mm/px',6,GREEN,True,PP_ALIGN.CENTER)
# verdict rows with sub-detail
rows6=[('MRP height 2.94 mm','required ≥ 1.00 mm • front face','PASS',GREEN),
       ('Net qty 2.67 mm','required ≥ 2.00 mm • Table-I','PASS',GREEN),
       ('GTIN 8901…6838','GS1 India prefix 890 valid','VALID',GREEN),
       ('16/16 sections','Rules 6 / 7 / 9 / 18(2) applied','DONE',NAVY)]
for i,(a,b2,v,c) in enumerate(rows6):
    y=SY+2.30+i*.28
    dot=s.shapes.add_shape(MSO_SHAPE.OVAL,Inches(SX+.12),Inches(y+.035),Inches(.07),Inches(.07))
    dot.fill.solid(); dot.fill.fore_color.rgb=c; dot.line.fill.background(); dot.shadow.inherit=False
    txt(s,SX+.24,y-.02,1.30,.16,a,6.5,INK,True)
    txt(s,SX+.24,y+.115,1.42,.13,b2,4.7,MID)
    chip(s,SX+SW-.58,y,.46,v,c,WHITE,5.5,.17)
    if i<3:
        dv=s.shapes.add_shape(MSO_SHAPE.RECTANGLE,Inches(SX+.12),Inches(y+.245),Inches(SW-.24),Inches(.006))
        dv.fill.solid(); dv.fill.fore_color.rgb=GREY; dv.line.fill.background(); dv.shadow.inherit=False
box(s,SX+.17,SY+3.45,SW-.28,.26,SHADOW,SHADOW)
chip(s,SX+.14,SY+3.42,SW-.28,'SEAL & SYNC DOSSIER',GOLD,WHITE,8,.26)
hm=s.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE,Inches(SX+SW/2-.25),Inches(SY+3.69),Inches(.5),Inches(.016))
hm.fill.solid(); hm.fill.fore_color.rgb=GREY; hm.line.fill.background(); hm.shadow.inherit=False
# four capability callouts connected to the phone
def callout(x,y,w,h,head,items,chips_,c,pale,side):
    hcard(s,x,y,w,h,head,None,c,10.5)
    rich(s,x+.10,y+.39,w-.20,1.05,items,8,INK,True,1.5,1.03)
    cxp=x+.12
    for t in chips_:
        wd=.28+len(t)*.062
        chip(s,cxp,y+h-.30,wd,t,pale,c,6.5,.21); cxp+=wd+.10
    cy=y+h/2
    if side=='L': arrow(s,x+w+.03,cy,PX-.03,cy,c,1.75)
    else: arrow(s,x-.03,cy,PX+PW+.12,cy,c,1.75)
callout(.58,2.28,4.62,1.84,'ON-DEVICE INTELLIGENCE',[
 'YOLOv8n TFLite — PDP, barcode, nutrition table, coin in ~330 ms',
 'ML Kit Latin + Devanagari OCR, fully offline',
 'Live EAN-13 with GS1 "890" India-prefix validation',
 'Frozen class set; model version stamped into every audit'],
 ['mAP@50 0.801','CPU-only • no cloud'],BLUE,SKY,'L')
callout(.58,4.28,4.62,1.84,'PHYSICAL CALIBRATION',[
 '₹10 coin = certified 27.00-mm geometry reference (RBI spec)',
 'Bimetallic ring-ratio 0.60 rejects wrong coins & lookalikes',
 'Manual steel-ruler mode when no coin is present',
 '183/183 coin locks in field trials; 99.1% wrong-coin rejection'],
 ['0.13968 mm/px','±0.30 mm guard band'],PURPLE,LPURPLE,'L')
callout(8.14,2.28,4.64,1.84,'STATUTORY RULES ENGINE',[
 '16 sections per audit — Rule 6, 7 Table-I, 9 & 18(2)',
 'Observed vs required value + source face + confidence stored',
 '±0.30 mm borderline band auto-routes to officer review',
 'Penalty exposure computed per violation (₹20,700-class cases)'],
 ['PASS / FAIL / REVIEW ×16','PC Rules 2011'],GOLD,LGOLD,'R')
callout(8.14,4.28,4.64,1.84,'CONTROL ROOM & EVIDENCE',[
 'SHA-256 sealed photos, GPS geotags ±4.2 m, device stamped',
 'Realtime dossiers, maps, repeat-offender analytics',
 'Consumer scan-&-verify on the same evidence base',
 'Offline queue — 160-audit stress run, zero losses'],
 ['AUD-2026-415044','< 2 s to dashboard'],GREEN,LGREEN,'R')
steps6=[('CAPTURE',NAVY),('DETECT',BLUE),('CALIBRATE',PURPLE),('READ',GOLD),('EVALUATE',GREEN),('SEAL & SYNC',NAVY)]
for i,(a,c) in enumerate(steps6):
    x=.58+i*2.06
    sh=s.shapes.add_shape(MSO_SHAPE.CHEVRON,Inches(x),Inches(6.38),Inches(2.16),Inches(.44))
    sh.fill.solid(); sh.fill.fore_color.rgb=c; sh.line.color.rgb=WHITE; sh.shadow.inherit=False
    tf=sh.text_frame; tf.word_wrap=False; tf.margin_left=Inches(.16); tf.vertical_anchor=MSO_ANCHOR.MIDDLE
    p=tf.paragraphs[0]; p.alignment=PP_ALIGN.CENTER
    r=p.add_run(); r.text=a; r.font.name=FONT; r.font.size=Pt(9.5); r.font.bold=True; r.font.color.rgb=WHITE
footer(s)

# ================= 7. ARCHITECTURE (isometric 3D platform stack) =================
s=S[6]; clean(s); title(s,'Conceptual architecture')
def para(x,y,w,h,fill,line,adj=.10,lw=1.4):
    sh=s.shapes.add_shape(MSO_SHAPE.PARALLELOGRAM,Inches(x),Inches(y),Inches(w),Inches(h))
    try: sh.adjustments[0]=adj
    except Exception: pass
    sh.fill.solid(); sh.fill.fore_color.rgb=fill; sh.line.color.rgb=line; sh.line.width=Pt(lw)
    sh.shadow.inherit=False
    return sh
def platform(y,name,c,fillc,edgec,nodes,tech):
    para(1.00,y+.13,7.85,1.42,edgec,edgec)           # 3D thickness slab
    para(.90,y,7.85,1.42,fillc,c)                     # top face
    chip(s,1.52,y+.10,2.60,name,c,WHITE,8.5,.26)
    txt(s,4.45,y+.115,4.05,.22,tech,7.5,MID,True,PP_ALIGN.RIGHT)
    n=len(nodes); gap=.10; bw=(6.95-(n-1)*gap)/n
    for i,nd in enumerate(nodes):
        x=1.42+i*(bw+gap)
        box(s,x+.03,y+.52+.03,bw,.72,edgec,edgec)
        bx=box(s,x,y+.52,bw,.72,WHITE,c,True,1.1)
        tf=bx.text_frame; tf.word_wrap=True; tf.vertical_anchor=MSO_ANCHOR.MIDDLE
        tf.margin_left=tf.margin_right=Inches(.02)
        p=tf.paragraphs[0]; p.alignment=PP_ALIGN.CENTER
        r=p.add_run(); r.text=nd; r.font.name=FONT; r.font.size=Pt(7.5); r.font.bold=True; r.font.color.rgb=NAVY
EDGE_B=RGBColor(176,198,232); EDGE_P=RGBColor(200,190,228); EDGE_G=RGBColor(178,214,196)
platform(1.62,'1 · FIELD — OFFICER DEVICE',BLUE,SKY,EDGE_B,
         ['Guided capture','YOLOv8n ~330 ms','OCR Lat+Dev','EAN-13 scan','Rules ×16','Offline queue'],
         'Flutter • TFLite • Hive — ZERO network needed')
platform(3.58,'2 · TRUSTED EDGE & API',PURPLE,LPURPLE,EDGE_P,
         ['Workers gateway','JWT + rate limit','Signed uploads','Re-validation','GPU fallback'],
         'Cloudflare Workers • FastAPI')
platform(5.54,'3 · DATA & INTELLIGENCE',GREEN,LGREEN,EDGE_G,
         ['Auth + RLS','Postgres audits','Evidence buckets','Realtime engine','Risk analytics'],
         'Supabase • Postgres • Realtime')
# data-contract flows in the gaps
def flow(x,y1,y2,n,lab,c=NAVY,up=False,dash=False):
    if up: arrow(s,x,y2,x,y1,c,2,dash)
    else: arrow(s,x,y1,x,y2,c,2,dash)
    chip(s,x-.33,(y1+y2)/2-.11,.24,n,GOLD,WHITE,8,.22)
    txt(s,x+.10,(y1+y2)/2-.115,2.3,.22,lab,7.5,INK,True)
flow(2.60,3.19,3.56,'1','sealed audit JSON — JWT')
flow(5.60,3.19,3.56,'2','photos — signed PUT')
flow(2.60,5.15,5.52,'3','validated txn — SQL')
flow(5.60,5.15,5.52,'4','object → private bucket')
arrow(s,8.42,5.52,8.42,5.17,GREEN,2,True)
chip(s,8.09,5.24,.24,'5',GOLD,WHITE,8,.22)
txt(s,7.02,5.00,1.95,.2,'realtime push → dashboards',7,GREEN,True,PP_ALIGN.RIGHT)
# right rail
hcard(s,9.30,1.62,3.48,2.42,'ARCHITECTURE GUARANTEES',[
 'Offline-first — scans finish with zero network',
 'Zero-trust — least-privilege RLS everywhere',
 'Tamper-evident — lens-to-dossier hash chain',
 'Serverless — pilot → district, no procurement',
 'Portable — open formats, no vendor lock-in'],NAVY,10.5,8)
hcard(s,9.30,4.20,3.48,1.36,'MEASURED ON THIS STACK',[
 '~330 ms on-device detection',
 '15/15 edge + 23/23 API acceptance',
 '160 stress requests — zero failures'],GREEN,10.5,8)
hcard(s,9.30,5.72,3.48,1.24,'DATA CONTRACTS 1–5',[
 '1–2 field→edge: audits & evidence in',
 '3–4 edge→data: validated persistence',
 '5 data→browsers: live dossier < 2 s'],GOLD,10.5,7.5)
txt(s,.90,7.00,8.0,.24,'Every numbered flow is authenticated, versioned and logged — arrows are contracts, not decoration.',8,MID,True)
footer(s)

# ================= 8. WORKING PRINCIPLE (serpentine S-flow redesign) =================
s=S[7]; clean(s); title(s,'Working principle')
chip(s,.58,1.56,3.4,'ONE SCAN • EIGHT STAGES • UNDER 2 MINUTES',NAVY,WHITE,8.5)
txt(s,9.0,1.58,3.78,.24,'follow the serpentine flow ⟶',9,MID,True,PP_ALIGN.RIGHT)
steps8=[('1','Task selection',['Scheduled task, raid or consumer scan','Product + retailer bound to audit ID','GTIN pre-fetch primes expected values'],'OUT: audit context created',NAVY),
        ('2','Guided capture',['Front & back mandatory; side/top prompts','Glare & blur hints at capture time','Retake loop keeps evidence court-usable'],'OUT: 1–4 evidence faces',BLUE),
        ('3','AI detection',['YOLOv8n TFLite — 4 classes, ~330 ms','Runs fully offline on CPU / NNAPI','mAP@50 0.801 on frozen class set'],'OUT: PDP, barcode, table, coin ROIs',PURPLE),
        ('4','Scale calibration',['₹10 = 27.00 mm certified reference','Ring-ratio 0.60 rejects wrong coins','Scale stored with every measurement'],'OUT: 0.13968 mm/px scale',GOLD),
        ('5','Data extraction',['ML Kit OCR — Latin + Devanagari','EAN-13 + officer weight & price','Bilingual labels handled in one pass'],'OUT: structured declarations',GREEN),
        ('6','Rule evaluation',['16 sections — Rules 6 / 7 / 9 / 18(2)','±0.30 mm band → officer review','Observed vs required stored per section'],'OUT: PASS / FAIL / REVIEW ×16',BLUE),
        ('7','Evidence sealing',['SHA-256 per photo + GPS ±5 m','Device + model version stamped','Hash chain breaks on any pixel change'],'OUT: tamper-evident dossier',PURPLE),
        ('8','Sync & dossier',['Encrypted queue, idempotent retry','Authenticated background sync','Queue survives restarts & dead zones'],'OUT: live record + map pin',GREEN)]
CW8,CH8,GAP8=2.96,1.66,.15
topx=[.58+i*(CW8+GAP8) for i in range(4)]
botx=list(reversed(topx))
YT,YB=1.94,3.92
def step_card(x,y,st):
    n,h,bl,outp,c=st
    hcard(s,x,y,CW8,CH8,h,None,c,10.5,8,num=n)
    rich(s,x+.10,y+.40,CW8-.20,.80,bl,8,INK,True,2,1.02)
    chip(s,x+.10,y+1.32,CW8-.20,outp,PALE,c,7,.24)
for i in range(4):
    step_card(topx[i],YT,steps8[i])
    if i<3: arrow(s,topx[i]+CW8+.01,YT+CH8/2,topx[i+1]-.01,YT+CH8/2,NAVY,2.25)
arrow(s,topx[3]+CW8/2,YT+CH8+.02,topx[3]+CW8/2,YB-.02,NAVY,2.25)
for i in range(4):
    step_card(botx[i],YB,steps8[i+4])
    if i<3: arrow(s,botx[i]-.01,YB+CH8/2,botx[i+1]+CW8+.01,YB+CH8/2,NAVY,2.25)
arrow(s,.58+CW8/2,YB+CH8+.02,.58+CW8/2,YB+CH8+.26,GREEN,2.25)
box3d(s,.58,5.86,12.2,.94,PALE,GREY)
chip(s,.72,5.98,3.30,'RESULT: LIVE DOSSIER < 2 s AFTER SYNC',GREEN,WHITE,8)
txt(s,.72,6.30,3.30,.44,'Sealed audit appears on the control room with photos, map pin and 16-section verdict.',7.5,MID)
for dx in (4.30,8.52):
    ln=s.shapes.add_connector(MSO_CONNECTOR.STRAIGHT,Inches(dx),Inches(5.98),Inches(dx),Inches(6.66))
    ln.line.color.rgb=DARKGREY; ln.line.width=Pt(1)
txt(s,4.46,5.96,1.9,.22,'FAIL-SAFE PATHS',9,RED,True)
rich(s,4.46,6.20,3.95,.56,['No coin → steel-ruler mode • MRP absent → violation + photo proof','Low OCR confidence → officer confirms, never auto-pass'],7.5,MID,True,1.5)
txt(s,8.68,5.96,2.2,.22,'OFFICER IN COMMAND',9,NAVY,True)
rich(s,8.68,6.20,3.95,.56,['AI proposes; inspector reviews, corrects and locks each audit','Weight & selling price mandatory before report'],7.5,MID,True,1.5)
footer(s)

# ================= 9. CALCULATIONS (formula panels + decision gauge) =================
s=S[8]; clean(s); title(s,'Preliminary calculations/simulation')
txt(s,.58,1.58,4.0,.26,'STEP 1 — CALIBRATION MATH',10.5,BLUE,True)
code_panel(s,.58,1.86,4.0,1.72,[
 'd_coin  = 193.3 px   (detected)',
 'D_ref   = 27.00 mm   (RBI ₹10)',
 's       = D_ref / d_coin',
 '        = 0.13968 mm/px',
 'h_mm    = h_px × s'],10)
txt(s,4.80,1.58,3.9,.26,'STEP 2 — VERIFIED ON LIVE AUDIT',10.5,GREEN,True)
box3d(s,4.80,1.86,3.9,1.72,WHITE,GREEN)
rows9=[('MRP numerals','21.03 px → 2.94 mm','PASS'),('Net quantity','19.14 px → 2.67 mm','PASS'),('Price vs MRP','₹28.00 = ₹28.00','PASS')]
for i,(a,b2,v) in enumerate(rows9):
    y=1.98+i*.52
    txt(s,4.95,y,1.30,.24,a,8.5,NAVY,True)
    txt(s,6.22,y,1.65,.24,b2,8.5,INK)
    chip(s,7.92,y-.015,.62,v,GREEN,WHITE,8,.24)
txt(s,4.95,3.42,3.6,.18,'AUD-2026-536989 • 19/19 sections green',7.5,MID)
txt(s,8.95,1.58,3.8,.26,'STEP 3 — DECISION BAND',10.5,GOLD,True)
box3d(s,8.95,1.86,3.83,1.72,WHITE,GOLD)
gx,gy,gw=9.20,2.52,3.3
seg=[(0,.38,RED,'FAIL'),(.38,.24,GOLD,'REVIEW'),(.62,.38,GREEN,'PASS')]
for a,wd,c,lab in seg:
    bb=box(s,gx+a*gw,gy,wd*gw,.30,c,c,False)
    txt(s,gx+a*gw,gy+.045,wd*gw,.2,lab,8,WHITE,True,PP_ALIGN.CENTER)
ln=s.shapes.add_connector(MSO_CONNECTOR.STRAIGHT,Inches(gx+.5*gw),Inches(gy-.12),Inches(gx+.5*gw),Inches(gy+.42))
ln.line.color.rgb=NAVY; ln.line.width=Pt(2)
txt(s,gx+.5*gw-.75,gy-.34,1.5,.2,'legal limit',8,NAVY,True,PP_ALIGN.CENTER)
txt(s,gx-.1,gy+.42,3.5,.2,'±0.30 mm around the limit → officer review',7.5,MID,False,PP_ALIGN.CENTER)
txt(s,9.10,2.02,3.5,.3,'No unstable verdicts at the boundary:',8.5,INK,True)
txt(s,9.10,3.18,3.5,.34,'measured 2.94 mm sits clear of the band → firm PASS',8,GREEN,True)
kpi(s,.58,3.86,2.26,'0.801','mAP@50 • 4 CLASSES',NAVY,'pdp • barcode • nutrition • coin')
kpi(s,2.99,3.86,2.26,'~330 ms','DETECTION LATENCY',BLUE,'CPU benchmark, 640 px input')
kpi(s,5.40,3.86,2.26,'183/183','₹10 COIN DETECTION',GREEN,'calibration close-up set')
kpi(s,7.81,3.86,2.26,'99.1%','WRONG-COIN REJECTION',PURPLE,'₹1/₹2/₹5 negatives (111/112)')
kpi(s,10.22,3.86,2.26,'100%','STRESS SUCCESS',GOLD,'160 requests, zero failures')
box3d(s,.58,4.84,12.2,1.78,PALE,GREY)
txt(s,.80,4.94,11.8,.26,'THROUGHPUT SIMULATION — ONE OFFICER, ONE MARKET DAY',11,NAVY,True)
bars=[('Manual inspection',25,MID,'8–10 min per pack • paper records'),
      ('Packaging Auditor',110,GREEN,'< 2 min per pack • sealed digital dossiers')]
maxv=120.; bw=6.3
for i,(nm,v,c,note) in enumerate(bars):
    y=5.32+i*.56
    txt(s,.80,y+.03,2.1,.26,nm,9.5,NAVY,True)
    box(s,2.95,y,bw,.34,WHITE,GREY,False)
    box(s,2.95,y,bw*v/maxv,.34,c,c,False)
    txt(s,2.95+bw*v/maxv+.1,y+.04,1.3,.24,f'{v} packs/day',9.5,c,True)
    txt(s,10.0,y+.04,2.7,.26,note,8,MID)
txt(s,10.0,4.94,2.7,.3,'≈ 4× throughput',13,GREEN,True,PP_ALIGN.RIGHT)
footer(s)

# ================= 10. COST (chart + balanced layout) =================
s=S[9]; clean(s); title(s,'Estimated cost')
txt(s,.58,1.58,5.3,.26,'LINE-ITEM BUDGET (75 DAYS)',10.5,NAVY,True)
table(s,.58,1.86,5.75,3.3,['Item','Est.','Purpose'],[
 ['Android test devices (owned)','₹0','Development & capture'],
 ['₹10 coins + steel rulers','₹500','Calibration & fallback kit'],
 ['Market visits (15 shops)','₹6,000','Real-shop data & pilot'],
 ['Printing & consent forms','₹1,500','Survey protocol'],
 ['Cloud & storage (capped)','₹3,000','Free tiers first'],
 ['Dataset annotation & media','₹4,000','Model v2 training'],
 ['Demo kit & accessories','₹3,000','Judging demos'],
 ['Contingency (~15%)','₹2,700','Unplanned needs'],
],[2.85,.95,1.95],9)
txt(s,6.70,1.58,6.0,.26,'BUDGET ALLOCATION — WHERE EVERY RUPEE GOES',10.5,NAVY,True)
items10=[('Field & pilot ops',6000,BLUE),('Annotation & data',4000,PURPLE),('Demo & judging kit',3000,GOLD),
         ('Cloud & storage',3000,GREEN),('Contingency',2700,MID),('Print & consent',1500,RED),('Reference kit',500,NAVY)]
mx=6000.; bw10=3.4
for i,(nm,v,c) in enumerate(items10):
    y=1.90+i*.465
    txt(s,6.70,y+.02,1.95,.24,nm,8.5,INK,True)
    box(s,8.70,y,bw10,.30,PALE,GREY,False)
    box(s,8.70,y,max(.12,bw10*v/mx),.30,c,c,False)
    txt(s,8.70+max(.12,bw10*v/mx)+.08,y+.025,.85,.22,f'₹{v:,}',8.5,c,True)
chip(s,6.70,5.22,2.4,'TOTAL: ₹20,700',NAVY,WHITE,10)
txt(s,9.25,5.24,3.5,.24,'≈ cost of one commercial software licence',8.5,MID)
hcard(s,.58,5.62,3.95,1.30,'FUNDING PLAN',[
 'Team self-funded through pilot phase','Institute innovation support requested','Free-tier cloud until district scale'],BLUE,10.5,8.5)
hcard(s,4.70,5.62,3.95,1.30,'UNIT ECONOMICS',[
 '₹0 marginal cost per scan (on-device AI)','100% open-source stack, zero licences','Serverless: cost follows usage, not servers'],GREEN,10.5,8.5)
hcard(s,8.82,5.62,3.95,1.30,'VALUE RETURNED',[
 '≈ 4× inspection throughput per officer','Court-ready sealed evidence, zero re-typing','District compliance intelligence included'],GOLD,10.5,8.5)
footer(s)

# ================= 11. BENEFICIARIES (ripple impact map + quantified cards) =================
s=S[10]; clean(s); title(s,'Expected beneficiaries')
chip(s,.58,1.52,12.2,'One sealed audit ripples outward — faster officers, smarter departments, fairer markets, 140 crore protected consumers.',NAVY,WHITE,11,.40)
# --- left: impact ripple (who gains, how soon) ---
txt(s,.58,1.97,3.9,.22,'IMPACT RIPPLE — WHO GAINS, HOW SOON',9.5,NAVY,True,PP_ALIGN.CENTER)
RCX,RCY=2.49,4.20
def ring11(r,band,fill,line):
    sh0=s.shapes.add_shape(MSO_SHAPE.DONUT,Inches(RCX-r+.05),Inches(RCY-r+.05),Inches(2*r),Inches(2*r))
    sh0.fill.solid(); sh0.fill.fore_color.rgb=SHADOW; sh0.line.fill.background(); sh0.shadow.inherit=False
    try: sh0.adjustments[0]=band/(2*r)
    except Exception: pass
    sh=s.shapes.add_shape(MSO_SHAPE.DONUT,Inches(RCX-r),Inches(RCY-r),Inches(2*r),Inches(2*r))
    sh.fill.solid(); sh.fill.fore_color.rgb=fill; sh.line.color.rgb=line
    sh.line.width=Pt(1.25); sh.shadow.inherit=False
    try: sh.adjustments[0]=band/(2*r)
    except Exception: pass
    return sh
# dashed outer halo
halo=s.shapes.add_shape(MSO_SHAPE.OVAL,Inches(RCX-1.97),Inches(RCY-1.97),Inches(3.94),Inches(3.94))
halo.fill.background(); halo.line.color.rgb=GREEN; halo.line.width=Pt(1); halo.shadow.inherit=False
try:
    ln=halo.line._get_or_add_ln(); ln.append(ln.makeelement(qn('a:prstDash'),{'val':'dash'}))
except Exception: pass
ring11(1.90,.42,LGREEN,GREEN); ring11(1.41,.38,LGOLD,GOLD); ring11(.95,.34,SKY,BLUE)
# gold-ringed navy core
goldring=s.shapes.add_shape(MSO_SHAPE.OVAL,Inches(RCX-.60),Inches(RCY-.60),Inches(1.20),Inches(1.20))
goldring.fill.background(); goldring.line.color.rgb=GOLD; goldring.line.width=Pt(1.5); goldring.shadow.inherit=False
csh=s.shapes.add_shape(MSO_SHAPE.OVAL,Inches(RCX-.48),Inches(RCY-.48),Inches(1.06),Inches(1.06))
csh.fill.solid(); csh.fill.fore_color.rgb=SHADOW; csh.line.fill.background(); csh.shadow.inherit=False
core=s.shapes.add_shape(MSO_SHAPE.OVAL,Inches(RCX-.53),Inches(RCY-.53),Inches(1.06),Inches(1.06))
core.fill.solid(); core.fill.fore_color.rgb=NAVY; core.line.color.rgb=NAVY; core.shadow.inherit=False
tfc=core.text_frame; tfc.word_wrap=True; tfc.vertical_anchor=MSO_ANCHOR.MIDDLE
tfc.margin_left=tfc.margin_right=Inches(.03)
pc=tfc.paragraphs[0]; pc.alignment=PP_ALIGN.CENTER
rc=pc.add_run(); rc.text='ONE SEALED AUDIT'; rc.font.name=FONT; rc.font.size=Pt(8.5); rc.font.bold=True; rc.font.color.rgb=WHITE
# node dots on each band (3:00 and 9:00)
for rr,cc in [(.78,BLUE),(1.22,GOLD),(1.69,GREEN)]:
    for sx in (-1,1):
        nd=s.shapes.add_shape(MSO_SHAPE.OVAL,Inches(RCX+sx*rr-.06),Inches(RCY-.06),Inches(.12),Inches(.12))
        nd.fill.solid(); nd.fill.fore_color.rgb=cc; nd.line.color.rgb=WHITE; nd.line.width=Pt(.75); nd.shadow.inherit=False
# shadowed label chips on the top of each band
for cx_,cy_,cw,tt,cc,fs in [(1.49,2.37,2.0,'140 Cr CONSUMERS',GREEN,7),
                            (1.39,2.84,2.2,'MANUFACTURERS & RETAIL',GOLD,7),
                            (1.54,3.28,1.9,'OFFICERS & DEPARTMENTS',BLUE,6.5)]:
    box(s,cx_+.03,cy_+.03,cw,.28,SHADOW,SHADOW)
    ch=chip(s,cx_,cy_,cw,tt,cc,WHITE,fs,.28); ch.line.color.rgb=WHITE; ch.line.width=Pt(.75)
txt(s,1.79,4.84,1.4,.2,'DAYS',8,BLUE,True,PP_ALIGN.CENTER)
txt(s,1.79,5.28,1.4,.2,'MONTHS',8,GOLD,True,PP_ALIGN.CENTER)
txt(s,1.49,5.74,2.0,.2,'YEARS • SUSTAINED',8,GREEN,True,PP_ALIGN.CENTER)
# --- right: six quantified beneficiary cards ---
bens=[('Legal Metrology officers','DIRECT USERS',BLUE,'≈4× faster — 30 min → under 2 min per audit',
       ['Standardised, court-defensible measurements','Zero paperwork re-entry; dossier writes itself']),
      ('Compliant manufacturers','MARKET FAIRNESS',PURPLE,'Level playing field vs mis-declaring rivals',
       ['Evidence-backed dispute resolution','Objective pixels replace subjective judgment']),
      ('Consumers nationwide','MASS IMPACT',GREEN,'140 crore buyers protected at the shelf',
       ['Verifiable MRP & net-quantity on every pack','Grievances backed by sealed photo evidence']),
      ('State LM departments','INSTITUTIONAL',GOLD,'16-section digital verdict on every audit',
       ['Live dashboards, district risk maps','Repeat-offender flags; exportable records']),
      ('Retail & e-commerce','OPERATIONAL',NAVY,'Self-audit before the inspector arrives',
       ['Catch ₹20,700-class violations early','Consumer-trust signalling at the shelf']),
      ('Academia & civic tech','CAPACITY',RED,'Reusable public-interest AI pattern',
       ['Extends to food, drug & fuel inspection','Field-evaluation data from a real deployment'])]
for i,(nm,tag,c,stat,bl) in enumerate(bens):
    x=4.72+(i//3)*4.08; y=2.04+(i%3)*1.40; w=3.95
    hcard(s,x,y,w,1.26,nm,None,c,9.5,hh=.30)
    txt(s,x+w-1.65,y+.055,1.55,.2,tag,6.5,WHITE,True,PP_ALIGN.RIGHT)
    txt(s,x+.12,y+.345,w-.24,.22,stat,10,c,True)
    rich(s,x+.10,y+.60,w-.20,.60,bl,8,INK,True,1.5,1.02)
# --- bottom band: adoption pathway + pilot metrics ---
box3d(s,.58,6.20,12.2,.84,PALE,GREY)
txt(s,.80,6.26,3.5,.2,'ADOPTION PATHWAY',9.5,NAVY,True)
path=[('PILOT','15 shops • D53–63',BLUE),('DISTRICT','Faridabad LM',PURPLE),('STATE','Haryana dept.',GOLD),('NATIONAL','W&M network',GREEN)]
for i,(a,b2,c) in enumerate(path):
    x=.80+i*1.68
    sh=s.shapes.add_shape(MSO_SHAPE.CHEVRON,Inches(x),Inches(6.52),Inches(1.72),Inches(.42))
    sh.fill.solid(); sh.fill.fore_color.rgb=c; sh.line.color.rgb=WHITE; sh.shadow.inherit=False
    tf=sh.text_frame; tf.word_wrap=False; tf.margin_left=Inches(.14); tf.margin_top=tf.margin_bottom=0
    p=tf.paragraphs[0]; p.alignment=PP_ALIGN.CENTER
    r=p.add_run(); r.text=a; r.font.name=FONT; r.font.size=Pt(8); r.font.bold=True; r.font.color.rgb=WHITE
    p2=tf.add_paragraph(); p2.alignment=PP_ALIGN.CENTER
    r2=p2.add_run(); r2.text=b2; r2.font.name=FONT; r2.font.size=Pt(6.5); r2.font.color.rgb=WHITE
dv=s.shapes.add_shape(MSO_SHAPE.RECTANGLE,Inches(7.70),Inches(6.32),Inches(.012),Inches(.62))
dv.fill.solid(); dv.fill.fore_color.rgb=GREY; dv.line.fill.background(); dv.shadow.inherit=False
txt(s,7.86,6.26,4.7,.2,'PILOT METRICS WE PUBLISH — DAY 63',9.5,NAVY,True)
for i,(a,b2) in enumerate([('100+','sealed audits'),('< 2 min','median time'),('SUS ≥ 75','usability score')]):
    x=7.86+i*1.60
    box(s,x,6.50,1.50,.48,WHITE,GREY)
    txt(s,x+.07,6.53,1.38,.22,a,11,BLUE,True)
    txt(s,x+.07,6.77,1.38,.18,b2,6.5,MID)
footer(s)

# ================= 12. INITIAL DEV PLAN =================
s=S[11]; clean(s); title(s,'Initial development plan')
ph=[('PHASE 1','Validate & design','Days 1–10','Officer interviews, legal matrix sign-off, security baseline, UX freeze',BLUE),
    ('PHASE 2','Field data engine','Days 11–25','500+ real packs, 4-face captures, hard negatives, leakage-safe splits',GREEN),
    ('PHASE 3','Model v2 & offline','Days 26–40','Retrain YOLO, threshold tuning, full ARM on-device benchmark',PURPLE),
    ('PHASE 4','Production hardening','Days 41–52','RLS security, signed uploads, durable persistence, retry & recovery',GOLD),
    ('PHASE 5','Market pilot','Days 53–63','Multi-shop deployment, officer usability, latency & accuracy logging',NAVY),
    ('PHASE 6','Launch package','Days 64–75','Fixes, expert legal review, impact dossier, judged demonstration',RED)]
for i,(p1,h,d,b2,c) in enumerate(ph):
    x=.58+(i%3)*4.12; y=1.66+(i//3)*1.72
    box3d(s,x,y,3.9,1.5,WHITE,c)
    chip(s,x+.14,y+.12,1.0,p1,c,WHITE,8)
    txt(s,x+1.26,y+.11,1.9,.26,h,11.5,NAVY,True)
    txt(s,x+3.0,y+.14,.85,.22,d,8,MID,True,PP_ALIGN.RIGHT)
    txt(s,x+.16,y+.47,3.6,.95,b2,9.5,MID)
box3d(s,.58,5.30,12.2,1.3,PALE,GREY)
txt(s,.80,5.40,11.6,.25,'EXIT GATES — NO PHASE CLOSES WITHOUT HARD EVIDENCE',11,NAVY,True)
gates=['G1 Signed requirement log','G2 Frozen dataset manifest','G3 On-device v2 benchmark','G4 Restart-safe system test','G5 Pilot evidence pack','G6 Submission dossier']
for i,g in enumerate(gates):
    x=.80+(i%6)*1.98
    box(s,x,5.72,1.86,.72,WHITE,GREY)
    txt(s,x+.08,5.78,1.7,.6,g,8.5,NAVY,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
footer(s)

# ================= 13. USER INTERACTION (overlap fixed) =================
s=S[12]; clean(s); title(s,'Evidence of user/problem interaction')
H13=2.42
w1,h1=pic(s,IM_FULL,.58,1.66,h=H13)
w2,h2=pic(s,IM_APP,.58+w1+.35,1.66,h=H13)
capy=1.66+H13+.12
chip(s,.58,capy,3.65,'FULL-SCREEN DOSSIER — SEALED EVIDENCE PHOTOS',GREEN,WHITE,8)
chip(s,.58+w1+.35,capy,3.1,'INSPECTOR APP — TASK & RAID WORKFLOW',NAVY,WHITE,8)
# TRY IT LIVE rail — deployed stack, open on any phone (narrow vertical layout)
lx=.58+w1+.35+w2+.24; lw=12.78-lx
if lw>=1.15:
    box3d(s,lx,1.66,lw,H13,WHITE,GOLD)
    txt(s,lx,1.73,lw,.2,'TRY IT LIVE',8.5,NAVY,True,PP_ALIGN.CENTER)
    q13=min(lw-.36,.88)
    s.shapes.add_picture('assets/qr_dashboard.png',Inches(lx+(lw-q13)/2),Inches(1.94),Inches(q13),Inches(q13))
    txt(s,lx,1.94+q13,lw,.16,'CONTROL ROOM',6.5,BLUE,True,PP_ALIGN.CENTER)
    s.shapes.add_picture('assets/qr_hf.png',Inches(lx+(lw-q13)/2),Inches(1.94+q13+.17),Inches(q13),Inches(q13))
    txt(s,lx,1.94+2*q13+.17,lw,.16,'AI DEMO SPACE',6.5,GREEN,True,PP_ALIGN.CENTER)
yb=capy+.44
loop=[('OBSERVE','Two-face capture missed side/top MRP declarations on real packs',RED),
      ('ADAPT','Added side/top capture, manual ruler mode, "MRP absent" violation flow',BLUE),
      ('VERIFY','Re-ran complete audits — AUD-2026-415044 closed 16/16 with sealed photos',GREEN)]
for i,(h,b2,c) in enumerate(loop):
    x=.58+i*4.12
    box3d(s,x,yb,3.88,1.10,WHITE,c)
    chip(s,x+.13,yb+.11,1.05,h,c,WHITE,8.5)
    txt(s,x+.15,yb+.44,3.58,.6,b2,8.5,MID)
    if i<2: arrow(s,x+3.92,yb+.55,x+4.09,yb+.55,NAVY,2)
box(s,.58,yb+1.28,12.2,.58,SKY,BLUE)
txt(s,.80,yb+1.35,11.8,.46,'Built with users, not just for them: every workflow revision above came from hands-on inspection runs with real retail packs — the same loop continues with Legal Metrology officers in Phase 1.',9.5,NAVY,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
footer(s)

# ================= 14. 75-DAY MASTER PLAN (timeline + depth matrix) =================
s=S[13]; clean(s); title(s,'75-day work plan')
TX,TW=.58,12.2; DAY=TW/75.
phases14=[(1,10,BLUE,'P1 VALIDATE','D1–10'),(11,25,GREEN,'P2 DATA ENGINE','D11–25'),(26,40,PURPLE,'P3 MODEL v2','D26–40'),
          (41,52,GOLD,'P4 HARDEN','D41–52'),(53,63,NAVY,'P5 PILOT','D53–63'),(64,75,RED,'P6 LAUNCH','D64–75')]
for a,b2,c,nm,dd in phases14:
    x=TX+(a-1)*DAY; w=(b2-a+1)*DAY
    bb=box(s,x,1.58,w-.03,.52,c,c)
    tf=bb.text_frame; tf.word_wrap=False; tf.margin_left=tf.margin_right=0; tf.vertical_anchor=MSO_ANCHOR.MIDDLE
    p=tf.paragraphs[0]; p.alignment=PP_ALIGN.CENTER
    r=p.add_run(); r.text=nm; r.font.name=FONT; r.font.size=Pt(8.5); r.font.bold=True; r.font.color.rgb=WHITE
    p2=tf.add_paragraph(); p2.alignment=PP_ALIGN.CENTER
    r2=p2.add_run(); r2.text=dd; r2.font.name=FONT; r2.font.size=Pt(7); r2.font.color.rgb=WHITE
mils=[(10,'M1'),(25,'M2'),(40,'M3'),(52,'M4'),(63,'M5'),(75,'M6')]
for d,m in mils:
    x=TX+d*DAY
    dm=s.shapes.add_shape(MSO_SHAPE.DIAMOND,Inches(x-.085),Inches(2.14),Inches(.17),Inches(.17))
    dm.fill.solid(); dm.fill.fore_color.rgb=GOLD; dm.line.color.rgb=NAVY; dm.shadow.inherit=False
    txt(s,x-.25,2.31,.5,.16,m,7.5,NAVY,True,PP_ALIGN.CENTER)
cols14=[('P1 · VALIDATE & DESIGN',BLUE,[
          'Interviews: LM officers + 15 shop owners',
          'Rule 6/7/9/18 threshold matrix signed off',
          'Threat model; RLS policy draft; consent kit',
          'UX freeze after officer walkthrough'],'G1 · requirement log'),
        ('P2 · FIELD DATA ENGINE',GREEN,[
          '500+ packs × 4 faces across 15 shops',
          'Hard negatives: ₹1/₹2/₹5 coins, round logos',
          'Double-review annotation QA (CVAT)',
          'Leakage-safe 70/20/10 split by product'],'G2 · dataset manifest'),
        ('P3 · MODEL v2 & OFFLINE',PURPLE,[
          'YOLOv8n retrain @640 px, mosaic + HSV aug',
          'Targets: mAP@50 ≥ 0.85, PDP recall ≥ 0.90',
          'INT8 quantisation; NNAPI / GPU delegates',
          'Benchmark on 3 ARM phones, battery & heat'],'G3 · on-device report'),
        ('P4 · PRODUCTION HARDENING',GOLD,[
          'Supabase RLS per role; signed upload URLs',
          'Idempotent sync; crash-safe offline queue',
          'Secrets out of APK; token rotation drill',
          '500-request burst + restart recovery tests'],'G4 · resilience log'),
        ('P5 · MARKET PILOT',NAVY,[
          '100+ real audits across 15 partner shops',
          'Officer usability sessions (SUS scoring)',
          'Field latency / accuracy telemetry log',
          'Weekly pilot-metrics review against gate targets'],'G5 · pilot evidence pack'),
        ('P6 · LAUNCH PACKAGE',RED,[
          'Defect burn-down to zero critical issues',
          'Legal-language review by LM domain expert',
          'Impact dossier: before/after field metrics',
          '3× demo rehearsals; final submission'],'G6 · submission dossier')]
for i,(nm,c,items,gate) in enumerate(cols14):
    x=.58+(i%3)*4.12; y=2.56+(i//3)*2.18
    hcard(s,x,y,3.9,1.96,nm,items,c,9.5,8)
    chip(s,x+.10,y+1.62,3.68,gate.upper(),PALE,c,7.5,.24)
footer(s,'M1–M6 MILESTONE DIAMONDS ON THE TIMELINE')

# ================= 15. TEAM ROLES =================
s=S[14]; clean(s); title(s,'Team composition and roles')
table(s,.58,1.65,12.2,3.6,['Member','Role','Owns during the 75 days','Deliverable accountability'],[
 ['Rahul Kumar','Team Lead — Product & Validation','Milestone management, officer & shop access, consent protocol, integration decisions','M1 requirements log • M5 pilot sign-off'],
 ['Aryan Singh','Mobile & Systems','Flutter capture flow, offline queue, API contracts, Android release engineering','On-device app v2 • sync pipeline'],
 ['Himanshi Jakhar','AI & Data','Dataset protocol, annotation QA, YOLO retraining, evaluation & model card','Frozen dataset • benchmarked model v2'],
 ['Ajay Tewatia','Compliance & QA','Rule 6/7/9/18 matrix, 84+ test cases, audit wording, references','Signed statutory logic • QA report'],
 ['Vishwanath Sharma','Dashboard & DevOps','Control-room UI, maps, evidence UX, deployment & monitoring','Live dashboard • demo runbook'],
],[1.55,2.15,5.3,3.2],9,9.5)
box3d(s,.58,5.50,12.2,1.1,PALE,GREY)
txt(s,.80,5.60,11.6,.25,'OPERATING SYSTEM OF THE TEAM',11,NAVY,True)
ops=[('Weekly demo Friday','Every stream shows working output',BLUE),('Pair review','No critical module owned by one person',GREEN),
     ('Shared tracker','All 6 gates visible to every member',GOLD),('Definition of done','Demo + tests + docs at every gate',PURPLE)]
for i,(a,b2,c) in enumerate(ops):
    x=.80+i*3.0
    chip(s,x,5.92,1.55,a,c,WHITE,8)
    txt(s,x,6.23,2.85,.3,b2,8.5,MID)
footer(s)

# ================= 16. RESOURCES (3-pillar redesign) =================
s=S[15]; clean(s); title(s,'Resource/facility requirements')
def pillar(x,head,c,items):
    box(s,x+.05,1.67,3.95,4.30,SHADOW,SHADOW)
    box(s,x,1.62,3.95,4.30,WHITE,c,True,1.4)
    hb=box(s,x,1.62,3.95,.42,c,c)
    tf=hb.text_frame; tf.vertical_anchor=MSO_ANCHOR.MIDDLE; tf.margin_left=Inches(.14)
    p=tf.paragraphs[0]; r=p.add_run(); r.text=head
    r.font.name=FONT; r.font.size=Pt(11.5); r.font.bold=True; r.font.color.rgb=WHITE
    for i,(it,st,sc) in enumerate(items):
        y=2.16+i*.76
        box(s,x+.13,y,3.69,.66,PALE,GREY)
        txt(s,x+.24,y+.06,2.45,.54,it,8.5,INK,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
        chip(s,x+2.72,y+.19,1.0,st,sc,WHITE,7,.26)
pillar(.58,'HARDWARE & FIELD KIT',BLUE,[
 ('2 Android dev phones + 3 ARM benchmark phones','READY',GREEN),
 ('₹10 reference coins ×5 + steel rulers ×2','READY',GREEN),
 ('Phone stand, lighting, sample retail packs','READY',GREEN),
 ('15-shop pilot pack inventory','D1–10',GOLD),
 ('Consent & evidence stationery kit','D1–10',GOLD)])
pillar(4.70,'COMPUTE & SOFTWARE',GREEN,[
 ('Team laptops — build, train, dashboard','READY',GREEN),
 ('Free-tier GPU (Colab) for YOLO retraining','READY',GREEN),
 ('Flutter • TFLite • ML Kit — open source','READY',GREEN),
 ('FastAPI • Supabase • Workers — free tier','READY',GREEN),
 ('CI scripts + 84-test regression harness','READY',GREEN)])
pillar(8.82,'PEOPLE & PARTNERSHIPS',GOLD,[
 ('J.C. Bose CSE labs & demo space','REQUESTED',GOLD),
 ('Open-source support channels (Ultralytics, Flutter)','READY',GREEN),
 ('LM officer as statutory reviewer','D1–10',GOLD),
 ('15 shop-owner pilot consents','D1–10',GOLD),
 ('GS1 / Open Food Facts public data','READY',GREEN)])
box3d(s,.58,6.12,12.2,.70,PALE,GREY)
txt(s,.80,6.20,3.4,.26,'RESOURCE READINESS: 10 / 15 SECURED',10,NAVY,True)
box(s,4.40,6.26,5.4,.26,WHITE,GREY,False)
box(s,4.40,6.26,5.4*10/15,.26,GREEN,GREEN,False)
txt(s,9.95,6.20,2.7,.26,'remaining 5 scheduled D1–10',8.5,MID)
txt(s,.80,6.52,11.6,.24,'Deliberately lean: no fabrication lab, no proprietary licences, no dedicated servers — a phone, a ₹10 coin and open-source software.',8.5,GREEN,True)
footer(s)

# ================= 17. TRL (journey map redesign) =================
s=S[16]; clean(s); title(s,'Entry and Target TRL, if any')
trln=['Basic principles','Concept formulated','Proof of concept','Lab validated','Relevant env. tested','Relevant env. demo','Operational demo','System qualified','Mission proven']
segw=12.2/9
for i in range(9):
    x=.58+i*segw
    c=GREEN if i<4 else (GOLD if i<6 else RGBColor(228,232,240))
    box(s,x,1.78,segw-.05,.62,c,c,False)
    txt(s,x,1.84,segw-.05,.22,f'TRL {i+1}',9,WHITE if i<6 else MID,True,PP_ALIGN.CENTER)
    txt(s,x+.02,2.06,segw-.09,.30,trln[i],6.5,WHITE if i<6 else MID,False,PP_ALIGN.CENTER)
mk=s.shapes.add_shape(MSO_SHAPE.ISOSCELES_TRIANGLE,Inches(.58+3*segw+segw/2-.11),Inches(2.46),Inches(.22),Inches(.16))
mk.fill.solid(); mk.fill.fore_color.rgb=GREEN; mk.line.fill.background(); mk.shadow.inherit=False
txt(s,.58+3*segw-.45,2.64,2.2,.2,'WE ARE HERE — TRL 4',8.5,GREEN,True,PP_ALIGN.CENTER)
fl=s.shapes.add_shape(MSO_SHAPE.ISOSCELES_TRIANGLE,Inches(.58+5*segw+segw/2-.11),Inches(2.46),Inches(.22),Inches(.16))
fl.fill.solid(); fl.fill.fore_color.rgb=GOLD; fl.line.fill.background(); fl.shadow.inherit=False
txt(s,.58+5*segw-.45,2.64,2.2,.2,'TARGET D75 — TRL 6',8.5,GOLD,True,PP_ALIGN.CENTER)
table(s,.58,2.98,12.2,2.5,['TRL milestone','Jury-checkable proof required','Our evidence / scheduled plan'],[
 ['TRL 3 — Proof of concept','Core algorithm works on bench data','Coin-calibrated mm measurement reproduced across bench images'],
 ['TRL 4 — Lab validated (ENTRY)','Integrated system works end-to-end in lab','84+ automated tests • live audits AUD-2026-415044 / 536989 • realtime dashboard'],
 ['TRL 5 — Tested in relevant env.','Components proven under field conditions','D53–63: telemetry from 15-shop pilot — latency, accuracy, failure log'],
 ['TRL 6 — Demonstrated (TARGET)','Integrated demo in relevant environment','D63: 100+ field audits + officer-reviewed statutory logic + pilot evidence pack'],
],[2.5,4.1,5.6],8.5,9)
hcard(s,.58,5.70,5.95,1.12,'WHAT TRL 4 MEANS TODAY',[
 'Working app + trained model + live control room, proven in lab runs',
 'Every subsystem covered by repeatable automated evidence'],GREEN,10.5,8.5)
hcard(s,6.83,5.70,5.95,1.12,'WHAT UNLOCKS TRL 6',[
 'Model v2 trained on real-shop data, benchmarked on ARM phones',
 '100+ pilot audits with officers in live market conditions'],GOLD,10.5,8.5)
footer(s)

# ================= 18. TECH DRAWINGS (real coin + annotations) =================
s=S[17]; clean(s); title(s,'Technical drawings/calculations/simulation')
txt(s,.58,1.56,3.6,.24,'CALIBRATION REFERENCE — ₹10 COIN',10.5,NAVY,True)
CW=2.72
cw,ch=pic(s,IM_COIN,.75,1.86,w=CW)
cx0,cy0=.75,1.86
dia_y=cy0+ch*.5
ln=s.shapes.add_connector(MSO_CONNECTOR.STRAIGHT,Inches(cx0+.06),Inches(dia_y),Inches(cx0+CW-.06),Inches(dia_y))
ln.line.color.rgb=RED; ln.line.width=Pt(1.75)
le=ln.line._get_or_add_ln()
for tag in ('a:headEnd','a:tailEnd'):
    e=le.makeelement(qn(tag),{'type':'triangle','w':'med','len':'med'}); le.append(e)
chip(s,cx0+CW/2-.75,dia_y+.08,1.5,'Ø 27.00 mm',RED,WHITE,8.5,.24)
ring=s.shapes.add_shape(MSO_SHAPE.OVAL,Inches(cx0+CW*.21),Inches(cy0+ch*.21),Inches(CW*.58),Inches(ch*.58))
ring.fill.background(); ring.line.color.rgb=BLUE; ring.line.width=Pt(1.5); ring.shadow.inherit=False
dl=ring.line._get_or_add_ln(); dd=dl.makeelement(qn('a:prstDash'),{'val':'dash'}); dl.insert(0,dd)
txt(s,cx0-.17,cy0+ch+.12,3.1,.2,'ring ratio 0.60 → coin authenticity check',7.5,BLUE,True,PP_ALIGN.CENTER)
chip(s,cx0+CW/2-.85,cy0-.13,1.7,'DETECTED: 193.3 px',NAVY,WHITE,8,.24)
code_panel(s,.58,5.02,3.55,1.28,[
 's  = 27.00 / 193.3',
 '   = 0.13968 mm/px',
 'h_mm = h_px × s'],10)
txt(s,.58,6.38,3.55,.4,'One coin in frame turns every photo into a measuring instrument.',8,MID,True)
txt(s,4.42,1.56,8.2,.24,'MEASUREMENT TRACE — PIXELS TO LEGAL VERDICT',10.5,NAVY,True)
trace=[('Coin ROI','193.3 px',BLUE),('Scale','0.13968 mm/px',PURPLE),('MRP token','21.03 px',GOLD),('Height','2.94 mm',GREEN),('Verdict','PASS',NAVY)]
for i,(a,b2,c) in enumerate(trace):
    x=4.42+i*1.70
    box3d(s,x,1.86,1.56,.88,WHITE,c)
    txt(s,x+.04,1.95,1.48,.24,a,9.5,c,True,PP_ALIGN.CENTER)
    txt(s,x+.04,2.26,1.48,.28,b2,9,INK,True,PP_ALIGN.CENTER)
    if i<4: arrow(s,x+1.57,2.30,x+1.69,2.30,NAVY,2)
txt(s,4.42,2.92,4.0,.24,'ERROR BUDGET & SENSITIVITY',10,NAVY,True)
table(s,4.42,3.18,4.05,2.6,['Error source','Bound','Effect @ 3 mm text'],[
 ['Coin edge detection','±2 px','±1.0% → ±0.03 mm'],
 ['Camera tilt ≤ 5°','cos θ','≤ 0.4% → ±0.01 mm'],
 ['Print curvature','multi-face','retake prompt'],
 ['Combined worst case','—','≈ ±0.05 mm'],
 ['Review band','±0.30 mm','6× safety margin'],
],[1.5,.95,1.6],8,8.5)
txt(s,8.72,2.92,4.0,.24,'WHAT THE DOSSIER STORES',10,NAVY,True)
table(s,8.72,3.18,4.06,2.6,['Field','Live example'],[
 ['Raw pixels','21.03 px'],
 ['Scale','0.13968 mm/px'],
 ['Source face','back / side / top'],
 ['Photo hash','SHA-256'],
 ['Geotag','28.6139°N ±4.2 m'],
 ['Model version','v1 (frozen classes)'],
],[1.7,2.36],8,8.5)
box(s,4.42,5.98,8.36,.70,SKY,BLUE)
txt(s,4.62,6.06,8.0,.54,'Engineering conclusion: total measurement uncertainty (≈ ±0.05 mm) is 6× smaller than the ±0.30 mm statutory review band — verdicts at the legal boundary stay stable and defensible.',9.5,NAVY,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
footer(s)

# ================= 19. LITERATURE =================
s=S[18]; clean(s); title(s,'Literature/patent survey')
hcard(s,.58,1.62,4.0,2.9,'STATUTORY FOUNDATION',[
 'Legal Metrology Act, 2009 — enforcement powers & penalties',
 'LM (Packaged Commodities) Rules, 2011 + 2021/2022 amendments',
 'Rule 6: mandatory declarations • Rule 7: Table-I text heights',
 'Rule 9: manner of declaration • Rule 18(2): price discipline',
 'RBI coinage specs: ₹10 bimetallic, Ø 27 mm',
 'GS1 General Specifications: GTIN-13 / EAN-13, prefix 890'],BLUE,11,8.5)
hcard(s,4.73,1.62,4.0,2.9,'TECHNOLOGY PRIOR ART',[
 'YOLO-family detectors: proven real-time localisation on mobile NPUs',
 'ML Kit Text Recognition v2: production Latin + Devanagari OCR',
 'TFLite/LiteRT: industry standard for on-device inference',
 'Open Food Facts: open GTIN product reference data',
 'Studied national-winning SIH decks for evidence & architecture patterns'],PURPLE,11,8.5)
hcard(s,8.88,1.62,3.9,2.9,'WHERE WE STAND APART',[
 'No surveyed tool measures statutory text height from a coin reference',
 'No tool fuses OCR + barcode + rulebook + evidence sealing offline',
 'Enforcement-grade traceability absent from consumer apps',
 'Patent landscape (IN/WO classes G06V, G01B) shows the combination is open'],GREEN,11,8.5)
box3d(s,.58,4.72,12.2,1.0,SKY,BLUE)
txt(s,.80,4.82,11.8,.26,'SURVEY CONCLUSION',11,BLUE,True)
txt(s,.80,5.10,11.8,.55,'Components are individually mature — their enforcement-focused integration is unclaimed territory. Packaging Auditor\'s ₹10-calibrated statutory measurement pipeline is a genuinely novel, defensible contribution.',11.5,NAVY,True)
for i,(a,b2) in enumerate([('6','Acts, rules & standards reviewed'),('5','winning decks analysed'),('2','patent classes screened'),('4','OSS stacks evaluated')]):
    x=.58+i*3.1
    box3d(s,x,5.95,2.9,.75,WHITE,GREY)
    txt(s,x+.12,6.03,.8,.4,a,19,GOLD,True)
    txt(s,x+.85,6.09,2.0,.5,b2,9,MID)
footer(s)

# ================= 20. LAB ACCESS (3 pillars + detailed phase timeline) =================
s=S[19]; clean(s); title(s,'Laboratory/fabrication access')
def pillar20(x,head,c,pale,items):
    box(s,x+.05,1.61,3.95,3.38,SHADOW,SHADOW)
    box(s,x,1.56,3.95,3.38,WHITE,c,True,1.4)
    hb=box(s,x,1.56,3.95,.42,c,c)
    tf=hb.text_frame; tf.vertical_anchor=MSO_ANCHOR.MIDDLE; tf.margin_left=Inches(.14)
    p=tf.paragraphs[0]; r=p.add_run(); r.text=head
    r.font.name=FONT; r.font.size=Pt(11); r.font.bold=True; r.font.color.rgb=WHITE
    for i,(it,note,badge) in enumerate(items):
        y=2.06+i*.57
        box(s,x+.13,y,3.69,.52,PALE,GREY)
        txt(s,x+.24,y+.04,2.95,.22,it,8.5,NAVY,True)
        txt(s,x+.24,y+.27,3.35,.22,note,7,MID)
        chip(s,x+3.12,y+.07,.62,badge,pale,c,6,.18)
pillar20(.58,'DEVELOPMENT ENVIRONMENT',BLUE,SKY,[
 ('J.C. Bose CSE computing labs','builds • dataset QA • evaluation • demos','24×7'),
 ('Team laptops + CI harness','84-test regression on every commit','84 tests'),
 ('ARM device farm (3 phones)','latency, battery & thermal benchmarks','3 tiers'),
 ('Deployed cloud test stack','live dashboard, storage & sync checks','LIVE'),
 ('Model training pipeline','YOLOv8n fine-tune + frozen-class evaluation','GPU')])
pillar20(4.70,'FIELD & PILOT INFRASTRUCTURE',GREEN,LGREEN,[
 ('15 Delhi–Faridabad retail shops','owner-consented pilot audit sites','15 sites'),
 ('Consent & permission workflow','forms, signage, PII-minimised handling','signed'),
 ('Pocket field kit','phone • ₹10 coins • ruler • stand','4 items'),
 ('Travel & logistics (₹6,000)','15 structured market visits','budgeted'),
 ('Reference pack library','37 SKUs spanning Table-I size bands','37 SKUs')])
pillar20(8.82,'EXPERT & INSTITUTIONAL SUPPORT',GOLD,LGOLD,[
 ('Open-source communities','Ultralytics • Flutter • ML Kit channels','active'),
 ('LM officer reviewer','statutory matrix & language sign-off','sign-off'),
 ('GS1 / Open Food Facts data','public GTIN reference lookups','public'),
 ('University demo space','judging & stakeholder presentations','booked'),
 ('Peer design reviews','security & privacy walkthrough each sprint','sprintly')])
# detailed, self-contained pilot timeline
box3d(s,.58,5.06,12.2,1.78,PALE,GREY)
txt(s,.80,5.14,7.6,.22,'PILOT LOGISTICS TIMELINE — HOW THE 75 DAYS RUN ON THE GROUND',10.5,NAVY,True)
txt(s,7.30,5.16,5.25,.2,'Days 26–52 in between = model training & hardening (slide 14)',7.5,MID,False,PP_ALIGN.RIGHT)
phases20=[('DAYS 1–10 — GROUNDWORK',BLUE,SKY,
  'Shop-owner consent drive across 15 Delhi–Faridabad stores; Legal Metrology officer interviews; field-kit assembly.',
  'OUT: 15 signed consent forms'),
 ('DAYS 11–25 — DATA CIRCUITS',GREEN,LGREEN,
  'Structured collection circuits through all 15 shops; 500+ pack photos captured and annotated for training.',
  'OUT: dataset v1 frozen'),
 ('DAYS 30–45 — DEVICE BENCHMARKS',PURPLE,LPURPLE,
  'ARM device-farm runs: latency, battery & thermal profiling on 3 phone classes; offline-sync stress tests.',
  'OUT: benchmark report + fixes'),
 ('DAYS 53–63 — LIVE PILOT',NAVY,SKY,
  'Supervised pilot audits in all 15 shops; officer usability sessions (SUS); 100+ sealed dossiers on dashboard.',
  'OUT: pilot evidence pack')]
for i,(hd,c,pale,body,out) in enumerate(phases20):
    x=.80+i*3.0
    hcard(s,x,5.42,2.84,1.28,hd,None,c,8,hh=.26)
    txt(s,x+.11,5.73,2.62,.62,body,7.5,INK)
    chip(s,x+.11,6.42,2.0,out,pale,c,6.5,.20)
    if i<3: arrow(s,x+2.87,6.06,x+3.00,6.06,NAVY,1.5)
footer(s)

# ================= 21. NOVELTY (cards + moat matrix) =================
s=S[20]; clean(s); title(s,'Novelty and IPR potential')
box(s,.58,1.50,12.2,.40,NAVY,NAVY)
txt(s,.82,1.52,11.75,.36,'WHY THIS EXISTS NOWHERE ELSE — the ₹10 coin in every pocket becomes a certified 27.00-mm standard: measurement + statute + sealed evidence in one offline scan, at zero hardware cost.',10,WHITE,True,PP_ALIGN.LEFT,MSO_ANCHOR.MIDDLE)
nov=[('N1','Coin-calibrated legal metrology','₹10 coin as certified 27.00 mm reference, authenticated by ring signature',BLUE),
     ('N2','Multi-face declaration search','Front/back/side/top hunt with photo-proven "absent" violation path',GREEN),
     ('N3','Boundary-honest verdicts','±0.30 mm review band gives stable outcomes at legal limits',PURPLE),
     ('N4','Glass-box statutory engine','Observed vs required value + source + confidence on all 16 sections',GOLD),
     ('N5','Offline-to-courtroom pipeline','No-network scan matures into hash-sealed live dossier',NAVY),
     ('N6','Dual-channel verification','Officer & consumer modes on one evidence foundation',RED)]
for i,(n,h,b2,c) in enumerate(nov):
    x=.58+(i%3)*4.12; y=2.02+(i//3)*1.04
    box3d(s,x,y,3.9,.96,WHITE,c)
    chip(s,x+.11,y+.08,.46,n,c,WHITE,8.5,.24)
    txt(s,x+.66,y+.065,3.2,.24,h,10,NAVY,True)
    txt(s,x+.13,y+.36,3.64,.56,b2,8,MID)
txt(s,.58,4.14,8.0,.24,'COMPETITIVE MOAT — CAPABILITY MATRIX',10.5,NAVY,True)
table(s,.58,4.38,12.2,1.9,['Capability','Consumer apps','OCR tools','Cloud AI suites','PACKAGING AUDITOR'],[
 ['Coin-calibrated mm measurement','✗','✗','✗','✓'],
 ['Rule 7 Table-I height verdicts','✗','✗','✗','✓'],
 ['Fully offline field operation','partial','✗','✗','✓'],
 ['Hash-sealed evidence chain','✗','✗','partial','✓'],
 ['Officer + consumer dual mode','partial','✗','✗','✓'],
],[4.0,1.95,1.85,2.1,2.3],9,9,align_center_cols=(1,2,3,4))
ipr=['Document inventive combination (done)','Formal prior-art / FTO search — P3','Provisional filing decision — P6']
for i,t in enumerate(ipr):
    x=.58+i*4.15
    sh=s.shapes.add_shape(MSO_SHAPE.CHEVRON,Inches(x),Inches(6.46),Inches(4.3),Inches(.46))
    sh.fill.solid(); sh.fill.fore_color.rgb=[NAVY,BLUE,GOLD][i]; sh.line.color.rgb=WHITE; sh.shadow.inherit=False
    tf=sh.text_frame; tf.word_wrap=False; tf.margin_left=Inches(.2); tf.vertical_anchor=MSO_ANCHOR.MIDDLE
    p=tf.paragraphs[0]; p.alignment=PP_ALIGN.CENTER
    r=p.add_run(); r.text=t; r.font.name=FONT; r.font.size=Pt(9); r.font.bold=True; r.font.color.rgb=WHITE
footer(s)

# ================= 22. REFERENCES (grouped, dense) =================
s=S[21]; clean(s); title(s,'REFERENCES')
def refgroup(x,y,w,head,items,c):
    txt(s,x,y,w,.24,head,10.5,c,True)
    rich(s,x,y+.26,w,1.9,items,9,INK,False,4,1.1)
refgroup(.58,1.60,5.95,'STATUTES & STANDARDS',[
 '1. Legal Metrology (Packaged Commodities) Rules, 2011 & amendments — DoCA. consumeraffairs.nic.in',
 '2. The Legal Metrology Act, 2009 — India Code.',
 '3. The Coinage Act, 2011 & RBI ₹10 bimetallic coin specification (Ø 27 mm). rbi.org.in',
 '4. GS1 General Specifications — GTIN / EAN-13; ISO/IEC 15420 symbology. gs1.org',
 '5. OIML R79 — Labeling requirements for prepackaged products. oiml.org'],BLUE)
refgroup(6.80,1.60,5.95,'TECHNOLOGY & FRAMEWORKS',[
 '6. Google ML Kit Text Recognition v2 — Latin + Devanagari. developers.google.com/ml-kit',
 '7. TensorFlow Lite / LiteRT on-device ML. ai.google.dev/edge/litert',
 '8. Ultralytics YOLOv8 — documentation & licensing. docs.ultralytics.com',
 '9. Flutter & Dart — cross-platform engineering. flutter.dev',
 '10. Supabase (Postgres, Auth, RLS, Realtime) & Cloudflare Workers docs.'],PURPLE)
refgroup(.58,3.78,5.95,'DATA & BENCHMARK SOURCES',[
 '11. Open Food Facts — open product & GTIN database. openfoodfacts.org',
 '12. Project dataset: 4-class annotations (pdp, barcode, nutrition table, coin), frozen class order.',
 '13. Winning SIH presentation corpus — structure & evidence-display study.'],GREEN)
refgroup(6.80,3.78,5.95,'PROJECT EVIDENCE TRAIL',[
 '14. Engineering logs: 37/37 + 23/23 + 15/15 + 9/9 test batteries; 160-request stress run.',
 '15. Live audit dossiers AUD-2026-415044 & AUD-2026-536989 with sealed photo evidence.',
 '16. SEVA FIRST 2026 official template & Screen-1 dossier — DTU portal.'],GOLD)
box3d(s,.58,5.62,12.2,1.0,SKY,BLUE)
txt(s,.80,5.72,11.8,.24,'PROJECT AT A GLANCE',10.5,BLUE,True)
glance=[('16','statutory sections automated'),('0.801','mAP@50 detection model'),('84+','automated tests, all green'),('2','live end-to-end audit dossiers'),('< 2 min','per-pack inspection target')]
for i,(a,b2) in enumerate(glance):
    x=.80+i*2.37
    box(s,x,6.00,2.2,.52,WHITE,GREY)
    txt(s,x+.1,6.05,.95,.4,a,14,NAVY,True)
    txt(s,x+.95,6.09,1.22,.4,b2,7.5,MID)
footer(s)

prs.save(str(PPTX))
print('saved',PPTX, round(PPTX.stat().st_size/1048576,2),'MB')
