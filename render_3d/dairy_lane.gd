extends RefCounted

const J:=preload("res://render_3d/joinery.gd")

static func dairy(m:J)->void:
	var grit:String="8A8174"
	var grit_d:String="6E675C"
	var grit_l:String="9C9486"
	var moss:String="4A5C32"
	var moss_d:String="3A4A28"
	var alum:String="C5C8C4"
	var alum_d:String="9AA09C"
	var alum_l:String="D8DCD6"
	var alum_s:String="7E8480"
	var rust:String="8A4A28"
	var tin:String="A32A24"
	var tin_d:String="7A1E1A"
	var tin_l:String="C43A30"
	var dent:String="5C1614"
	var cane:String="3D4A22"
	var cane_d:String="2A3418"
	var leaf:String="3F6A2C"
	var leaf_d:String="2C4A1E"
	var berry:String="2A1830"
	var berry_r:String="4A2038"
	var straw:String="C4A85A"
	var mud:String="5A4632"
	var i:int=0
	var a:float=0.0
	var x:float=0.0
	var z:float=0.0
	var y:float=0.0
	var s:float=0.0
	m.box(Vector3(0.0,0.035,0.0),Vector3(1.86,0.07,1.86),mud)
	m.box(Vector3(-0.42,0.09,-0.38),Vector3(0.92,0.11,0.78),grit)
	m.box(Vector3(0.48,0.085,0.36),Vector3(0.86,0.10,0.82),grit_d)
	m.box(Vector3(0.38,0.08,-0.46),Vector3(0.78,0.09,0.70),grit_l)
	m.box(Vector3(-0.50,0.078,0.44),Vector3(0.80,0.086,0.74),grit)
	m.box(Vector3(0.02,0.095,0.02),Vector3(0.62,0.08,0.58),grit_d)
	m.box(Vector3(-0.78,0.055,-0.72),Vector3(0.28,0.07,0.22),grit_l)
	m.box(Vector3(0.80,0.05,0.74),Vector3(0.24,0.06,0.26),grit)
	m.box(Vector3(0.74,0.048,-0.78),Vector3(0.22,0.056,0.20),grit_d)
	m.box(Vector3(-0.76,0.046,0.76),Vector3(0.26,0.052,0.18),grit_l)
	m.box(Vector3(-0.18,0.132,-0.12),Vector3(0.34,0.018,0.16),moss)
	m.box(Vector3(0.22,0.128,0.18),Vector3(0.28,0.016,0.14),moss_d)
	m.box(Vector3(-0.55,0.126,0.30),Vector3(0.18,0.014,0.22),moss)
	m.box(Vector3(0.50,0.124,-0.28),Vector3(0.16,0.014,0.20),moss_d)
	m.tri(Vector3(-0.70,0.142,-0.08),Vector3(-0.52,0.148,0.06),Vector3(-0.62,0.144,0.14),moss)
	m.tri(Vector3(0.58,0.136,0.52),Vector3(0.74,0.140,0.40),Vector3(0.66,0.138,0.62),moss_d)
	m.box(Vector3(-0.08,0.118,0.62),Vector3(0.12,0.012,0.08),straw)
	m.box(Vector3(0.14,0.116,-0.64),Vector3(0.10,0.010,0.14),straw)
	m.rod(Vector3(-0.22,0.122,0.70),Vector3(0.06,0.126,0.74),0.008,straw,5)
	_churn(m,Vector3(-0.38,0.145,-0.22),0.0,0.0,0.62,0.175,alum,alum_d,alum_l,alum_s,true,false)
	_churn(m,Vector3(0.28,0.140,0.18),0.35,0.08,0.54,0.158,alum_d,alum_s,alum,alum_d,false,true)
	_churn(m,Vector3(0.02,0.142,-0.48),-0.55,0.0,0.48,0.148,alum_l,alum,alum_d,alum_s,true,false)
	_churn_fallen(m,Vector3(-0.08,0.20,0.42),1.15,alum,alum_d,alum_l,alum_s)
	m.cone(Vector3(-0.38,0.78,-0.22),Vector3(-0.38,0.805,-0.22),0.092,0.088,alum_s,8)
	m.box(Vector3(-0.38,0.812,-0.22),Vector3(0.05,0.018,0.05),alum_d)
	m.rod(Vector3(-0.30,0.79,-0.22),Vector3(-0.18,0.62,-0.18),0.006,alum_s,5)
	m.cone(Vector3(0.02,0.635,-0.48),Vector3(0.08,0.655,-0.42),0.078,0.074,alum_d,8)
	m.box(Vector3(0.10,0.662,-0.40),Vector3(0.042,0.016,0.042),alum_s)
	m.box(Vector3(0.52,0.195, -0.08),Vector3(0.22,0.16,0.18),tin)
	m.box(Vector3(0.52,0.278,-0.08),Vector3(0.20,0.018,0.16),tin_d)
	m.box(Vector3(0.52,0.118,-0.08),Vector3(0.21,0.016,0.17),tin_d)
	m.box(Vector3(0.625,0.195,-0.08),Vector3(0.018,0.14,0.16),tin_l)
	m.box(Vector3(0.415,0.195,-0.08),Vector3(0.016,0.14,0.16),tin_d)
	m.box(Vector3(0.52,0.195,0.012),Vector3(0.20,0.14,0.016),tin)
	m.box(Vector3(0.52,0.195,-0.172),Vector3(0.20,0.14,0.016),tin_d)
	m.box(Vector3(0.58,0.21,-0.02),Vector3(0.06,0.05,0.04),dent)
	m.box(Vector3(0.46,0.17,-0.14),Vector3(0.05,0.04,0.035),dent)
	m.box(Vector3(0.54,0.24,-0.10),Vector3(0.04,0.03,0.03),tin_l)
	m.cone(Vector3(0.52,0.288,-0.08),Vector3(0.52,0.305,-0.08),0.055,0.048,tin_d,7)
	m.rod(Vector3(0.44,0.30,-0.08),Vector3(0.40,0.34,-0.08),0.008,rust,5)
	m.rod(Vector3(0.60,0.30,-0.08),Vector3(0.64,0.34,-0.08),0.008,rust,5)
	m.rod(Vector3(0.40,0.34,-0.08),Vector3(0.64,0.345,-0.08),0.007,rust,5)
	m.box(Vector3(0.52,0.20,-0.08),Vector3(0.08,0.05,0.012),tin_l)
	m.tri(Vector3(0.44,0.16,-0.175),Vector3(0.50,0.22,-0.178),Vector3(0.47,0.14,-0.176),dent)
	m.box(Vector3(-0.62,0.155,0.08),Vector3(0.10,0.07,0.08),tin_d)
	m.box(Vector3(-0.62,0.192,0.08),Vector3(0.09,0.012,0.07),tin)
	m.cone(Vector3(-0.62,0.198,0.08),Vector3(-0.62,0.214,0.08),0.028,0.022,rust,6)
	i=0
	while i<9:
		a=float(i)*0.70+0.2
		x=cos(a)*0.82
		z=sin(a)*0.82
		y=0.12+float(i%3)*0.03
		m.rod(Vector3(x,0.10,z),Vector3(x*0.72,y+0.28,z*0.72),0.012,cane,5)
		m.rod(Vector3(x*0.72,y+0.28,z*0.72),Vector3(x*0.55,y+0.46,z*0.50),0.009,cane_d,5)
		m.cone(Vector3(x*0.68,y+0.22,z*0.68),Vector3(x*0.68+0.03,y+0.26,z*0.68+0.02),0.006,0.001,cane_d,4)
		m.tri(Vector3(x*0.66,y+0.30,z*0.66),Vector3(x*0.58,y+0.36,z*0.60),Vector3(x*0.70,y+0.34,z*0.58),leaf)
		m.tri(Vector3(x*0.60,y+0.38,z*0.54),Vector3(x*0.52,y+0.44,z*0.48),Vector3(x*0.64,y+0.42,z*0.46),leaf_d)
		if i%2==0:
			m.cone(Vector3(x*0.56,y+0.40,z*0.50),Vector3(x*0.56,y+0.43,z*0.50),0.018,0.012,berry,6)
			m.cone(Vector3(x*0.54,y+0.42,z*0.48),Vector3(x*0.54,y+0.445,z*0.48),0.012,0.008,berry_r,6)
		i+=1
	m.rod(Vector3(-0.88,0.11,-0.20),Vector3(-0.70,0.38,-0.05),0.011,cane,5)
	m.rod(Vector3(-0.70,0.38,-0.05),Vector3(-0.48,0.52,0.08),0.008,cane_d,5)
	m.rod(Vector3(0.86,0.10,0.22),Vector3(0.62,0.34,0.10),0.011,cane,5)
	m.rod(Vector3(0.62,0.34,0.10),Vector3(0.40,0.50,-0.02),0.008,cane_d,5)
	m.tri(Vector3(-0.66,0.40,-0.02),Vector3(-0.58,0.46,0.04),Vector3(-0.70,0.44,0.06),leaf)
	m.tri(Vector3(0.58,0.36,0.08),Vector3(0.50,0.42,0.02),Vector3(0.62,0.40,0.00),leaf_d)
	m.cone(Vector3(-0.50,0.50,0.06),Vector3(-0.50,0.528,0.06),0.016,0.010,berry,6)
	m.cone(Vector3(0.42,0.48,-0.01),Vector3(0.42,0.506,-0.01),0.015,0.009,berry_r,6)
	m.box(Vector3(0.0,0.112,0.0),Vector3(0.08,0.01,0.06),"6A5A40")
	s=0.0
	i=0
	while i<6:
		s=float(i)*1.047
		m.box(Vector3(cos(s)*0.90,0.04,sin(s)*0.90),Vector3(0.10,0.04,0.08),grit_d)
		i+=1

static func plough(m:J)->void:
	var oak:String="6B4A2A"
	var oak_d:String="4A321C"
	var oak_l:String="8A6238"
	var iron:String="4A4038"
	var iron_d:String="2E2824"
	var rust:String="8A3E22"
	var rust_d:String="6A2C18"
	var rust_l:String="A85A32"
	var rust_p:String="5A2414"
	var steel:String="6A6560"
	var mud:String="4A3828"
	var mud_w:String="3A2C20"
	var grass:String="4A5C28"
	var grass_d:String="3A4A1E"
	var paint:String="3A4A38"
	var i:int=0
	var t:float=0.0
	var x:float=0.0
	var z:float=0.0
	m.box(Vector3(0.0,0.02,0.0),Vector3(1.70,0.04,2.70),mud)
	m.box(Vector3(-0.20,0.028,0.40),Vector3(0.50,0.02,0.40),mud_w)
	m.box(Vector3(0.24,0.026,-0.50),Vector3(0.40,0.018,0.36),mud_w)
	m.beam(Vector3(0.0,0.62,-1.28),Vector3(0.0,0.58,1.18),0.11,oak)
	m.beam(Vector3(0.0,0.66,-1.26),Vector3(0.0,0.62,1.16),0.04,oak_l)
	m.box(Vector3(0.0,0.60,-1.22),Vector3(0.14,0.10,0.16),oak_d)
	m.box(Vector3(0.0,0.56,1.12),Vector3(0.13,0.09,0.14),oak_d)
	m.box(Vector3(0.0,0.60,-0.40),Vector3(0.125,0.08,0.10),iron)
	m.box(Vector3(0.0,0.595,0.20),Vector3(0.125,0.08,0.10),iron_d)
	m.box(Vector3(0.0,0.59,-0.90),Vector3(0.12,0.07,0.08),rust)
	m.rod(Vector3(-0.07,0.60,-0.40),Vector3(0.07,0.60,-0.40),0.012,iron_d,6)
	m.rod(Vector3(-0.07,0.595,0.20),Vector3(0.07,0.595,0.20),0.012,iron_d,6)
	m.rod(Vector3(0.0,0.68,-1.30),Vector3(0.0,0.42,-1.42),0.028,iron,6)
	m.cone(Vector3(0.0,0.42,-1.42),Vector3(0.0,0.38,-1.48),0.034,0.018,iron_d,7)
	m.rod(Vector3(-0.06,0.50,-1.38),Vector3(0.06,0.50,-1.38),0.016,steel,6)
	m.rod(Vector3(0.0,0.50,-1.38),Vector3(0.0,0.50,-1.52),0.014,iron,6)
	m.cone(Vector3(-0.08,0.50,-1.52),Vector3(0.08,0.50,-1.52),0.022,0.022,iron_d,7)
	m.rod(Vector3(-0.08,0.50,-1.52),Vector3(-0.08,0.50,-1.58),0.010,rust,5)
	m.rod(Vector3(0.08,0.50,-1.52),Vector3(0.08,0.50,-1.58),0.010,rust,5)
	i=0
	while i<5:
		t=float(i)*0.08
		m.rod(Vector3(-0.05,0.48-t*0.3,-1.56-t),Vector3(0.05,0.48-t*0.3,-1.56-t),0.008,iron,5)
		i+=1
	m.rod(Vector3(0.0,0.58,-0.10),Vector3(0.0,0.18,-0.06),0.038,iron,7)
	m.box(Vector3(0.0,0.40,-0.08),Vector3(0.09,0.22,0.07),rust_d)
	m.tri(Vector3(0.0,0.52,-0.02),Vector3(0.0,0.16,-0.02),Vector3(0.0,0.34,0.10),steel)
	m.tri(Vector3(0.012,0.52,-0.02),Vector3(0.012,0.16,-0.02),Vector3(0.012,0.34,0.10),rust_l)
	m.tri(Vector3(-0.012,0.52,-0.02),Vector3(-0.012,0.16,-0.02),Vector3(-0.012,0.34,0.10),rust)
	m.beam(Vector3(0.0,0.20,-0.04),Vector3(0.0,0.14,0.55),0.07,iron)
	m.cone(Vector3(0.0,0.14,0.55),Vector3(0.0,0.13,0.78),0.055,0.018,steel,8)
	m.cone(Vector3(0.0,0.13,0.78),Vector3(0.0,0.128,0.88),0.018,0.004,rust_l,7)
	m.cone(Vector3(0.0,0.145,0.42),Vector3(0.0,0.15,0.28),0.048,0.072,iron,8)
	m.cone(Vector3(0.0,0.15,0.28),Vector3(0.0,0.152,0.18),0.072,0.060,rust,8)
	m.rod(Vector3(0.0,0.18,-0.06),Vector3(0.0,0.16,0.18),0.042,rust_d,7)
	m.box(Vector3(0.0,0.22,0.08),Vector3(0.08,0.06,0.10),rust_p)
	m.box(Vector3(0.03,0.15,0.50),Vector3(0.03,0.025,0.08),mud)
	m.box(Vector3(-0.025,0.145,0.62),Vector3(0.028,0.02,0.06),mud_w)
	m.rod(Vector3(0.0,0.58,0.55),Vector3(0.0,0.22,0.52),0.022,iron_d,6)
	m.box(Vector3(0.0,0.56,0.55),Vector3(0.10,0.06,0.08),oak_d)
	m.rod(Vector3(-0.18,0.22,0.92),Vector3(0.18,0.22,0.92),0.018,iron,6)
	m.cone(Vector3(-0.20,0.22,0.92),Vector3(-0.20,0.22,0.92),0.11,0.11,oak,8)
	m.rod(Vector3(-0.20,0.12,0.92),Vector3(-0.20,0.32,0.92),0.11,oak_d,8)
	m.rod(Vector3(0.20,0.12,0.92),Vector3(0.20,0.32,0.92),0.11,oak,8)
	m.rod(Vector3(-0.20,0.22,0.92),Vector3(-0.20,0.22,0.92),0.03,iron_d,6)
	m.box(Vector3(-0.20,0.22,0.92),Vector3(0.05,0.05,0.05),iron)
	m.box(Vector3(0.20,0.22,0.92),Vector3(0.05,0.05,0.05),iron_d)
	m.beam(Vector3(-0.20,0.22,0.92),Vector3(-0.04,0.56,0.70),0.05,oak)
	m.beam(Vector3(0.20,0.22,0.92),Vector3(0.04,0.56,0.70),0.05,oak_d)
	m.box(Vector3(0.0,0.56,0.70),Vector3(0.12,0.07,0.10),iron)
	m.rod(Vector3(0.0,0.62,0.70),Vector3(0.0,0.78,0.70),0.012,steel,5)
	m.box(Vector3(0.0,0.80,0.70),Vector3(0.06,0.03,0.04),rust)
	i=0
	while i<8:
		t=float(i)*0.785
		x=cos(t)*0.10
		z=sin(t)*0.10
		m.rod(Vector3(-0.20+x,0.22+z,0.92),Vector3(-0.20+x*0.4,0.22+z*0.4,0.92),0.008,oak_l,4)
		m.rod(Vector3(0.20+x,0.22+z,0.92),Vector3(0.20+x*0.4,0.22+z*0.4,0.92),0.008,oak_l,4)
		i+=1
	m.box(Vector3(0.06,0.64,-0.70),Vector3(0.05,0.03,0.12),paint)
	m.box(Vector3(-0.05,0.63,0.10),Vector3(0.04,0.025,0.10),paint)
	m.box(Vector3(0.04,0.50,-1.10),Vector3(0.03,0.04,0.08),rust_l)
	m.box(Vector3(-0.03,0.36,-0.06),Vector3(0.025,0.06,0.04),rust_p)
	m.box(Vector3(0.035,0.16,0.34),Vector3(0.02,0.03,0.05),rust_l)
	m.box(Vector3(-0.03,0.145,0.70),Vector3(0.018,0.02,0.04),rust)
	m.tri(Vector3(0.02,0.30,-0.01),Vector3(0.04,0.22,0.04),Vector3(0.03,0.18,0.00),rust_l)
	m.rod(Vector3(0.02,0.20,0.80),Vector3(0.08,0.26,0.86),0.006,grass,4)
	m.rod(Vector3(-0.02,0.18,0.74),Vector3(-0.07,0.24,0.80),0.005,grass_d,4)
	m.tri(Vector3(0.08,0.26,0.86),Vector3(0.12,0.28,0.84),Vector3(0.10,0.24,0.90),grass)
	m.box(Vector3(0.0,0.08,1.05),Vector3(0.16,0.04,0.12),mud)
	m.box(Vector3(-0.12,0.06,-0.20),Vector3(0.10,0.03,0.08),mud_w)
	m.rod(Vector3(0.0,0.60,-0.20),Vector3(0.0,0.60,-0.20),0.055,oak_d,6)
	m.box(Vector3(0.0,0.605,-1.00),Vector3(0.08,0.02,0.06),"5A4030")
	m.cone(Vector3(0.0,0.14,0.10),Vector3(0.0,0.10,0.10),0.03,0.02,mud,6)

static func scarecrow(m:J)->void:
	var post:String="6A4A2C"
	var post_d:String="4A321C"
	var post_l:String="8A6238"
	var straw:String="D4B45A"
	var straw_d:String="B89440"
	var straw_l:String="E8CC78"
	var sack:String="C4B48A"
	var sack_d:String="A89870"
	var stitch:String="3A2A1C"
	var hat:String="8A6A32"
	var hat_d:String="6A4E22"
	var hat_l:String="A88440"
	var band:String="3A4A28"
	var shirt:String="A82828"
	var shirt_d:String="7A1C1C"
	var check:String="E8D8C8"
	var check_d:String="C4A090"
	var btn:String="2A2418"
	var trous:String="3A4A5A"
	var trous_d:String="2A3848"
	var patch:String="6A5A38"
	var boot:String="2A2218"
	var boot_l:String="3A3228"
	var rope:String="8A7040"
	var crow:String="1A1A1C"
	var crow_b:String="2A2A32"
	var crow_i:String="1A2430"
	var beak:String="C4A040"
	var eye:String="E8C84A"
	var pupil:String="1A1408"
	var blush:String="C46A58"
	var i:int=0
	var j:int=0
	var x:float=0.0
	var y:float=0.0
	var z:float=0.0
	var a:float=0.0
	m.box(Vector3(0.0,0.02,0.0),Vector3(0.70,0.04,0.70),"5A4A32")
	m.rod(Vector3(0.0,0.0,0.0),Vector3(0.0,1.42,0.0),0.045,post,7)
	m.rod(Vector3(0.0,1.42,0.0),Vector3(0.02,1.58,0.0),0.038,post_d,6)
	m.box(Vector3(0.0,0.08,0.0),Vector3(0.12,0.06,0.12),post_d)
	m.rod(Vector3(-0.08,0.04,0.06),Vector3(-0.08,0.18,0.06),0.012,post_l,5)
	m.beam(Vector3(-0.62,1.22,0.02),Vector3(0.58,1.18,-0.02),0.055,post)
	m.beam(Vector3(-0.60,1.24,0.02),Vector3(0.56,1.20,-0.02),0.02,post_l)
	m.rod(Vector3(0.0,1.20,0.0),Vector3(0.0,1.20,0.0),0.05,rope,6)
	m.box(Vector3(0.0,1.18,0.0),Vector3(0.10,0.08,0.10),rope)
	i=0
	while i<10:
		a=float(i)*0.628
		m.rod(Vector3(cos(a)*0.04,1.08,sin(a)*0.04),Vector3(cos(a)*0.10,0.96,sin(a)*0.10),0.008,straw,4)
		m.rod(Vector3(cos(a)*0.03,0.72,sin(a)*0.03),Vector3(cos(a)*0.09,0.62,sin(a)*0.09),0.007,straw_d,4)
		i+=1
	m.box(Vector3(0.0,0.92,0.02),Vector3(0.34,0.38,0.22),shirt)
	m.box(Vector3(0.0,0.92,0.135),Vector3(0.32,0.36,0.02),shirt_d)
	i=0
	while i<4:
		j=0
		while j<5:
			x=-0.12+float(i)*0.08
			y=0.78+float(j)*0.07
			if (i+j)%2==0:
				m.box(Vector3(x,y,0.148),Vector3(0.07,0.06,0.012),check)
			else:
				m.box(Vector3(x,y,0.148),Vector3(0.07,0.06,0.012),shirt)
			j+=1
		i+=1
	i=0
	while i<4:
		j=0
		while j<5:
			x=-0.12+float(i)*0.08
			y=0.78+float(j)*0.07
			if (i+j)%2==0:
				m.box(Vector3(x,y,-0.108),Vector3(0.07,0.06,0.012),check_d)
			else:
				m.box(Vector3(x,y,-0.108),Vector3(0.07,0.06,0.012),shirt_d)
			j+=1
		i+=1
	m.box(Vector3(0.0,1.12,0.02),Vector3(0.36,0.06,0.24),shirt_d)
	m.box(Vector3(-0.08,0.96,0.155),Vector3(0.08,0.07,0.012),patch)
	m.rod(Vector3(-0.11,0.96,0.162),Vector3(-0.05,0.96,0.162),0.003,stitch,4)
	m.rod(Vector3(-0.08,0.93,0.162),Vector3(-0.08,0.99,0.162),0.003,stitch,4)
	m.cone(Vector3(-0.02,1.08,0.155),Vector3(-0.02,1.08,0.168),0.012,0.012,btn,6)
	m.cone(Vector3(-0.02,1.00,0.155),Vector3(-0.02,1.00,0.168),0.012,0.012,btn,6)
	m.cone(Vector3(-0.02,0.92,0.155),Vector3(-0.02,0.92,0.168),0.012,0.012,btn,6)
	m.cone(Vector3(-0.02,0.84,0.155),Vector3(-0.02,0.84,0.168),0.012,0.012,btn,6)
	m.box(Vector3(0.10,0.86,0.15),Vector3(0.08,0.08,0.02),shirt_d)
	m.box(Vector3(0.0,0.70,0.02),Vector3(0.30,0.08,0.20),rope)
	m.rod(Vector3(-0.16,0.70,0.12),Vector3(0.16,0.70,0.12),0.012,rope,5)
	m.box(Vector3(-0.08,0.52,0.03),Vector3(0.12,0.28,0.12),trous)
	m.box(Vector3(0.09,0.50,0.02),Vector3(0.12,0.32,0.12),trous_d)
	m.box(Vector3(-0.08,0.48,0.09),Vector3(0.08,0.08,0.012),patch)
	m.box(Vector3(0.10,0.42,0.085),Vector3(0.07,0.07,0.012),sack_d)
	m.rod(Vector3(-0.08,0.38,0.03),Vector3(-0.08,0.16,0.04),0.05,trous,6)
	m.rod(Vector3(0.09,0.36,0.02),Vector3(0.10,0.14,0.03),0.05,trous_d,6)
	m.box(Vector3(-0.08,0.10,0.06),Vector3(0.12,0.10,0.18),boot)
	m.box(Vector3(0.10,0.09,0.07),Vector3(0.12,0.10,0.20),boot_l)
	m.box(Vector3(-0.08,0.055,0.12),Vector3(0.13,0.03,0.10),boot)
	m.box(Vector3(0.10,0.05,0.14),Vector3(0.13,0.03,0.10),boot)
	m.rod(Vector3(-0.58,1.22,0.02),Vector3(-0.72,1.08,0.10),0.04,shirt,6)
	m.rod(Vector3(-0.72,1.08,0.10),Vector3(-0.78,0.92,0.16),0.035,shirt_d,6)
	m.box(Vector3(-0.78,0.88,0.18),Vector3(0.08,0.08,0.08),sack)
	m.rod(Vector3(-0.78,0.86,0.20),Vector3(-0.80,0.80,0.24),0.012,sack_d,5)
	m.rod(Vector3(-0.76,0.86,0.20),Vector3(-0.74,0.80,0.24),0.012,sack_d,5)
	i=0
	while i<6:
		a=float(i)*1.047
		m.rod(Vector3(-0.60+cos(a)*0.03,1.20,0.02+sin(a)*0.03),Vector3(-0.66+cos(a)*0.06,1.12,0.06+sin(a)*0.06),0.007,straw_l,4)
		i+=1
	m.rod(Vector3(0.54,1.18,-0.02),Vector3(0.78,1.22,0.06),0.04,shirt,6)
	m.rod(Vector3(0.78,1.22,0.06),Vector3(0.92,1.20,0.10),0.032,shirt_d,6)
	m.box(Vector3(0.94,1.18,0.12),Vector3(0.08,0.07,0.08),sack)
	i=0
	while i<6:
		a=float(i)*1.047
		m.rod(Vector3(0.56+cos(a)*0.03,1.18,sin(a)*0.03),Vector3(0.64+cos(a)*0.06,1.20,0.04+sin(a)*0.06),0.007,straw,4)
		i+=1
	m.box(Vector3(-0.20,1.00,0.04),Vector3(0.10,0.28,0.16),shirt)
	m.box(Vector3(0.20,1.00,0.02),Vector3(0.10,0.28,0.16),shirt_d)
	m.cone(Vector3(0.0,1.18,0.0),Vector3(0.0,1.28,0.0),0.07,0.06,sack_d,7)
	m.cone(Vector3(0.0,1.28,0.0),Vector3(0.0,1.52,0.02),0.13,0.12,sack,8)
	m.cone(Vector3(0.0,1.52,0.02),Vector3(0.0,1.58,0.02),0.12,0.08,sack_d,8)
	m.rod(Vector3(-0.10,1.40,0.02),Vector3(0.10,1.40,0.02),0.004,stitch,4)
	m.rod(Vector3(0.0,1.30,0.12),Vector3(0.0,1.54,0.10),0.004,stitch,4)
	m.rod(Vector3(-0.08,1.32,0.11),Vector3(-0.08,1.50,0.10),0.003,stitch,4)
	m.rod(Vector3(0.08,1.32,0.11),Vector3(0.08,1.50,0.10),0.003,stitch,4)
	m.cone(Vector3(-0.045,1.44,0.13),Vector3(-0.045,1.44,0.145),0.022,0.022,btn,6)
	m.cone(Vector3(0.048,1.445,0.13),Vector3(0.048,1.445,0.148),0.028,0.028,btn,6)
	m.cone(Vector3(-0.045,1.44,0.146),Vector3(-0.045,1.44,0.152),0.010,0.010,"E8E0C8",5)
	m.cone(Vector3(0.048,1.445,0.149),Vector3(0.048,1.445,0.156),0.012,0.012,"E8E0C8",5)
	m.tri(Vector3(-0.06,1.36,0.125),Vector3(0.07,1.355,0.125),Vector3(0.01,1.32,0.13),stitch)
	m.rod(Vector3(-0.05,1.355,0.128),Vector3(0.06,1.35,0.128),0.004,stitch,4)
	m.box(Vector3(-0.08,1.38,0.12),Vector3(0.04,0.025,0.012),blush)
	m.box(Vector3(0.085,1.38,0.12),Vector3(0.04,0.025,0.012),blush)
	m.cone(Vector3(0.0,1.40,0.13),Vector3(0.0,1.40,0.155),0.018,0.008,sack_d,5)
	i=0
	while i<8:
		a=float(i)*0.785
		m.rod(Vector3(cos(a)*0.08,1.56,0.02+sin(a)*0.08),Vector3(cos(a)*0.14,1.64,0.02+sin(a)*0.14),0.008,straw_l,4)
		i+=1
	m.cone(Vector3(0.0,1.58,0.02),Vector3(0.0,1.62,0.02),0.16,0.15,hat_d,8)
	m.cone(Vector3(0.0,1.62,0.02),Vector3(0.02,1.78,0.00),0.12,0.10,hat,8)
	m.cone(Vector3(0.02,1.78,0.00),Vector3(0.03,1.84,-0.01),0.10,0.04,hat_l,7)
	m.rod(Vector3(-0.12,1.64,0.02),Vector3(0.14,1.64,0.02),0.018,band,6)
	m.box(Vector3(0.08,1.70,0.08),Vector3(0.04,0.03,0.02),hat_d)
	m.tri(Vector3(-0.16,1.60,0.02),Vector3(-0.22,1.58,0.06),Vector3(-0.18,1.62,-0.02),hat)
	m.tri(Vector3(0.16,1.60,0.02),Vector3(0.24,1.57,0.04),Vector3(0.18,1.63,-0.02),hat_l)
	m.rod(Vector3(0.10,1.80,0.02),Vector3(0.18,1.90,0.06),0.006,straw,4)
	m.tri(Vector3(0.18,1.90,0.06),Vector3(0.22,1.88,0.10),Vector3(0.16,1.92,0.08),band)
	m.cone(Vector3(0.90,1.26,0.12),Vector3(0.98,1.34,0.14),0.055,0.04,crow,7)
	m.cone(Vector3(0.98,1.34,0.14),Vector3(1.06,1.36,0.16),0.04,0.028,crow_b,7)
	m.cone(Vector3(1.06,1.36,0.16),Vector3(1.14,1.34,0.18),0.022,0.006,beak,6)
	m.cone(Vector3(1.02,1.38,0.18),Vector3(1.02,1.38,0.195),0.012,0.012,eye,6)
	m.cone(Vector3(1.02,1.38,0.196),Vector3(1.02,1.38,0.202),0.006,0.006,pupil,5)
	m.cone(Vector3(0.88,1.24,0.10),Vector3(0.78,1.18,0.06),0.03,0.008,crow_i,6)
	m.tri(Vector3(0.92,1.28,0.08),Vector3(0.86,1.22,0.02),Vector3(0.98,1.26,0.04),crow_b)
	m.tri(Vector3(0.94,1.30,0.18),Vector3(1.00,1.24,0.24),Vector3(0.88,1.26,0.22),crow)
	m.rod(Vector3(0.90,1.22,0.12),Vector3(0.88,1.18,0.10),0.008,crow,4)
	m.rod(Vector3(0.94,1.22,0.14),Vector3(0.96,1.18,0.16),0.008,crow,4)
	m.rod(Vector3(0.88,1.18,0.10),Vector3(0.86,1.175,0.08),0.005,beak,4)
	m.rod(Vector3(0.96,1.18,0.16),Vector3(0.98,1.175,0.18),0.005,beak,4)
	m.box(Vector3(1.00,1.32,0.20),Vector3(0.02,0.015,0.01),crow_i)
	m.rod(Vector3(1.08,1.35,0.17),Vector3(1.12,1.33,0.19),0.004,beak,4)
	m.tri(Vector3(0.0,1.14,0.14),Vector3(-0.04,1.10,0.15),Vector3(0.04,1.10,0.15),shirt_d)
	m.box(Vector3(0.0,0.04,0.22),Vector3(0.18,0.02,0.08),"4A5C28")
	i=0
	while i<5:
		m.rod(Vector3(-0.10+float(i)*0.04,1.22,0.12),Vector3(-0.10+float(i)*0.04,1.16,0.13),0.003,stitch,4)
		i+=1

static func _churn(m:J,origin:Vector3,yaw:float,lean:float,h:float,r:float,body:String,shade:String,lite:String,dark:String,lidded:bool,open_lid:bool)->void:
	var c:float=cos(yaw)
	var s:float=sin(yaw)
	var cl:float=cos(lean)
	var sl:float=sin(lean)
	var p0:Vector3=Vector3.ZERO
	var p1:Vector3=Vector3.ZERO
	var hx:float=0.0
	var hz:float=0.0
	p0=_xf(origin,c,s,cl,sl,Vector3(0.0,0.02,0.0))
	p1=_xf(origin,c,s,cl,sl,Vector3(0.0,h*0.62,0.0))
	m.cone(p0,p1,r,r*0.96,body,8)
	p0=_xf(origin,c,s,cl,sl,Vector3(0.0,h*0.62,0.0))
	p1=_xf(origin,c,s,cl,sl,Vector3(0.0,h*0.78,0.0))
	m.cone(p0,p1,r*0.96,r*0.62,lite,8)
	p0=_xf(origin,c,s,cl,sl,Vector3(0.0,h*0.78,0.0))
	p1=_xf(origin,c,s,cl,sl,Vector3(0.0,h*0.92,0.0))
	m.cone(p0,p1,r*0.62,r*0.58,shade,8)
	p0=_xf(origin,c,s,cl,sl,Vector3(0.0,0.0,0.0))
	p1=_xf(origin,c,s,cl,sl,Vector3(0.0,0.04,0.0))
	m.cone(p0,p1,r*1.06,r*1.04,dark,8)
	p0=_xf(origin,c,s,cl,sl,Vector3(0.0,h*0.90,0.0))
	p1=_xf(origin,c,s,cl,sl,Vector3(0.0,h*0.96,0.0))
	m.cone(p0,p1,r*0.64,r*0.66,lite,8)
	hx=r*1.02
	p0=_xf(origin,c,s,cl,sl,Vector3(-hx,h*0.70,0.0))
	p1=_xf(origin,c,s,cl,sl,Vector3(-hx-0.04,h*0.58,0.0))
	m.rod(p0,p1,0.012,dark,5)
	p0=_xf(origin,c,s,cl,sl,Vector3(-hx-0.04,h*0.58,0.0))
	p1=_xf(origin,c,s,cl,sl,Vector3(-hx,h*0.46,0.0))
	m.rod(p0,p1,0.012,dark,5)
	p0=_xf(origin,c,s,cl,sl,Vector3(hx,h*0.70,0.0))
	p1=_xf(origin,c,s,cl,sl,Vector3(hx+0.04,h*0.58,0.0))
	m.rod(p0,p1,0.012,dark,5)
	p0=_xf(origin,c,s,cl,sl,Vector3(hx+0.04,h*0.58,0.0))
	p1=_xf(origin,c,s,cl,sl,Vector3(hx,h*0.46,0.0))
	m.rod(p0,p1,0.012,dark,5)
	p0=_xf(origin,c,s,cl,sl,Vector3(0.0,h*0.40,r*0.92))
	m.box(p0,Vector3(0.04,0.06,0.012),shade)
	p0=_xf(origin,c,s,cl,sl,Vector3(r*0.55,h*0.28,r*0.55))
	m.box(p0,Vector3(0.03,0.04,0.02),dark)
	p0=_xf(origin,c,s,cl,sl,Vector3(-r*0.40,h*0.50,-r*0.70))
	m.box(p0,Vector3(0.025,0.05,0.018),"8A4A28")
	if lidded:
		p0=_xf(origin,c,s,cl,sl,Vector3(0.0,h*0.96,0.0))
		p1=_xf(origin,c,s,cl,sl,Vector3(0.0,h*1.02,0.0))
		m.cone(p0,p1,r*0.60,r*0.56,lite,8)
		p0=_xf(origin,c,s,cl,sl,Vector3(0.0,h*1.02,0.0))
		p1=_xf(origin,c,s,cl,sl,Vector3(0.0,h*1.08,0.0))
		m.cone(p0,p1,0.03,0.022,dark,6)
	elif open_lid:
		p0=_xf(origin,c,s,cl,sl,Vector3(0.0,h*0.94,0.0))
		p1=_xf(origin,c,s,cl,sl,Vector3(0.0,h*0.90,0.0))
		m.cone(p0,p1,r*0.50,r*0.48,"5A5E5A",8)
		p0=_xf(origin,c,s,cl,sl,Vector3(r*0.70,h*0.98,0.04))
		p1=_xf(origin,c,s,cl,sl,Vector3(r*1.10,h*1.08,0.10))
		m.cone(p0,p1,r*0.52,r*0.48,lite,8)
		p0=_xf(origin,c,s,cl,sl,Vector3(r*1.10,h*1.08,0.10))
		p1=_xf(origin,c,s,cl,sl,Vector3(r*1.18,h*1.12,0.12))
		m.cone(p0,p1,0.028,0.02,dark,6)
	else:
		p0=_xf(origin,c,s,cl,sl,Vector3(0.0,h*0.94,0.0))
		p1=_xf(origin,c,s,cl,sl,Vector3(0.0,h*0.88,0.0))
		m.cone(p0,p1,r*0.50,r*0.46,"4A4E4A",8)
	hz=0.0
	p0=_xf(origin,c,s,cl,sl,Vector3(0.02,h*0.18,r*0.98))
	m.tri(p0,p0+Vector3(0.03,0.04,0.01),p0+Vector3(-0.02,0.03,0.012),shade)
	hz=hz+0.0

static func _churn_fallen(m:J,origin:Vector3,yaw:float,body:String,shade:String,lite:String,dark:String)->void:
	var c:float=cos(yaw)
	var s:float=sin(yaw)
	var along:Vector3=Vector3(c,0.0,s)
	var side:Vector3=Vector3(-s,0.0,c)
	var a:Vector3=origin-along*0.28
	var b:Vector3=origin+along*0.22
	var n:Vector3=origin+along*0.34
	var rim:Vector3=origin+along*0.40
	m.cone(a,b,0.15,0.145,body,8)
	m.cone(b,n,0.145,0.09,lite,8)
	m.cone(n,rim,0.09,0.088,shade,8)
	m.cone(a-along*0.02,a+along*0.02,0.16,0.158,dark,8)
	m.cone(rim,rim+along*0.03,0.07,0.06,"4A4E4A",8)
	m.rod(origin+side*0.16+Vector3(0.0,0.02,0.0),origin+side*0.20+along*0.06,0.012,dark,5)
	m.rod(origin+side*0.20+along*0.06,origin+side*0.16+along*0.12,0.012,dark,5)
	m.rod(origin-side*0.16+Vector3(0.0,0.02,0.0),origin-side*0.20+along*0.06,0.012,dark,5)
	m.rod(origin-side*0.20+along*0.06,origin-side*0.16+along*0.12,0.012,dark,5)
	m.box(origin+Vector3(0.0,-0.02,0.0)+side*0.02,Vector3(0.08,0.03,0.05),shade)
	m.cone(rim+along*0.10+side*0.12+Vector3(0.0,-0.04,0.0),rim+along*0.14+side*0.12+Vector3(0.0,-0.02,0.0),0.09,0.08,lite,8)
	m.cone(rim+along*0.14+side*0.12+Vector3(0.0,-0.02,0.0),rim+along*0.16+side*0.12,0.03,0.02,dark,6)
	m.box(origin+along*0.05+Vector3(0.0,0.12,0.0),Vector3(0.04,0.02,0.03),"8A4A28")

static func _xf(origin:Vector3,c:float,s:float,cl:float,sl:float,local:Vector3)->Vector3:
	var y1:float=local.y*cl-local.x*sl
	var x1:float=local.y*sl+local.x*cl
	var x2:float=x1*c-local.z*s
	var z2:float=x1*s+local.z*c
	return origin+Vector3(x2,y1,z2)
