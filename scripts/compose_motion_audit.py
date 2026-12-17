"""Compose native-rendered contact sheets for visual review, not correctness certification."""
import json
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
ROOT=Path(__file__).resolve().parents[1];dest=ROOT/'.runtime/motion-audit'
def font(size):
    for path in ['/System/Library/Fonts/HelveticaNeue.ttc','DejaVuSans.ttf']:
        try:return ImageFont.truetype(path,size)
        except OSError:pass
    return ImageFont.load_default()
library=json.loads((ROOT/'content/library.json').read_text())['poses']
clips=json.loads((ROOT/'content/pose_motion.json').read_text())['clips']
ids=list(library)
for start in range(0,len(ids),7):
    page=Image.new('RGB',(1500,1330),'#f6f5f0');d=ImageDraw.Draw(page)
    d.text((20,10),f'Motion review · {start+1}–{min(start+7,len(ids))} · phase 0%, 20%, 40%, 60%, 80%',fill='#293a33',font=font(22))
    for row,id in enumerate(ids[start:start+7]):
        y=55+row*180;p=library[id]
        d.text((12,y+12),id,fill='#293a33',font=font(18));d.text((12,y+40),clips[id]['kind'],fill='#687269',font=font(15))
        for frame in range(5):
            art=Image.open(dest/f'frames/{id}-{frame}.png').convert('RGBA');art.thumbnail((256,172));page.paste(art,(210+frame*256,y),art)
        d.line((10,y+174,1490,y+174),fill='#dedfd6')
    page.save(dest/f'page-{start//7+1:02}.jpg')
print(f'Created {(len(ids)+6)//7} review sheets in {dest}')
