import re, html
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib import colors
from reportlab.lib.units import mm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import BaseDocTemplate, PageTemplate, Frame, Paragraph, Spacer, Table, TableStyle, PageBreak, Preformatted, KeepTogether, Image, HRFlowable
D="/usr/share/fonts/truetype/dejavu/"
pdfmetrics.registerFont(TTFont("S",D+"DejaVuSans.ttf")); pdfmetrics.registerFont(TTFont("SB",D+"DejaVuSans-Bold.ttf"))
pdfmetrics.registerFont(TTFont("Se",D+"DejaVuSerif.ttf")); pdfmetrics.registerFont(TTFont("SeB",D+"DejaVuSerif-Bold.ttf"))
pdfmetrics.registerFont(TTFont("M",D+"DejaVuSansMono.ttf"))
from reportlab.pdfbase.pdfmetrics import registerFontFamily
registerFontFamily("S",normal="S",bold="SB",italic="S",boldItalic="SB")
INK=colors.HexColor("#2A1D14"); BR=colors.HexColor("#8E7447"); WAX=colors.HexColor("#8E3B34"); PAR=colors.HexColor("#F3EAD3")
def st(n,**k): return ParagraphStyle(n,**k)
BODY=st("b",fontName="S",fontSize=8.8,leading=12.4,textColor=INK,spaceAfter=3.5)
H1=st("h1",fontName="SeB",fontSize=19,leading=23,textColor=WAX,spaceBefore=6,spaceAfter=8)
H2=st("h2",fontName="SeB",fontSize=14,leading=18,textColor=WAX,spaceBefore=12,spaceAfter=5)
H3=st("h3",fontName="SeB",fontSize=11.2,leading=14.5,textColor=BR,spaceBefore=9,spaceAfter=3)
H4=st("h4",fontName="SB",fontSize=9.6,leading=13,textColor=INK,spaceBefore=6,spaceAfter=2)
BUL=st("bl",parent=BODY,leftIndent=12,bulletIndent=3)
BUL2=st("bl2",parent=BODY,leftIndent=26,bulletIndent=17)
QUO=st("q",parent=BODY,leftIndent=10,textColor=colors.HexColor("#5A4630"),backColor=colors.HexColor("#EFE3C4"),borderPadding=4)
CELL=st("c",fontName="S",fontSize=7.4,leading=9.6,textColor=INK)
CELLH=st("ch",parent=CELL,fontName="SB",textColor=colors.white)
CODE=st("code",fontName="M",fontSize=7.2,leading=9,textColor=INK,backColor=colors.HexColor("#EFE8D6"),borderPadding=3)
def inline(s):
    s=html.escape(s,quote=False)
    s=re.sub(r"`([^`]+)`",r'<font name="M" size="7.8" color="#5A3A2A">\1</font>',s)
    s=re.sub(r"\*\*([^*]+)\*\*",r"<b>\1</b>",s)
    s=re.sub(r"(?<![\w*])\*([^*\n]+)\*(?![\w*])",r'<font color="#5A4630">\1</font>',s)
    s=s.replace("[CONFIRMAR CON CLAUDE]",'<font color="#B03020"><b>[CONFIRMAR CON CLAUDE]</b></font>')
    return s
def hdr(c,doc):
    c.saveState(); c.setFillColor(BR); c.setFont("S",7)
    c.drawString(18*mm,10*mm,"MIXING LINE · La Última Nota · Biblia de historia v1.0"); c.drawRightString(A4[0]-18*mm,10*mm,"pág. %d"%doc.page)
    c.setStrokeColor(BR); c.line(18*mm,13*mm,A4[0]-18*mm,13*mm); c.restoreState()
doc=BaseDocTemplate("/workspace/mixing-line-v5/historia/HISTORIA_MIXING_LINE.pdf",pagesize=A4,leftMargin=18*mm,rightMargin=18*mm,topMargin=16*mm,bottomMargin=18*mm,title="Mixing Line · La Última Nota · Biblia de historia",author="Grok Bot")
fr=Frame(doc.leftMargin,doc.bottomMargin,doc.width,doc.height,id="f")
cover=PageTemplate(id="cover",frames=[fr],onPage=lambda c,d:None); doc.addPageTemplates([PageTemplate(id="n",frames=[fr],onPage=hdr)])
W=doc.width
S=[]
# portada
P="/workspace/mixing-line-v5/historia/previews/"
S+= [Spacer(1,30*mm),Paragraph("MIXING LINE",st("t",fontName="SeB",fontSize=34,leading=40,textColor=WAX,alignment=1)),
Paragraph("«La Última Nota»",st("t2",fontName="Se",fontSize=22,leading=28,textColor=BR,alignment=1)),Spacer(1,6*mm),
Paragraph("Biblia de historia, mapa de desbloqueos y plan de producción",st("t3",fontName="S",fontSize=12,leading=16,textColor=INK,alignment=1)),
Paragraph("Versión 1.0 · 27 de noviembre de 2026 · español de Colombia · todo original",st("t4",fontName="S",fontSize=9,leading=13,textColor=BR,alignment=1)),Spacer(1,10*mm)]
def img(f,w=W):
    from PIL import Image as PI
    im=PI.open(P+f); h=w*im.height/im.width; return Image(P+f,width=w,height=h)
S+=[img("01_mapa_del_mundo.jpg"),PageBreak()]
lines=open("/workspace/mixing-line-v5/historia/HISTORIA_MIXING_LINE.md",encoding="utf-8").read().split("\n")
i=0; buf=[]
def flush():
    global buf
    if buf: S.append(Paragraph(inline(" ".join(buf)),BODY)); buf=[]
def table(rows):
    rows=[r for r in rows]
    hdrr=rows[0]; body=[r for r in rows[2:]]
    n=len(hdrr)
    data=[[Paragraph(inline(c),CELLH) for c in hdrr]]+[[Paragraph(inline(c),CELL) for c in (r+[""]*n)[:n]] for r in body]
    # anchos por longitud media
    L=[max(4,sum(len(r[k]) if k<len(r) else 0 for r in rows)/len(rows)) for k in range(n)]
    L=[min(l,60) for l in L]; tot=sum(L); cw=[max(14*mm,W*l/tot) for l in L]; sc=W/sum(cw); cw=[c*sc for c in cw]
    t=Table(data,colWidths=cw,repeatRows=1)
    t.setStyle(TableStyle([("BACKGROUND",(0,0),(-1,0),BR),("VALIGN",(0,0),(-1,-1),"TOP"),("GRID",(0,0),(-1,-1),0.3,colors.HexColor("#CDBB92")),("ROWBACKGROUNDS",(0,1),(-1,-1),[colors.white,PAR]),("LEFTPADDING",(0,0),(-1,-1),3),("RIGHTPADDING",(0,0),(-1,-1),3),("TOPPADDING",(0,0),(-1,-1),2),("BOTTOMPADDING",(0,0),(-1,-1),2)]))
    S.append(t); S.append(Spacer(1,4))
first_h=True
while i<len(lines):
    l=lines[i]
    if l.startswith("```"):
        flush(); j=i+1; code=[]
        while j<len(lines) and not lines[j].startswith("```"): code.append(lines[j]); j+=1
        S.append(Preformatted("\n".join(code),CODE)); S.append(Spacer(1,4)); i=j+1; continue
    if l.startswith("|"):
        flush(); rows=[]
        while i<len(lines) and lines[i].startswith("|"):
            rows.append([c.strip() for c in lines[i].strip().strip("|").split("|")]); i+=1
        table(rows); continue
    m=re.match(r"^(#{1,4}) (.*)",l)
    if m:
        flush(); k=len(m.group(1)); txt=inline(m.group(2))
        if k==1: S.append(Paragraph(txt,H1))
        elif k==2:
            if not first_h: S.append(PageBreak()) if re.match(r"^## \d+\.",l) and l.split()[1].rstrip(".") in [str(n) for n in range(1,15)] and False else None
            S.append(Paragraph(txt,H2)); first_h=False
        elif k==3: S.append(Paragraph(txt,H3))
        else: S.append(Paragraph(txt,H4))
        i+=1; continue
    if l.strip()=="---": flush(); S.append(HRFlowable(width="100%",color=BR,thickness=0.6,spaceBefore=3,spaceAfter=3)); i+=1; continue
    if not l.strip(): flush(); i+=1; continue
    if l.startswith(">"): flush(); S.append(Paragraph(inline(l.lstrip("> ")),QUO)); i+=1; continue
    mb=re.match(r"^(\s*)([-*]|\d+\.) (.*)",l)
    if mb:
        flush(); ind=len(mb.group(1)); bullet="•" if mb.group(2) in "-*" else mb.group(2)
        S.append(Paragraph(inline(mb.group(3)),BUL2 if ind>=2 else BUL,bulletText=bullet)); i+=1; continue
    if l.startswith("  ") and buf==[] and S and False: pass
    buf.append(l.strip()); i+=1
flush()
# anexo de imágenes
S.append(PageBreak()); S.append(Paragraph("Anexo · láminas",H1))
for f,t in [("02_mapa_de_desbloqueos.jpg","Mapa de desbloqueos"),("05_curva_del_dia.jpg","Curva del día"),("04_personajes_nuevos_siluetas.jpg","Personajes nuevos (siluetas)"),("03_los_25_guardianes.jpg","Los 25 guardianes")]:
    S.append(Paragraph(t,H3)); S.append(img(f,W if f!="03_los_25_guardianes.jpg" else W*0.8)); S.append(PageBreak())
doc.build(S)
print("ok")
