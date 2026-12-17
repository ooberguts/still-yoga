#!/usr/bin/env python3
"""Bake the shared rig. Fixed sample indices keep joints aligned between keys."""
import json
from pathlib import Path
from reviewed_motion import build_clips
ROOT=Path(__file__).resolve().parents[1]

def limb(values):
    assert len(values)==8, values
    joints=list(zip(values[::2],values[1::2]))
    points=[]
    for a,b,n in zip(joints,joints[1:],(10,10,3)):
        for i in range(n):
            points.append([round(x+(y-x)*i/n,3) for x,y in zip(a,b)])
    return points+[list(joints[-1])]

def bake(s):
    assert len(s['torso'])==6
    a,b,c,d,e,f=s['torso']
    spine=[]
    for k in range(24):
        t=k/23;u=1-t
        spine.append([round(u*u*a+2*u*t*c+t*t*e,3),round(u*u*b+2*u*t*d+t*t*f,3)])
    return dict(s,torso=spine,arms=list(map(limb,s['arms'])),legs=list(map(limb,s['legs'])))

def main():
    raw=json.loads((ROOT/'content/pose_geometry.json').read_text())
    library=json.loads((ROOT/'content/library.json').read_text())
    shapes,clips=build_clips(raw,library,bake)
    result=dict(schema_version=3,points_per_path=24,shapes=shapes,clips=clips)
    (ROOT/'content/pose_motion.json').write_text(json.dumps(result,separators=(',',':'))+'\n')
    print(f'Built {len(clips)} pose clips and {len(shapes)} reusable motion shapes.')
if __name__=='__main__':main()
