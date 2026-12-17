#!/usr/bin/env python3
"""Compose the original Godot-rendered portraits/frames. Optional developer dependency: Pillow."""
import json
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
ROOT=Path(__file__).resolve().parents[1];source=ROOT/'.runtime/avatar-previews';docs=ROOT/'docs'
def font(size,serif=False):
    paths=['/System/Library/Fonts/Supplemental/Georgia.ttf' if serif else '/System/Library/Fonts/HelveticaNeue.ttc','DejaVuSerif.ttf' if serif else 'DejaVuSans.ttf']
    for p in paths:
        try:return ImageFont.truetype(p,size)
        except OSError:pass
    return ImageFont.load_default()
catalog=json.loads((ROOT/'content/avatars.json').read_text());paper='#f6f5f0';ink='#293a33';muted='#687269'
sheet=Image.new('RGB',(1200,1400),paper);draw=ImageDraw.Draw(sheet)
draw.text((38,28),'The Still avatar collection',fill=ink,font=font(34,True));draw.text((40,74),'12 characters · shared pose guidance · individual idle personalities',fill=muted,font=font(18))
for i,(id,p) in enumerate(catalog.items()):
    x=36+(i%3)*380;y=115+(i//3)*312
    draw.rounded_rectangle((x,y,x+364,y+294),radius=14,fill='#fffefa',outline='#dedfd6',width=1)
    portrait=Image.open(source/(id+'.png')).convert('RGBA');portrait.thumbnail((332,213),Image.Resampling.LANCZOS);sheet.paste(portrait,(x+(364-portrait.width)//2,y+4),portrait)
    draw.text((x+18,y+216),p['name'],fill=ink,font=font(25,True));draw.text((x+18,y+253),p['description'],fill=muted,font=font(14))
sheet.save(docs/'avatar-catalog.png')
frames=[]
for f in sorted(source.glob('motion-*.png')):
    frame=Image.new('RGB',(960,330),paper);frame.paste(Image.open(f).convert('RGB'),(0,88));d=ImageDraw.Draw(frame)
    d.text((24,12),'One animated pose, interchangeable characters',fill=ink,font=font(24,True))
    for i,name in enumerate(['Sage','Moss','Clover']):d.text((i*320+24,57),name+' · Cat–cow',fill=muted,font=font(16))
    frames.append(frame.quantize(colors=96))
frames[0].save(docs/'pose-animation-preview.gif',save_all=True,append_images=frames[1:],duration=83,loop=0,optimize=True,disposal=2)
print('Created docs/avatar-catalog.png and docs/pose-animation-preview.gif')
