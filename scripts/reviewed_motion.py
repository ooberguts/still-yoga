"""Original movement-specific keys. Review notes and limitations: docs/MOTION-REVIEW.md.

Do not mirror an entire seated body to alternate sides: that exchanges the leg paths
and collapses them during interpolation. Preserve support anchors and go through center.
"""
import copy,math

def build_clips(raw,library,bake):
    shapes={k:bake(v) for k,v in raw.items()}
    def add(name,base,**changes):
        value=copy.deepcopy(raw[base]);value.update(changes);shapes[name]=bake(value);return name
    def upper_other(name,base):
        value=copy.deepcopy(shapes[base]);value['head'][0]=400-value['head'][0]
        for field in ['torso','arms']:
            paths=[value[field]] if field=='torso' else value[field]
            for path in paths:
                for point in path:point[0]=400-point[0]
        # Exchange anatomical arm paths, retaining the original leg identities.
        value['arms'].reverse();value['head_angle']=-value['head_angle'];value['face_yaw']=-value['face_yaw']
        if base in ['neck','neckForward']:
            value['torso']=copy.deepcopy(shapes[base]['torso']);value['arms']=copy.deepcopy(shapes[base]['arms'])
        shapes[name]=value;return name
    def cycle(names,seconds,labels,**extra):
        return dict(kind='dynamic',duration=seconds,keyframes=[dict(at=round(i/(len(names)-1),6),shape=n,cue=labels[i%len(labels)]) for i,n in enumerate(names)],**extra)
    def fixed_legs(name,base):shapes[name]['legs']=copy.deepcopy(shapes[base]['legs'])

    # Each limb has four landmarks. Reference the original supports directly.
    add('marchCenter','stand',arms=[[186,79,177,115,177,146,173,160],[214,79,223,115,223,146,227,160]],legs=[[192,142,183,188,177,235,163,240],[208,142,217,188,223,235,237,240]])
    upper_other('marchOther','stand')
    shapes['marchOther']['legs']=[[[400-x,y] for x,y in leg] for leg in reversed(shapes['stand']['legs'])]
    upper_other('sideOther','side')
    add('sideCenter','sit',arms=[[181,139,140,132,106,111,92,104],[219,139,260,132,294,111,308,104]])
    add('seatedCow','sit',head=[198,100],face_pitch=-.4,torso=[200,133,213,176,200,215])
    add('claspUp','sit',arms=[[181,139,143,126,176,105,190,103],[219,139,257,126,224,105,210,103]])
    add('circleLeft','sit',head=[191,105],torso=[191,138,181,174,200,215],arms=[[172,140,156,169,150,207,137,212],[210,140,232,174,250,207,263,212]])
    upper_other('circleRight','circleLeft')
    add('massageStroke','massage',arms=[[181,139,172,170,204,143,216,139],raw['massage']['arms'][1]])
    add('wristBack','wrist',head=[267,157],torso=[235,156,198,151,160,158],arms=[[234,159,240,199,248,236,266,240],[238,156,252,191,266,228,283,232]])
    add('dogBentA','dog')
    add('dogBentB','downDog',legs=[raw['downDog']['legs'][0],[191,97,196,165,138,213,148,232]])
    add('bridgeLow','bridge',torso=raw['rest']['torso'],legs=[[213,222,262,170,288,234,310,240],[212,215,277,161,306,226,328,232]])
    add('shouldersUp','sit',arms=[[181,130,160,165,150,199,137,204],[219,130,240,165,250,199,263,204]])
    add('shouldersBack','sit',arms=[[179,136,156,170,147,206,134,211],[221,136,244,170,253,206,266,211]])
    add('shouldersDown','sit',arms=[[182,145,163,182,151,209,138,214],[218,145,237,182,249,209,262,214]])
    add('angelClosed','angel',arms=[[181,139,193,158,194,123,194,109],[219,139,207,158,206,123,206,109]])
    add('thoracicMiddle','thoracic',head=[282,158],head_angle=82,arms=[raw['thoracic']['arms'][0],[237,157,208,138,250,143,265,151]])
    add('thoracicClosed','thoracic',head=[270,177],head_angle=115,arms=[raw['thoracic']['arms'][0],[237,160,239,201,256,170,261,159]])
    add('heartRight','heartTwist',head=[207,102],torso=[205,135,201,176,200,215],arms=[[190,139,178,175,205,204,217,207],[219,139,243,179,221,201,211,209]],face_yaw=.85)
    upper_other('heartLeft','heartRight')
    add('reverseLift','camelShake',head=[145,103],head_angle=-23,torso=[162,132,179,161,194,183],arms=[[162,136,141,187,119,235,102,240],[171,130,155,185,140,227,123,232]],legs=raw['chestFloor']['legs'])
    add('legShake','camelShake',legs=[[189,222,255,224,318,219,324,201],[188,215,264,225,331,231,338,212]])
    add('kneelSeat','camelKneeling',head=[166,111],head_angle=0,torso=[166,144,159,178,148,208],arms=[[159,147,165,183,183,214,198,220],[178,144,185,180,198,206,211,211]],legs=[[148,208,196,232,133,236,112,240],[154,203,209,224,146,228,126,232]])
    add('kneelTall','camelKneeling',head=[192,68],head_angle=0,torso=[192,101,192,135,192,169],arms=[[180,105,166,144,167,182,173,196],[204,105,220,144,217,182,212,196]])
    add('kneelOther','camelKneeling',arms=[[168,111,149,151,135,184,126,198],[190,108,208,70,206,32,201,18]])
    add('twistReach','twistDynamic')
    add('twistOpen','sit',arms=[[181,139,142,142,108,128,94,121],[219,139,258,142,292,128,306,121]])
    add('twistRight','seatedTwist',front_arms=True)
    upper_other('twistLeft','twistRight')
    add('wristOpen','wristSeated')
    add('wristTurn','wristSeated',arms=[[181,139,153,168,191,159,201,169],[219,139,247,168,209,159,199,169]])
    add('wristPalm','wristSeated',arms=[[181,139,175,164,214,157,217,142],[219,139,245,168,223,147,213,143]])
    upper_other('wristPalmOther','wristPalm')
    add('sideWaveOther','sideWave',torso=[200,106,239,144,200,181])
    # Keep the floor hand in place while the other arm sweeps around the shoulder.
    for j in range(16):
        angle=-math.pi/2-j*math.pi/8
        x,y=math.cos(angle),math.sin(angle)
        dy=86*y if y<0 else 82*y
        arm=[231,142,round(231+39*x+8*y),round(142+dy*.47-8*x),round(231+74*x),round(142+dy*.85),round(231+88*x),round(142+dy)]
        add('armCircle'+str(j),'twistedLunge',arms=[raw['twistedLunge']['arms'][0],arm])
    add('wildSeat','fold',head=[174,115],head_angle=0,face_yaw=.55,torso=[174,148,174,184,174,221],arms=[[161,151,142,195,128,234,111,239],[190,151,220,187,254,216,269,222]],front_arms=True)
    add('wildLift','miniWild')
    add('hipsCenter','hipRotation',legs=[[192,215,150,168,163,238,145,240],[208,215,249,168,257,238,272,243]])
    add('hipsLeft','hipRotation')
    add('hipsRight','hipRotation',legs=[[192,215,221,232,163,238,145,240],[208,215,285,216,257,238,272,243]])
    add('neckHalfDown','neckForward')
    upper_other('neckOther','neck')
    add('childRollUp','cat',head=[302,181],torso=[276,161,242,127,205,166],arms=[[276,165,296,201,321,236,338,240],[279,158,298,192,318,228,334,232]],legs=[[205,166,208,232,145,235,124,239],[212,160,213,224,154,227,134,231]])
    add('dogWaveForward','dogWave')

    # These entries start in a shallower version of the same position. Keep
    # floor supports explicit. A hold never repeats the approach on the clock.
    add('lungeReady','lunge',head=[194,68],head_angle=3,torso=[190,100,181,136,177,169],
        arms=[[189,104,209,144,240,170,255,171],[198,101,217,139,249,163,263,166]],
        legs=[[179,169,263,177,268,234,291,240],[176,169,141,225,81,229,61,232]])
    add('runnerReady','runner',head=[277,140],torso=[246,143,209,148,179,170],
        arms=[[245,149,239,193,243,236,261,240],[236,147,222,187,214,228,232,232]],
        legs=[[179,170,243,191,300,235,307,214],[176,171,152,225,90,228,69,232]])
    add('foldReady','fold',head=[218,122],head_angle=24,torso=[207,151,191,185,174,221],
        arms=[[207,155,227,191,248,219,263,224],[207,148,235,183,257,211,272,216]])
    shapes['twoLegFoldReady']=dict(shapes['foldReady'],legs=shapes['seatedForward']['legs'])
    add('puppyReady','puppy',head=[273,202],head_angle=89,torso=[245,187,201,179,160,158],
        arms=[[245,189,282,217,321,236,338,240],[243,181,279,206,318,228,334,232]])
    add('childReady','child',head=[271,195],head_angle=96,torso=[242,181,201,158,164,194],
        arms=[[242,183,281,211,321,236,338,240],[240,176,278,205,318,228,334,232]],
        legs=[[164,194,208,232,145,235,124,239],[169,188,213,224,154,227,134,231]])
    add('pigeonReady','pigeon',head=[264,186],head_angle=75,torso=[237,181,196,177,152,219],
        arms=[[237,184,279,212,321,236,338,240],[237,178,276,205,318,228,334,232]])
    add('sphinxReady','sphinx',head=[297,178],head_angle=45,torso=[275,199,240,223,195,224],
        arms=[[275,200,270,235,313,237,331,240],[264,197,255,226,296,229,313,232]])
    add('butterflyReady','butterfly',head=[200,104],face_pitch=0,torso=raw['sit']['torso'],
        arms=[[181,139,164,181,184,215,196,228],[219,139,236,181,216,215,204,228]])
    add('straddleReady','straddle',head=[200,104],face_pitch=0,torso=raw['sit']['torso'],
        arms=[[181,139,159,181,148,211,135,217],[219,139,241,181,252,211,265,217]])
    add('crossReady','crossFold',head=[200,120],face_pitch=.35,torso=[200,150,200,186,200,215],
        arms=[[181,150,149,189,133,229,129,239],[219,150,251,189,267,229,271,239]])
    add('twistedReady','twistedLunge',head=[269,143],head_angle=50,face_yaw=.8,
        arms=[raw['twistedLunge']['arms'][0],[231,142,194,160,219,182,233,183]])
    add('hugReady','kneeHug',arms=[[134,225,168,188,207,166,221,163],[134,216,166,178,210,156,224,153]],
        legs=[[211,223,218,159,274,189,293,191],[214,218,228,151,286,177,305,179]])
    shapes['singleReady']=dict(shapes['hugReady'],legs=[shapes['hugReady']['legs'][0],shapes['singleKnee']['legs'][1]])
    add('hamstringReady','hamstring',legs=[[212,222,226,155,282,122,279,101],raw['hamstring']['legs'][1]])
    add('sideLegReady','sideLeg',head=[200,104],head_angle=0,torso=raw['sit']['torso'],
        arms=[[181,139,163,103,170,66,175,52],[219,139,236,177,254,211,267,219]])
    approaches={
        'neck':'sit','neckForward':'sit','claspHold':'claspUp','eagle':'sit','seatedTwist':'sit',
        'side':'sideCenter','bridgeHold':'bridgeLow','diagonal':'sideCenter','chest':'sit',
        'lunge':'lungeReady','runner':'runnerReady','fold':'foldReady','seatedForward':'twoLegFoldReady',
        'puppy':'puppyReady','child':'childReady','pigeon':'pigeonReady','sphinx':'sphinxReady',
        'butterfly':'butterflyReady','straddle':'straddleReady','crossFoldStatic':'crossReady',
        'twistedLunge':'twistedReady','kneeHug':'hugReady','singleKnee':'singleReady',
        'hamstring':'hamstringReady','sideLeg':'sideLegReady','downDog':'dogWaveForward'
    }

    clips={
      'march':cycle(['stand','marchCenter','marchOther','marchCenter','stand'],2.8,['Easy steps']),
      'dynamicSide':cycle(['side','sideCenter','sideOther','sideCenter','side'],12,['Reach & lean','Return through center','Reach the other arm','Return through center']),
      'cat':cycle(['cat','cow','cat'],8,['Round gently','Open the chest gently']),
      'seatedCat':cycle(['seatedCat','seatedCow','seatedCat'],8,['Round gently','Lift through the chest']),
      'claspDynamic':cycle(['claspUp','claspDown','claspUp'],8,['Sit tall · hands rest lightly','Lower chin gently · do not pull']),
      'spineCircle':cycle(['sit','circleLeft','seatedCat','circleRight','sit'],12,['Small chest circle'],half_switch='reverse'),
      'massage':cycle(['massage','massageStroke','massage'],4,['Light pressure · opposite shoulder'],half_switch='side'),
      'wrist':cycle(['wrist','wristBack','wrist'],7,['Small weight shift · hands stay down']),
      'dog':cycle(['dogBentA','downDog','dogBentB','downDog','dogBentA'],6,['Bend one knee','Lengthen','Bend the other knee','Lengthen']),
      'bridge':cycle(['bridgeLow','bridge','bridgeLow'],8,['Lower gently','Lift the hips gently']),
      'shoulderCircles':cycle(['shoulderCircles','shouldersUp','shouldersBack','shouldersDown','shoulderCircles'],6,['Relax','Lift shoulders','Roll back','Lower shoulders']),
      'angel':cycle(['angel','angelClosed','angel'],8,['Open elbows gently','Bring elbows toward each other']),
      'thoracic':cycle(['thoracicClosed','thoracicMiddle','thoracic','thoracicMiddle','thoracicClosed'],8,['Elbow toward opposite wrist','Open elbow toward ceiling','Chest open','Elbow toward opposite wrist']),
      'heartTwist':cycle(['heartTwist','heartRight','heartTwist','heartLeft','heartTwist'],12,['Return through center','Turn gently','Return through center','Turn the other way']),
      'camelShake':cycle(['camelShake','chestFloor','reverseLift','chestFloor','camelShake','legShake','camelShake'],12,['Sit · hands behind hips','Bend knees','Small supported hip lift','Lower hips','Extend gently','Release & shake legs gently']),
      'camelKneeling':cycle(['kneelSeat','kneelTall','camelKneeling','kneelTall','kneelSeat','kneelTall','kneelOther','kneelTall','kneelSeat'],16,['Sit toward heels','Rise to tall kneel','Reach one arm','Return to tall kneel','Lower gently','Rise to tall kneel','Reach the other arm','Return to tall kneel']),
      'twistDynamic':cycle(['twistReach','twistOpen','twistRight','twistOpen','twistReach','twistOpen','twistLeft','twistOpen','twistReach'],12,['Reach up through center','Open arms','Lower hands & turn','Return through center','Reach up through center','Open arms','Lower hands & turn the other way','Return through center']),
      'wristSeated':cycle(['wristOpen','wristTurn','wristOpen','wristPalm','wristOpen','wristPalmOther','wristOpen'],12,['Small wrist movement','Move through a comfortable range','Return to center','Light palm stretch','Release gently','Change hands · light pressure']),
      'sideWave':cycle(['sideWave','sideWaveOther','sideWave'],8,['Top view · ribs shift side to side']),
      'lungeCircle':cycle([f'armCircle{j}' for j in range(16)]+['armCircle0'],12,['Supported arm sweep · comfortable range'],continuous=True),
      'miniWild':cycle(['fold','wildSeat','wildLift','wildSeat','fold'],16,['Fold gently','Sit up & plant supporting hand','Small hip lift & overhead reach','Lower & sit before folding']),
      'hipRotation':cycle(['hipsLeft','hipsCenter','hipsRight','hipsCenter','hipsLeft'],12,['Knees to one side','Return through center','Knees to the other side','Return through center']),
      'halfNeck':cycle(['neck','neckHalfDown','neckOther','neckHalfDown','neck'],12,['Small front half-circle · shoulders stay still']),
      'childRoll':cycle(['child','childRollUp','child'],10,['Hips toward heels','Roll forward · knees & hands stay down']),
      'dogWaves':cycle(['downDog','dogWaveForward','downDog'],9,['Hips up & back','Rise through toes · soften knees'])
    }
    centers={'neckSequence':'sit','neckSequenceLong':'sit','seatedTwistBoth':'sit','sideBoth':'sideCenter','squatTwist':'squat','crossFold':'crossFold'}
    for id,p in library['poses'].items():
        if id in clips:continue
        if p.get('parts'):
            center=centers[id];keys=[dict(at=0,shape=center,cue='Preview · return through center')]
            total=sum(part['duration'] for part in p['parts']);at=0;practice_parts=[]
            for i,part in enumerate(p['parts']):
                name=part['art']
                if part.get('side')=='left':name=upper_other('sequence:'+id+str(i),name)
                # The squat and cross-legged base must not change identity on a side switch.
                fixed_legs(name,center)
                practice_parts.append(dict(shape=name,duration=part['duration'],cue=part['name']))
                span=part['duration']/total
                keys.extend([dict(at=round(at+.16*span,6),shape=name,cue='Preview · '+part['name']),dict(at=round(at+.80*span,6),shape=name,cue='Preview · '+part['name'])])
                at+=span;keys.append(dict(at=round(at,6),shape=center,cue='Preview · return through center'))
            clips[id]=dict(kind='sequence',duration=12,keyframes=keys,practice_parts=practice_parts,center=center)
        else:
            art=p['art']
            ready=approaches.get(id,art)
            if ready==art:
                keys=[dict(at=at,shape=art,cue='Hold & breathe') for at in (0,1)]
            else:
                keys=[dict(at=0,shape=ready,cue='Move gently'),dict(at=.28,shape=art,cue='Hold & breathe'),dict(at=.76,shape=art,cue='Hold & breathe'),dict(at=1,shape=ready,cue='Return gently')]
            clips[id]=dict(kind='hold',duration=9,keyframes=keys,setup='reference' if ready==art else 'approach')
    # A dynamic setup should establish its actual first frame, with no unrelated blended posture.
    for clip in clips.values():
        if clip['kind']=='dynamic':clip['setup']='reference'
    return shapes,clips
