extends RefCounted

const J:=preload("res://render_3d/joinery.gd")

static func lysimeter(m:J)->void:
	var wood:String="6B4423"
	var wood_d:String="4A2E18"
	var wood_l:String="8B5A2B"
	var plank:String="7A4E2A"
	var soil_h:String="3A2614"
	var soil_m:String="4A3420"
	var soil_d:String="2C1C10"
	var mulch:String="2A1A0C"
	var mulch_c:String="3E2A16"
	var pale:String="C9BBA3"
	var pale_d:String="B8A888"
	var mott_o:String="B8895A"
	var mott_g:String="8A8478"
	var mott_c:String="D8CBB4"
	var root_c:String="D4C4A0"
	var root_d:String="C2B089"
	var worm:String="C17A62"
	var worm_d:String="A86B55"
	var grass:String="3F6B32"
	var grass_y:String="8A8A4A"
	var leaf:String="4A7A3A"
	var i:int=0
	var k:int=0
	var x:float=0.0
	var y:float=0.0
	var z:float=0.0
	var sx:float=0.0
	var cx:float=0.0
	var cz:float=0.0
	var a:Vector3=Vector3.ZERO
	var b:Vector3=Vector3.ZERO
	var c:Vector3=Vector3.ZERO
	var p:Vector3=Vector3.ZERO
	var q:Vector3=Vector3.ZERO
	m.box(Vector3(0.0,0.055,0.0),Vector3(1.62,0.11,0.82),wood)
	m.box(Vector3(0.0,0.028,0.42),Vector3(1.66,0.056,0.05),wood_d)
	m.box(Vector3(0.0,0.028,-0.42),Vector3(1.66,0.056,0.05),wood_d)
	m.box(Vector3(-0.82,0.028,0.0),Vector3(0.05,0.056,0.78),wood_d)
	m.box(Vector3(0.82,0.028,0.0),Vector3(0.05,0.056,0.78),wood_d)
	m.box(Vector3(-0.62,0.018,0.28),Vector3(0.12,0.036,0.12),wood_l)
	m.box(Vector3(0.62,0.018,0.28),Vector3(0.12,0.036,0.12),wood_l)
	m.box(Vector3(-0.62,0.018,-0.28),Vector3(0.12,0.036,0.12),wood_l)
	m.box(Vector3(0.62,0.018,-0.28),Vector3(0.12,0.036,0.12),wood_l)
	i=0
	while i<5:
		z=-0.28+float(i)*0.14
		m.box(Vector3(0.0,0.112,z),Vector3(1.54,0.012,0.018),plank)
		i+=1
	m.beam(Vector3(-0.74,0.12,0.34),Vector3(-0.74,0.96,0.34),0.055,wood)
	m.beam(Vector3(0.74,0.12,0.34),Vector3(0.74,0.96,0.34),0.055,wood)
	m.beam(Vector3(-0.74,0.12,-0.34),Vector3(-0.74,0.96,-0.34),0.055,wood_d)
	m.beam(Vector3(0.74,0.12,-0.34),Vector3(0.74,0.96,-0.34),0.055,wood_d)
	m.beam(Vector3(-0.74,0.94,0.34),Vector3(0.74,0.94,0.34),0.05,wood_l)
	m.beam(Vector3(-0.74,0.94,-0.34),Vector3(0.74,0.94,-0.34),0.05,wood)
	m.beam(Vector3(-0.74,0.94,-0.34),Vector3(-0.74,0.94,0.34),0.048,wood)
	m.beam(Vector3(0.74,0.94,-0.34),Vector3(0.74,0.94,0.34),0.048,wood)
	m.beam(Vector3(0.0,0.12,0.34),Vector3(0.0,0.90,0.34),0.042,wood_d)
	m.box(Vector3(0.0,0.99,0.0),Vector3(1.58,0.06,0.74),wood_l)
	m.box(Vector3(0.0,1.035,0.36),Vector3(0.72,0.07,0.04),plank)
	m.box(Vector3(-0.36,0.175,-0.02),Vector3(0.50,0.05,0.42),wood)
	m.box(Vector3(-0.36,0.50,-0.24),Vector3(0.50,0.62,0.04),wood_d)
	m.box(Vector3(-0.62,0.50,-0.02),Vector3(0.04,0.62,0.42),wood)
	m.box(Vector3(-0.10,0.50,-0.02),Vector3(0.04,0.62,0.42),wood)
	m.box(Vector3(-0.36,0.82,-0.02),Vector3(0.50,0.04,0.42),wood_l)
	m.box(Vector3(0.36,0.175,-0.02),Vector3(0.50,0.05,0.42),wood)
	m.box(Vector3(0.36,0.50,-0.24),Vector3(0.50,0.62,0.04),wood_d)
	m.box(Vector3(0.10,0.50,-0.02),Vector3(0.04,0.62,0.42),wood)
	m.box(Vector3(0.62,0.50,-0.02),Vector3(0.04,0.62,0.42),wood)
	m.box(Vector3(0.36,0.82,-0.02),Vector3(0.50,0.04,0.42),wood_l)
	m.box(Vector3(-0.36,0.255,-0.02),Vector3(0.44,0.12,0.36),soil_d)
	m.box(Vector3(-0.36,0.385,-0.02),Vector3(0.438,0.14,0.358),soil_h)
	m.box(Vector3(-0.36,0.525,-0.02),Vector3(0.436,0.14,0.356),soil_m)
	m.box(Vector3(-0.36,0.655,-0.02),Vector3(0.434,0.12,0.354),soil_h)
	m.box(Vector3(-0.36,0.745,-0.018),Vector3(0.432,0.06,0.35),mulch)
	m.box(Vector3(-0.48,0.778,0.04),Vector3(0.08,0.028,0.06),mulch_c)
	m.box(Vector3(-0.30,0.776,-0.06),Vector3(0.10,0.026,0.05),mulch)
	m.box(Vector3(-0.22,0.780,0.08),Vector3(0.07,0.024,0.07),mulch_c)
	m.box(Vector3(-0.42,0.774,-0.10),Vector3(0.09,0.022,0.04),mulch)
	m.box(Vector3(-0.36,0.255,0.168),Vector3(0.42,0.118,0.018),soil_d)
	m.box(Vector3(-0.36,0.385,0.170),Vector3(0.418,0.138,0.016),soil_h)
	m.box(Vector3(-0.36,0.525,0.172),Vector3(0.416,0.138,0.016),soil_m)
	m.box(Vector3(-0.36,0.655,0.174),Vector3(0.414,0.118,0.016),soil_h)
	m.box(Vector3(-0.36,0.745,0.176),Vector3(0.412,0.058,0.016),mulch)
	m.rod(Vector3(-0.40,0.78,0.02),Vector3(-0.42,0.62,0.06),0.012,grass,5)
	m.rod(Vector3(-0.34,0.78,0.00),Vector3(-0.32,0.58,0.04),0.011,grass,5)
	m.rod(Vector3(-0.28,0.78,0.03),Vector3(-0.26,0.64,0.07),0.010,leaf,5)
	m.tri(Vector3(-0.42,0.86,0.06),Vector3(-0.48,0.82,0.10),Vector3(-0.38,0.81,0.11),leaf)
	m.tri(Vector3(-0.32,0.84,0.04),Vector3(-0.28,0.80,0.10),Vector3(-0.36,0.79,0.09),grass)
	m.tri(Vector3(-0.26,0.83,0.07),Vector3(-0.22,0.79,0.12),Vector3(-0.30,0.78,0.11),leaf)
	m.rod(Vector3(-0.40,0.76,0.10),Vector3(-0.44,0.48,0.12),0.009,root_c,5)
	m.rod(Vector3(-0.44,0.48,0.12),Vector3(-0.50,0.28,0.10),0.007,root_d,5)
	m.rod(Vector3(-0.44,0.48,0.12),Vector3(-0.36,0.34,0.14),0.006,root_c,5)
	m.rod(Vector3(-0.34,0.76,0.11),Vector3(-0.32,0.50,0.13),0.008,root_c,5)
	m.rod(Vector3(-0.32,0.50,0.13),Vector3(-0.28,0.26,0.12),0.006,root_d,5)
	m.rod(Vector3(-0.32,0.50,0.13),Vector3(-0.40,0.32,0.15),0.005,root_c,5)
	m.rod(Vector3(-0.28,0.76,0.09),Vector3(-0.24,0.54,0.12),0.007,root_d,5)
	m.rod(Vector3(-0.24,0.54,0.12),Vector3(-0.20,0.30,0.11),0.005,root_c,5)
	m.rod(Vector3(-0.36,0.62,0.14),Vector3(-0.46,0.56,0.16),0.005,root_c,5)
	m.rod(Vector3(-0.34,0.44,0.15),Vector3(-0.26,0.38,0.16),0.004,root_d,5)
	m.rod(Vector3(-0.48,0.58,0.155),Vector3(-0.42,0.56,0.168),0.011,worm,5)
	m.rod(Vector3(-0.42,0.56,0.168),Vector3(-0.36,0.60,0.170),0.010,worm_d,5)
	m.rod(Vector3(-0.36,0.60,0.170),Vector3(-0.30,0.55,0.166),0.009,worm,5)
	m.rod(Vector3(-0.50,0.42,0.158),Vector3(-0.44,0.40,0.170),0.010,worm_d,5)
	m.rod(Vector3(-0.44,0.40,0.170),Vector3(-0.38,0.44,0.168),0.009,worm,5)
	m.rod(Vector3(-0.30,0.34,0.156),Vector3(-0.24,0.36,0.168),0.009,worm,5)
	m.rod(Vector3(-0.24,0.36,0.168),Vector3(-0.20,0.32,0.164),0.008,worm_d,5)
	m.box(Vector3(-0.46,0.50,0.182),Vector3(0.028,0.022,0.012),soil_d)
	m.box(Vector3(-0.28,0.46,0.182),Vector3(0.024,0.020,0.012),soil_d)
	m.box(Vector3(0.36,0.250,-0.02),Vector3(0.44,0.11,0.36),mott_g)
	m.box(Vector3(0.36,0.380,-0.02),Vector3(0.438,0.15,0.358),pale_d)
	m.box(Vector3(0.36,0.530,-0.02),Vector3(0.436,0.15,0.356),pale)
	m.box(Vector3(0.36,0.655,-0.02),Vector3(0.434,0.10,0.354),pale_d)
	m.box(Vector3(0.36,0.735,-0.018),Vector3(0.432,0.05,0.35),pale)
	m.box(Vector3(0.36,0.250,0.168),Vector3(0.42,0.108,0.018),mott_g)
	m.box(Vector3(0.36,0.380,0.170),Vector3(0.418,0.148,0.016),pale_d)
	m.box(Vector3(0.36,0.530,0.172),Vector3(0.416,0.148,0.016),pale)
	m.box(Vector3(0.36,0.655,0.174),Vector3(0.414,0.098,0.016),pale_d)
	m.box(Vector3(0.36,0.735,0.176),Vector3(0.412,0.048,0.016),pale)
	m.box(Vector3(0.36,0.458,0.178),Vector3(0.42,0.018,0.014),mott_c)
	i=0
	while i<8:
		sx=-0.16+float(i%4)*0.10
		y=0.28+float(i/4)*0.22
		if i%3==0:
			m.box(Vector3(0.36+sx,y,0.184),Vector3(0.07,0.05,0.012),mott_o)
		elif i%3==1:
			m.box(Vector3(0.36+sx,y+0.04,0.184),Vector3(0.06,0.045,0.012),mott_c)
		else:
			m.box(Vector3(0.36+sx,y-0.02,0.184),Vector3(0.055,0.04,0.012),mott_g)
		i+=1
	m.box(Vector3(0.22,0.34,0.185),Vector3(0.08,0.06,0.012),mott_o)
	m.box(Vector3(0.50,0.40,0.185),Vector3(0.07,0.05,0.012),mott_c)
	m.box(Vector3(0.28,0.56,0.186),Vector3(0.09,0.05,0.012),mott_g)
	m.box(Vector3(0.48,0.60,0.186),Vector3(0.06,0.045,0.012),mott_o)
	m.rod(Vector3(0.32,0.76,0.02),Vector3(0.30,0.70,0.05),0.009,grass_y,5)
	m.rod(Vector3(0.40,0.76,0.00),Vector3(0.42,0.71,0.04),0.008,grass_y,5)
	m.tri(Vector3(0.30,0.78,0.05),Vector3(0.26,0.75,0.09),Vector3(0.34,0.74,0.08),grass_y)
	m.tri(Vector3(0.42,0.77,0.04),Vector3(0.46,0.74,0.08),Vector3(0.38,0.73,0.07),grass_y)
	m.rod(Vector3(0.32,0.74,0.12),Vector3(0.30,0.68,0.14),0.006,root_d,5)
	m.rod(Vector3(0.30,0.68,0.14),Vector3(0.34,0.64,0.15),0.005,root_c,5)
	m.rod(Vector3(0.40,0.74,0.11),Vector3(0.42,0.67,0.14),0.006,root_d,5)
	m.rod(Vector3(0.42,0.67,0.14),Vector3(0.38,0.63,0.15),0.004,root_c,5)
	m.box(Vector3(-0.36,0.145,0.40),Vector3(0.28,0.05,0.03),plank)
	m.box(Vector3(0.36,0.145,0.40),Vector3(0.28,0.05,0.03),plank)
	m.rod(Vector3(-0.70,0.12,0.38),Vector3(-0.70,0.20,0.38),0.012,wood_l,6)
	m.rod(Vector3(0.70,0.12,0.38),Vector3(0.70,0.20,0.38),0.012,wood_l,6)
	k=0
	while k<3:
		cx=-0.50+float(k)*0.14
		m.tri(Vector3(cx,0.80,0.20),Vector3(cx-0.03,0.76,0.24),Vector3(cx+0.03,0.76,0.24),grass)
		k+=1
	p=Vector3(-0.36,0.70,0.19)
	q=Vector3(0.36,0.70,0.19)
	a=p
	b=q
	c=Vector3(0.0,0.70,0.19)
	x=a.x+b.x+c.x
	y=x*0.0
	if y>1.0:
		m.box(Vector3.ZERO,Vector3.ONE,wood)

static func bundles(m:J)->void:
	var willow:String="C4A86A"
	var willow_d:String="A67C52"
	var willow_l:String="D4BC82"
	var bark:String="8B6914"
	var hazel:String="6B4423"
	var hazel_l:String="7A4E2A"
	var twine:String="8B7355"
	var twine_d:String="6B5344"
	var stake:String="5C3A1E"
	var i:int=0
	var j:int=0
	var n:int=0
	var ang:float=0.0
	var rad:float=0.0
	var x0:float=0.0
	var z0:float=0.0
	var x1:float=0.0
	var z1:float=0.0
	var yb:float=0.0
	var yt:float=0.0
	var zoff:float=0.0
	var h:float=0.0
	var from_p:Vector3=Vector3.ZERO
	var to_p:Vector3=Vector3.ZERO
	var mid:Vector3=Vector3.ZERO
	i=0
	while i<7:
		x0=-0.54+float(i)*0.18
		h=0.86+float(i%3)*0.04
		m.rod(Vector3(x0,0.0,-0.22),Vector3(x0+0.01*float(i%2),h,-0.20),0.018,hazel,6)
		m.cone(Vector3(x0+0.01*float(i%2),h,-0.20),Vector3(x0,h+0.07,-0.20),0.016,0.004,hazel_l,6)
		i+=1
	m.rod(Vector3(-0.62,0.0,-0.24),Vector3(-0.62,0.94,-0.22),0.026,stake,6)
	m.rod(Vector3(0.62,0.0,-0.24),Vector3(0.62,0.94,-0.22),0.026,stake,6)
	m.cone(Vector3(-0.62,0.94,-0.22),Vector3(-0.62,1.02,-0.22),0.024,0.006,hazel,6)
	m.cone(Vector3(0.62,0.94,-0.22),Vector3(0.62,1.02,-0.22),0.024,0.006,hazel,6)
	j=0
	while j<9:
		yb=0.10+float(j)*0.085
		if j%2==0:
			zoff=-0.175
		else:
			zoff=-0.245
		m.rod(Vector3(-0.64,yb,zoff),Vector3(0.64,yb+0.012,zoff),0.011,willow,5)
		i=0
		while i<7:
			x0=-0.54+float(i)*0.18
			if (i+j)%2==0:
				m.rod(Vector3(x0-0.03,yb,zoff+0.012),Vector3(x0+0.03,yb,zoff+0.012),0.009,willow_d,5)
			else:
				m.rod(Vector3(x0-0.03,yb,zoff-0.012),Vector3(x0+0.03,yb,zoff-0.012),0.009,willow_l,5)
			i+=1
		j+=1
	m.rod(Vector3(-0.64,0.10,-0.21),Vector3(-0.64,0.82,-0.21),0.008,twine,5)
	m.rod(Vector3(0.64,0.10,-0.21),Vector3(0.64,0.82,-0.21),0.008,twine,5)
	n=0
	while n<14:
		ang=float(n)*0.4488
		rad=0.055+float(n%3)*0.012
		x0=0.02+cos(ang)*rad
		z0=0.28+sin(ang)*rad*0.7
		x1=0.02+cos(ang)*rad*1.55
		z1=0.28+sin(ang)*rad*1.15
		yt=1.08+float(n%4)*0.03
		if n%2==0:
			m.cone(Vector3(x0,0.02,z0),Vector3(x1,yt,z1),0.011,0.006,willow,5)
		else:
			m.cone(Vector3(x0,0.02,z0),Vector3(x1,yt,z1),0.010,0.005,willow_d,5)
		n+=1
	m.cone(Vector3(0.02,0.02,0.28),Vector3(0.00,1.16,0.26),0.012,0.006,willow_l,5)
	i=0
	while i<8:
		ang=float(i)*0.7854
		x0=0.02+cos(ang)*0.09
		z0=0.28+sin(ang)*0.07
		x1=0.02+cos(ang+0.7854)*0.09
		z1=0.28+sin(ang+0.7854)*0.07
		m.rod(Vector3(x0,0.38,z0),Vector3(x1,0.38,z1),0.008,twine,5)
		m.rod(Vector3(x0,0.62,z0),Vector3(x1,0.62,z1),0.008,twine_d,5)
		i+=1
	m.rod(Vector3(-0.04,0.38,0.36),Vector3(0.08,0.36,0.38),0.007,twine,5)
	m.rod(Vector3(0.08,0.36,0.38),Vector3(0.06,0.34,0.34),0.007,twine_d,5)
	m.cone(Vector3(-0.28,0.03,0.42),Vector3(0.22,0.05,0.48),0.010,0.006,willow,5)
	m.cone(Vector3(-0.22,0.04,0.50),Vector3(0.26,0.035,0.44),0.009,0.005,willow_d,5)
	m.cone(Vector3(-0.18,0.05,0.38),Vector3(0.18,0.045,0.52),0.008,0.005,willow_l,5)
	m.rod(Vector3(-0.10,0.045,0.40),Vector3(-0.08,0.055,0.50),0.006,twine,5)
	m.rod(Vector3(0.08,0.04,0.42),Vector3(0.10,0.05,0.50),0.006,twine_d,5)
	m.box(Vector3(-0.70,0.03,-0.08),Vector3(0.08,0.06,0.08),stake)
	m.box(Vector3(0.70,0.03,-0.08),Vector3(0.08,0.06,0.08),stake)
	from_p=Vector3(-0.62,0.0,-0.24)
	to_p=Vector3(0.62,0.0,-0.24)
	mid=from_p.lerp(to_p,0.5)
	if mid.y>2.0:
		m.rod(from_p,to_p,0.01,bark,5)

static func nursery(m:J)->void:
	var wood:String="6B4423"
	var wood_d:String="4A2E18"
	var wood_l:String="8B5A2B"
	var plank:String="7A4E2A"
	var tray:String="5A5348"
	var tray_l:String="6E675C"
	var soil:String="3A2614"
	var pot_t:String="C4784A"
	var pot_r:String="5A6B4A"
	var pot_b:String="4A5560"
	var pot_y:String="C4B48A"
	var pot_g:String="6B7A58"
	var stem:String="3D5A28"
	var leaf_a:String="3F6B32"
	var leaf_b:String="4A7A3A"
	var leaf_c:String="2F5A28"
	var leaf_d:String="5C8A48"
	var leaf_e:String="6B8A3A"
	var metal:String="8A8A82"
	var metal_d:String="6E7068"
	var can_c:String="6B7A4A"
	var i:int=0
	var r:int=0
	var cix:int=0
	var x:float=0.0
	var z:float=0.0
	var y:float=0.0
	var px:float=0.0
	var pz:float=0.0
	var pot_col:String=""
	var lf:String=""
	m.beam(Vector3(-0.52,0.0,0.16),Vector3(-0.52,0.82,0.16),0.045,wood)
	m.beam(Vector3(0.52,0.0,0.16),Vector3(0.52,0.82,0.16),0.045,wood)
	m.beam(Vector3(-0.52,0.0,-0.16),Vector3(-0.52,0.82,-0.16),0.045,wood_d)
	m.beam(Vector3(0.52,0.0,-0.16),Vector3(0.52,0.82,-0.16),0.045,wood_d)
	m.box(Vector3(-0.52,0.02,0.16),Vector3(0.08,0.04,0.08),wood_l)
	m.box(Vector3(0.52,0.02,0.16),Vector3(0.08,0.04,0.08),wood_l)
	m.box(Vector3(-0.52,0.02,-0.16),Vector3(0.08,0.04,0.08),wood_l)
	m.box(Vector3(0.52,0.02,-0.16),Vector3(0.08,0.04,0.08),wood_l)
	m.box(Vector3(0.0,0.28,0.0),Vector3(1.12,0.035,0.40),plank)
	m.box(Vector3(0.0,0.58,0.0),Vector3(1.12,0.035,0.40),wood_l)
	m.box(Vector3(0.0,0.84,0.0),Vector3(1.14,0.04,0.42),wood)
	m.beam(Vector3(-0.52,0.28,-0.16),Vector3(0.52,0.28,-0.16),0.03,wood_d)
	m.beam(Vector3(-0.52,0.58,-0.16),Vector3(0.52,0.58,-0.16),0.03,wood_d)
	m.beam(Vector3(-0.52,0.18,0.16),Vector3(-0.52,0.18,-0.16),0.028,wood)
	m.beam(Vector3(0.52,0.18,0.16),Vector3(0.52,0.18,-0.16),0.028,wood)
	m.rod(Vector3(-0.58,0.70,0.0),Vector3(-0.58,0.78,0.0),0.012,wood_l,6)
	m.rod(Vector3(-0.58,0.78,-0.08),Vector3(-0.58,0.78,0.08),0.012,wood_l,6)
	m.rod(Vector3(0.58,0.70,0.0),Vector3(0.58,0.78,0.0),0.012,wood_l,6)
	m.rod(Vector3(0.58,0.78,-0.08),Vector3(0.58,0.78,0.08),0.012,wood_l,6)
	m.box(Vector3(-0.28,0.615,0.02),Vector3(0.42,0.03,0.26),tray)
	m.box(Vector3(-0.28,0.632,0.02),Vector3(0.40,0.012,0.24),tray_l)
	m.box(Vector3(0.28,0.615,-0.02),Vector3(0.42,0.03,0.26),tray)
	m.box(Vector3(0.28,0.632,-0.02),Vector3(0.40,0.012,0.24),tray_l)
	r=0
	while r<2:
		cix=0
		while cix<4:
			x=-0.43+float(cix)*0.10
			z=-0.06+float(r)*0.12
			m.box(Vector3(x,0.648,z),Vector3(0.07,0.028,0.07),soil)
			m.rod(Vector3(x,0.66,z),Vector3(x+0.004,0.74,z),0.004,stem,5)
			if (cix+r)%3==0:
				lf=leaf_a
			elif (cix+r)%3==1:
				lf=leaf_b
			else:
				lf=leaf_d
			m.tri(Vector3(x,0.75,z),Vector3(x-0.025,0.73,z+0.02),Vector3(x+0.02,0.725,z+0.018),lf)
			m.tri(Vector3(x,0.748,z),Vector3(x+0.022,0.728,z-0.02),Vector3(x-0.018,0.722,z-0.016),leaf_c)
			cix+=1
		r+=1
	r=0
	while r<2:
		cix=0
		while cix<4:
			x=0.13+float(cix)*0.10
			z=-0.10+float(r)*0.12
			m.box(Vector3(x,0.648,z),Vector3(0.07,0.028,0.07),soil)
			m.rod(Vector3(x,0.66,z),Vector3(x-0.003,0.735,z+0.004),0.004,stem,5)
			if (cix+r)%2==0:
				lf=leaf_e
			else:
				lf=leaf_b
			m.tri(Vector3(x,0.745,z),Vector3(x-0.02,0.725,z+0.022),Vector3(x+0.024,0.722,z+0.016),lf)
			m.tri(Vector3(x,0.742,z),Vector3(x+0.018,0.724,z-0.02),Vector3(x-0.02,0.720,z-0.014),leaf_a)
			cix+=1
		r+=1
	i=0
	while i<6:
		px=-0.45+float(i)*0.18
		pz=0.02+float(i%2)*0.04
		if i%5==0:
			pot_col=pot_t
		elif i%5==1:
			pot_col=pot_r
		elif i%5==2:
			pot_col=pot_b
		elif i%5==3:
			pot_col=pot_y
		else:
			pot_col=pot_g
		m.cone(Vector3(px,0.30,pz),Vector3(px,0.42,pz),0.038,0.048,pot_col,7)
		m.rod(Vector3(px,0.415,pz),Vector3(px,0.428,pz),0.046,pot_col,7)
		m.box(Vector3(px,0.422,pz),Vector3(0.07,0.016,0.07),soil)
		m.rod(Vector3(px,0.43,pz),Vector3(px+0.006,0.54,pz),0.006,stem,5)
		if i%3==0:
			lf=leaf_a
		elif i%3==1:
			lf=leaf_d
		else:
			lf=leaf_e
		m.tri(Vector3(px,0.55,pz),Vector3(px-0.04,0.51,pz+0.03),Vector3(px+0.035,0.505,pz+0.028),lf)
		m.tri(Vector3(px,0.548,pz),Vector3(px+0.038,0.508,pz-0.03),Vector3(px-0.03,0.502,pz-0.026),leaf_c)
		m.tri(Vector3(px+0.006,0.53,pz),Vector3(px+0.03,0.50,pz+0.02),Vector3(px-0.01,0.495,pz+0.025),leaf_b)
		i+=1
	m.rod(Vector3(-0.18,0.30,0.28),Vector3(-0.02,0.305,0.34),0.012,wood_l,6)
	m.box(Vector3(0.04,0.308,0.36),Vector3(0.10,0.012,0.06),metal)
	m.tri(Vector3(0.09,0.308,0.36),Vector3(0.14,0.306,0.33),Vector3(0.14,0.306,0.39),metal_d)
	m.rod(Vector3(-0.10,0.302,0.31),Vector3(-0.08,0.318,0.31),0.006,metal,5)
	m.rod(Vector3(0.42,0.0,0.38),Vector3(0.42,0.16,0.38),0.07,can_c,8)
	m.rod(Vector3(0.42,0.16,0.38),Vector3(0.42,0.175,0.38),0.062,metal,8)
	m.cone(Vector3(0.42,0.12,0.44),Vector3(0.42,0.22,0.58),0.018,0.012,can_c,6)
	m.cone(Vector3(0.42,0.22,0.58),Vector3(0.42,0.24,0.64),0.012,0.028,metal,7)
	m.rod(Vector3(0.36,0.14,0.32),Vector3(0.34,0.22,0.30),0.010,metal_d,6)
	m.rod(Vector3(0.34,0.22,0.30),Vector3(0.40,0.26,0.32),0.010,metal_d,6)
	m.rod(Vector3(0.40,0.26,0.32),Vector3(0.48,0.22,0.34),0.010,metal_d,6)
	m.rod(Vector3(0.48,0.22,0.34),Vector3(0.48,0.14,0.36),0.010,metal_d,6)
	m.box(Vector3(0.42,0.175,0.38),Vector3(0.04,0.02,0.04),metal_d)
	y=0.0
	if y>1.0:
		m.box(Vector3.ZERO,Vector3.ONE,wood)
