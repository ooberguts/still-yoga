#!/usr/bin/env python3
"""Validate or add a data-only avatar profile with Python's standard library."""
import argparse,json,math,re
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
STYLES={'human','stick','robot','fox','rabbit','bear','cat','plant'}
CATEGORIES={'people','simple','robots','creatures','garden'}
COLORS={'skin','hair','shirt','pants','accent','mat'}
REQUIRED={'name','description','style','category','expression',*COLORS}
OPTIONAL={'hair_style','accessory','head_shape','body_width','arm_width','leg_width','personality','head_scale','body_shape','eye_style','mouth_style','face_detail'}
RANGES={'body_width':(9,40),'arm_width':(6,16),'leg_width':(8,24),'head_scale':(.8,1.2)}
PERSONALITY={'breath_period':(3.5,8),'breath_amount':(0,.012),'blink_interval':(3,8),'wave_speed':(2,5),'greeting_seconds':(1.5,3.5)}
def validate(id,p):
    errors=[]
    if not isinstance(id,str) or not re.fullmatch('[a-z][a-z0-9_-]{1,31}',id):errors.append('id must be 2–32 lowercase ASCII letters, digits, underscores or hyphens, starting with a letter')
    if not isinstance(p,dict):return errors+['profile must be an object']
    for k in REQUIRED-p.keys():errors.append('missing '+k)
    for k in p.keys()-REQUIRED-OPTIONAL:errors.append('unknown field '+k)
    for k,n in [('name',32),('description',100)]:
        if not isinstance(p.get(k),str) or not 1<=len(p.get(k,''))<=n or any(c in p.get(k,'') for c in '<>&"\n\r'):errors.append(f'{k} must be 1–{n} plain-text characters')
    for k,values in [('style',STYLES),('category',CATEGORIES),('expression',{'focused','calm','curious','happy'}),('hair_style',{'bun','crop','bob','none'}),('accessory',{'none','glasses'}),('head_shape',{'round','visor'}),('body_shape',{'neutral','feminine','masculine'}),('eye_style',{'dots','oval','soft'}),('mouth_style',{'soft','smile','neutral'}),('face_detail',{'none','freckles','blush','brows'})]:
        if k in p and (not isinstance(p[k],str) or p[k] not in values):errors.append(f'{k} must be one of '+', '.join(sorted(values)))
    for k in COLORS:
        if not isinstance(p.get(k),str) or not re.fullmatch('#[0-9a-fA-F]{6}',p.get(k,'')):errors.append(k+' must be a #RRGGBB color')
    def number(k,v,limits):
        if isinstance(v,bool) or not isinstance(v,(float,int)) or not math.isfinite(v) or not limits[0]<=v<=limits[1]:errors.append(f'{k} must be a finite number in {limits}')
    for k,limits in RANGES.items():
        if k in p:number(k,p[k],limits)
    if 'personality' in p:
        if not isinstance(p['personality'],dict):errors.append('personality must be an object')
        else:
            for k,v in p['personality'].items():
                if k not in PERSONALITY:errors.append('unknown personality field '+k)
                else:number('personality.'+k,v,PERSONALITY[k])
    return errors

def main():
    parser=argparse.ArgumentParser(description=__doc__);sub=parser.add_subparsers(dest='command',required=True)
    v=sub.add_parser('validate');v.add_argument('file',nargs='?',type=Path,help='single {id,profile} file; omit to check the installed catalog')
    a=sub.add_parser('add');a.add_argument('file',type=Path);a.add_argument('--replace',action='store_true',help='explicitly replace an existing stable id')
    args=parser.parse_args();catalog_path=ROOT/'content/avatars.json';catalog=json.loads(catalog_path.read_text())
    supplied=None
    if args.file:
        supplied=json.loads(args.file.read_text())
        if not isinstance(supplied,dict) or set(supplied)!={'id','profile'}:parser.error('avatar file must contain exactly id and profile')
        if not isinstance(supplied['id'],str):parser.error('id must be a string')
        candidates={supplied['id']:supplied['profile']}
    else:candidates=catalog
    errors=[f'{id}: {e}' for id,p in candidates.items() for e in validate(id,p)]
    if errors:raise SystemExit('\n'.join(errors))
    if args.command=='add':
        id=supplied['id']
        if id in catalog and not args.replace:parser.error(f'{id} already exists; use another id or explicitly use --replace')
        catalog[id]=supplied['profile'];catalog_path.write_text(json.dumps(catalog,indent=2)+'\n');print('Added '+id+'. Run the Godot avatar and motion checks before distributing.')
    else:print(f'Validated {len(candidates)} avatar profile(s).')
if __name__=='__main__':main()
