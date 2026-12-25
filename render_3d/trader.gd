extends RefCounted

const J:=preload("res://render_3d/joinery.gd")


static func orchard_stall(m:J)->void:
	var oak:String="6B4423"
	var oak_dk:String="4A2E16"
	var oak_lt:String="8B5A2B"
	var pine:String="A0724A"
	var ochre:String="C4922A"
	var ochre_dk:String="A67818"
	var cream:String="E8D4A0"
	var cloth:String="D8C49A"
	var apple_r:String="B43328"
	var apple_g:String="C4A03A"
	var apple_y:String="D4B44A"
	var pear:String="C9B84A"
	var pear_dk:String="A89838"
	var plum:String="5C2D62"
	var plum_lt:String="6E3A78"
	var leaf:String="4A6B32"
	var iron:String="4A4844"
	var brass:String="B08A3A"
	var barrel:String="7A4E28"
	var hoop:String="3A3834"
	var x:float=0.0
	var z:float=0.0
	var y:float=0.0
	var stripe:String=ochre
	m.rod(Vector3(-1.38,0.0,-0.88),Vector3(-1.38,2.42,-0.88),0.055,oak,7)
	m.rod(Vector3(1.38,0.0,-0.88),Vector3(1.38,2.42,-0.88),0.055,oak,7)
	m.rod(Vector3(-1.38,0.0,0.88),Vector3(-1.38,2.18,0.88),0.055,oak,7)
	m.rod(Vector3(1.38,0.0,0.88),Vector3(1.38,2.18,0.88),0.055,oak,7)
	m.box(Vector3(-1.38,0.04,-0.88),Vector3(0.16,0.08,0.16),oak_dk)
	m.box(Vector3(1.38,0.04,-0.88),Vector3(0.16,0.08,0.16),oak_dk)
	m.box(Vector3(-1.38,0.04,0.88),Vector3(0.16,0.08,0.16),oak_dk)
	m.box(Vector3(1.38,0.04,0.88),Vector3(0.16,0.08,0.16),oak_dk)
	m.beam(Vector3(-1.38,2.38,-0.88),Vector3(1.38,2.38,-0.88),0.07,oak_lt)
	m.beam(Vector3(-1.38,2.14,0.88),Vector3(1.38,2.14,0.88),0.07,oak_lt)
	m.beam(Vector3(-1.38,2.38,-0.88),Vector3(-1.38,2.14,0.88),0.06,oak)
	m.beam(Vector3(1.38,2.38,-0.88),Vector3(1.38,2.14,0.88),0.06,oak)
	m.beam(Vector3(-1.38,1.12,-0.88),Vector3(-1.38,1.12,0.88),0.05,oak_dk)
	m.beam(Vector3(1.38,1.12,-0.88),Vector3(1.38,1.12,0.88),0.05,oak_dk)
	m.beam(Vector3(-1.32,0.42,-0.82),Vector3(-1.32,2.28,-0.82),0.04,oak_lt)
	m.beam(Vector3(1.32,0.42,-0.82),Vector3(1.32,2.28,-0.82),0.04,oak_lt)
	m.beam(Vector3(-1.22,2.22,-0.78),Vector3(-1.22,2.02,0.72),0.035,oak)
	m.beam(Vector3(1.22,2.22,-0.78),Vector3(1.22,2.02,0.72),0.035,oak)
	m.beam(Vector3(-0.42,2.28,-0.78),Vector3(-0.42,2.08,0.72),0.03,oak_dk)
	m.beam(Vector3(0.42,2.28,-0.78),Vector3(0.42,2.08,0.72),0.03,oak_dk)
	for i:int in range(10):
		x=-1.50+float(i)*0.30
		if i%2==0:
			stripe=ochre
		else:
			stripe=cream
		m.tri(Vector3(x,2.44,-0.96),Vector3(x+0.30,2.44,-0.96),Vector3(x+0.30,2.16,0.98),stripe)
		m.tri(Vector3(x,2.44,-0.96),Vector3(x+0.30,2.16,0.98),Vector3(x,2.16,0.98),stripe)
		if i%2==0:
			stripe=ochre_dk
		else:
			stripe=cloth
		m.tri(Vector3(x,2.16,0.98),Vector3(x+0.30,2.16,0.98),Vector3(x+0.30,1.92,1.00),stripe)
		m.tri(Vector3(x,2.16,0.98),Vector3(x+0.30,1.92,1.00),Vector3(x,1.92,1.00),stripe)
	m.tri(Vector3(-1.50,2.44,-0.96),Vector3(-1.50,2.16,0.98),Vector3(-1.50,1.78,0.92),ochre_dk)
	m.tri(Vector3(-1.50,2.44,-0.96),Vector3(-1.50,1.78,0.92),Vector3(-1.50,2.08,-0.90),ochre)
	m.tri(Vector3(1.50,2.44,-0.96),Vector3(1.50,2.08,-0.90),Vector3(1.50,1.78,0.92),ochre)
	m.tri(Vector3(1.50,2.44,-0.96),Vector3(1.50,1.78,0.92),Vector3(1.50,2.16,0.98),ochre_dk)
	m.box(Vector3(0.0,0.90,0.42),Vector3(2.52,0.07,0.78),pine)
	m.box(Vector3(0.0,0.86,0.80),Vector3(2.56,0.10,0.06),oak_lt)
	m.box(Vector3(0.0,0.48,0.78),Vector3(2.48,0.72,0.05),oak)
	m.box(Vector3(-1.24,0.48,0.42),Vector3(0.05,0.72,0.74),oak_dk)
	m.box(Vector3(1.24,0.48,0.42),Vector3(0.05,0.72,0.74),oak_dk)
	m.box(Vector3(-1.10,0.42,0.08),Vector3(0.08,0.84,0.08),oak)
	m.box(Vector3(1.10,0.42,0.08),Vector3(0.08,0.84,0.08),oak)
	m.box(Vector3(-1.10,0.42,0.74),Vector3(0.08,0.84,0.08),oak)
	m.box(Vector3(1.10,0.42,0.74),Vector3(0.08,0.84,0.08),oak)
	m.box(Vector3(0.0,0.935,0.42),Vector3(2.40,0.012,0.70),cloth)
	m.box(Vector3(0.0,1.18,-0.62),Vector3(2.40,0.05,0.42),oak_lt)
	m.box(Vector3(0.0,1.52,-0.64),Vector3(2.36,0.05,0.40),oak_lt)
	m.box(Vector3(0.0,1.86,-0.66),Vector3(2.32,0.05,0.38),oak_lt)
	m.box(Vector3(0.0,1.205,-0.62),Vector3(2.28,0.012,0.36),cloth)
	m.box(Vector3(0.0,1.545,-0.64),Vector3(2.24,0.012,0.34),cloth)
	m.box(Vector3(0.0,1.885,-0.66),Vector3(2.20,0.012,0.32),cloth)
	m.box(Vector3(-1.18,1.50,-0.78),Vector3(0.05,1.10,0.05),oak)
	m.box(Vector3(1.18,1.50,-0.78),Vector3(0.05,1.10,0.05),oak)
	m.box(Vector3(0.0,1.50,-0.80),Vector3(0.05,1.10,0.05),oak_dk)
	m.box(Vector3(-1.18,1.18,-0.48),Vector3(0.04,0.05,0.28),oak_dk)
	m.box(Vector3(1.18,1.18,-0.48),Vector3(0.04,0.05,0.28),oak_dk)
	m.box(Vector3(-1.18,1.52,-0.50),Vector3(0.04,0.05,0.26),oak_dk)
	m.box(Vector3(1.18,1.52,-0.50),Vector3(0.04,0.05,0.26),oak_dk)
	m.box(Vector3(-1.18,1.86,-0.52),Vector3(0.04,0.05,0.24),oak_dk)
	m.box(Vector3(1.18,1.86,-0.52),Vector3(0.04,0.05,0.24),oak_dk)
	for i:int in range(8):
		x=-1.05+float(i)*0.30
		m.cone(Vector3(x,1.22,-0.70),Vector3(x,1.32,-0.70),0.055,0.042,apple_r,6)
		m.rod(Vector3(x,1.32,-0.70),Vector3(x+0.01,1.36,-0.69),0.008,oak_dk,5)
		m.tri(Vector3(x+0.01,1.35,-0.69),Vector3(x+0.05,1.37,-0.67),Vector3(x+0.02,1.34,-0.66),leaf)
	for i:int in range(7):
		x=-0.90+float(i)*0.30
		m.cone(Vector3(x,1.22,-0.52),Vector3(x,1.31,-0.52),0.050,0.040,apple_g,6)
		m.rod(Vector3(x,1.31,-0.52),Vector3(x,1.35,-0.51),0.007,oak_dk,5)
	for i:int in range(7):
		x=-0.90+float(i)*0.30
		m.cone(Vector3(x,1.56,-0.72),Vector3(x,1.70,-0.72),0.048,0.022,pear,6)
		m.rod(Vector3(x,1.70,-0.72),Vector3(x+0.008,1.75,-0.71),0.007,oak_dk,5)
	for i:int in range(6):
		x=-0.75+float(i)*0.30
		m.cone(Vector3(x,1.56,-0.54),Vector3(x,1.69,-0.54),0.046,0.020,pear_dk,6)
		m.rod(Vector3(x,1.69,-0.54),Vector3(x,1.74,-0.53),0.007,oak_dk,5)
	for i:int in range(8):
		x=-1.05+float(i)*0.30
		m.cone(Vector3(x,1.90,-0.72),Vector3(x,1.98,-0.72),0.038,0.034,plum,6)
		m.rod(Vector3(x,1.98,-0.72),Vector3(x,2.02,-0.71),0.006,oak_dk,5)
	for i:int in range(7):
		x=-0.90+float(i)*0.30
		m.cone(Vector3(x,1.90,-0.56),Vector3(x,1.975,-0.56),0.036,0.032,plum_lt,6)
	for i:int in range(6):
		x=-0.90+float(i)*0.36
		m.cone(Vector3(x,0.95,0.28),Vector3(x,1.05,0.28),0.058,0.044,apple_r,6)
		m.rod(Vector3(x,1.05,0.28),Vector3(x,1.09,0.29),0.008,oak_dk,5)
	for i:int in range(5):
		x=-0.72+float(i)*0.36
		m.cone(Vector3(x,0.95,0.48),Vector3(x,1.04,0.48),0.054,0.042,apple_y,6)
	for i:int in range(5):
		x=-0.72+float(i)*0.36
		m.cone(Vector3(x,0.95,0.64),Vector3(x,1.08,0.64),0.050,0.022,pear,6)
	m.cone(Vector3(-1.18,0.0,0.22),Vector3(-1.18,0.62,0.22),0.22,0.20,barrel,8)
	m.rod(Vector3(-1.18,0.12,0.22),Vector3(-1.18,0.16,0.22),0.215,hoop,8)
	m.rod(Vector3(-1.18,0.46,0.22),Vector3(-1.18,0.50,0.22),0.208,hoop,8)
	m.cone(Vector3(-1.18,0.62,0.22),Vector3(-1.18,0.66,0.22),0.195,0.195,oak_lt,8)
	m.cone(Vector3(-1.18,0.66,0.18),Vector3(-1.10,0.78,0.10),0.04,0.03,apple_r,6)
	m.cone(Vector3(-1.22,0.66,0.26),Vector3(-1.26,0.78,0.32),0.038,0.028,apple_g,6)
	m.cone(Vector3(-1.12,0.66,0.28),Vector3(-1.08,0.77,0.34),0.036,0.026,apple_y,6)
	m.cone(Vector3(1.18,0.0,-0.18),Vector3(1.18,0.58,-0.18),0.21,0.19,barrel,8)
	m.rod(Vector3(1.18,0.10,-0.18),Vector3(1.18,0.14,-0.18),0.205,hoop,8)
	m.rod(Vector3(1.18,0.42,-0.18),Vector3(1.18,0.46,-0.18),0.198,hoop,8)
	m.cone(Vector3(1.18,0.58,-0.18),Vector3(1.18,0.62,-0.18),0.185,0.185,oak_lt,8)
	m.cone(Vector3(1.18,0.62,-0.22),Vector3(1.22,0.74,-0.28),0.042,0.020,pear,6)
	m.cone(Vector3(1.14,0.62,-0.12),Vector3(1.10,0.73,-0.06),0.040,0.018,pear_dk,6)
	m.box(Vector3(-0.92,0.16,-0.22),Vector3(0.42,0.28,0.36),oak_lt)
	m.box(Vector3(-0.92,0.31,-0.22),Vector3(0.44,0.03,0.38),oak)
	m.box(Vector3(-0.92,0.08,-0.40),Vector3(0.40,0.04,0.03),oak_dk)
	m.box(Vector3(-0.92,0.08,-0.04),Vector3(0.40,0.04,0.03),oak_dk)
	m.box(Vector3(-1.12,0.16,-0.22),Vector3(0.03,0.26,0.34),oak)
	m.box(Vector3(-0.72,0.16,-0.22),Vector3(0.03,0.26,0.34),oak)
	m.cone(Vector3(-1.00,0.33,-0.28),Vector3(-1.00,0.43,-0.28),0.05,0.038,apple_r,6)
	m.cone(Vector3(-0.86,0.33,-0.18),Vector3(-0.86,0.43,-0.18),0.048,0.036,apple_g,6)
	m.cone(Vector3(-0.94,0.33,-0.12),Vector3(-0.94,0.42,-0.12),0.046,0.034,apple_y,6)
	m.box(Vector3(0.92,0.16,-0.28),Vector3(0.40,0.26,0.34),oak_lt)
	m.box(Vector3(0.92,0.30,-0.28),Vector3(0.42,0.03,0.36),oak)
	m.box(Vector3(0.92,0.08,-0.44),Vector3(0.38,0.04,0.03),oak_dk)
	m.box(Vector3(0.92,0.08,-0.12),Vector3(0.38,0.04,0.03),oak_dk)
	m.cone(Vector3(0.84,0.32,-0.32),Vector3(0.84,0.40,-0.32),0.034,0.030,plum,6)
	m.cone(Vector3(0.98,0.32,-0.24),Vector3(0.98,0.40,-0.24),0.033,0.029,plum_lt,6)
	m.cone(Vector3(0.90,0.32,-0.18),Vector3(0.90,0.395,-0.18),0.032,0.028,plum,6)
	m.cone(Vector3(-0.42,0.0,0.62),Vector3(-0.42,0.22,0.62),0.16,0.20,pine,7)
	m.rod(Vector3(-0.42,0.20,0.62),Vector3(-0.42,0.23,0.62),0.205,oak_dk,7)
	m.rod(Vector3(-0.56,0.22,0.62),Vector3(-0.42,0.38,0.62),0.018,oak,5)
	m.rod(Vector3(-0.42,0.38,0.62),Vector3(-0.28,0.22,0.62),0.018,oak,5)
	m.cone(Vector3(-0.48,0.23,0.58),Vector3(-0.48,0.32,0.58),0.042,0.032,apple_r,6)
	m.cone(Vector3(-0.36,0.23,0.66),Vector3(-0.36,0.32,0.66),0.040,0.030,apple_y,6)
	m.cone(Vector3(-0.42,0.23,0.70),Vector3(-0.42,0.315,0.70),0.038,0.028,apple_g,6)
	m.cone(Vector3(0.48,0.0,0.58),Vector3(0.48,0.20,0.58),0.15,0.19,pine,7)
	m.rod(Vector3(0.48,0.18,0.58),Vector3(0.48,0.21,0.58),0.195,oak_dk,7)
	m.rod(Vector3(0.34,0.20,0.58),Vector3(0.48,0.36,0.58),0.016,oak,5)
	m.rod(Vector3(0.48,0.36,0.58),Vector3(0.62,0.20,0.58),0.016,oak,5)
	m.cone(Vector3(0.42,0.21,0.54),Vector3(0.42,0.33,0.54),0.044,0.020,pear,6)
	m.cone(Vector3(0.54,0.21,0.62),Vector3(0.54,0.325,0.62),0.042,0.018,pear_dk,6)
	m.rod(Vector3(0.0,2.12,0.86),Vector3(0.0,1.78,0.86),0.012,iron,6)
	m.box(Vector3(0.0,1.76,0.86),Vector3(0.22,0.03,0.22),brass)
	m.rod(Vector3(-0.10,1.76,0.86),Vector3(-0.10,1.62,0.86),0.008,iron,5)
	m.rod(Vector3(0.10,1.76,0.86),Vector3(0.10,1.62,0.86),0.008,iron,5)
	m.cone(Vector3(0.0,1.58,0.86),Vector3(0.0,1.62,0.86),0.12,0.12,brass,8)
	m.cone(Vector3(-0.04,1.62,0.86),Vector3(-0.04,1.70,0.86),0.04,0.03,apple_r,6)
	m.cone(Vector3(0.05,1.62,0.88),Vector3(0.05,1.695,0.88),0.038,0.028,apple_g,6)
	m.box(Vector3(0.0,1.28,0.82),Vector3(0.46,0.28,0.03),oak_dk)
	m.box(Vector3(0.0,1.28,0.835),Vector3(0.40,0.22,0.012),cream)
	m.box(Vector3(-0.10,1.32,0.845),Vector3(0.12,0.03,0.008),apple_r)
	m.box(Vector3(0.10,1.26,0.845),Vector3(0.14,0.03,0.008),pear_dk)
	m.cone(Vector3(0.78,0.94,0.18),Vector3(0.78,1.18,0.18),0.055,0.04,barrel,7)
	m.cone(Vector3(0.78,1.18,0.18),Vector3(0.78,1.24,0.18),0.028,0.022,oak_lt,6)
	m.rod(Vector3(0.78,1.08,0.18),Vector3(0.78,1.11,0.18),0.058,brass,7)
	m.box(Vector3(-0.22,0.955,0.12),Vector3(0.18,0.03,0.12),leaf)
	m.tri(Vector3(-0.30,0.97,0.08),Vector3(-0.18,0.99,0.10),Vector3(-0.22,0.97,0.18),leaf)
	m.tri(Vector3(0.18,0.97,0.10),Vector3(0.30,0.985,0.14),Vector3(0.22,0.97,0.20),leaf)
	m.cone(Vector3(-0.28,0.0,0.92),Vector3(-0.22,0.06,0.96),0.04,0.03,apple_r,6)
	m.cone(Vector3(0.34,0.0,0.94),Vector3(0.40,0.055,0.90),0.038,0.028,apple_y,6)
	m.rod(Vector3(-1.38,2.18,0.88),Vector3(-1.22,2.02,0.88),0.018,oak_dk,5)
	m.rod(Vector3(1.38,2.18,0.88),Vector3(1.22,2.02,0.88),0.018,oak_dk,5)
	m.beam(Vector3(-1.38,0.55,-0.88),Vector3(-1.18,0.55,-0.62),0.04,oak_lt)
	m.beam(Vector3(1.38,0.55,-0.88),Vector3(1.18,0.55,-0.62),0.04,oak_lt)


static func wool_stall(m:J)->void:
	var oak:String="5C3A1E"
	var oak_dk:String="3E2612"
	var oak_lt:String="8A5A32"
	var pine:String="9A6A40"
	var green:String="2F5A3C"
	var green_dk:String="234830"
	var sage:String="C5D0B4"
	var cream:String="E6D8BE"
	var rust:String="A24A32"
	var indigo:String="3A4A6E"
	var mustard:String="C4A035"
	var heather:String="7A5A78"
	var moss:String="5A6B3A"
	var fleece:String="EDE4D2"
	var iron:String="3E3C38"
	var x:float=0.0
	var stripe:String=green
	m.rod(Vector3(-1.38,0.0,-0.88),Vector3(-1.38,2.46,-0.88),0.052,oak,7)
	m.rod(Vector3(1.38,0.0,-0.88),Vector3(1.38,2.46,-0.88),0.052,oak,7)
	m.rod(Vector3(-1.38,0.0,0.88),Vector3(-1.38,2.20,0.88),0.052,oak,7)
	m.rod(Vector3(1.38,0.0,0.88),Vector3(1.38,2.20,0.88),0.052,oak,7)
	m.box(Vector3(-1.38,0.04,-0.88),Vector3(0.15,0.08,0.15),oak_dk)
	m.box(Vector3(1.38,0.04,-0.88),Vector3(0.15,0.08,0.15),oak_dk)
	m.box(Vector3(-1.38,0.04,0.88),Vector3(0.15,0.08,0.15),oak_dk)
	m.box(Vector3(1.38,0.04,0.88),Vector3(0.15,0.08,0.15),oak_dk)
	m.beam(Vector3(-1.38,2.42,-0.88),Vector3(1.38,2.42,-0.88),0.07,oak_lt)
	m.beam(Vector3(-1.38,2.16,0.88),Vector3(1.38,2.16,0.88),0.07,oak_lt)
	m.beam(Vector3(-1.38,2.42,-0.88),Vector3(-1.38,2.16,0.88),0.055,oak)
	m.beam(Vector3(1.38,2.42,-0.88),Vector3(1.38,2.16,0.88),0.055,oak)
	m.beam(Vector3(-1.38,1.18,-0.88),Vector3(-1.38,1.18,0.88),0.045,oak_dk)
	m.beam(Vector3(1.38,1.18,-0.88),Vector3(1.38,1.18,0.88),0.045,oak_dk)
	m.rod(Vector3(-1.28,1.92,-0.20),Vector3(1.28,1.92,-0.20),0.022,oak_lt,6)
	m.rod(Vector3(-1.28,1.92,0.22),Vector3(1.28,1.92,0.22),0.022,oak_lt,6)
	m.beam(Vector3(-1.22,2.26,-0.78),Vector3(-1.22,2.04,0.72),0.032,oak)
	m.beam(Vector3(1.22,2.26,-0.78),Vector3(1.22,2.04,0.72),0.032,oak)
	m.beam(Vector3(0.0,2.32,-0.78),Vector3(0.0,2.10,0.72),0.028,oak_dk)
	for i:int in range(10):
		x=-1.50+float(i)*0.30
		if i%2==0:
			stripe=green
		else:
			stripe=sage
		m.tri(Vector3(x,2.48,-0.96),Vector3(x+0.30,2.48,-0.96),Vector3(x+0.30,2.18,0.98),stripe)
		m.tri(Vector3(x,2.48,-0.96),Vector3(x+0.30,2.18,0.98),Vector3(x,2.18,0.98),stripe)
		if i%2==0:
			stripe=green_dk
		else:
			stripe=cream
		m.tri(Vector3(x,2.18,0.98),Vector3(x+0.30,2.18,0.98),Vector3(x+0.30,1.94,1.00),stripe)
		m.tri(Vector3(x,2.18,0.98),Vector3(x+0.30,1.94,1.00),Vector3(x,1.94,1.00),stripe)
	m.tri(Vector3(-1.50,2.48,-0.96),Vector3(-1.50,2.18,0.98),Vector3(-1.50,1.80,0.90),green_dk)
	m.tri(Vector3(-1.50,2.48,-0.96),Vector3(-1.50,1.80,0.90),Vector3(-1.50,2.10,-0.90),green)
	m.tri(Vector3(1.50,2.48,-0.96),Vector3(1.50,2.10,-0.90),Vector3(1.50,1.80,0.90),green)
	m.tri(Vector3(1.50,2.48,-0.96),Vector3(1.50,1.80,0.90),Vector3(1.50,2.18,0.98),green_dk)
	m.tri(Vector3(-1.18,1.90,-0.18),Vector3(-0.78,1.90,-0.18),Vector3(-0.74,1.18,-0.12),rust)
	m.tri(Vector3(-1.18,1.90,-0.18),Vector3(-0.74,1.18,-0.12),Vector3(-1.22,1.16,-0.14),rust)
	m.tri(Vector3(-1.16,1.88,-0.16),Vector3(-0.80,1.88,-0.16),Vector3(-0.82,1.42,-0.10),mustard)
	m.box(Vector3(-0.98,1.22,-0.13),Vector3(0.38,0.04,0.02),cream)
	m.tri(Vector3(-0.70,1.90,-0.16),Vector3(-0.28,1.90,-0.16),Vector3(-0.24,1.12,-0.10),indigo)
	m.tri(Vector3(-0.70,1.90,-0.16),Vector3(-0.24,1.12,-0.10),Vector3(-0.74,1.10,-0.12),indigo)
	m.tri(Vector3(-0.66,1.86,-0.14),Vector3(-0.32,1.86,-0.14),Vector3(-0.34,1.38,-0.08),sage)
	m.box(Vector3(-0.49,1.16,-0.11),Vector3(0.40,0.035,0.018),cream)
	m.tri(Vector3(-0.20,1.90,0.20),Vector3(0.24,1.90,0.20),Vector3(0.28,1.20,0.26),heather)
	m.tri(Vector3(-0.20,1.90,0.20),Vector3(0.28,1.20,0.26),Vector3(-0.24,1.18,0.24),heather)
	m.tri(Vector3(-0.16,1.86,0.22),Vector3(0.20,1.86,0.22),Vector3(0.18,1.46,0.28),cream)
	m.box(Vector3(0.02,1.24,0.25),Vector3(0.42,0.04,0.02),mustard)
	m.tri(Vector3(0.32,1.90,0.18),Vector3(0.76,1.90,0.18),Vector3(0.80,1.14,0.24),moss)
	m.tri(Vector3(0.32,1.90,0.18),Vector3(0.80,1.14,0.24),Vector3(0.28,1.12,0.22),moss)
	m.tri(Vector3(0.36,1.86,0.20),Vector3(0.72,1.86,0.20),Vector3(0.70,1.40,0.26),rust)
	m.box(Vector3(0.54,1.18,0.23),Vector3(0.40,0.035,0.018),cream)
	m.tri(Vector3(0.84,1.90,-0.14),Vector3(1.22,1.90,-0.14),Vector3(1.26,1.22,-0.08),cream)
	m.tri(Vector3(0.84,1.90,-0.14),Vector3(1.26,1.22,-0.08),Vector3(0.80,1.20,-0.10),cream)
	m.box(Vector3(1.03,1.26,-0.09),Vector3(0.36,0.04,0.018),indigo)
	m.box(Vector3(0.0,0.88,0.38),Vector3(2.40,0.06,0.72),pine)
	m.box(Vector3(0.0,0.84,0.72),Vector3(2.44,0.09,0.05),oak_lt)
	m.box(Vector3(0.0,0.46,0.70),Vector3(2.36,0.70,0.05),oak)
	m.box(Vector3(-1.18,0.46,0.38),Vector3(0.05,0.70,0.68),oak_dk)
	m.box(Vector3(1.18,0.46,0.38),Vector3(0.05,0.70,0.68),oak_dk)
	m.box(Vector3(-1.04,0.40,0.08),Vector3(0.07,0.80,0.07),oak)
	m.box(Vector3(1.04,0.40,0.08),Vector3(0.07,0.80,0.07),oak)
	m.box(Vector3(-1.04,0.40,0.66),Vector3(0.07,0.80,0.07),oak)
	m.box(Vector3(1.04,0.40,0.66),Vector3(0.07,0.80,0.07),oak)
	m.box(Vector3(0.0,0.915,0.38),Vector3(2.28,0.012,0.64),fleece)
	m.box(Vector3(-0.86,1.22,-0.70),Vector3(0.92,0.05,0.36),oak_lt)
	m.box(Vector3(0.86,1.22,-0.70),Vector3(0.92,0.05,0.36),oak_lt)
	m.box(Vector3(-1.22,1.48,-0.78),Vector3(0.05,0.92,0.05),oak)
	m.box(Vector3(-0.50,1.48,-0.78),Vector3(0.05,0.92,0.05),oak)
	m.box(Vector3(0.50,1.48,-0.78),Vector3(0.05,0.92,0.05),oak)
	m.box(Vector3(1.22,1.48,-0.78),Vector3(0.05,0.92,0.05),oak)
	m.rod(Vector3(-1.22,1.70,-0.62),Vector3(-0.50,1.70,-0.62),0.016,oak_lt,6)
	m.rod(Vector3(0.50,1.70,-0.62),Vector3(1.22,1.70,-0.62),0.016,oak_lt,6)
	m.rod(Vector3(-1.22,1.42,-0.62),Vector3(-0.50,1.42,-0.62),0.016,oak_lt,6)
	m.rod(Vector3(0.50,1.42,-0.62),Vector3(1.22,1.42,-0.62),0.016,oak_lt,6)
	m.cone(Vector3(-1.10,1.58,-0.62),Vector3(-1.10,1.70,-0.62),0.07,0.07,rust,7)
	m.cone(Vector3(-1.10,1.70,-0.62),Vector3(-1.10,1.82,-0.62),0.07,0.07,rust,7)
	m.rod(Vector3(-1.10,1.68,-0.62),Vector3(-1.10,1.72,-0.62),0.078,oak_dk,7)
	m.cone(Vector3(-0.86,1.58,-0.62),Vector3(-0.86,1.70,-0.62),0.068,0.068,indigo,7)
	m.cone(Vector3(-0.86,1.70,-0.62),Vector3(-0.86,1.82,-0.62),0.068,0.068,indigo,7)
	m.rod(Vector3(-0.86,1.68,-0.62),Vector3(-0.86,1.72,-0.62),0.076,oak_dk,7)
	m.cone(Vector3(-0.62,1.58,-0.62),Vector3(-0.62,1.70,-0.62),0.066,0.066,mustard,7)
	m.cone(Vector3(-0.62,1.70,-0.62),Vector3(-0.62,1.82,-0.62),0.066,0.066,mustard,7)
	m.rod(Vector3(-0.62,1.68,-0.62),Vector3(-0.62,1.72,-0.62),0.074,oak_dk,7)
	m.cone(Vector3(0.62,1.58,-0.62),Vector3(0.62,1.70,-0.62),0.07,0.07,heather,7)
	m.cone(Vector3(0.62,1.70,-0.62),Vector3(0.62,1.82,-0.62),0.07,0.07,heather,7)
	m.rod(Vector3(0.62,1.68,-0.62),Vector3(0.62,1.72,-0.62),0.078,oak_dk,7)
	m.cone(Vector3(0.86,1.58,-0.62),Vector3(0.86,1.70,-0.62),0.068,0.068,moss,7)
	m.cone(Vector3(0.86,1.70,-0.62),Vector3(0.86,1.82,-0.62),0.068,0.068,moss,7)
	m.rod(Vector3(0.86,1.68,-0.62),Vector3(0.86,1.72,-0.62),0.076,oak_dk,7)
	m.cone(Vector3(1.10,1.58,-0.62),Vector3(1.10,1.70,-0.62),0.066,0.066,cream,7)
	m.cone(Vector3(1.10,1.70,-0.62),Vector3(1.10,1.82,-0.62),0.066,0.066,cream,7)
	m.rod(Vector3(1.10,1.68,-0.62),Vector3(1.10,1.72,-0.62),0.074,oak_dk,7)
	m.cone(Vector3(-1.10,1.30,-0.62),Vector3(-1.10,1.42,-0.62),0.064,0.064,sage,7)
	m.cone(Vector3(-1.10,1.42,-0.62),Vector3(-1.10,1.54,-0.62),0.064,0.064,sage,7)
	m.rod(Vector3(-1.10,1.40,-0.62),Vector3(-1.10,1.44,-0.62),0.072,oak_dk,7)
	m.cone(Vector3(-0.86,1.30,-0.62),Vector3(-0.86,1.42,-0.62),0.062,0.062,rust,7)
	m.cone(Vector3(-0.86,1.42,-0.62),Vector3(-0.86,1.54,-0.62),0.062,0.062,rust,7)
	m.rod(Vector3(-0.86,1.40,-0.62),Vector3(-0.86,1.44,-0.62),0.070,oak_dk,7)
	m.cone(Vector3(-0.62,1.30,-0.62),Vector3(-0.62,1.42,-0.62),0.060,0.060,indigo,7)
	m.cone(Vector3(-0.62,1.42,-0.62),Vector3(-0.62,1.54,-0.62),0.060,0.060,indigo,7)
	m.rod(Vector3(-0.62,1.40,-0.62),Vector3(-0.62,1.44,-0.62),0.068,oak_dk,7)
	m.cone(Vector3(0.62,1.30,-0.62),Vector3(0.62,1.42,-0.62),0.064,0.064,mustard,7)
	m.cone(Vector3(0.62,1.42,-0.62),Vector3(0.62,1.54,-0.62),0.064,0.064,mustard,7)
	m.rod(Vector3(0.62,1.40,-0.62),Vector3(0.62,1.44,-0.62),0.072,oak_dk,7)
	m.cone(Vector3(0.86,1.30,-0.62),Vector3(0.86,1.42,-0.62),0.062,0.062,heather,7)
	m.cone(Vector3(0.86,1.42,-0.62),Vector3(0.86,1.54,-0.62),0.062,0.062,heather,7)
	m.rod(Vector3(0.86,1.40,-0.62),Vector3(0.86,1.44,-0.62),0.070,oak_dk,7)
	m.cone(Vector3(1.10,1.30,-0.62),Vector3(1.10,1.42,-0.62),0.060,0.060,moss,7)
	m.cone(Vector3(1.10,1.42,-0.62),Vector3(1.10,1.54,-0.62),0.060,0.060,moss,7)
	m.rod(Vector3(1.10,1.40,-0.62),Vector3(1.10,1.44,-0.62),0.068,oak_dk,7)
	m.rod(Vector3(-0.18,0.92,0.18),Vector3(-0.18,1.38,0.18),0.012,oak_lt,6)
	m.cone(Vector3(-0.18,1.10,0.18),Vector3(-0.18,1.16,0.18),0.055,0.055,oak,8)
	m.cone(Vector3(-0.18,1.16,0.18),Vector3(-0.18,1.22,0.18),0.055,0.018,oak_dk,8)
	m.cone(Vector3(-0.18,1.22,0.18),Vector3(-0.18,1.34,0.18),0.028,0.022,rust,6)
	m.rod(Vector3(-0.18,1.34,0.18),Vector3(-0.18,1.42,0.18),0.006,iron,5)
	m.cone(Vector3(-0.18,0.92,0.18),Vector3(-0.18,0.96,0.18),0.04,0.04,oak_dk,6)
	m.cone(Vector3(0.22,0.93,0.22),Vector3(0.22,1.05,0.22),0.07,0.07,indigo,7)
	m.cone(Vector3(0.38,0.93,0.30),Vector3(0.38,1.04,0.30),0.065,0.065,mustard,7)
	m.cone(Vector3(0.08,0.93,0.34),Vector3(0.08,1.035,0.34),0.062,0.062,rust,7)
	m.cone(Vector3(0.52,0.93,0.18),Vector3(0.52,1.03,0.18),0.060,0.060,heather,7)
	m.box(Vector3(-0.72,0.96,0.42),Vector3(0.42,0.08,0.32),moss)
	m.box(Vector3(-0.72,1.04,0.42),Vector3(0.40,0.07,0.30),cream)
	m.box(Vector3(-0.72,1.11,0.42),Vector3(0.38,0.06,0.28),indigo)
	m.box(Vector3(0.78,0.96,0.40),Vector3(0.40,0.07,0.30),rust)
	m.box(Vector3(0.78,1.03,0.40),Vector3(0.38,0.06,0.28),sage)
	m.cone(Vector3(-1.16,0.0,-0.22),Vector3(-1.16,0.28,-0.22),0.20,0.24,pine,7)
	m.rod(Vector3(-1.16,0.26,-0.22),Vector3(-1.16,0.30,-0.22),0.245,oak_dk,7)
	m.cone(Vector3(-1.16,0.30,-0.22),Vector3(-1.16,0.42,-0.22),0.18,0.16,fleece,7)
	m.cone(Vector3(-1.22,0.38,-0.18),Vector3(-1.18,0.48,-0.14),0.08,0.06,fleece,6)
	m.cone(Vector3(-1.10,0.38,-0.26),Vector3(-1.06,0.47,-0.30),0.07,0.05,cream,6)
	m.cone(Vector3(1.16,0.0,-0.28),Vector3(1.16,0.26,-0.28),0.18,0.22,pine,7)
	m.rod(Vector3(1.16,0.24,-0.28),Vector3(1.16,0.28,-0.28),0.225,oak_dk,7)
	m.cone(Vector3(1.10,0.28,-0.24),Vector3(1.10,1.02,-0.24),0.018,0.012,oak_lt,6)
	m.cone(Vector3(1.22,0.28,-0.32),Vector3(1.22,0.98,-0.32),0.016,0.011,oak,6)
	m.rod(Vector3(1.10,0.98,-0.24),Vector3(1.22,0.94,-0.32),0.012,oak_dk,5)
	m.box(Vector3(0.0,1.18,-0.78),Vector3(0.36,0.22,0.03),oak_dk)
	m.box(Vector3(0.0,1.18,-0.765),Vector3(0.30,0.16,0.012),cream)
	m.box(Vector3(-0.06,1.20,-0.755),Vector3(0.10,0.025,0.008),green)
	m.box(Vector3(0.08,1.14,-0.755),Vector3(0.12,0.025,0.008),rust)
	m.rod(Vector3(-1.38,2.20,0.88),Vector3(-1.20,2.04,0.88),0.016,oak_dk,5)
	m.rod(Vector3(1.38,2.20,0.88),Vector3(1.20,2.04,0.88),0.016,oak_dk,5)
	m.beam(Vector3(-1.38,0.58,-0.88),Vector3(-1.20,0.58,-0.64),0.038,oak_lt)
	m.beam(Vector3(1.38,0.58,-0.88),Vector3(1.20,0.58,-0.64),0.038,oak_lt)
	m.tri(Vector3(-1.28,1.90,-0.20),Vector3(-1.18,1.90,-0.18),Vector3(-1.22,1.78,-0.16),oak_lt)
	m.tri(Vector3(1.18,1.90,-0.18),Vector3(1.28,1.90,-0.20),Vector3(1.22,1.78,-0.16),oak_lt)
	m.cone(Vector3(-0.42,0.93,0.52),Vector3(-0.42,1.02,0.52),0.055,0.055,fleece,6)
	m.cone(Vector3(0.96,0.93,0.22),Vector3(0.96,1.015,0.22),0.052,0.052,cream,6)


static func bakery(m:J)->void:
	var oak:String="6A4220"
	var oak_dk:String="432810"
	var oak_lt:String="8C5C34"
	var pine:String="A06E42"
	var red:String="9B3228"
	var red_dk:String="7A241C"
	var cream:String="F0D8C4"
	var stone:String="8E887C"
	var stone_dk:String="6E6A62"
	var stone_lt:String="A8A298"
	var crust:String="C4924A"
	var crust_dk:String="8B6230"
	var crust_lt:String="D4B06A"
	var crumb:String="E8D4A8"
	var rye:String="7A5A38"
	var basket:String="B08958"
	var cloth:String="E4D2B0"
	var sack:String="C8B898"
	var iron:String="3C3A36"
	var x:float=0.0
	var stripe:String=red
	m.rod(Vector3(-1.38,0.0,-0.88),Vector3(-1.38,2.40,-0.88),0.054,oak,7)
	m.rod(Vector3(1.38,0.0,-0.88),Vector3(1.38,2.40,-0.88),0.054,oak,7)
	m.rod(Vector3(-1.38,0.0,0.88),Vector3(-1.38,2.16,0.88),0.054,oak,7)
	m.rod(Vector3(1.38,0.0,0.88),Vector3(1.38,2.16,0.88),0.054,oak,7)
	m.box(Vector3(-1.38,0.04,-0.88),Vector3(0.16,0.08,0.16),oak_dk)
	m.box(Vector3(1.38,0.04,-0.88),Vector3(0.16,0.08,0.16),oak_dk)
	m.box(Vector3(-1.38,0.04,0.88),Vector3(0.16,0.08,0.16),oak_dk)
	m.box(Vector3(1.38,0.04,0.88),Vector3(0.16,0.08,0.16),oak_dk)
	m.beam(Vector3(-1.38,2.36,-0.88),Vector3(1.38,2.36,-0.88),0.07,oak_lt)
	m.beam(Vector3(-1.38,2.12,0.88),Vector3(1.38,2.12,0.88),0.07,oak_lt)
	m.beam(Vector3(-1.38,2.36,-0.88),Vector3(-1.38,2.12,0.88),0.055,oak)
	m.beam(Vector3(1.38,2.36,-0.88),Vector3(1.38,2.12,0.88),0.055,oak)
	m.beam(Vector3(-1.38,1.10,-0.88),Vector3(-1.38,1.10,0.88),0.045,oak_dk)
	m.beam(Vector3(1.38,1.10,-0.88),Vector3(1.38,1.10,0.88),0.045,oak_dk)
	m.beam(Vector3(-1.22,2.20,-0.78),Vector3(-1.22,2.00,0.72),0.032,oak)
	m.beam(Vector3(1.22,2.20,-0.78),Vector3(1.22,2.00,0.72),0.032,oak)
	m.beam(Vector3(-0.40,2.26,-0.78),Vector3(-0.40,2.06,0.72),0.028,oak_dk)
	m.beam(Vector3(0.40,2.26,-0.78),Vector3(0.40,2.06,0.72),0.028,oak_dk)
	for i:int in range(10):
		x=-1.50+float(i)*0.30
		if i%2==0:
			stripe=red
		else:
			stripe=cream
		m.tri(Vector3(x,2.42,-0.96),Vector3(x+0.30,2.42,-0.96),Vector3(x+0.30,2.14,0.98),stripe)
		m.tri(Vector3(x,2.42,-0.96),Vector3(x+0.30,2.14,0.98),Vector3(x,2.14,0.98),stripe)
		if i%2==0:
			stripe=red_dk
		else:
			stripe=cloth
		m.tri(Vector3(x,2.14,0.98),Vector3(x+0.30,2.14,0.98),Vector3(x+0.30,1.90,1.00),stripe)
		m.tri(Vector3(x,2.14,0.98),Vector3(x+0.30,1.90,1.00),Vector3(x,1.90,1.00),stripe)
	m.tri(Vector3(-1.50,2.42,-0.96),Vector3(-1.50,2.14,0.98),Vector3(-1.50,1.76,0.92),red_dk)
	m.tri(Vector3(-1.50,2.42,-0.96),Vector3(-1.50,1.76,0.92),Vector3(-1.50,2.06,-0.90),red)
	m.tri(Vector3(1.50,2.42,-0.96),Vector3(1.50,2.06,-0.90),Vector3(1.50,1.76,0.92),red)
	m.tri(Vector3(1.50,2.42,-0.96),Vector3(1.50,1.76,0.92),Vector3(1.50,2.14,0.98),red_dk)
	m.box(Vector3(-0.62,0.42,0.10),Vector3(1.10,0.84,1.10),stone_dk)
	m.box(Vector3(0.58,0.42,0.08),Vector3(1.18,0.84,1.06),stone)
	m.box(Vector3(-0.08,0.42,-0.42),Vector3(0.70,0.84,0.42),stone_lt)
	m.box(Vector3(-0.70,0.88,0.22),Vector3(1.22,0.10,1.18),stone_lt)
	m.box(Vector3(0.62,0.88,0.18),Vector3(1.28,0.10,1.14),stone)
	m.box(Vector3(-0.04,0.90,-0.38),Vector3(0.86,0.08,0.48),stone_dk)
	m.box(Vector3(-1.18,0.88,0.78),Vector3(0.28,0.12,0.22),stone)
	m.box(Vector3(1.22,0.88,0.74),Vector3(0.26,0.11,0.24),stone_lt)
	m.box(Vector3(0.04,0.945,0.18),Vector3(2.20,0.012,0.92),cloth)
	m.box(Vector3(-1.10,0.40,0.08),Vector3(0.10,0.80,0.10),oak)
	m.box(Vector3(1.10,0.40,0.08),Vector3(0.10,0.80,0.10),oak)
	m.box(Vector3(-1.10,0.40,0.70),Vector3(0.10,0.80,0.10),oak_dk)
	m.box(Vector3(1.10,0.40,0.70),Vector3(0.10,0.80,0.10),oak_dk)
	m.cone(Vector3(-0.92,0.96,0.08),Vector3(-0.92,1.12,0.08),0.13,0.10,crust,7)
	m.cone(Vector3(-0.92,1.12,0.08),Vector3(-0.92,1.20,0.08),0.10,0.04,crust_lt,7)
	m.box(Vector3(-0.92,1.14,0.08),Vector3(0.16,0.012,0.03),crust_dk)
	m.cone(Vector3(-0.58,0.96,0.22),Vector3(-0.58,1.10,0.22),0.12,0.09,crust_dk,7)
	m.cone(Vector3(-0.58,1.10,0.22),Vector3(-0.58,1.18,0.22),0.09,0.035,crust,7)
	m.box(Vector3(-0.58,1.12,0.22),Vector3(0.14,0.012,0.028),crust_lt)
	m.cone(Vector3(-0.24,0.96,0.02),Vector3(-0.24,1.11,0.02),0.125,0.095,crust_lt,7)
	m.cone(Vector3(-0.24,1.11,0.02),Vector3(-0.24,1.19,0.02),0.095,0.038,crust,7)
	m.cone(Vector3(0.18,0.96,0.28),Vector3(0.18,1.08,0.28),0.11,0.085,rye,7)
	m.cone(Vector3(0.18,1.08,0.28),Vector3(0.18,1.15,0.28),0.085,0.032,crust_dk,7)
	m.box(Vector3(-0.70,1.02,0.48),Vector3(0.28,0.12,0.16),crust)
	m.box(Vector3(-0.70,1.09,0.48),Vector3(0.26,0.04,0.14),crust_lt)
	m.box(Vector3(-0.36,1.02,0.52),Vector3(0.26,0.11,0.15),crust_dk)
	m.box(Vector3(-0.36,1.085,0.52),Vector3(0.24,0.035,0.13),crumb)
	m.box(Vector3(0.02,1.02,0.46),Vector3(0.30,0.13,0.16),crust)
	m.box(Vector3(0.02,1.095,0.46),Vector3(0.28,0.04,0.14),crust_lt)
	m.box(Vector3(0.40,1.02,0.50),Vector3(0.24,0.10,0.14),rye)
	m.box(Vector3(0.40,1.08,0.50),Vector3(0.22,0.03,0.12),crust_dk)
	m.rod(Vector3(-1.08,1.00,0.62),Vector3(-0.52,1.02,0.70),0.045,crust_lt,6)
	m.rod(Vector3(-1.08,1.00,0.62),Vector3(-1.12,0.99,0.60),0.028,crust,6)
	m.rod(Vector3(-0.52,1.02,0.70),Vector3(-0.48,1.03,0.72),0.026,crust,6)
	m.rod(Vector3(-0.98,1.06,0.50),Vector3(-0.46,1.07,0.56),0.042,crust,6)
	m.rod(Vector3(0.52,1.00,0.58),Vector3(1.10,1.01,0.50),0.044,crust_dk,6)
	m.rod(Vector3(0.52,1.00,0.58),Vector3(0.48,0.99,0.60),0.026,crust,6)
	m.rod(Vector3(1.10,1.01,0.50),Vector3(1.14,1.02,0.48),0.025,crust_lt,6)
	m.rod(Vector3(0.58,1.07,0.42),Vector3(1.08,1.08,0.36),0.040,crust_lt,6)
	m.rod(Vector3(-0.08,1.08,0.08),Vector3(0.10,1.10,0.22),0.028,crust,5)
	m.rod(Vector3(-0.04,1.08,0.22),Vector3(0.12,1.10,0.08),0.028,crust_lt,5)
	m.rod(Vector3(-0.06,1.12,0.15),Vector3(0.14,1.14,0.16),0.026,crust_dk,5)
	m.rod(Vector3(0.28,1.08,-0.08),Vector3(0.46,1.10,0.06),0.026,crust_lt,5)
	m.rod(Vector3(0.32,1.08,0.06),Vector3(0.48,1.10,-0.08),0.026,crust,5)
	m.rod(Vector3(0.30,1.12,-0.01),Vector3(0.50,1.14,0.00),0.024,crust_dk,5)
	m.cone(Vector3(0.72,0.96,0.08),Vector3(0.72,1.14,0.08),0.09,0.07,crust,7)
	m.cone(Vector3(0.72,1.14,0.08),Vector3(0.72,1.22,0.08),0.055,0.04,crust_lt,6)
	m.cone(Vector3(0.96,0.96,0.18),Vector3(0.96,1.12,0.18),0.085,0.065,crust_dk,7)
	m.cone(Vector3(0.96,1.12,0.18),Vector3(0.96,1.20,0.18),0.052,0.038,crust,6)
	m.cone(Vector3(-1.16,0.0,0.28),Vector3(-1.16,0.22,0.28),0.18,0.22,basket,7)
	m.rod(Vector3(-1.16,0.20,0.28),Vector3(-1.16,0.24,0.28),0.225,oak_dk,7)
	m.rod(Vector3(-1.32,0.23,0.28),Vector3(-1.16,0.40,0.28),0.016,oak,5)
	m.rod(Vector3(-1.16,0.40,0.28),Vector3(-1.00,0.23,0.28),0.016,oak,5)
	m.cone(Vector3(-1.22,0.24,0.22),Vector3(-1.22,0.34,0.22),0.07,0.05,crust,6)
	m.cone(Vector3(-1.10,0.24,0.34),Vector3(-1.10,0.33,0.34),0.065,0.048,crust_lt,6)
	m.rod(Vector3(-1.28,0.26,0.30),Vector3(-1.04,0.28,0.26),0.032,crust_dk,6)
	m.cone(Vector3(1.16,0.0,0.22),Vector3(1.16,0.20,0.22),0.17,0.21,basket,7)
	m.rod(Vector3(1.16,0.18,0.22),Vector3(1.16,0.22,0.22),0.215,oak_dk,7)
	m.rod(Vector3(1.00,0.21,0.22),Vector3(1.16,0.38,0.22),0.015,oak,5)
	m.rod(Vector3(1.16,0.38,0.22),Vector3(1.32,0.21,0.22),0.015,oak,5)
	m.cone(Vector3(1.10,0.22,0.16),Vector3(1.10,0.32,0.16),0.068,0.05,rye,6)
	m.cone(Vector3(1.22,0.22,0.28),Vector3(1.22,0.31,0.28),0.062,0.046,crust,6)
	m.box(Vector3(1.16,0.28,0.22),Vector3(0.16,0.08,0.10),crust_lt)
	m.cone(Vector3(-0.42,0.0,-0.62),Vector3(-0.42,0.24,-0.62),0.16,0.20,basket,7)
	m.rod(Vector3(-0.42,0.22,-0.62),Vector3(-0.42,0.26,-0.62),0.205,oak_dk,7)
	m.rod(Vector3(-0.56,-0.0,0.0),Vector3(-0.56,0.0,0.0),0.01,oak,5)
	m.rod(Vector3(-0.56,0.25,-0.62),Vector3(-0.42,0.42,-0.62),0.015,oak,5)
	m.rod(Vector3(-0.42,0.42,-0.62),Vector3(-0.28,0.25,-0.62),0.015,oak,5)
	m.cone(Vector3(-0.48,0.26,-0.66),Vector3(-0.48,0.36,-0.66),0.06,0.045,crust,6)
	m.cone(Vector3(-0.36,0.26,-0.56),Vector3(-0.36,0.35,-0.56),0.058,0.042,crust_lt,6)
	m.box(Vector3(0.0,1.22,-0.70),Vector3(2.20,0.05,0.32),oak_lt)
	m.box(Vector3(-1.08,1.48,-0.78),Vector3(0.05,0.70,0.05),oak)
	m.box(Vector3(1.08,1.48,-0.78),Vector3(0.05,0.70,0.05),oak)
	m.box(Vector3(0.0,1.48,-0.80),Vector3(0.05,0.70,0.05),oak_dk)
	m.cone(Vector3(-0.78,1.25,-0.70),Vector3(-0.78,1.38,-0.70),0.10,0.07,crust,7)
	m.cone(Vector3(-0.78,1.38,-0.70),Vector3(-0.78,1.45,-0.70),0.07,0.028,crust_lt,7)
	m.cone(Vector3(-0.42,1.25,-0.68),Vector3(-0.42,1.37,-0.68),0.095,0.068,crust_dk,7)
	m.cone(Vector3(-0.42,1.37,-0.68),Vector3(-0.42,1.44,-0.68),0.068,0.026,crust,7)
	m.box(Vector3(-0.06,1.30,-0.70),Vector3(0.24,0.10,0.14),crust)
	m.box(Vector3(-0.06,1.36,-0.70),Vector3(0.22,0.03,0.12),crust_lt)
	m.box(Vector3(0.32,1.30,-0.68),Vector3(0.22,0.09,0.13),rye)
	m.rod(Vector3(0.52,1.28,-0.72),Vector3(0.96,1.29,-0.66),0.038,crust_lt,6)
	m.cone(Vector3(0.78,1.25,-0.58),Vector3(0.78,1.36,-0.58),0.08,0.055,crust,6)
	m.cone(Vector3(-1.18,0.0,-0.48),Vector3(-1.18,0.42,-0.48),0.16,0.14,sack,7)
	m.cone(Vector3(-1.18,0.42,-0.48),Vector3(-1.18,0.50,-0.48),0.10,0.04,sack,6)
	m.rod(Vector3(-1.18,0.46,-0.48),Vector3(-1.18,0.49,-0.48),0.08,oak_dk,6)
	m.box(Vector3(-1.18,0.28,-0.34),Vector3(0.18,0.10,0.02),cream)
	m.rod(Vector3(1.22,0.0,-0.10),Vector3(1.18,1.28,-0.42),0.018,oak_lt,6)
	m.box(Vector3(1.16,1.34,-0.48),Vector3(0.22,0.04,0.28),pine)
	m.rod(Vector3(1.16,1.34,-0.62),Vector3(1.16,1.34,-0.34),0.012,oak,5)
	m.cone(Vector3(0.62,0.96,-0.18),Vector3(0.62,1.10,-0.18),0.05,0.038,stone_lt,7)
	m.cone(Vector3(0.62,1.10,-0.18),Vector3(0.62,1.14,-0.18),0.03,0.028,oak_lt,6)
	m.box(Vector3(0.0,1.26,0.80),Vector3(0.44,0.26,0.03),oak_dk)
	m.box(Vector3(0.0,1.26,0.815),Vector3(0.38,0.20,0.012),cream)
	m.box(Vector3(-0.08,1.30,0.825),Vector3(0.14,0.028,0.008),crust_dk)
	m.box(Vector3(0.10,1.22,0.825),Vector3(0.12,0.028,0.008),red)
	m.rod(Vector3(-1.38,2.16,0.88),Vector3(-1.22,2.00,0.88),0.016,oak_dk,5)
	m.rod(Vector3(1.38,2.16,0.88),Vector3(1.22,2.00,0.88),0.016,oak_dk,5)
	m.beam(Vector3(-1.38,0.54,-0.88),Vector3(-1.18,0.54,-0.62),0.038,oak_lt)
	m.beam(Vector3(1.38,0.54,-0.88),Vector3(1.18,0.54,-0.62),0.038,oak_lt)
	m.cone(Vector3(-0.08,0.96,-0.12),Vector3(-0.08,1.06,-0.12),0.09,0.07,crust_lt,7)
	m.cone(Vector3(0.86,0.96,-0.08),Vector3(0.86,1.08,-0.08),0.095,0.07,crust,7)
	m.box(Vector3(-0.50,0.955,0.70),Vector3(0.20,0.03,0.12),cloth)
	m.tri(Vector3(-0.62,0.97,0.64),Vector3(-0.40,0.98,0.66),Vector3(-0.50,0.97,0.78),cloth)
	m.rod(Vector3(0.22,0.96,0.72),Vector3(0.48,0.97,0.68),0.022,iron,5)
	m.box(Vector3(0.50,0.97,0.67),Vector3(0.10,0.012,0.06),iron)
	m.cone(Vector3(-1.08,0.96,0.18),Vector3(-1.08,1.04,0.18),0.07,0.05,crust_dk,6)
	m.box(Vector3(0.70,1.02,-0.22),Vector3(0.18,0.08,0.12),crust)
	m.cone(Vector3(0.08,1.25,-0.58),Vector3(0.08,1.36,-0.58),0.07,0.05,crust_lt,6)
