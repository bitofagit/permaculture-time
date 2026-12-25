extends RefCounted

const J:=preload("res://render_3d/joinery.gd")

static func cottage(m:J)->void:
	var grit_a:String="8A8174"
	var grit_b:String="9A9184"
	var grit_c:String="7A7268"
	var grit_d:String="6E665C"
	var grit_e:String="A3988A"
	var mortar:String="6A6258"
	var plinth:String="5C564C"
	var found_a:String="4E4A42"
	var found_b:String="5A564C"
	var slate_a:String="3E4852"
	var slate_b:String="4A5560"
	var slate_c:String="353E48"
	var slate_d:String="55606A"
	var ridge_c:String="2E363E"
	var teal:String="1F6B66"
	var teal_d:String="185550"
	var teal_l:String="2A7A74"
	var gold:String="C9A227"
	var gold_d:String="A7841C"
	var glass:String="C4A35A"
	var glass_d:String="8A7040"
	var iron:String="3A3C3E"
	var iron_d:String="2A2C2E"
	var iron_l:String="4E5256"
	var wood:String="6B4A2A"
	var wood_d:String="54381E"
	var wood_l:String="7A5A38"
	var chim:String="8B7358"
	var chim_d:String="6E5A44"
	var pot:String="A07050"
	var earth:String="5C4A32"
	var earth_d:String="4A3C28"
	var earth_l:String="6B5A40"
	var cob_a:String="6A6560"
	var cob_b:String="7A756C"
	var cob_c:String="5C5852"
	var cob_d:String="8A847A"
	var leaf:String="3F6A32"
	var leaf_d:String="2F5226"
	var holly_a:String="A33A62"
	var holly_b:String="C45C7A"
	var holly_c:String="E8A0B8"
	var holly_d:String="7A2E52"
	var bloom_a:String="C43A3A"
	var bloom_b:String="E8C040"
	var bloom_c:String="D46A8A"
	var cream:String="D8CDB8"
	var x:float=0.0
	var y:float=0.0
	var z:float=0.0
	var t:float=0.0
	var sx:float=0.0
	var sy:float=0.0
	var sz:float=0.0
	var col:String=grit_a
	var hx:float=0.0
	var fy:float=0.0
	var wx:float=0.0
	var wy:float=0.0
	var wz:float=0.0
	m.box(Vector3(0.0,-1.0,0.0),Vector3(7.42,2.0,5.42),found_a)
	m.box(Vector3(0.0,-1.92,-0.08),Vector3(7.56,0.18,5.58),found_b)
	m.box(Vector3(0.0,-0.55,2.78),Vector3(7.5,0.9,0.22),found_b)
	m.box(Vector3(0.0,-1.35,-2.78),Vector3(7.5,1.3,0.22),found_a)
	m.box(Vector3(-3.78,-1.15,0.0),Vector3(0.22,1.7,5.5),found_b)
	m.box(Vector3(3.78,-1.15,0.0),Vector3(0.22,1.7,5.5),found_a)
	for i:int in range(6):
		y=-1.85+float(i)*0.28
		col=found_a if i%2==0 else found_b
		m.box(Vector3(0.0,y,-2.82),Vector3(7.36,0.12,0.1),col)
		m.box(Vector3(-3.82,y,0.0),Vector3(0.1,0.12,5.28),col)
		m.box(Vector3(3.82,y,0.0),Vector3(0.1,0.12,5.28),col)
	m.box(Vector3(-2.4,-1.55,-3.15),Vector3(2.2,0.7,0.55),earth)
	m.box(Vector3(1.8,-1.7,-3.35),Vector3(2.6,0.5,0.7),earth_d)
	m.box(Vector3(0.2,-1.85,-3.55),Vector3(6.8,0.28,0.9),earth_l)
	m.tri(Vector3(-3.7,-0.05,-2.7),Vector3(-3.7,-2.0,-3.6),Vector3(3.7,-2.0,-3.6),earth_d)
	m.tri(Vector3(-3.7,-0.05,-2.7),Vector3(3.7,-2.0,-3.6),Vector3(3.7,-0.05,-2.7),earth)
	m.tri(Vector3(-3.85,-0.05,-2.6),Vector3(-4.4,-2.0,-2.6),Vector3(-4.4,-2.0,2.4),earth_l)
	m.tri(Vector3(-3.85,-0.05,-2.6),Vector3(-4.4,-2.0,2.4),Vector3(-3.85,-0.05,2.4),earth)
	m.tri(Vector3(3.85,-0.05,-2.6),Vector3(4.4,-2.0,2.4),Vector3(4.4,-2.0,-2.6),earth_d)
	m.tri(Vector3(3.85,-0.05,-2.6),Vector3(3.85,-0.05,2.4),Vector3(4.4,-2.0,2.4),earth_l)
	m.box(Vector3(0.0,0.11,0.0),Vector3(7.18,0.22,5.18),plinth)
	m.box(Vector3(0.0,0.24,2.56),Vector3(7.22,0.08,0.12),grit_d)
	m.box(Vector3(0.0,0.24,-2.56),Vector3(7.22,0.08,0.12),grit_d)
	m.box(Vector3(-3.56,0.24,0.0),Vector3(0.12,0.08,5.22),grit_d)
	m.box(Vector3(3.56,0.24,0.0),Vector3(0.12,0.08,5.22),grit_d)
	m.box(Vector3(0.0,1.48,2.325),Vector3(7.0,2.48,0.35),grit_a)
	m.box(Vector3(0.0,1.48,-2.325),Vector3(7.0,2.48,0.35),grit_b)
	m.box(Vector3(-3.325,1.48,0.0),Vector3(0.35,2.48,4.3),grit_c)
	m.box(Vector3(3.325,1.48,0.0),Vector3(0.35,2.48,4.3),grit_c)
	for i:int in range(8):
		y=0.42+float(i)*0.28
		col=mortar if i%2==0 else grit_d
		m.box(Vector3(0.0,y,2.512),Vector3(6.7,0.018,0.02),col)
		m.box(Vector3(0.0,y,-2.512),Vector3(6.7,0.018,0.02),col)
		m.box(Vector3(-3.512,y,0.0),Vector3(0.02,0.018,4.2),col)
		m.box(Vector3(3.512,y,0.0),Vector3(0.02,0.018,4.2),col)
	for i:int in range(7):
		for j:int in range(4):
			x=-2.85+float(j)*1.9
			y=0.58+float(i)*0.3
			if absf(x)<0.55 and y<2.15:
				continue
			if absf(x-1.85)<0.55 and y>1.15 and y<2.15:
				continue
			if absf(x+1.85)<0.55 and y>1.15 and y<2.15:
				continue
			col=grit_b if (i+j)%3==0 else (grit_e if (i+j)%3==1 else grit_a)
			sx=0.72+float((i+j)%3)*0.04
			m.box(Vector3(x,y,2.528),Vector3(sx,0.2,0.04),col)
	for i:int in range(6):
		for j:int in range(3):
			x=-2.4+float(j)*2.4
			y=0.62+float(i)*0.32
			col=grit_c if (i+j)%2==0 else grit_b
			m.box(Vector3(x,y,-2.528),Vector3(0.9,0.18,0.04),col)
	for i:int in range(7):
		y=0.5+float(i)*0.3
		col=grit_e if i%2==0 else grit_d
		m.box(Vector3(-3.42,y,2.42),Vector3(0.28,0.26,0.28),col)
		m.box(Vector3(3.42,y,2.42),Vector3(0.28,0.26,0.28),grit_b if i%2==0 else grit_e)
		m.box(Vector3(-3.42,y,-2.42),Vector3(0.28,0.26,0.28),grit_a if i%2==0 else grit_d)
		m.box(Vector3(3.42,y,-2.42),Vector3(0.28,0.26,0.28),grit_c if i%2==0 else grit_e)
	m.tri(Vector3(-3.49,2.72,-2.48),Vector3(-3.49,2.72,2.48),Vector3(-3.49,4.28,0.0),grit_b)
	m.tri(Vector3(3.49,2.72,2.48),Vector3(3.49,2.72,-2.48),Vector3(3.49,4.28,0.0),grit_a)
	m.tri(Vector3(-3.47,2.74,-2.4),Vector3(-3.47,2.74,2.4),Vector3(-3.47,4.22,0.0),grit_e)
	m.tri(Vector3(3.47,2.74,2.4),Vector3(3.47,2.74,-2.4),Vector3(3.47,4.22,0.0),grit_c)
	for i:int in range(5):
		y=2.9+float(i)*0.24
		sz=2.2-float(i)*0.38
		m.box(Vector3(-3.505,y,0.0),Vector3(0.04,0.16,sz),grit_d if i%2==0 else grit_b)
		m.box(Vector3(3.505,y,0.0),Vector3(0.04,0.16,sz),grit_a if i%2==0 else grit_c)
	m.tri(Vector3(-3.72,2.62,2.74),Vector3(3.72,2.62,2.74),Vector3(3.72,4.34,0.02),slate_a)
	m.tri(Vector3(-3.72,2.62,2.74),Vector3(3.72,4.34,0.02),Vector3(-3.72,4.34,0.02),slate_b)
	m.tri(Vector3(3.72,2.62,-2.74),Vector3(-3.72,2.62,-2.74),Vector3(-3.72,4.34,-0.02),slate_c)
	m.tri(Vector3(3.72,2.62,-2.74),Vector3(-3.72,4.34,-0.02),Vector3(3.72,4.34,-0.02),slate_a)
	m.tri(Vector3(-3.74,2.58,2.78),Vector3(-3.74,2.58,-2.78),Vector3(-3.74,4.3,0.0),slate_d)
	m.tri(Vector3(3.74,2.58,-2.78),Vector3(3.74,2.58,2.78),Vector3(3.74,4.3,0.0),slate_b)
	m.beam(Vector3(-3.78,4.36,0.0),Vector3(3.78,4.36,0.0),0.1,ridge_c)
	m.beam(Vector3(-3.76,2.6,2.76),Vector3(3.76,2.6,2.76),0.08,slate_c)
	m.beam(Vector3(-3.76,2.6,-2.76),Vector3(3.76,2.6,-2.76),0.08,slate_c)
	m.beam(Vector3(-3.74,2.62,2.74),Vector3(-3.74,4.32,0.0),0.07,wood_d)
	m.beam(Vector3(-3.74,2.62,-2.74),Vector3(-3.74,4.32,0.0),0.07,wood_d)
	m.beam(Vector3(3.74,2.62,2.74),Vector3(3.74,4.32,0.0),0.07,wood_d)
	m.beam(Vector3(3.74,2.62,-2.74),Vector3(3.74,4.32,0.0),0.07,wood_d)
	for i:int in range(9):
		t=float(i)/9.0
		y=2.68+t*1.62
		z=2.68-t*2.62
		col=slate_b if i%2==0 else slate_d
		m.beam(Vector3(-3.68,y,z),Vector3(3.68,y,z),0.045,col)
		z=-2.68+t*2.62
		col=slate_a if i%2==0 else slate_c
		m.beam(Vector3(-3.68,y,z),Vector3(3.68,y,z),0.045,col)
	for i:int in range(8):
		x=-3.15+float(i)*0.9
		for j:int in range(4):
			t=0.12+float(j)*0.22
			y=2.7+t*1.58
			z=2.66-t*2.58
			col=slate_d if (i+j)%2==0 else slate_b
			m.box(Vector3(x,y,z),Vector3(0.38,0.03,0.16),col)
			z=-2.66+t*2.58
			col=slate_a if (i+j)%2==0 else slate_c
			m.box(Vector3(x,y,z),Vector3(0.38,0.03,0.16),col)
	m.box(Vector3(-3.18,3.55,0.0),Vector3(0.72,2.55,0.58),chim)
	m.box(Vector3(3.18,3.55,0.0),Vector3(0.72,2.55,0.58),chim_d)
	m.box(Vector3(-3.18,4.88,0.0),Vector3(0.84,0.12,0.7),grit_d)
	m.box(Vector3(3.18,4.88,0.0),Vector3(0.84,0.12,0.7),grit_c)
	m.box(Vector3(-3.18,4.98,0.0),Vector3(0.76,0.08,0.62),slate_c)
	m.box(Vector3(3.18,4.98,0.0),Vector3(0.76,0.08,0.62),slate_c)
	m.cone(Vector3(-3.32,5.02,-0.12),Vector3(-3.32,5.38,-0.12),0.09,0.07,pot,8)
	m.cone(Vector3(-3.04,5.02,0.12),Vector3(-3.04,5.36,0.12),0.09,0.07,pot,8)
	m.cone(Vector3(3.32,5.02,-0.12),Vector3(3.32,5.38,-0.12),0.09,0.07,pot,8)
	m.cone(Vector3(3.04,5.02,0.12),Vector3(3.04,5.36,0.12),0.09,0.07,pot,8)
	m.rod(Vector3(-3.32,5.36,-0.12),Vector3(-3.32,5.42,-0.12),0.075,iron_d,8)
	m.rod(Vector3(-3.04,5.34,0.12),Vector3(-3.04,5.4,0.12),0.075,iron_d,8)
	m.rod(Vector3(3.32,5.36,-0.12),Vector3(3.32,5.42,-0.12),0.075,iron_d,8)
	m.rod(Vector3(3.04,5.34,0.12),Vector3(3.04,5.4,0.12),0.075,iron_d,8)
	for i:int in range(6):
		y=2.85+float(i)*0.32
		m.box(Vector3(-3.18,y,0.3),Vector3(0.74,0.04,0.04),chim_d)
		m.box(Vector3(3.18,y,-0.3),Vector3(0.74,0.04,0.04),chim)
	m.box(Vector3(0.0,1.18,2.54),Vector3(1.08,2.12,0.1),grit_d)
	m.box(Vector3(0.0,1.16,2.58),Vector3(0.92,2.0,0.08),teal)
	m.box(Vector3(0.0,1.16,2.63),Vector3(0.78,1.86,0.03),teal_d)
	m.box(Vector3(-0.18,1.52,2.655),Vector3(0.32,0.7,0.02),teal_l)
	m.box(Vector3(0.18,1.52,2.655),Vector3(0.32,0.7,0.02),teal_l)
	m.box(Vector3(-0.18,0.72,2.655),Vector3(0.32,0.62,0.02),teal)
	m.box(Vector3(0.18,0.72,2.655),Vector3(0.32,0.62,0.02),teal)
	m.box(Vector3(0.0,2.22,2.56),Vector3(1.18,0.16,0.14),grit_e)
	m.box(Vector3(0.0,2.34,2.55),Vector3(1.28,0.1,0.16),grit_b)
	m.rod(Vector3(0.28,1.18,2.68),Vector3(0.28,1.18,2.74),0.025,iron,8)
	m.box(Vector3(0.28,1.18,2.72),Vector3(0.06,0.06,0.04),iron_l)
	m.rod(Vector3(0.0,1.72,2.67),Vector3(0.0,1.72,2.73),0.018,iron,6)
	m.box(Vector3(0.0,1.66,2.72),Vector3(0.08,0.1,0.03),iron_d)
	m.box(Vector3(0.0,0.14,2.72),Vector3(1.2,0.12,0.42),grit_c)
	m.box(Vector3(0.0,0.06,2.92),Vector3(1.32,0.1,0.28),grit_d)
	m.box(Vector3(-0.52,0.22,2.58),Vector3(0.06,0.28,0.06),iron)
	m.box(Vector3(-0.52,0.08,2.7),Vector3(0.18,0.04,0.22),iron_d)
	wx=-1.85
	wy=1.62
	wz=2.54
	m.box(Vector3(wx,wy,wz),Vector3(1.12,1.18,0.08),gold_d)
	m.box(Vector3(wx,wy,wz+0.03),Vector3(0.96,1.02,0.04),gold)
	m.box(Vector3(wx,wy,wz+0.05),Vector3(0.84,0.9,0.03),glass_d)
	m.box(Vector3(wx,wy,wz+0.065),Vector3(0.78,0.84,0.02),glass)
	m.box(Vector3(wx,wy,wz+0.08),Vector3(0.04,0.86,0.03),gold)
	m.box(Vector3(wx,wy+0.02,wz+0.08),Vector3(0.8,0.035,0.03),gold)
	m.box(Vector3(wx,wy-0.28,wz+0.08),Vector3(0.8,0.03,0.03),gold_d)
	m.box(Vector3(wx,wy+0.3,wz+0.08),Vector3(0.8,0.03,0.03),gold_d)
	m.box(Vector3(wx,0.98,2.58),Vector3(1.22,0.1,0.16),grit_e)
	m.box(Vector3(wx,2.26,2.56),Vector3(1.22,0.12,0.14),grit_b)
	wx=1.85
	m.box(Vector3(wx,wy,wz),Vector3(1.12,1.18,0.08),gold_d)
	m.box(Vector3(wx,wy,wz+0.03),Vector3(0.96,1.02,0.04),gold)
	m.box(Vector3(wx,wy,wz+0.05),Vector3(0.84,0.9,0.03),glass_d)
	m.box(Vector3(wx,wy,wz+0.065),Vector3(0.78,0.84,0.02),glass)
	m.box(Vector3(wx,wy,wz+0.08),Vector3(0.04,0.86,0.03),gold)
	m.box(Vector3(wx,wy+0.02,wz+0.08),Vector3(0.8,0.035,0.03),gold)
	m.box(Vector3(wx,wy-0.28,wz+0.08),Vector3(0.8,0.03,0.03),gold_d)
	m.box(Vector3(wx,wy+0.3,wz+0.08),Vector3(0.8,0.03,0.03),gold_d)
	m.box(Vector3(wx,0.98,2.58),Vector3(1.22,0.1,0.16),grit_e)
	m.box(Vector3(wx,2.26,2.56),Vector3(1.22,0.12,0.14),grit_b)
	wx=0.0
	wy=2.95
	m.box(Vector3(wx,wy,2.18),Vector3(0.72,0.7,0.08),gold_d)
	m.box(Vector3(wx,wy,2.22),Vector3(0.58,0.56,0.04),gold)
	m.box(Vector3(wx,wy,2.25),Vector3(0.48,0.46,0.03),glass)
	m.box(Vector3(wx,wy,2.275),Vector3(0.03,0.46,0.025),gold)
	m.box(Vector3(wx,wy,2.275),Vector3(0.48,0.03,0.025),gold)
	m.box(Vector3(-3.54,1.58,0.85),Vector3(0.08,0.95,0.85),gold_d)
	m.box(Vector3(-3.58,1.58,0.85),Vector3(0.04,0.82,0.72),gold)
	m.box(Vector3(-3.61,1.58,0.85),Vector3(0.03,0.7,0.62),glass)
	m.box(Vector3(-3.635,1.58,0.85),Vector3(0.025,0.7,0.03),gold)
	m.box(Vector3(-3.635,1.58,0.85),Vector3(0.025,0.03,0.62),gold)
	m.box(Vector3(-3.56,1.06,0.85),Vector3(0.14,0.08,0.95),grit_e)
	m.box(Vector3(3.54,1.58,-0.7),Vector3(0.08,0.95,0.85),gold_d)
	m.box(Vector3(3.58,1.58,-0.7),Vector3(0.04,0.82,0.72),gold)
	m.box(Vector3(3.61,1.58,-0.7),Vector3(0.03,0.7,0.62),glass)
	m.box(Vector3(3.635,1.58,-0.7),Vector3(0.025,0.7,0.03),gold)
	m.box(Vector3(3.635,1.58,-0.7),Vector3(0.025,0.03,0.62),gold)
	m.box(Vector3(3.56,1.06,-0.7),Vector3(0.14,0.08,0.95),grit_e)
	m.box(Vector3(-1.7,1.55,-2.54),Vector3(0.95,1.0,0.08),gold_d)
	m.box(Vector3(-1.7,1.55,-2.58),Vector3(0.8,0.86,0.04),gold)
	m.box(Vector3(-1.7,1.55,-2.61),Vector3(0.68,0.74,0.03),glass_d)
	m.box(Vector3(-1.7,1.55,-2.635),Vector3(0.03,0.7,0.025),gold)
	m.box(Vector3(-1.7,1.55,-2.635),Vector3(0.66,0.03,0.025),gold)
	m.box(Vector3(-1.7,1.0,-2.56),Vector3(1.05,0.08,0.14),grit_c)
	m.box(Vector3(1.7,1.55,-2.54),Vector3(0.95,1.0,0.08),gold_d)
	m.box(Vector3(1.7,1.55,-2.58),Vector3(0.8,0.86,0.04),gold)
	m.box(Vector3(1.7,1.55,-2.61),Vector3(0.68,0.74,0.03),glass_d)
	m.box(Vector3(1.7,1.55,-2.635),Vector3(0.03,0.7,0.025),gold)
	m.box(Vector3(1.7,1.55,-2.635),Vector3(0.66,0.03,0.025),gold)
	m.box(Vector3(1.7,1.0,-2.56),Vector3(1.05,0.08,0.14),grit_c)
	m.rod(Vector3(-3.42,2.58,2.62),Vector3(3.42,2.58,2.62),0.035,iron,8)
	m.rod(Vector3(-3.42,2.58,-2.62),Vector3(3.42,2.58,-2.62),0.035,iron,8)
	m.box(Vector3(3.28,2.42,2.58),Vector3(0.16,0.18,0.16),iron_l)
	m.cone(Vector3(3.28,2.5,2.58),Vector3(3.28,2.28,2.58),0.07,0.04,iron,8)
	m.rod(Vector3(3.28,2.28,2.58),Vector3(3.28,0.28,2.58),0.032,iron,8)
	m.rod(Vector3(3.28,0.28,2.58),Vector3(3.28,0.16,2.72),0.03,iron_d,8)
	m.box(Vector3(3.28,1.4,2.54),Vector3(0.08,0.06,0.08),iron_l)
	m.box(Vector3(3.28,0.7,2.54),Vector3(0.08,0.06,0.08),iron_l)
	m.box(Vector3(-1.85,0.92,2.68),Vector3(1.08,0.16,0.22),wood)
	m.box(Vector3(-1.85,0.84,2.68),Vector3(1.12,0.04,0.24),wood_d)
	m.box(Vector3(-1.85,1.0,2.78),Vector3(1.08,0.04,0.04),wood_l)
	m.box(Vector3(-2.36,0.92,2.68),Vector3(0.05,0.18,0.22),wood_d)
	m.box(Vector3(-1.34,0.92,2.68),Vector3(0.05,0.18,0.22),wood_d)
	for i:int in range(5):
		x=-2.22+float(i)*0.18
		col=leaf if i%2==0 else leaf_d
		m.rod(Vector3(x,1.0,2.68),Vector3(x+0.02,1.16,2.72),0.012,col,5)
		col=bloom_a if i%3==0 else (bloom_b if i%3==1 else bloom_c)
		m.cone(Vector3(x,1.14,2.7),Vector3(x,1.26,2.74),0.045,0.012,col,6)
		m.tri(Vector3(x-0.04,1.08,2.7),Vector3(x+0.04,1.08,2.7),Vector3(x,1.12,2.78),leaf)
	for i:int in range(5):
		hx=-3.05+float(i)*0.22
		if hx>-2.35 and hx<-1.3:
			hx=hx-0.15
		m.rod(Vector3(hx,0.18,2.62),Vector3(hx+0.03,2.15,2.56),0.022,leaf_d,6)
		for j:int in range(4):
			fy=0.55+float(j)*0.28
			m.tri(Vector3(hx,fy,2.6),Vector3(hx+0.12,fy+0.04,2.68),Vector3(hx-0.02,fy+0.1,2.58),leaf)
			m.tri(Vector3(hx,fy+0.08,2.59),Vector3(hx-0.11,fy+0.12,2.66),Vector3(hx+0.02,fy+0.16,2.57),leaf_d)
		for k:int in range(7):
			fy=0.72+float(k)*0.2
			col=holly_a if (i+k)%4==0 else (holly_b if (i+k)%4==1 else (holly_c if (i+k)%4==2 else holly_d))
			sx=0.07 if k%2==0 else -0.06
			m.cone(Vector3(hx,fy,2.58),Vector3(hx+sx,fy+0.05,2.7),0.038,0.01,col,6)
	m.box(Vector3(0.0,0.03,3.55),Vector3(8.4,0.06,2.4),cob_c)
	m.box(Vector3(0.0,0.07,2.62),Vector3(8.2,0.08,0.16),grit_d)
	for i:int in range(10):
		for j:int in range(5):
			x=-3.9+float(i)*0.86+float(j%2)*0.12
			z=2.85+float(j)*0.42
			y=0.07+float((i+j)%3)*0.012
			col=cob_a if (i+j)%4==0 else (cob_b if (i+j)%4==1 else (cob_c if (i+j)%4==2 else cob_d))
			sx=0.38+float((i+j)%3)*0.04
			sz=0.28+float((i*2+j)%3)*0.03
			m.box(Vector3(x,y,z),Vector3(sx,0.05,sz),col)
	m.box(Vector3(-3.15,0.16,3.35),Vector3(0.55,0.22,0.42),wood)
	m.box(Vector3(-3.15,0.3,3.35),Vector3(0.58,0.06,0.44),wood_d)
	m.box(Vector3(-3.15,0.22,3.35),Vector3(0.5,0.08,0.36),cream)
	m.box(Vector3(3.05,0.18,3.55),Vector3(0.7,0.28,0.38),grit_c)
	m.box(Vector3(3.05,0.34,3.55),Vector3(0.74,0.06,0.42),grit_d)
	m.rod(Vector3(-2.55,0.12,3.15),Vector3(-2.55,0.55,3.15),0.03,iron,6)
	m.box(Vector3(-2.55,0.58,3.15),Vector3(0.22,0.08,0.08),iron_l)
	m.box(Vector3(2.4,0.14,4.15),Vector3(0.9,0.16,0.28),wood_l)
	m.box(Vector3(2.4,0.28,4.15),Vector3(0.08,0.18,0.28),wood_d)
	m.box(Vector3(-0.9,0.1,4.05),Vector3(0.42,0.12,0.32),wood)
	m.cone(Vector3(-0.9,0.16,4.05),Vector3(-0.9,0.28,4.05),0.16,0.12,bloom_b,6)

static func bunting(m:J)->void:
	var timber:String="6B4A2A"
	var timber_d:String="54381E"
	var timber_l:String="7A5A38"
	var bark:String="4A3824"
	var rope:String="5A4632"
	var iron:String="3A3C3E"
	var stone:String="6E665C"
	var stone_d:String="5C564C"
	var flag_a:String="B83A3A"
	var flag_b:String="D4A017"
	var flag_c:String="1F6B66"
	var flag_d:String="E8D8B0"
	var flag_e:String="3F6A32"
	var flag_f:String="7A2E52"
	var flag_g:String="C46A2A"
	var flag_h:String="3A5A8A"
	var segs:int=20
	var flags:int=18
	var t0:float=0.0
	var t1:float=0.0
	var x0:float=0.0
	var x1:float=0.0
	var y0:float=0.0
	var y1:float=0.0
	var x:float=0.0
	var y:float=0.0
	var col:String=flag_a
	var px:float=0.0
	m.box(Vector3(-4.5,0.06,0.0),Vector3(0.42,0.12,0.42),stone)
	m.box(Vector3(4.5,0.06,0.0),Vector3(0.42,0.12,0.42),stone_d)
	m.box(Vector3(-4.5,0.14,0.0),Vector3(0.28,0.08,0.28),stone_d)
	m.box(Vector3(4.5,0.14,0.0),Vector3(0.28,0.08,0.28),stone)
	m.box(Vector3(-4.5,1.9,0.0),Vector3(0.16,3.52,0.16),timber)
	m.box(Vector3(4.5,1.9,0.0),Vector3(0.16,3.52,0.16),timber_d)
	m.box(Vector3(-4.5,1.9,0.085),Vector3(0.12,3.4,0.02),timber_l)
	m.box(Vector3(4.5,1.9,-0.085),Vector3(0.12,3.4,0.02),timber_l)
	m.box(Vector3(-4.42,1.9,0.0),Vector3(0.02,3.36,0.12),bark)
	m.box(Vector3(4.42,1.9,0.0),Vector3(0.02,3.36,0.12),bark)
	m.box(Vector3(-4.5,3.7,0.0),Vector3(0.22,0.08,0.22),timber_d)
	m.box(Vector3(4.5,3.7,0.0),Vector3(0.22,0.08,0.22),timber)
	m.cone(Vector3(-4.5,3.74,0.0),Vector3(-4.5,3.98,0.0),0.11,0.02,timber_l,6)
	m.cone(Vector3(4.5,3.74,0.0),Vector3(4.5,3.98,0.0),0.11,0.02,timber_l,6)
	m.rod(Vector3(-4.5,3.58,0.0),Vector3(-4.5,3.58,0.12),0.025,iron,6)
	m.rod(Vector3(4.5,3.58,0.0),Vector3(4.5,3.58,0.12),0.025,iron,6)
	m.box(Vector3(-4.5,0.22,0.0),Vector3(0.2,0.08,0.2),iron)
	m.box(Vector3(4.5,0.22,0.0),Vector3(0.2,0.08,0.2),iron)
	for i:int in range(4):
		px=-4.62+float(i)*0.08
		m.box(Vector3(px,0.05,0.18),Vector3(0.1,0.08,0.1),stone if i%2==0 else stone_d)
		m.box(Vector3(-px,0.05,-0.18),Vector3(0.1,0.08,0.1),stone_d if i%2==0 else stone)
	for i:int in range(segs):
		t0=float(i)/float(segs)
		t1=float(i+1)/float(segs)
		x0=-4.5+9.0*t0
		x1=-4.5+9.0*t1
		y0=2.8+0.8*(x0/4.5)*(x0/4.5)
		y1=2.8+0.8*(x1/4.5)*(x1/4.5)
		m.rod(Vector3(x0,y0,0.0),Vector3(x1,y1,0.0),0.016,rope,6)
	m.rod(Vector3(-4.5,3.6,0.0),Vector3(-4.38,3.58,0.04),0.018,rope,6)
	m.rod(Vector3(4.5,3.6,0.0),Vector3(4.38,3.58,0.04),0.018,rope,6)
	for i:int in range(flags):
		t0=(float(i)+0.5)/float(flags)
		x=-4.5+9.0*t0
		y=2.8+0.8*(x/4.5)*(x/4.5)
		if i%8==0:
			col=flag_a
		elif i%8==1:
			col=flag_b
		elif i%8==2:
			col=flag_c
		elif i%8==3:
			col=flag_d
		elif i%8==4:
			col=flag_e
		elif i%8==5:
			col=flag_f
		elif i%8==6:
			col=flag_g
		else:
			col=flag_h
		m.tri(Vector3(x-0.16,y-0.02,0.01),Vector3(x+0.16,y-0.02,0.01),Vector3(x,y-0.34,0.03),col)
		m.rod(Vector3(x-0.16,y,0.0),Vector3(x+0.16,y,0.0),0.01,rope,5)
		m.box(Vector3(x,y-0.01,0.0),Vector3(0.03,0.03,0.03),iron)
