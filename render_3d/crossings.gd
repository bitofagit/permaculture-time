extends RefCounted

const J:=preload("res://render_3d/joinery.gd")

static func bridge(m:J)->void:
	var stone_a:String="C6B496"
	var stone_b:String="B09A7C"
	var stone_c:String="8E7C62"
	var stone_d:String="D4C6AA"
	var stone_e:String="6F6252"
	var stone_f:String="A89070"
	var mortar:String="7A7060"
	var moss_a:String="4A6834"
	var moss_b:String="3A5428"
	var moss_c:String="5C7840"
	var moss_d:String="6A8450"
	var timber:String="6A4A2C"
	var timber_d:String="4E3420"
	var iron:String="3C3A38"
	var water:String="3D5C5A"
	var water_d:String="2C484C"
	var silt:String="5A5344"
	var i:int=0
	var j:int=0
	var k:int=0
	var x:float=0.0
	var y:float=0.0
	var z:float=0.0
	var sx:float=0.0
	var sy:float=0.0
	var sz:float=0.0
	var ang:float=0.0
	var cs:float=0.0
	var sn:float=0.0
	var spring_y:float=-2.55
	var r_in:float=1.95
	var r_out:float=2.32
	var col:String=stone_a
	m.box(Vector3(0.0,-1.62,0.0),Vector3(3.42,0.10,12.6),water)
	m.box(Vector3(0.22,-1.70,1.8),Vector3(2.15,0.05,3.4),water_d)
	m.box(Vector3(-0.28,-1.71,-2.4),Vector3(1.85,0.04,2.6),water_d)
	m.box(Vector3(0.0,-1.78,0.0),Vector3(3.70,0.08,12.8),silt)
	m.box(Vector3(-4.18,-1.78,0.0),Vector3(3.55,3.12,4.18),stone_c)
	m.box(Vector3(4.18,-1.78,0.0),Vector3(3.55,3.12,4.18),stone_c)
	m.box(Vector3(-2.72,-1.48,0.0),Vector3(0.92,2.28,4.02),stone_b)
	m.box(Vector3(2.72,-1.48,0.0),Vector3(0.92,2.28,4.02),stone_b)
	m.box(Vector3(-5.92,-2.05,0.0),Vector3(0.28,2.42,4.28),stone_e)
	m.box(Vector3(5.92,-2.05,0.0),Vector3(0.28,2.42,4.28),stone_e)
	i=0
	while i<7:
		y=-3.12+float(i)*0.38
		j=0
		while j<6:
			z=-1.78+float(j)*0.70
			sx=0.34+float((i+j)%3)*0.03
			sy=0.32+float((i*2+j)%3)*0.02
			sz=0.62+float((i+j)%2)*0.05
			if (i+j)%3==0:
				col=stone_a
			elif (i+j)%3==1:
				col=stone_f
			else:
				col=stone_d
			m.box(Vector3(-5.78,y,z),Vector3(sx,sy,sz),col)
			m.box(Vector3(5.78,y,z),Vector3(sx,sy,sz),col)
			j+=1
		i+=1
	i=0
	while i<6:
		y=-3.08+float(i)*0.40
		j=0
		while j<5:
			x=-5.35+float(j)*0.62
			sx=0.54+float((i+j)%3)*0.04
			sy=0.34+float((i+j)%2)*0.03
			sz=0.30
			if (i+j)%2==0:
				col=stone_b
			else:
				col=stone_a
			m.box(Vector3(x,y,-2.12),Vector3(sx,sy,sz),col)
			m.box(Vector3(x,y,2.12),Vector3(sx,sy,sz),col)
			m.box(Vector3(-x,y,-2.12),Vector3(sx,sy,sz),col)
			m.box(Vector3(-x,y,2.12),Vector3(sx,sy,sz),col)
			j+=1
		i+=1
	i=0
	while i<5:
		y=-3.05+float(i)*0.42
		j=0
		while j<4:
			z=-1.55+float(j)*1.02
			if (i+j)%2==0:
				col=stone_d
			else:
				col=stone_f
			m.box(Vector3(-2.38,y,z),Vector3(0.28,0.36,0.90),col)
			m.box(Vector3(2.38,y,z),Vector3(0.28,0.36,0.90),col)
			j+=1
		i+=1
	m.box(Vector3(-2.22,-2.58,0.0),Vector3(0.62,0.38,3.92),stone_d)
	m.box(Vector3(2.22,-2.58,0.0),Vector3(0.62,0.38,3.92),stone_d)
	m.box(Vector3(-2.22,-2.38,0.0),Vector3(0.54,0.16,3.78),stone_a)
	m.box(Vector3(2.22,-2.38,0.0),Vector3(0.54,0.16,3.78),stone_a)
	i=0
	while i<11:
		ang=PI-float(i)*(PI/10.0)
		cs=cos(ang)
		sn=sin(ang)
		k=0
		while k<7:
			z=-1.68+float(k)*0.56
			if i==5:
				col=stone_d
			elif (i+k)%2==0:
				col=stone_a
			else:
				col=stone_b
			m.beam(Vector3(cs*r_in,spring_y+sn*r_in,z),Vector3(cs*r_out,spring_y+sn*r_out,z),0.34,col)
			k+=1
		i+=1
	m.box(Vector3(0.0,-0.18,0.0),Vector3(0.46,0.28,3.86),stone_d)
	m.box(Vector3(0.0,-0.02,0.0),Vector3(0.38,0.10,3.70),stone_a)
	i=0
	while i<8:
		ang=PI-float(i)*(PI/7.0)
		cs=cos(ang)
		sn=sin(ang)
		m.rod(Vector3(cs*(r_in-0.04),spring_y+sn*(r_in-0.04),-1.92),Vector3(cs*(r_in-0.04),spring_y+sn*(r_in-0.04),1.92),0.035,mortar,6)
		i+=1
	i=0
	while i<5:
		x=-1.55+float(i)*0.78
		y=-0.92+abs(x)*0.18
		m.box(Vector3(x,y,0.0),Vector3(0.70,0.52,3.78),stone_b)
		m.box(Vector3(x,y+0.28,0.0),Vector3(0.62,0.22,3.62),stone_a)
		i+=1
	m.box(Vector3(-3.55,-0.42,0.0),Vector3(1.55,0.48,3.88),stone_c)
	m.box(Vector3(3.55,-0.42,0.0),Vector3(1.55,0.48,3.88),stone_c)
	m.box(Vector3(-5.05,-0.38,0.0),Vector3(1.70,0.42,3.92),stone_b)
	m.box(Vector3(5.05,-0.38,0.0),Vector3(1.70,0.42,3.92),stone_b)
	m.box(Vector3(0.0,-0.22,0.0),Vector3(11.92,0.16,3.62),mortar)
	i=0
	while i<16:
		x=-5.62+float(i)*0.75
		j=0
		while j<5:
			z=-1.48+float(j)*0.74
			sx=0.70
			sz=0.68
			sy=0.11+float((i+j)%3)*0.006
			y=-0.055-float((i+j)%3)*0.004
			if (i+j)%4==0:
				col=stone_d
			elif (i+j)%4==1:
				col=stone_a
			elif (i+j)%4==2:
				col=stone_f
			else:
				col=stone_b
			m.box(Vector3(x,y,z),Vector3(sx,sy,sz),col)
			j+=1
		i+=1
	i=0
	while i<18:
		x=-5.70+float(i)*0.67
		if i%2==0:
			col=stone_a
		else:
			col=stone_d
		m.box(Vector3(x,0.18,-1.78),Vector3(0.62,0.36,0.24),col)
		m.box(Vector3(x,0.18,1.78),Vector3(0.62,0.36,0.24),col)
		if i%2==0:
			col=stone_b
		else:
			col=stone_f
		m.box(Vector3(x+0.02,0.40,-1.80),Vector3(0.66,0.10,0.30),col)
		m.box(Vector3(x+0.02,0.40,1.80),Vector3(0.66,0.10,0.30),col)
		i+=1
	m.box(Vector3(-5.92,0.22,-1.78),Vector3(0.22,0.44,0.28),stone_c)
	m.box(Vector3(-5.92,0.22,1.78),Vector3(0.22,0.44,0.28),stone_c)
	m.box(Vector3(5.92,0.22,-1.78),Vector3(0.22,0.44,0.28),stone_c)
	m.box(Vector3(5.92,0.22,1.78),Vector3(0.22,0.44,0.28),stone_c)
	m.box(Vector3(-5.92,0.46,-1.80),Vector3(0.28,0.10,0.34),stone_d)
	m.box(Vector3(-5.92,0.46,1.80),Vector3(0.28,0.10,0.34),stone_d)
	m.box(Vector3(5.92,0.46,-1.80),Vector3(0.28,0.10,0.34),stone_d)
	m.box(Vector3(5.92,0.46,1.80),Vector3(0.28,0.10,0.34),stone_d)
	i=0
	while i<9:
		x=-4.80+float(i)*1.20
		m.rod(Vector3(x,0.46,-1.80),Vector3(x,0.62,-1.80),0.028,iron,6)
		m.rod(Vector3(x,0.46,1.80),Vector3(x,0.62,1.80),0.028,iron,6)
		i+=1
	m.beam(Vector3(-5.70,0.60,-1.80),Vector3(5.70,0.60,-1.80),0.07,timber)
	m.beam(Vector3(-5.70,0.60,1.80),Vector3(5.70,0.60,1.80),0.07,timber)
	m.beam(Vector3(-5.70,0.54,-1.80),Vector3(5.70,0.54,-1.80),0.045,timber_d)
	m.beam(Vector3(-5.70,0.54,1.80),Vector3(5.70,0.54,1.80),0.045,timber_d)
	i=0
	while i<4:
		z=-1.35+float(i)*0.90
		m.tri(Vector3(-2.55,-2.42,2.18),Vector3(-2.55,-3.18,2.18),Vector3(-2.55,-2.78,2.72),stone_b)
		m.tri(Vector3(2.55,-2.42,2.18),Vector3(2.55,-3.18,2.18),Vector3(2.55,-2.78,2.72),stone_b)
		m.tri(Vector3(-2.55,-2.42,-2.18),Vector3(-2.55,-3.18,-2.18),Vector3(-2.55,-2.78,-2.72),stone_b)
		m.tri(Vector3(2.55,-2.42,-2.18),Vector3(2.55,-3.18,-2.18),Vector3(2.55,-2.78,-2.72),stone_b)
		m.box(Vector3(-2.55,-2.78,2.42),Vector3(0.42,0.70,0.48),stone_c)
		m.box(Vector3(2.55,-2.78,2.42),Vector3(0.42,0.70,0.48),stone_c)
		m.box(Vector3(-2.55,-2.78,-2.42),Vector3(0.42,0.70,0.48),stone_c)
		m.box(Vector3(2.55,-2.78,-2.42),Vector3(0.42,0.70,0.48),stone_c)
		i+=1
	m.box(Vector3(-4.90,-2.55,-2.22),Vector3(0.55,0.22,0.10),moss_a)
	m.box(Vector3(-3.70,-2.85,2.22),Vector3(0.62,0.18,0.10),moss_b)
	m.box(Vector3(-5.40,-2.35,-2.22),Vector3(0.48,0.16,0.09),moss_c)
	m.box(Vector3(-4.20,-3.05,2.22),Vector3(0.70,0.20,0.10),moss_a)
	m.box(Vector3(-5.70,-2.70,0.85),Vector3(0.10,0.28,0.55),moss_b)
	m.box(Vector3(-5.70,-2.95,-1.10),Vector3(0.10,0.22,0.48),moss_d)
	m.box(Vector3(4.90,-2.55,2.22),Vector3(0.55,0.22,0.10),moss_a)
	m.box(Vector3(3.70,-2.85,-2.22),Vector3(0.62,0.18,0.10),moss_b)
	m.box(Vector3(5.40,-2.35,2.22),Vector3(0.48,0.16,0.09),moss_c)
	m.box(Vector3(4.20,-3.05,-2.22),Vector3(0.70,0.20,0.10),moss_a)
	m.box(Vector3(5.70,-2.70,-0.85),Vector3(0.10,0.28,0.55),moss_b)
	m.box(Vector3(5.70,-2.95,1.10),Vector3(0.10,0.22,0.48),moss_d)
	m.box(Vector3(-2.48,-2.72,2.08),Vector3(0.22,0.18,0.10),moss_c)
	m.box(Vector3(2.48,-2.72,-2.08),Vector3(0.22,0.18,0.10),moss_a)
	m.box(Vector3(-1.10,-2.42,1.98),Vector3(0.35,0.12,0.08),moss_b)
	m.box(Vector3(1.25,-2.38,-1.98),Vector3(0.32,0.11,0.08),moss_d)
	m.box(Vector3(-0.40,-0.55,1.96),Vector3(0.50,0.10,0.08),moss_c)
	m.box(Vector3(0.85,-0.58,-1.96),Vector3(0.44,0.09,0.08),moss_a)
	m.box(Vector3(-5.10,-0.55,-2.08),Vector3(0.40,0.12,0.08),moss_b)
	m.box(Vector3(5.10,-0.55,2.08),Vector3(0.40,0.12,0.08),moss_c)
	m.cone(Vector3(-1.85,-1.52,3.40),Vector3(-1.85,-1.18,3.40),0.05,0.01,moss_d,5)
	m.cone(Vector3(1.70,-1.52,-3.55),Vector3(1.70,-1.22,-3.55),0.045,0.01,moss_c,5)
	m.cone(Vector3(-0.55,-1.52,-4.10),Vector3(-0.55,-1.28,-4.10),0.04,0.008,moss_a,5)
	m.box(Vector3(-1.20,-1.74,2.80),Vector3(0.55,0.06,0.28),silt)
	m.box(Vector3(1.45,-1.74,-3.10),Vector3(0.48,0.05,0.32),silt)

static func finger(m:J)->void:
	var cream:String="E6D8B8"
	var cream_d:String="D2C4A0"
	var green:String="2C4A30"
	var green_m:String="3A5C3C"
	var green_l:String="4A6E48"
	var timber:String="7A5A38"
	var timber_d:String="5A3E24"
	var iron:String="3A3936"
	var rust:String="6B3E28"
	var stone:String="A89070"
	var stone_d:String="8A7860"
	var moss:String="4A6834"
	var soil:String="5C4A34"
	m.box(Vector3(0.0,-0.03,0.0),Vector3(0.72,0.06,0.72),soil)
	m.box(Vector3(0.0,0.08,0.0),Vector3(0.46,0.16,0.46),stone_d)
	m.box(Vector3(0.02,0.18,0.01),Vector3(0.40,0.08,0.40),stone)
	m.box(Vector3(-0.12,0.10,0.14),Vector3(0.16,0.10,0.14),moss)
	m.box(Vector3(0.0,0.28,0.0),Vector3(0.20,0.10,0.20),iron)
	m.box(Vector3(0.0,0.36,0.0),Vector3(0.16,0.08,0.16),rust)
	m.rod(Vector3(0.0,0.34,0.0),Vector3(0.0,1.22,0.0),0.078,green,8)
	m.rod(Vector3(0.0,1.18,0.0),Vector3(0.0,2.28,0.0),0.074,cream,8)
	m.box(Vector3(0.0,0.52,0.0),Vector3(0.17,0.07,0.17),green_m)
	m.box(Vector3(0.0,1.20,0.0),Vector3(0.18,0.08,0.18),green)
	m.box(Vector3(0.0,1.26,0.0),Vector3(0.16,0.05,0.16),cream_d)
	m.rod(Vector3(0.0,2.24,0.0),Vector3(0.0,2.42,0.0),0.070,green,8)
	m.cone(Vector3(0.0,2.40,0.0),Vector3(0.0,2.62,0.0),0.078,0.012,green_l,8)
	m.cone(Vector3(0.0,2.58,0.0),Vector3(0.0,2.70,0.0),0.028,0.006,cream,6)
	m.box(Vector3(0.0,2.08,0.0),Vector3(0.20,0.10,0.20),green)
	m.box(Vector3(0.0,1.78,0.0),Vector3(0.20,0.10,0.20),green_m)
	m.box(Vector3(0.0,1.48,0.0),Vector3(0.20,0.10,0.20),green)
	m.box(Vector3(0.0,1.18,0.0),Vector3(0.20,0.10,0.20),green_m)
	m.beam(Vector3(0.08,2.08,0.0),Vector3(0.78,2.08,0.0),0.11,cream)
	m.beam(Vector3(0.08,2.08,0.0),Vector3(0.78,2.08,0.0),0.13,green)
	m.beam(Vector3(0.10,2.08,0.0),Vector3(0.76,2.08,0.0),0.09,cream)
	m.cone(Vector3(0.76,2.08,0.0),Vector3(1.02,2.08,0.0),0.055,0.008,cream_d,4)
	m.box(Vector3(0.42,2.08,0.0),Vector3(0.62,0.012,0.10),cream)
	m.rod(Vector3(0.12,2.08,0.07),Vector3(0.12,2.08,-0.07),0.012,iron,6)
	m.rod(Vector3(0.12,2.14,0.0),Vector3(0.12,2.02,0.0),0.012,iron,6)
	m.beam(Vector3(0.0,1.78,0.08),Vector3(0.0,1.78,0.78),0.11,cream)
	m.beam(Vector3(0.0,1.78,0.08),Vector3(0.0,1.78,0.78),0.13,green)
	m.beam(Vector3(0.0,1.78,0.10),Vector3(0.0,1.78,0.76),0.09,cream)
	m.cone(Vector3(0.0,1.78,0.76),Vector3(0.0,1.78,1.02),0.055,0.008,cream_d,4)
	m.box(Vector3(0.0,1.78,0.42),Vector3(0.10,0.012,0.62),cream)
	m.rod(Vector3(0.07,1.78,0.12),Vector3(-0.07,1.78,0.12),0.012,iron,6)
	m.rod(Vector3(0.0,1.84,0.12),Vector3(0.0,1.72,0.12),0.012,iron,6)
	m.beam(Vector3(-0.08,1.48,0.0),Vector3(-0.78,1.48,0.0),0.11,cream)
	m.beam(Vector3(-0.08,1.48,0.0),Vector3(-0.78,1.48,0.0),0.13,green)
	m.beam(Vector3(-0.10,1.48,0.0),Vector3(-0.76,1.48,0.0),0.09,cream)
	m.cone(Vector3(-0.76,1.48,0.0),Vector3(-1.02,1.48,0.0),0.055,0.008,cream_d,4)
	m.box(Vector3(-0.42,1.48,0.0),Vector3(0.62,0.012,0.10),cream)
	m.rod(Vector3(-0.12,1.48,0.07),Vector3(-0.12,1.48,-0.07),0.012,iron,6)
	m.rod(Vector3(-0.12,1.54,0.0),Vector3(-0.12,1.42,0.0),0.012,iron,6)
	m.beam(Vector3(0.0,1.18,-0.08),Vector3(0.0,1.18,-0.78),0.11,cream)
	m.beam(Vector3(0.0,1.18,-0.08),Vector3(0.0,1.18,-0.78),0.13,green)
	m.beam(Vector3(0.0,1.18,-0.10),Vector3(0.0,1.18,-0.76),0.09,cream)
	m.cone(Vector3(0.0,1.18,-0.76),Vector3(0.0,1.18,-1.02),0.055,0.008,cream_d,4)
	m.box(Vector3(0.0,1.18,-0.42),Vector3(0.10,0.012,0.62),cream)
	m.rod(Vector3(0.07,1.18,-0.12),Vector3(-0.07,1.18,-0.12),0.012,iron,6)
	m.rod(Vector3(0.0,1.24,-0.12),Vector3(0.0,1.12,-0.12),0.012,iron,6)
	m.box(Vector3(0.0,0.92,0.0),Vector3(0.15,0.06,0.15),green_l)
	m.box(Vector3(0.055,1.70,0.055),Vector3(0.03,0.55,0.03),timber)
	m.box(Vector3(-0.04,0.70,-0.05),Vector3(0.04,0.28,0.03),timber_d)
	m.rod(Vector3(0.09,0.40,0.09),Vector3(0.09,0.48,0.09),0.014,rust,5)
	m.rod(Vector3(-0.09,0.40,-0.09),Vector3(-0.09,0.48,-0.09),0.014,rust,5)
	m.tri(Vector3(0.78,2.14,0.05),Vector3(0.78,2.02,0.05),Vector3(1.00,2.08,0.05),green)
	m.tri(Vector3(0.78,2.14,-0.05),Vector3(0.78,2.02,-0.05),Vector3(1.00,2.08,-0.05),green)
	m.tri(Vector3(0.05,1.84,0.78),Vector3(-0.05,1.84,0.78),Vector3(0.0,1.84,1.00),green)
	m.tri(Vector3(0.05,1.72,0.78),Vector3(-0.05,1.72,0.78),Vector3(0.0,1.72,1.00),green)
	m.tri(Vector3(-0.78,1.54,0.05),Vector3(-0.78,1.42,0.05),Vector3(-1.00,1.48,0.05),green)
	m.tri(Vector3(-0.78,1.54,-0.05),Vector3(-0.78,1.42,-0.05),Vector3(-1.00,1.48,-0.05),green)
	m.tri(Vector3(0.05,1.24,-0.78),Vector3(-0.05,1.24,-0.78),Vector3(0.0,1.24,-1.00),green)
	m.tri(Vector3(0.05,1.12,-0.78),Vector3(-0.05,1.12,-0.78),Vector3(0.0,1.12,-1.00),green)

static func gate(m:J)->void:
	var stone_a:String="C4B496"
	var stone_b:String="A89070"
	var stone_c:String="8A7860"
	var stone_d:String="D2C4A6"
	var stone_e:String="6E6254"
	var stone_f:String="B7A484"
	var moss_a:String="4A6834"
	var moss_b:String="3A5428"
	var moss_c:String="5C7840"
	var timber:String="6E4C2E"
	var timber_d:String="4A3220"
	var timber_l:String="8A6844"
	var iron:String="3C3A38"
	var rust:String="6A3C26"
	var earth:String="6A5840"
	var earth_d:String="5A4A34"
	var grass:String="5A7040"
	var grass_d:String="4A6234"
	var i:int=0
	var j:int=0
	var x:float=0.0
	var y:float=0.0
	var z:float=0.0
	var sx:float=0.0
	var sy:float=0.0
	var sz:float=0.0
	var col:String=stone_a
	var z0:float=0.0
	m.box(Vector3(0.0,-0.03,0.0),Vector3(3.52,0.05,8.40),earth)
	m.box(Vector3(0.12,-0.015,1.40),Vector3(1.10,0.03,2.20),earth_d)
	m.box(Vector3(-0.18,-0.012,-1.80),Vector3(0.95,0.028,1.70),earth_d)
	m.box(Vector3(0.40,-0.010,3.10),Vector3(0.70,0.022,1.10),earth_d)
	i=0
	while i<9:
		z=-3.80+float(i)*0.95
		m.box(Vector3(-1.92,0.02,z),Vector3(0.22,0.05,0.55),grass)
		m.box(Vector3(1.92,0.02,z+0.18),Vector3(0.22,0.05,0.50),grass_d)
		i+=1
	i=0
	while i<6:
		y=0.10+float(i)*0.24
		j=0
		while j<3:
			z=-0.28+float(j)*0.28
			sx=0.62+float((i+j)%3)*0.03
			sy=0.22
			sz=0.26+float((i+j)%2)*0.03
			if (i+j)%3==0:
				col=stone_a
			elif (i+j)%3==1:
				col=stone_d
			else:
				col=stone_f
			m.box(Vector3(-2.18,y,z),Vector3(sx,sy,sz),col)
			m.box(Vector3(2.18,y,z),Vector3(sx,sy,sz),col)
			j+=1
		i+=1
	m.box(Vector3(-2.18,1.52,0.0),Vector3(0.78,0.16,0.78),stone_d)
	m.box(Vector3(2.18,1.52,0.0),Vector3(0.78,0.16,0.78),stone_d)
	m.box(Vector3(-2.18,1.64,0.0),Vector3(0.62,0.10,0.62),stone_a)
	m.box(Vector3(2.18,1.64,0.0),Vector3(0.62,0.10,0.62),stone_a)
	m.box(Vector3(-2.18,1.72,0.0),Vector3(0.28,0.08,0.28),stone_e)
	m.box(Vector3(2.18,1.72,0.0),Vector3(0.28,0.08,0.28),stone_e)
	m.box(Vector3(-2.42,0.22,0.22),Vector3(0.12,0.18,0.20),moss_a)
	m.box(Vector3(2.42,0.18,-0.18),Vector3(0.12,0.16,0.22),moss_b)
	m.box(Vector3(-2.18,0.08,0.42),Vector3(0.40,0.10,0.12),moss_c)
	m.box(Vector3(2.18,0.08,-0.42),Vector3(0.38,0.10,0.12),moss_a)
	i=0
	while i<5:
		y=0.10+float(i)*0.22
		j=0
		while j<14:
			z0=-4.05+float(j)*0.58
			if abs(z0)<0.55:
				j+=1
				continue
			sx=0.50
			sy=0.20
			sz=0.52+float((i+j)%3)*0.04
			if i%2==1:
				z0+=0.18
			if (i+j)%4==0:
				col=stone_b
			elif (i+j)%4==1:
				col=stone_a
			elif (i+j)%4==2:
				col=stone_f
			else:
				col=stone_c
			m.box(Vector3(-2.28,y,z0),Vector3(sx,sy,sz),col)
			m.box(Vector3(2.28,y,z0),Vector3(sx,sy,sz),col)
			j+=1
		i+=1
	i=0
	while i<13:
		z=-3.90+float(i)*0.64
		if abs(z)<0.50:
			i+=1
			continue
		if i%2==0:
			col=stone_d
		else:
			col=stone_a
		m.box(Vector3(-2.28,1.16,z),Vector3(0.58,0.14,0.58),col)
		m.box(Vector3(2.28,1.16,z),Vector3(0.58,0.14,0.58),col)
		i+=1
	m.box(Vector3(-2.52,0.28,-2.40),Vector3(0.10,0.16,0.42),moss_a)
	m.box(Vector3(-2.52,0.55,-3.20),Vector3(0.10,0.14,0.36),moss_b)
	m.box(Vector3(-2.52,0.20,2.60),Vector3(0.10,0.18,0.40),moss_c)
	m.box(Vector3(2.52,0.32,2.20),Vector3(0.10,0.16,0.38),moss_a)
	m.box(Vector3(2.52,0.48,-2.80),Vector3(0.10,0.14,0.44),moss_b)
	m.box(Vector3(2.52,0.18,3.40),Vector3(0.10,0.12,0.34),moss_c)
	m.box(Vector3(-2.28,0.06,-1.70),Vector3(0.36,0.08,0.28),moss_c)
	m.box(Vector3(2.28,0.06,1.55),Vector3(0.34,0.08,0.26),moss_a)
	m.rod(Vector3(-2.18,0.42,-0.38),Vector3(-2.18,0.42,-0.52),0.028,iron,6)
	m.rod(Vector3(-2.18,1.18,-0.38),Vector3(-2.18,1.18,-0.52),0.028,iron,6)
	m.rod(Vector3(-2.18,0.42,-0.52),Vector3(-2.18,1.18,-0.52),0.022,rust,6)
	m.box(Vector3(-2.22,0.78,-3.55),Vector3(0.10,1.22,0.12),timber_d)
	m.box(Vector3(-2.22,0.78,-0.62),Vector3(0.10,1.22,0.12),timber)
	m.beam(Vector3(-2.22,0.28,-3.50),Vector3(-2.22,0.28,-0.66),0.07,timber_l)
	m.beam(Vector3(-2.22,0.52,-3.50),Vector3(-2.22,0.52,-0.66),0.07,timber)
	m.beam(Vector3(-2.22,0.76,-3.50),Vector3(-2.22,0.76,-0.66),0.07,timber_l)
	m.beam(Vector3(-2.22,1.00,-3.50),Vector3(-2.22,1.00,-0.66),0.07,timber)
	m.beam(Vector3(-2.22,1.24,-3.50),Vector3(-2.22,1.24,-0.66),0.07,timber_l)
	m.beam(Vector3(-2.22,0.30,-3.48),Vector3(-2.22,1.22,-0.68),0.055,timber_d)
	m.box(Vector3(-2.22,1.30,-3.55),Vector3(0.12,0.08,0.12),timber)
	m.box(Vector3(-2.22,1.30,-0.62),Vector3(0.12,0.08,0.12),timber)
	m.rod(Vector3(-2.16,0.42,-0.58),Vector3(-2.28,0.42,-0.58),0.018,iron,6)
	m.rod(Vector3(-2.16,1.18,-0.58),Vector3(-2.28,1.18,-0.58),0.018,iron,6)
	m.box(Vector3(-2.16,0.88,-0.62),Vector3(0.04,0.10,0.08),rust)
	m.rod(Vector3(-2.10,0.88,-0.62),Vector3(-2.10,0.88,-0.78),0.012,iron,5)
	m.box(Vector3(2.18,0.92,0.38),Vector3(0.06,0.08,0.10),iron)
	m.cone(Vector3(-1.70,0.00,-3.60),Vector3(-1.70,0.16,-3.60),0.04,0.01,grass,5)
	m.cone(Vector3(1.68,0.00,3.45),Vector3(1.68,0.14,3.45),0.035,0.008,grass_d,5)
	m.cone(Vector3(-1.72,0.00,2.90),Vector3(-1.72,0.12,2.90),0.03,0.008,grass,5)
	m.box(Vector3(-2.55,0.04,-4.10),Vector3(0.28,0.06,0.22),grass_d)
	m.box(Vector3(2.55,0.04,4.05),Vector3(0.26,0.06,0.20),grass)
