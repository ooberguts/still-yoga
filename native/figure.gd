extends RefCounted
# Shared vector illustrator. All coordinates are in the rig's 400 × 280 space.
# A tapered curve between two joint disks gives a continuous silhouette even
# at a deep knee or elbow bend. Hands and feet have their own orientation.
static func point(p:Array) -> Vector2:
	return Vector2(p[0],p[1])

static func xy(p:Vector2) -> String:
	return "%.2f %.2f"%[p.x,p.y]

static func fill(d:String,color:String,alpha:float=1.0) -> String:
	return '<path d="%s" fill="%s" opacity="%.2f"/>'%[d,color,alpha]

static func dot(p:Vector2,r:float,color:String) -> String:
	return '<circle cx="%.2f" cy="%.2f" r="%.2f" fill="%s"/>'%[p.x,p.y,r,color]

static func shade(value:String,amount:float) -> String:
	var color:=Color(value)
	return "#"+(color.darkened(-amount) if amount<0 else color.lightened(amount)).to_html(false)

static func section(a:Vector2,b:Vector2,r:float,s:float,belly:float,color:String) -> String:
	var n:Vector2=(b-a).normalized().orthogonal()
	var mid:Vector2=a.lerp(b,.42)
	var width:float=lerpf(r,s,.42)+belly
	var d:String="M%s Q%s %s L%s Q%s %s Z"%[xy(a+n*r),xy(mid+n*width),xy(b+n*s),xy(b-n*s),xy(mid-n*width),xy(a-n*r)]
	return fill(d,color)+dot(a,r,color)+dot(b,s,color)

static func limb(path:Array,p:Dictionary,arm:bool,near:bool) -> String:
	var origin:=point(path[0])
	var joint:=point(path[10])
	var end:=point(path[20])
	var tip:=point(path[23])
	var stick:bool=p.style=="stick"
	var robot:bool=p.style=="robot"
	var width:float=float(p.get("arm_width",9 if stick else 13)) if arm else float(p.get("leg_width",10 if stick else 22))
	var cloth:String=p.accent if arm else p.pants
	var skin:String=p.skin if p.style=="human" else p.accent
	if not near:
		cloth=shade(cloth,-.21)
		skin=shade(skin,-.18)
	var upper:float=width*(.54 if arm else .62)
	var knee:float=width*(.40 if arm else .38)
	var ankle:float=width*(.255 if arm else .21)
	if robot or stick:
		upper=width*.5;knee=upper*.92;ankle=upper*.8
	var result:=section(origin,joint,upper,knee,1.3,cloth)
	var lower:String=shade(cloth,.09) if not arm and near and (origin-joint).dot(end-joint)>0 else cloth
	result+=section(joint,end,knee,ankle,width*.24,lower)
	# Thin fabric piping separates the near leg from the far one at crossings.
	if near and not arm and not stick:
		var n:Vector2=(joint-origin).normalized().orthogonal()
		var a:Vector2=origin.lerp(joint,.26)+n*upper*.67
		var b:Vector2=origin.lerp(joint,.87)+n*knee*.68
		result+='<path d="M%s Q%s %s" fill="none" stroke="%s" stroke-width="1.1" opacity=".55" stroke-linecap="round"/>'%[xy(a),xy(a.lerp(b,.6)+n),xy(b),shade(cloth,.35)]
	if robot:
		result+=dot(joint,knee+1.1,p.hair)+dot(joint,knee*.59,p.skin)
	if arm and p.style=="human":
		var sleeve:String=p.shirt if near else shade(p.shirt,-.18)
		result+=section(origin,origin.lerp(joint,.25),upper*1.08,upper*.98,.4,sleeve)
	if stick:return result+section(end,tip,ankle,ankle*.72,0,skin)
	var axis:Vector2=(tip-end).normalized()
	var normal:=axis.orthogonal()
	if arm:
		var palm:=end.lerp(tip,.43)
		result+=section(end,palm,ankle,ankle*1.15,.1,skin)
		result+=section(palm,tip,ankle*1.15,ankle*.59,.3,skin)
		result+=section(end+axis*2,palm+axis*1.8+normal*ankle*1.32,ankle*.59,ankle*.37,.2,skin)
	else:
		var heel:Vector2=end-axis*1.8
		var ball:Vector2=tip-axis*4.0
		result+=section(heel,ball,ankle*1.18,ankle*.92,-1,skin)
		result+=section(ball,tip,ankle*.92,ankle*.73,0,skin)
	return result

static func torso(shape:Dictionary,p:Dictionary) -> String:
	var spine:Array=shape.torso
	var top:=point(spine[0]);var hips:=point(spine[-1])
	var width:float=float(p.get("body_width",11 if p.style=="stick" else (32 if p.style=="robot" else 36)))
	var side:bool=shape.get("profile",false)
	var stick:bool=p.style=="stick"
	var feminine:bool=p.get("body_shape","")=="feminine"
	var masculine:bool=p.get("body_shape","")=="masculine"
	var radius:float=width*.5
	var shoulder:float=radius*(.8 if side else (1.26 if masculine else 1.06))
	var waist:float=radius*(.68 if feminine else (.78 if side else .88))
	var pelvis:float=radius*(.89 if side else (1.19 if feminine else 1.09))
	if stick:shoulder=radius;waist=radius;pelvis=radius
	# Use the shoulder landmarks for the shoulder line. This also connects
	# the smallest custom body to its sleeves without changing hand positions.
	var a:=point(shape.arms[0][0]);var b:=point(shape.arms[1][0])
	var cap:float=minf(shoulder*.72,float(p.get("arm_width",13))*.54)
	var shirt:String=p.shirt
	var result:=section(a,top,cap,shoulder*.76,1,shirt)+section(b,top,cap,shoulder*.76,1,shirt)
	var left:Array[Vector2]=[];var right:Array[Vector2]=[]
	var normal:Vector2
	for i in spine.size():
		var center:=point(spine[i])
		normal=(point(spine[mini(23,i+1)])-point(spine[maxi(0,i-1)])).normalized().orthogonal()
		var t:float=float(i)/23.0
		var w:float=lerpf(shoulder,waist,smoothstep(.17,.66,t)) if t<.66 else lerpf(waist,pelvis,smoothstep(.66,1,t))
		if i<3:w*=lerpf(.65,1.0,float(i)/3.0)
		left.append(center-normal*w);right.append(center+normal*w)
	result+=dot(top,shoulder*.84,shirt)+dot(hips,pelvis,p.pants)
	result+=band(left,right,0,23,shirt)
	result+=band(left,right,19,23,p.pants)
	if not stick:
		result+=band(left,right,19,21,shade(p.pants,.12))
		result+=band(left,right,17,19,shade(shirt,-.12))
		var edge:Array[Vector2]=[]
		for i in left.size():edge.append(left[i].lerp(right[i],.16))
		result+=band(left,edge,2,17,shade(shirt,-.08))
		if p.style=="robot":result+=dot(point(spine[7]),6,p.hair)+dot(point(spine[7]),3,p.skin)
	# A round neckline, beneath the head, follows the upper spine.
	var neck:float=minf(6,shoulder*.64)
	var skin:String=shade(p.skin,-.12)
	var head:=point(shape.head)
	var collar:=top.lerp(head,.21)
	result+=dot(collar,neck+1.9,shade(shirt,-.14))
	result+=section(collar,head,neck,neck*.88,0,skin)
	return result

static func band(left:Array[Vector2],right:Array[Vector2],start:int,stop:int,color:String) -> String:
	var line:String="M"+xy(left[start])
	for i in range(start+1,stop+1):line+="L"+xy(left[i])
	for i in range(stop,start-1,-1):line+="L"+xy(right[i])
	return fill(line+"Z",color)

static func body(shape:Dictionary,p:Dictionary,wave:int) -> String:
	var arms:Array=shape.arms.duplicate()
	if wave>=0:
		arms[1]=arms[1].duplicate()
		arms[1][10]=[253,123];arms[1][20]=[246,87] if wave==0 else [269,90]
		arms[1][23]=[241,74] if wave==0 else [277,78]
	var near_arm:int=shape.get("near_arm",0)
	var far:=limb(arms[1-near_arm],p,true,false)
	var near:=limb(arms[near_arm],p,true,true)
	var hips:=point(shape.torso[-1])
	var base:float=float(p.get("leg_width",10 if p.style=="stick" else 22))*.43
	var legs:=section(hips,point(shape.legs[1][0]),base,base,0,p.pants)
	legs+=section(hips,point(shape.legs[0][0]),base,base,0,p.pants)
	legs+=limb(shape.legs[1],p,false,false)+limb(shape.legs[0],p,false,true)
	var shirt:=torso(shape,p)
	# A crossed shin passes in front of the pelvis rather than behind it.
	var leg:Array=shape.legs[0]
	if shape.get("crossed",false):
		var calf:float=float(p.get("leg_width",10 if p.style=="stick" else 22))
		if p.style not in ["stick","robot"]:
			shirt+=section(point(leg[10]),point(leg[20]),calf*.38,calf*.21,calf*.24,shade(p.pants,.12))
	if shape.get("behind",false):return far+near+legs+shirt
	if shape.get("front_arms",false):return legs+shirt+far+near
	return far+legs+shirt+near

static func human(p:Dictionary,yaw:float,pitch:float,closed:bool,happy:bool,back:bool) -> String:
	var hair:String=p.hair
	var skin:String=p.skin
	var style:String=p.get("hair_style","bun")
	var mirror:int=-1 if yaw<0 else 1
	var turn:float=absf(yaw)
	var result:String='<g transform="scale(%s 1)">'%mirror
	var profile:bool=turn>.66
	if style=="bob":result+=fill("M-19 18 Q-25 -21 0 -20 Q20 -19 18 18 Q-1 25 -19 18",hair)
	if style=="bun":
		result+=dot(Vector2(-7-turn*6,-18),9.3,hair)
		result+=fill("M-16 -14Q-10 -18 -3 -15L-1 -12L-15 -10Z",p.shirt)
	result+=fill("M-15 -1 C-16 -21 13 -23 15 -4 Q16 4 13 12 Q8 20 2 18 Q-12 15 -15 -1",skin)
	if profile:result+=fill("M14 -2 L18 5 Q18 6 14 7Z",skin)
	if style!="none":
		var sweep:float=12-turn*13
		result+=fill("M-14 9 C-28 -21 9 -28 16 -9 Q11 -6 6 -10 Q-1 -1 %.1f 2 L%.1f 10 Q-11 13 -14 9"%[-sweep,-sweep-2],hair)
		if not profile:result+=fill("M3 -14 Q6 -4 15 -2 L15 -8Z",hair)
		result+=fill("M-15 -8 Q-11 -18 1 -17 Q-10 -15 -15 -8",shade(hair,.13))
	if back:return result+dot(Vector2.ZERO,16,hair if style!="none" else skin)+'</g>'
	var ear:=Vector2(-14+turn*12,4)
	result+=dot(ear,3.6,skin)+dot(ear+Vector2(.3,1),1.7,shade(skin,-.12))
	if style=="bun":result+=dot(ear+Vector2(0,3.1),1.25,"#f9dd94")
	var ink:String=hair if absf(Color(hair).get_luminance()-Color(skin).get_luminance())>.15 else shade(skin,-.62)
	var eyes:Array=[9.5] if profile else [turn*8-5.5,turn*8+5.5]
	var h:float=2.6+pitch*4.2
	for x in eyes:
		if closed:
			result+='<path d="M%s q2.3 %s 4.6 0" stroke="%s" stroke-width="1.4" stroke-linecap="round" fill="none"/>'%[xy(Vector2(x-2.3,h)), -2 if happy else 2.2,ink]
		else:result+='<ellipse cx="%s" cy="%s" rx="1.25" ry="%s" fill="%s"/>'%[x,h,2.1 if p.get("eye_style","")=="oval" else 1.55,ink]
		if p.get("accessory","")=="glasses":result+='<circle cx="%s" cy="%s" r="5" stroke="%s" fill="none" stroke-width="1.2"/>'%[x,h,hair]
		if p.get("face_detail","")=="brows":result+=fill("M%s q3 -3 6 0Z"%xy(Vector2(x-3,h-4)),ink)
		var cheek:=Vector2(x-2 if profile or x<0 else x+2,h+3.7)
		result+=fill("M%s a3.2 1.9 0 1 0 6.4 0 a3.2 1.9 0 1 0 -6.4 0"%xy(cheek-Vector2(3.2,0)),"#c7614d",.48 if p.get("face_detail","")=="blush" else .22)
		if p.get("face_detail","")=="freckles":
			for offset in [Vector2(-2,0),Vector2(0,1),Vector2(2,-1)]:result+=dot(cheek+offset,.55,ink)
	var mouth:String=p.get("mouth_style","soft")
	var smile:float=3.6 if happy or mouth=="smile" else (0 if mouth=="neutral" else 1.85)
	result+='<path d="M%s q2.4 %.2f 4.8 0" stroke="%s" stroke-width="1.25" stroke-linecap="round" fill="none"/>'%[xy(Vector2(10 if profile else turn*8-2.4,h+6)),smile,ink]
	return result+"</g>"

static func mat(p:Dictionary) -> String:
	var base:String=p.mat
	var result:String='<ellipse cx="200" cy="247" rx="181" ry="11" fill="#273f39" opacity=".10"/>'
	result+=fill("M39 224H361L382 248Q386 254 378 254H22Q15 254 18 248Z",shade(base,-.23))
	result+=fill("M42 222H358Q362 222 365 226L381 247Q384 251 377 251H23Q16 251 19 247L35 226Q38 222 42 222",base)
	result+=fill("M52 222H58L41 251H34ZM62 222H64L47 251H45ZM348 222H342L359 251H366ZM338 222H336L353 251H355Z","#fffaf1",.64)
	result+='<ellipse cx="200" cy="238" rx="135" ry="6.5" fill="#172f31" opacity=".13"/>'
	return result
