"""Helpers for maintaining the hand-checked, source-timed content library."""
import json
from pathlib import Path
PATH=Path(__file__).resolve().parents[1]/'content/library.json'
def load():return json.loads(PATH.read_text())
def save(data):PATH.write_text(json.dumps(data,indent=2)+'\n')
def add_pose(data,key,name,base,art=None,entry=None,cues=None,easier=None,dynamic=False):
    p=data['poses'][base].copy();p.update(name=name,art=art or p['art'],dynamic=dynamic)
    if entry:p['entry']=entry
    if cues:p['cues']=cues
    if easier:p['easier']=easier
    data['poses'][key]=p

def add_preset(data,key,title,video,start,sequence,focus='full',views='',rank=0):
    end=start+sum(s[1] for s in sequence)+10*(len(sequence)-1)
    p=dict(id=key,title=title,subtitle='Mady Morrison · '+title,kind='mady',focus=[focus],color='sage' if focus=='shoulders' else 'clay',hero=data['poses'][sequence[0][0]]['art'],video=video,sourceStart=start,sourceEnd=end,sequence=sequence,views=views,rank=rank,description='The source exercise order, hold lengths and 10-second rests, with original Still diagrams and cue sounds. Video intro and outro omitted.')
    data['presets']=[x for x in data['presets'] if x['id']!=key]+[p]
    return p
