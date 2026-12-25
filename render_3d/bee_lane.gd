extends RefCounted

const J:=preload("res://render_3d/joinery.gd")

static func _hex_pick(palette:PackedStringArray,i:int)->String:
	var n:int=palette.size()
	var k:int=i%n
	if k<0:
		k+=n
	return palette[k]

static func apiary(m:J)->void:
	var timber:PackedStringArray=PackedStringArray(["6B4A2E","5C3F28","7A5434","4E3622","8A6240"])
	var cream:PackedStringArray=PackedStringArray(["C9B48A","BBA67C","D4C29A","A89068","C2AD82"])
	var moss:PackedStringArray=PackedStringArray(["4F5C38","5A6840","3E4A2C"])
	var t:float=0.0
	var x:float=0.0
	var y:float=0.0
	var z:float=0.0
	var a:float=0.0
	m.box(Vector3(0.0,0.018,0.0),Vector3(0.92,0.036,0.78),"5A4A34")
	m.box(Vector3(-0.28,0.042,-0.22),Vector3(0.22,0.028,0.18),"6A5840")
	m.box(Vector3(0.26,0.040,0.20),Vector3(0.20,0.026,0.16),"4E4030")
	m.box(Vector3(0.04,0.038,-0.26),Vector3(0.16,0.022,0.12),"62523A")
	for i:int in range(4):
		x=-0.28+float(i%2)*0.56
		z=-0.22+float(i/2)*0.44
		m.box(Vector3(x,0.11,z),Vector3(0.07,0.14,0.07),_hex_pick(timber,i))
		m.rod(Vector3(x,0.18,z),Vector3(x,0.22,z),0.018,"3A2A1C",6)
	m.beam(Vector3(-0.30,0.175,-0.22),Vector3(0.30,0.175,-0.22),0.045,"5C3F28")
	m.beam(Vector3(-0.30,0.175,0.22),Vector3(0.30,0.175,0.22),0.045,"6B4A2E")
	m.beam(Vector3(-0.28,0.172,-0.24),Vector3(-0.28,0.172,0.24),0.042,"4E3622")
	m.beam(Vector3(0.28,0.172,-0.24),Vector3(0.28,0.172,0.24),0.042,"7A5434")
	m.box(Vector3(0.0,0.205,0.0),Vector3(0.62,0.028,0.50),"8A6A42")
	m.box(Vector3(0.0,0.198,0.28),Vector3(0.36,0.016,0.18),"7A5A38")
	m.box(Vector3(0.0,0.192,0.40),Vector3(0.30,0.014,0.10),"6A4C30")
	m.box(Vector3(-0.14,0.208,0.34),Vector3(0.04,0.012,0.16),"5C4028")
	m.box(Vector3(0.14,0.208,0.34),Vector3(0.04,0.012,0.16),"5C4028")
	m.box(Vector3(0.0,0.214,0.255),Vector3(0.22,0.010,0.04),"2A2218")
	m.box(Vector3(0.0,0.248,0.0),Vector3(0.50,0.072,0.42),_hex_pick(cream,0))
	m.box(Vector3(0.0,0.328,0.0),Vector3(0.50,0.078,0.42),_hex_pick(cream,1))
	m.box(Vector3(0.0,0.412,0.0),Vector3(0.50,0.070,0.42),_hex_pick(cream,2))
	m.box(Vector3(0.0,0.488,0.0),Vector3(0.50,0.062,0.42),_hex_pick(cream,3))
	m.box(Vector3(0.0,0.286,0.0),Vector3(0.512,0.010,0.432),"8A7048")
	m.box(Vector3(0.0,0.372,0.0),Vector3(0.508,0.010,0.428),"7A6440")
	m.box(Vector3(0.0,0.452,0.0),Vector3(0.514,0.010,0.434),"907850")
	for i:int in range(4):
		x=-0.248+float(i%2)*0.496
		z=-0.208+float(i/2)*0.416
		m.rod(Vector3(x,0.214,z),Vector3(x,0.518,z),0.012,"4A3420",6)
	m.box(Vector3(0.0,0.248,0.214),Vector3(0.46,0.062,0.012),"B89A6A")
	m.box(Vector3(0.0,0.328,0.214),Vector3(0.46,0.068,0.012),"C4A878")
	m.box(Vector3(0.0,0.412,0.214),Vector3(0.46,0.060,0.012),"B09062")
	m.box(Vector3(0.0,0.488,0.214),Vector3(0.46,0.052,0.012),"C8B080")
	m.box(Vector3(-0.254,0.368,0.0),Vector3(0.012,0.30,0.38),"A88858")
	m.box(Vector3(0.254,0.368,0.0),Vector3(0.012,0.30,0.38),"9A7C50")
	m.box(Vector3(0.0,0.368,-0.214),Vector3(0.46,0.30,0.012),"B89868")
	for i:int in range(3):
		y=0.248+float(i)*0.082
		m.box(Vector3(-0.18,y,0.222),Vector3(0.08,0.018,0.016),"5A4030")
		m.box(Vector3(0.18,y,0.222),Vector3(0.08,0.018,0.016),"4E3828")
		m.rod(Vector3(-0.22,y,0.228),Vector3(-0.14,y,0.228),0.006,"8A8070",5)
		m.rod(Vector3(0.14,y,0.228),Vector3(0.22,y,0.228),0.006,"8A8070",5)
	m.box(Vector3(0.0,0.528,0.0),Vector3(0.54,0.018,0.46),"6A4A30")
	m.box(Vector3(0.0,0.548,0.0),Vector3(0.58,0.022,0.50),"5C4028")
	m.box(Vector3(0.0,0.572,0.0),Vector3(0.62,0.028,0.54),"4A3420")
	m.tri(Vector3(-0.32,0.586,-0.28),Vector3(0.32,0.586,-0.28),Vector3(0.0,0.70,-0.02),"5A4030")
	m.tri(Vector3(0.32,0.586,0.28),Vector3(-0.32,0.586,0.28),Vector3(0.0,0.70,0.02),"4E3828")
	m.tri(Vector3(-0.32,0.586,0.28),Vector3(-0.32,0.586,-0.28),Vector3(0.0,0.70,-0.02),"6A4C34")
	m.tri(Vector3(-0.32,0.586,0.28),Vector3(0.0,0.70,-0.02),Vector3(0.0,0.70,0.02),"6A4C34")
	m.tri(Vector3(0.32,0.586,-0.28),Vector3(0.32,0.586,0.28),Vector3(0.0,0.70,0.02),"3E2C1C")
	m.tri(Vector3(0.32,0.586,-0.28),Vector3(0.0,0.70,0.02),Vector3(0.0,0.70,-0.02),"3E2C1C")
	m.beam(Vector3(0.0,0.698,-0.04),Vector3(0.0,0.698,0.04),0.028,"3A2A1C")
	m.box(Vector3(0.0,0.578,-0.275),Vector3(0.60,0.016,0.03),"7A5A38")
	m.box(Vector3(0.0,0.578,0.275),Vector3(0.60,0.016,0.03),"6A4C30")
	m.rod(Vector3(-0.08,0.70,0.0),Vector3(-0.08,0.74,0.0),0.012,"8A8070",6)
	m.cone(Vector3(-0.08,0.74,0.0),Vector3(-0.08,0.78,0.0),0.018,0.006,"6A6050",6)
	for i:int in range(8):
		a=float(i)*0.785398
		x=cos(a)*0.18
		z=sin(a)*0.16
		m.box(Vector3(x,0.592,z),Vector3(0.05,0.008,0.04),_hex_pick(moss,i))
	m.box(Vector3(-0.22,0.34,-0.218),Vector3(0.10,0.06,0.008),"5A6840")
	m.box(Vector3(0.20,0.44,-0.218),Vector3(0.08,0.05,0.008),"4F5C38")
	m.box(Vector3(0.08,0.26,0.218),Vector3(0.12,0.04,0.008),"6A7848")
	for i:int in range(6):
		t=float(i)
		x=-0.10+t*0.04
		y=0.22+0.012*sin(t*1.7)
		z=0.36+0.02*cos(t)
		m.rod(Vector3(x-0.012,y,z),Vector3(x+0.012,y,z),0.007,"2A2218",5)
		m.box(Vector3(x,y+0.002,z),Vector3(0.018,0.008,0.012),"E0B03A")
		m.tri(Vector3(x,y+0.006,z-0.01),Vector3(x-0.016,y+0.014,z),Vector3(x,y+0.006,z+0.01),"E8E0C4")
		m.tri(Vector3(x,y+0.006,z-0.01),Vector3(x+0.016,y+0.014,z),Vector3(x,y+0.006,z+0.01),"F0E8D0")
	for i:int in range(5):
		t=float(i)
		x=-0.22+t*0.09
		y=0.62+0.04*sin(t*1.3)
		z=0.18+0.06*cos(t*0.9)
		m.rod(Vector3(x-0.01,y,z),Vector3(x+0.014,y+0.004,z+0.006),0.006,"1E1810",5)
		m.box(Vector3(x,y+0.002,z),Vector3(0.016,0.007,0.011),"D4A428")
		m.tri(Vector3(x-0.002,y+0.008,z),Vector3(x-0.02,y+0.018,z+0.01),Vector3(x+0.006,y+0.01,z-0.008),"EDE4C8")
		m.tri(Vector3(x+0.002,y+0.008,z),Vector3(x+0.02,y+0.016,z-0.01),Vector3(x-0.004,y+0.01,z+0.008),"E4DCC0")
	m.rod(Vector3(0.16,0.58,0.22),Vector3(0.20,0.64,0.28),0.005,"1A140C",5)
	m.box(Vector3(0.18,0.61,0.25),Vector3(0.014,0.006,0.01),"C89820")
	m.rod(Vector3(-0.24,0.50,-0.10),Vector3(-0.28,0.56,-0.16),0.005,"1A140C",5)
	m.box(Vector3(-0.26,0.53,-0.13),Vector3(0.014,0.006,0.01),"D8A830")
	m.rod(Vector3(0.30,0.08,0.30),Vector3(0.30,0.22,0.30),0.008,"3E5A28",5)
	m.cone(Vector3(0.30,0.22,0.30),Vector3(0.30,0.28,0.30),0.028,0.004,"C8B040",6)
	m.rod(Vector3(-0.34,0.06,-0.28),Vector3(-0.34,0.18,-0.28),0.007,"3A5424",5)
	m.cone(Vector3(-0.34,0.18,-0.28),Vector3(-0.32,0.24,-0.26),0.022,0.003,"B8A038",6)
	m.box(Vector3(0.32,0.05,-0.30),Vector3(0.10,0.04,0.08),"4A5C34")
	m.box(Vector3(-0.30,0.048,0.28),Vector3(0.12,0.036,0.09),"3E4A2C")
	for j:int in range(4):
		m.rod(Vector3(-0.08+float(j)*0.05,0.206,0.255),Vector3(-0.08+float(j)*0.05,0.206,0.268),0.004,"C8A050",5)

static func hotel(m:J)->void:
	var timber:PackedStringArray=PackedStringArray(["5C3E28","6A4A30","4A3220","7A5638","3E2A1A"])
	var tile:PackedStringArray=PackedStringArray(["8A4030","7A3828","9A4A38","6E3024","A0503C"])
	var reed:PackedStringArray=PackedStringArray(["C4B078","B8A468","D0BC88","A89058"])
	var bark:PackedStringArray=PackedStringArray(["4A3424","5A4030","3A281C","6A4C34"])
	var x:float=0.0
	var y:float=0.0
	var z:float=0.0
	var r:float=0.0
	m.box(Vector3(0.0,0.02,0.0),Vector3(1.18,0.04,0.62),"4A3C2C")
	m.box(Vector3(-0.42,0.046,-0.18),Vector3(0.22,0.028,0.16),"5A4A34")
	m.box(Vector3(0.40,0.044,0.16),Vector3(0.20,0.026,0.14),"3E3224")
	for i:int in range(4):
		x=-0.48+float(i%2)*0.96
		z=-0.22+float(i/2)*0.44
		m.box(Vector3(x,0.08,z),Vector3(0.10,0.08,0.10),"6A6254")
		m.rod(Vector3(x,0.12,z),Vector3(x,1.08,z),0.038,_hex_pick(timber,i),7)
		m.rod(Vector3(x,1.08,z),Vector3(x,1.14,z),0.022,"3A2A1C",6)
	m.beam(Vector3(-0.50,0.22,-0.22),Vector3(0.50,0.22,-0.22),0.05,"5C3E28")
	m.beam(Vector3(-0.50,0.22,0.22),Vector3(0.50,0.22,0.22),0.05,"6A4A30")
	m.beam(Vector3(-0.48,0.58,-0.22),Vector3(0.48,0.58,-0.22),0.046,"4A3220")
	m.beam(Vector3(-0.48,0.58,0.22),Vector3(0.48,0.58,0.22),0.046,"7A5638")
	m.beam(Vector3(-0.48,0.94,-0.22),Vector3(0.48,0.94,-0.22),0.048,"5C3E28")
	m.beam(Vector3(-0.48,0.94,0.22),Vector3(0.48,0.94,0.22),0.048,"4A3220")
	m.beam(Vector3(-0.48,0.22,-0.22),Vector3(-0.48,0.94,-0.22),0.04,"3E2A1A")
	m.beam(Vector3(0.48,0.22,-0.22),Vector3(0.48,0.94,-0.22),0.04,"6A4A30")
	m.beam(Vector3(-0.48,0.22,0.22),Vector3(-0.48,0.94,0.22),0.04,"5C3E28")
	m.beam(Vector3(0.48,0.22,0.22),Vector3(0.48,0.94,0.22),0.04,"4A3220")
	m.box(Vector3(0.0,0.58,-0.235),Vector3(0.92,0.70,0.018),"5A4030")
	m.box(Vector3(-0.50,0.58,0.0),Vector3(0.018,0.70,0.42),"4A3424")
	m.box(Vector3(0.50,0.58,0.0),Vector3(0.018,0.70,0.42),"3E2A1A")
	m.box(Vector3(0.0,0.40,0.0),Vector3(0.90,0.022,0.40),"6A4A30")
	m.box(Vector3(0.0,0.76,0.0),Vector3(0.90,0.022,0.40),"5C3E28")
	m.beam(Vector3(-0.16,0.24,0.0),Vector3(-0.16,0.92,0.0),0.028,"4A3220")
	m.beam(Vector3(0.16,0.24,0.0),Vector3(0.16,0.92,0.0),0.028,"6A4A30")
	m.box(Vector3(0.0,0.98,0.0),Vector3(1.08,0.03,0.52),"4A3220")
	m.tri(Vector3(-0.56,1.00,-0.28),Vector3(0.56,1.00,-0.28),Vector3(0.0,1.28,-0.02),"5C3E28")
	m.tri(Vector3(0.56,1.00,0.28),Vector3(-0.56,1.00,0.28),Vector3(0.0,1.28,0.02),"4A3220")
	m.tri(Vector3(-0.56,1.00,0.28),Vector3(-0.56,1.00,-0.28),Vector3(0.0,1.28,-0.02),"6A4A30")
	m.tri(Vector3(-0.56,1.00,0.28),Vector3(0.0,1.28,-0.02),Vector3(0.0,1.28,0.02),"6A4A30")
	m.tri(Vector3(0.56,1.00,-0.28),Vector3(0.56,1.00,0.28),Vector3(0.0,1.28,0.02),"3E2A1A")
	m.tri(Vector3(0.56,1.00,-0.28),Vector3(0.0,1.28,0.02),Vector3(0.0,1.28,-0.02),"3E2A1A")
	m.beam(Vector3(0.0,1.275,-0.04),Vector3(0.0,1.275,0.04),0.03,"3A281C")
	for i:int in range(6):
		for j:int in range(5):
			x=-0.44+float(j)*0.20+float(i%2)*0.08
			y=1.03+float(i)*0.038
			z=-0.24+float(i)*0.042
			if x<0.50:
				m.box(Vector3(x,y,z),Vector3(0.18,0.016,0.09),_hex_pick(tile,i+j))
	for i:int in range(6):
		for j:int in range(5):
			x=-0.44+float(j)*0.20+float(i%2)*0.08
			y=1.03+float(i)*0.038
			z=0.24-float(i)*0.042
			if x<0.50:
				m.box(Vector3(x,y+0.004,z),Vector3(0.18,0.016,0.09),_hex_pick(tile,i+j+3))
	m.box(Vector3(-0.50,1.02,-0.26),Vector3(0.08,0.02,0.10),"7A3828")
	m.box(Vector3(0.50,1.02,0.26),Vector3(0.08,0.02,0.10),"8A4030")
	for i:int in range(9):
		x=-0.40+float(i)*0.05
		y=0.28+0.01*float(i%3)
		z=0.08
		r=0.008+0.003*float(i%4)
		m.rod(Vector3(x,y,z-0.16),Vector3(x+0.01,y+0.02,z+0.16),r,_hex_pick(reed,i),5)
	for i:int in range(8):
		x=-0.38+float(i)*0.048
		m.rod(Vector3(x,0.46,-0.14),Vector3(x-0.008,0.50,0.16),0.007,_hex_pick(reed,i+2),5)
		m.rod(Vector3(x+0.01,0.50,-0.15),Vector3(x,0.54,0.15),0.006,_hex_pick(reed,i),5)
	for i:int in range(7):
		x=0.20+float(i)*0.038
		m.rod(Vector3(x,0.28,-0.15),Vector3(x+0.006,0.36,0.15),0.009,_hex_pick(bark,i),6)
	for i:int in range(6):
		x=-0.42+float(i)*0.04
		m.rod(Vector3(x,0.64,-0.14),Vector3(x,0.72,0.14),0.008,_hex_pick(reed,i+1),5)
	m.rod(Vector3(-0.40,0.30,0.02),Vector3(-0.22,0.30,0.02),0.055,_hex_pick(bark,0),8)
	m.rod(Vector3(-0.40,0.30,0.02),Vector3(-0.405,0.30,0.02),0.018,"1A140C",6)
	m.rod(Vector3(-0.36,0.33,0.06),Vector3(-0.36,0.345,0.06),0.01,"1A140C",5)
	m.rod(Vector3(-0.32,0.28,0.06),Vector3(-0.32,0.295,0.06),0.008,"1A140C",5)
	m.rod(Vector3(-0.28,0.32,-0.02),Vector3(-0.28,0.335,-0.02),0.009,"1A140C",5)
	m.rod(Vector3(-0.24,0.30,0.055),Vector3(-0.24,0.312,0.055),0.007,"1A140C",5)
	m.rod(Vector3(0.22,0.48,0.0),Vector3(0.42,0.48,0.0),0.048,_hex_pick(bark,1),8)
	m.rod(Vector3(0.42,0.48,0.0),Vector3(0.428,0.48,0.0),0.016,"1A140C",6)
	m.rod(Vector3(0.28,0.51,0.04),Vector3(0.28,0.522,0.04),0.009,"1A140C",5)
	m.rod(Vector3(0.34,0.46,0.04),Vector3(0.34,0.472,0.04),0.008,"1A140C",5)
	m.rod(Vector3(0.38,0.50,-0.03),Vector3(0.38,0.512,-0.03),0.007,"1A140C",5)
	m.rod(Vector3(-0.08,0.84,0.02),Vector3(0.12,0.84,0.02),0.042,_hex_pick(bark,2),8)
	m.rod(Vector3(0.12,0.84,0.02),Vector3(0.128,0.84,0.02),0.014,"1A140C",6)
	m.rod(Vector3(-0.02,0.87,0.05),Vector3(-0.02,0.882,0.05),0.008,"1A140C",5)
	m.rod(Vector3(0.04,0.82,0.05),Vector3(0.04,0.832,0.05),0.007,"1A140C",5)
	m.rod(Vector3(0.08,0.86,-0.01),Vector3(0.08,0.872,-0.01),0.006,"1A140C",5)
	m.rod(Vector3(-0.36,0.84,-0.04),Vector3(-0.20,0.86,0.06),0.036,_hex_pick(bark,3),7)
	m.rod(Vector3(-0.20,0.86,0.06),Vector3(-0.192,0.862,0.064),0.012,"1A140C",5)
	m.rod(Vector3(-0.30,0.87,0.02),Vector3(-0.30,0.882,0.02),0.007,"1A140C",5)
	m.rod(Vector3(-0.26,0.83,0.04),Vector3(-0.26,0.842,0.04),0.006,"1A140C",5)
	m.cone(Vector3(0.28,0.64,0.04),Vector3(0.28,0.74,0.04),0.028,0.01,"6A4A28",6)
	m.cone(Vector3(0.34,0.64,-0.04),Vector3(0.35,0.73,-0.03),0.024,0.008,"5A3E22",6)
	m.cone(Vector3(0.30,0.65,0.10),Vector3(0.30,0.72,0.11),0.02,0.006,"7A5430",6)
	m.box(Vector3(-0.32,0.68,0.06),Vector3(0.10,0.04,0.08),"4A3424")
	m.box(Vector3(-0.28,0.70,-0.04),Vector3(0.08,0.03,0.10),"5A4030")
	m.box(Vector3(0.0,0.30,0.10),Vector3(0.12,0.05,0.08),"C4B078")
	m.box(Vector3(0.04,0.32,0.04),Vector3(0.10,0.04,0.07),"B8A468")
	m.box(Vector3(-0.04,0.66,0.08),Vector3(0.14,0.03,0.06),"3E4A2C")
	m.box(Vector3(0.42,0.96,0.18),Vector3(0.10,0.02,0.08),"4F5C38")
	m.box(Vector3(-0.44,0.97,-0.16),Vector3(0.12,0.018,0.07),"5A6840")
	m.rod(Vector3(-0.52,0.10,0.26),Vector3(-0.52,0.28,0.26),0.01,"3A5424",5)
	m.cone(Vector3(-0.52,0.28,0.26),Vector3(-0.50,0.34,0.28),0.03,0.004,"A09040",6)
	m.rod(Vector3(0.54,0.08,-0.24),Vector3(0.54,0.24,-0.24),0.009,"3E5A28",5)
	m.cone(Vector3(0.54,0.24,-0.24),Vector3(0.56,0.30,-0.22),0.026,0.003,"B8A038",6)
	m.box(Vector3(0.0,1.00,0.255),Vector3(0.22,0.06,0.012),"6A4A30")
	m.box(Vector3(0.0,1.00,0.262),Vector3(0.18,0.04,0.008),"C4B078")

static func stile(m:J)->void:
	var stone:PackedStringArray=PackedStringArray(["8A8478","7A7468","9A9488","6B6558","A39B8C","5C564C","918A7C","746E62"])
	var moss:PackedStringArray=PackedStringArray(["4A5C38","3E4A2C","5A6840","54643A"])
	var lichen:PackedStringArray=PackedStringArray(["8A9060","7A8458","9AA070"])
	var x:float=0.0
	var y:float=0.0
	var z:float=0.0
	var w:float=0.0
	var h:float=0.0
	var d:float=0.0
	var gap:float=0.42
	m.box(Vector3(0.0,0.03,0.0),Vector3(4.04,0.06,0.62),"5A5348")
	m.box(Vector3(-1.40,0.055,0.04),Vector3(0.50,0.04,0.28),"6A6458")
	m.box(Vector3(1.36,0.052,-0.03),Vector3(0.46,0.038,0.26),"4E4940")
	for i:int in range(11):
		x=-1.90+float(i)*0.38
		if absf(x)>gap:
			w=0.34+0.04*float(i%3)
			h=0.16+0.03*float(i%2)
			d=0.50+0.04*float((i+1)%3)
			m.box(Vector3(x,0.06+h*0.5,0.01*float(i%2)-0.005),Vector3(w,h,d),_hex_pick(stone,i))
	for i:int in range(10):
		x=-1.82+float(i)*0.40
		if absf(x)>gap+0.04:
			w=0.30+0.05*float((i+1)%3)
			h=0.14+0.025*float(i%3)
			d=0.46+0.03*float(i%2)
			y=0.28+h*0.5
			m.box(Vector3(x+0.03,y,0.012*float(i%2)-0.008),Vector3(w,h,d),_hex_pick(stone,i+3))
	for i:int in range(11):
		x=-1.88+float(i)*0.37
		if absf(x)>gap:
			w=0.28+0.04*float(i%4)
			h=0.13+0.02*float((i+2)%3)
			d=0.44+0.03*float(i%3)
			y=0.46+h*0.5
			m.box(Vector3(x-0.02,y,-0.01+0.01*float(i%2)),Vector3(w,h,d),_hex_pick(stone,i+5))
	for i:int in range(10):
		x=-1.78+float(i)*0.39
		if absf(x)>gap+0.02:
			w=0.32+0.03*float(i%3)
			h=0.12+0.02*float(i%2)
			d=0.42+0.025*float((i+1)%3)
			y=0.64+h*0.5
			m.box(Vector3(x+0.015,y,0.008-0.012*float(i%2)),Vector3(w,h,d),_hex_pick(stone,i+1))
	for i:int in range(9):
		x=-1.70+float(i)*0.42
		if absf(x)>gap+0.06:
			w=0.36+0.04*float(i%2)
			h=0.10+0.015*float(i%3)
			d=0.40+0.02*float(i%2)
			y=0.80+h*0.5
			m.box(Vector3(x,y,0.006*float(i%2)),Vector3(w,h,d),_hex_pick(stone,i+4))
	for i:int in range(12):
		x=-1.92+float(i)*0.35
		if absf(x)>0.50:
			m.box(Vector3(x,0.92,0.0),Vector3(0.30,0.08,0.18),_hex_pick(stone,i+2))
			m.box(Vector3(x+0.04,0.965,0.01),Vector3(0.22,0.03,0.16),_hex_pick(stone,i+6))
	m.box(Vector3(-2.00,0.48,0.0),Vector3(0.10,0.90,0.52),"6B6558")
	m.box(Vector3(2.00,0.48,0.0),Vector3(0.10,0.90,0.52),"7A7468")
	m.box(Vector3(-0.50,0.42,0.0),Vector3(0.12,0.78,0.50),"8A8478")
	m.box(Vector3(0.50,0.42,0.0),Vector3(0.12,0.78,0.50),"7A7468")
	m.box(Vector3(-0.50,0.86,0.0),Vector3(0.16,0.10,0.28),"9A9488")
	m.box(Vector3(0.50,0.86,0.0),Vector3(0.16,0.10,0.28),"A39B8C")
	m.box(Vector3(0.0,0.10,-0.78),Vector3(0.46,0.12,0.28),"8A8478")
	m.box(Vector3(0.0,0.22,-0.56),Vector3(0.44,0.12,0.26),"7A7468")
	m.box(Vector3(0.0,0.36,-0.36),Vector3(0.42,0.12,0.24),"9A9488")
	m.box(Vector3(0.0,0.52,-0.16),Vector3(0.40,0.12,0.22),"6B6558")
	m.box(Vector3(0.0,0.68,0.0),Vector3(0.44,0.10,0.36),"A39B8C")
	m.box(Vector3(0.0,0.52,0.16),Vector3(0.40,0.12,0.22),"8A8478")
	m.box(Vector3(0.0,0.36,0.36),Vector3(0.42,0.12,0.24),"7A7468")
	m.box(Vector3(0.0,0.22,0.56),Vector3(0.44,0.12,0.26),"9A9488")
	m.box(Vector3(0.0,0.10,0.78),Vector3(0.46,0.12,0.28),"6B6558")
	m.box(Vector3(-0.02,0.165,-0.78),Vector3(0.40,0.03,0.24),"918A7C")
	m.box(Vector3(0.015,0.285,-0.56),Vector3(0.38,0.028,0.22),"746E62")
	m.box(Vector3(-0.01,0.425,-0.36),Vector3(0.36,0.026,0.20),"8A8478")
	m.box(Vector3(0.01,0.585,-0.16),Vector3(0.34,0.024,0.18),"7A7468")
	m.box(Vector3(0.0,0.735,0.0),Vector3(0.38,0.03,0.30),"9A9488")
	m.box(Vector3(-0.012,0.585,0.16),Vector3(0.34,0.024,0.18),"6B6558")
	m.box(Vector3(0.01,0.425,0.36),Vector3(0.36,0.026,0.20),"A39B8C")
	m.box(Vector3(-0.008,0.285,0.56),Vector3(0.38,0.028,0.22),"8A8478")
	m.box(Vector3(0.012,0.165,0.78),Vector3(0.40,0.03,0.24),"7A7468")
	m.box(Vector3(-0.28,0.18,-0.56),Vector3(0.10,0.16,0.18),"5C564C")
	m.box(Vector3(0.28,0.18,0.56),Vector3(0.10,0.16,0.18),"6B6558")
	m.box(Vector3(0.26,0.32,-0.36),Vector3(0.09,0.14,0.16),"7A7468")
	m.box(Vector3(-0.26,0.32,0.36),Vector3(0.09,0.14,0.16),"8A8478")
	for i:int in range(8):
		x=-1.70+float(i)*0.48
		if absf(x)>0.55:
			m.box(Vector3(x,0.20,0.255),Vector3(0.16,0.06,0.02),_hex_pick(moss,i))
			m.box(Vector3(x+0.08,0.50,-0.248),Vector3(0.12,0.05,0.018),_hex_pick(moss,i+1))
	for i:int in range(6):
		x=-1.50+float(i)*0.58
		if absf(x)>0.55:
			m.box(Vector3(x,0.74,0.22),Vector3(0.10,0.04,0.016),_hex_pick(lichen,i))
			m.box(Vector3(x-0.06,0.38,-0.23),Vector3(0.08,0.035,0.014),_hex_pick(lichen,i+2))
	m.box(Vector3(-1.20,0.08,0.32),Vector3(0.22,0.05,0.10),"4A5C38")
	m.box(Vector3(1.28,0.07,-0.30),Vector3(0.20,0.046,0.09),"3E4A2C")
	m.box(Vector3(-0.70,0.06,0.34),Vector3(0.16,0.04,0.08),"5A6840")
	m.box(Vector3(0.72,0.055,-0.33),Vector3(0.14,0.038,0.07),"54643A")
	m.box(Vector3(0.0,0.70,-0.02),Vector3(0.18,0.02,0.12),"5A6840")
	m.box(Vector3(-0.08,0.24,-0.70),Vector3(0.10,0.018,0.08),"4A5C38")
	m.box(Vector3(0.06,0.24,0.70),Vector3(0.09,0.016,0.07),"3E4A2C")
	for k:int in range(5):
		x=-1.60+float(k)*0.80
		if absf(x)>0.6:
			m.rod(Vector3(x,0.90,0.08),Vector3(x+0.04,0.98,0.10),0.008,"3A5424",5)
			m.cone(Vector3(x+0.04,0.98,0.10),Vector3(x+0.05,1.04,0.11),0.016,0.003,"8A9060",5)
	m.box(Vector3(-1.10,0.34,0.26),Vector3(0.06,0.08,0.03),"5C564C")
	m.box(Vector3(1.16,0.52,-0.25),Vector3(0.05,0.07,0.028),"6B6558")
	m.box(Vector3(-0.86,0.60,0.24),Vector3(0.07,0.05,0.022),"746E62")
	m.box(Vector3(1.44,0.28,0.25),Vector3(0.08,0.06,0.02),"4A5C38")
	m.tri(Vector3(-1.96,0.06,0.28),Vector3(-1.70,0.06,0.30),Vector3(-1.84,0.14,0.26),"6B6558")
	m.tri(Vector3(1.72,0.06,-0.28),Vector3(1.98,0.06,-0.30),Vector3(1.86,0.13,-0.26),"7A7468")
	m.box(Vector3(-0.50,0.20,-0.28),Vector3(0.08,0.10,0.06),"8A8478")
	m.box(Vector3(0.50,0.20,0.28),Vector3(0.08,0.10,0.06),"7A7468")
	m.box(Vector3(-0.50,0.48,-0.27),Vector3(0.07,0.08,0.05),"9A9488")
	m.box(Vector3(0.50,0.48,0.27),Vector3(0.07,0.08,0.05),"6B6558")
	for j:int in range(4):
		m.box(Vector3(-1.40+float(j)*0.18,0.90,0.0),Vector3(0.04,0.05,0.20),_hex_pick(stone,j+7))
		m.box(Vector3(0.86+float(j)*0.18,0.90,0.0),Vector3(0.04,0.05,0.20),_hex_pick(stone,j+2))
