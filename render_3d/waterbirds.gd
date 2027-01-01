extends RefCounted

const J:=preload("res://render_3d/joinery.gd")

static func heron(m:J)->void:
	var grey:String="8A8E88"
	var grey_dk:String="6C716C"
	var grey_lt:String="A4A8A2"
	var grey_mid:String="7A807A"
	var black:String="1E1E1C"
	var ink:String="2C2C28"
	var side:float=0.0
	var zf:float=0.0
	var yf:float=0.0
	m.box(Vector3(0.000,0.575,0.010),Vector3(0.198,0.168,0.355),grey)
	m.box(Vector3(0.000,0.548,0.028),Vector3(0.168,0.118,0.292),grey_lt)
	m.box(Vector3(0.000,0.612,0.006),Vector3(0.176,0.072,0.318),grey_dk)
	m.cone(Vector3(0.000,0.568,0.168),Vector3(0.000,0.548,0.248),0.078,0.042,grey_lt,8)
	m.cone(Vector3(0.000,0.582,-0.148),Vector3(0.000,0.562,-0.248),0.072,0.028,grey_dk,8)
	m.box(Vector3(0.000,0.528,0.018),Vector3(0.142,0.048,0.248),grey_mid)
	m.box(Vector3(-0.108,0.572,0.012),Vector3(0.042,0.118,0.268),grey_dk)
	m.box(Vector3(0.108,0.572,0.012),Vector3(0.042,0.118,0.268),grey_dk)
	m.box(Vector3(-0.118,0.548,-0.028),Vector3(0.028,0.078,0.188),grey_mid)
	m.box(Vector3(0.118,0.548,-0.028),Vector3(0.028,0.078,0.188),grey_mid)
	m.box(Vector3(-0.112,0.598,0.048),Vector3(0.024,0.052,0.142),grey_lt)
	m.box(Vector3(0.112,0.598,0.048),Vector3(0.024,0.052,0.142),grey_lt)
	for i:int in range(5):
		zf=-0.168-float(i)*0.018
		yf=0.538-float(i)*0.006
		m.beam(Vector3(-0.092,yf,zf),Vector3(-0.108,yf-0.018,zf-0.072),0.016,ink)
		m.beam(Vector3(0.092,yf,zf),Vector3(0.108,yf-0.018,zf-0.072),0.016,ink)
	m.beam(Vector3(-0.042,0.548,-0.228),Vector3(-0.048,0.528,-0.318),0.018,grey_dk)
	m.beam(Vector3(0.000,0.552,-0.232),Vector3(0.000,0.530,-0.328),0.020,grey_mid)
	m.beam(Vector3(0.042,0.548,-0.228),Vector3(0.048,0.528,-0.318),0.018,grey_dk)
	m.tri(Vector3(-0.028,0.542,-0.308),Vector3(0.000,0.538,-0.338),Vector3(0.028,0.542,-0.308),grey_dk)
	m.box(Vector3(-0.072,0.548,0.118),Vector3(0.018,0.062,0.048),black)
	m.box(Vector3(0.072,0.548,0.118),Vector3(0.018,0.062,0.048),black)
	m.box(Vector3(-0.062,0.612,0.092),Vector3(0.028,0.048,0.062),grey_lt)
	m.box(Vector3(0.062,0.612,0.092),Vector3(0.028,0.048,0.062),grey_lt)
	m.beam(Vector3(-0.078,0.628,0.072),Vector3(-0.092,0.608,-0.048),0.014,grey_mid)
	m.beam(Vector3(0.078,0.628,0.072),Vector3(0.092,0.608,-0.048),0.014,grey_mid)
	for i:int in range(4):
		side=-1.0 if i<2 else 1.0
		zf=0.042-float(i%2)*0.048
		m.box(Vector3(side*0.086,0.532,zf),Vector3(0.012,0.042,0.018),ink)

static func heron_legs(m:J)->void:
	var grey_dk:String="6C716C"
	var grey_mid:String="7A807A"
	var leg:String="B8A06A"
	var leg_dk:String="9A8454"
	m.rod(Vector3(-0.058,0.012,0.028),Vector3(-0.058,0.012,0.092),0.007,leg,6)
	m.rod(Vector3(-0.058,0.012,0.028),Vector3(-0.092,0.011,0.078),0.006,leg,6)
	m.rod(Vector3(-0.058,0.012,0.028),Vector3(-0.028,0.011,0.076),0.006,leg,6)
	m.rod(Vector3(-0.058,0.012,0.028),Vector3(-0.062,0.011,-0.018),0.0055,leg_dk,6)
	m.rod(Vector3(0.058,0.012,0.012),Vector3(0.058,0.012,0.076),0.007,leg,6)
	m.rod(Vector3(0.058,0.012,0.012),Vector3(0.024,0.011,0.062),0.006,leg,6)
	m.rod(Vector3(0.058,0.012,0.012),Vector3(0.092,0.011,0.060),0.006,leg,6)
	m.rod(Vector3(0.058,0.012,0.012),Vector3(0.062,0.011,-0.034),0.0055,leg_dk,6)
	m.rod(Vector3(-0.056,0.068,0.018),Vector3(-0.058,0.014,0.028),0.011,leg,7)
	m.rod(Vector3(0.056,0.068,0.002),Vector3(0.058,0.014,0.012),0.011,leg,7)
	m.cone(Vector3(-0.054,0.255,0.042),Vector3(-0.056,0.072,0.018),0.016,0.012,leg_dk,7)
	m.cone(Vector3(0.054,0.255,0.026),Vector3(0.056,0.072,0.002),0.016,0.012,leg_dk,7)
	m.cone(Vector3(-0.048,0.492,0.028),Vector3(-0.054,0.258,0.042),0.028,0.017,grey_mid,7)
	m.cone(Vector3(0.048,0.492,0.012),Vector3(0.054,0.258,0.026),0.028,0.017,grey_mid,7)
	m.box(Vector3(-0.050,0.268,0.040),Vector3(0.034,0.028,0.036),grey_dk)
	m.box(Vector3(0.050,0.268,0.024),Vector3(0.034,0.028,0.036),grey_dk)

static func heron_neck(m:J)->void:
	var white:String="E8E4D6"
	var cream:String="F0EBDC"
	var ink:String="2C2C28"
	m.cone(Vector3(0.000,0.612,0.168),Vector3(0.000,0.688,0.092),0.052,0.040,white,8)
	m.cone(Vector3(0.000,0.688,0.092),Vector3(0.000,0.768,0.018),0.040,0.034,cream,8)
	m.cone(Vector3(0.000,0.768,0.018),Vector3(0.000,0.848,-0.012),0.034,0.030,white,8)
	m.cone(Vector3(0.000,0.848,-0.012),Vector3(0.000,0.928,0.028),0.030,0.028,cream,8)
	m.cone(Vector3(0.000,0.928,0.028),Vector3(0.000,0.992,0.078),0.028,0.032,white,8)
	m.beam(Vector3(-0.018,0.648,0.128),Vector3(-0.016,0.728,0.048),0.008,ink)
	m.beam(Vector3(0.018,0.648,0.128),Vector3(0.016,0.728,0.048),0.008,ink)
	m.beam(Vector3(-0.014,0.748,0.028),Vector3(-0.012,0.828,-0.002),0.007,ink)
	m.beam(Vector3(0.014,0.748,0.028),Vector3(0.012,0.828,-0.002),0.007,ink)
	m.beam(Vector3(0.000,0.808,0.008),Vector3(0.000,0.888,0.018),0.007,ink)

static func heron_head(m:J)->void:
	var white:String="E8E4D6"
	var cream:String="F0EBDC"
	var black:String="1E1E1C"
	var ink:String="2C2C28"
	var beak:String="C9A44A"
	var beak_dk:String="A88838"
	var beak_tip:String="3A3428"
	var iris:String="D4B43A"
	var pupil:String="1A1814"
	m.box(Vector3(0.000,1.018,0.108),Vector3(0.078,0.062,0.092),white)
	m.box(Vector3(0.000,1.042,0.102),Vector3(0.068,0.028,0.078),cream)
	m.box(Vector3(0.000,1.048,0.078),Vector3(0.062,0.018,0.072),black)
	m.box(Vector3(-0.028,1.018,0.128),Vector3(0.022,0.036,0.048),white)
	m.box(Vector3(0.028,1.018,0.128),Vector3(0.022,0.036,0.048),white)
	m.beam(Vector3(-0.032,1.028,0.092),Vector3(-0.018,1.022,0.148),0.010,black)
	m.beam(Vector3(0.032,1.028,0.092),Vector3(0.018,1.022,0.148),0.010,black)
	m.box(Vector3(-0.038,1.016,0.118),Vector3(0.012,0.016,0.016),iris)
	m.box(Vector3(0.038,1.016,0.118),Vector3(0.012,0.016,0.016),iris)
	m.box(Vector3(-0.042,1.016,0.122),Vector3(0.007,0.009,0.009),pupil)
	m.box(Vector3(0.042,1.016,0.122),Vector3(0.007,0.009,0.009),pupil)
	m.cone(Vector3(0.000,1.012,0.148),Vector3(0.000,0.998,0.292),0.016,0.0035,beak,7)
	m.cone(Vector3(0.000,1.002,0.152),Vector3(0.000,0.994,0.268),0.011,0.003,beak_dk,6)
	m.beam(Vector3(0.000,1.018,0.158),Vector3(0.000,1.006,0.278),0.006,beak)
	m.cone(Vector3(0.000,0.998,0.278),Vector3(0.000,0.994,0.298),0.004,0.0018,beak_tip,6)
	m.rod(Vector3(0.000,1.052,0.062),Vector3(-0.012,1.078,-0.018),0.0045,black,5)
	m.rod(Vector3(0.000,1.054,0.058),Vector3(0.010,1.086,-0.028),0.0042,ink,5)
	m.rod(Vector3(0.000,1.050,0.054),Vector3(0.002,1.072,-0.042),0.0038,black,5)
	m.tri(Vector3(-0.008,1.048,0.048),Vector3(-0.018,1.082,-0.022),Vector3(0.004,1.052,0.042),black)
	m.tri(Vector3(0.006,1.050,0.046),Vector3(0.016,1.090,-0.032),Vector3(-0.002,1.054,0.040),ink)

static func mallard_hen(m:J)->void:
	mallard(m,true)

static func mallard(m:J,hen:bool=false)->void:
	var green:String="1F6B3C"
	var green_dk:String="14532C"
	var green_lt:String="2E8A4A"
	var yellow:String="D4B84A"
	var yellow_dk:String="B89838"
	var nail:String="2A2820"
	var white:String="EDE8DA"
	var cream:String="F2EEE2"
	var chestnut:String="7C3C2A"
	var chest_dk:String="623024"
	var grey:String="8E8A82"
	var grey_lt:String="A8A49C"
	var grey_dk:String="6E6A64"
	var black:String="242220"
	var spec:String="2A4A78"
	var spec_lt:String="3A5E92"
	var iris:String="3A2A18"
	if hen:
		green="B68C57"
		green_lt="D3AC70"
		green_dk="815C3C"
		chestnut="AB7949"
		chest_dk="87623D"
		grey="996F44"
		grey_lt="CFA366"
		grey_dk="634631"
		yellow="C77C37"
		yellow_dk="774426"
		cream="B58B54"
	var side:float=0.0
	var zf:float=0.0
	m.box(Vector3(0.000,0.042,0.000),Vector3(0.168,0.108,0.368),grey)
	m.box(Vector3(0.000,0.028,0.008),Vector3(0.148,0.072,0.328),grey_lt)
	m.box(Vector3(0.000,0.078,0.004),Vector3(0.142,0.048,0.312),grey_dk)
	m.cone(Vector3(0.000,0.048,0.168),Vector3(0.000,0.062,0.228),0.072,0.048,chestnut,8)
	m.box(Vector3(0.000,0.058,0.148),Vector3(0.128,0.078,0.092),chestnut)
	m.box(Vector3(0.000,0.042,0.168),Vector3(0.108,0.052,0.062),chest_dk)
	m.cone(Vector3(0.000,0.052,-0.168),Vector3(0.000,0.062,-0.248),0.062,0.028,black,8)
	m.box(Vector3(0.000,0.058,-0.188),Vector3(0.092,0.048,0.072),black)
	m.box(Vector3(-0.092,0.048,0.004),Vector3(0.028,0.072,0.248),grey_dk)
	m.box(Vector3(0.092,0.048,0.004),Vector3(0.028,0.072,0.248),grey_dk)
	m.box(Vector3(-0.102,0.042,-0.012),Vector3(0.018,0.048,0.168),grey)
	m.box(Vector3(0.102,0.042,-0.012),Vector3(0.018,0.048,0.168),grey)
	m.box(Vector3(-0.108,0.052,-0.028),Vector3(0.014,0.028,0.072),spec)
	m.box(Vector3(0.108,0.052,-0.028),Vector3(0.014,0.028,0.072),spec)
	m.box(Vector3(-0.112,0.052,-0.028),Vector3(0.008,0.032,0.078),spec_lt)
	m.box(Vector3(0.112,0.052,-0.028),Vector3(0.008,0.032,0.078),spec_lt)
	m.box(Vector3(-0.110,0.068,-0.028),Vector3(0.010,0.008,0.076),white)
	m.box(Vector3(0.110,0.068,-0.028),Vector3(0.010,0.008,0.076),white)
	m.box(Vector3(-0.110,0.036,-0.028),Vector3(0.010,0.008,0.076),white)
	m.box(Vector3(0.110,0.036,-0.028),Vector3(0.010,0.008,0.076),white)
	for i:int in range(6):
		zf=-0.072+float(i)*0.028
		m.beam(Vector3(-0.078,0.072,zf),Vector3(-0.108,0.058,zf-0.018),0.010,grey_lt)
		m.beam(Vector3(0.078,0.072,zf),Vector3(0.108,0.058,zf-0.018),0.010,grey_lt)
	for i:int in range(5):
		zf=-0.048+float(i)*0.032
		m.box(Vector3(-0.072,0.038,zf),Vector3(0.010,0.006,0.018),grey_dk)
		m.box(Vector3(0.072,0.038,zf),Vector3(0.010,0.006,0.018),grey_dk)
	m.beam(Vector3(-0.028,0.072,-0.228),Vector3(-0.032,0.078,-0.292),0.016,black)
	m.beam(Vector3(0.000,0.074,-0.232),Vector3(0.000,0.082,-0.302),0.018,black)
	m.beam(Vector3(0.028,0.072,-0.228),Vector3(0.032,0.078,-0.292),0.016,black)
	if not hen:m.cone(Vector3(-0.012,0.078,-0.278),Vector3(-0.018,0.108,-0.292),0.010,0.004,black,6)
	if not hen:m.cone(Vector3(0.012,0.078,-0.278),Vector3(0.018,0.108,-0.292),0.010,0.004,black,6)
	m.tri(Vector3(-0.022,0.070,-0.288),Vector3(0.000,0.074,-0.312),Vector3(0.022,0.070,-0.288),black)
	m.box(Vector3(-0.048,0.068,-0.208),Vector3(0.028,0.022,0.036),white)
	m.box(Vector3(0.048,0.068,-0.208),Vector3(0.028,0.022,0.036),white)
	m.cone(Vector3(0.000,0.092,0.168),Vector3(0.000,0.128,0.188),0.038,0.032,chestnut if hen else white,8)
	m.box(Vector3(0.000,0.118,0.178),Vector3(0.072,0.018,0.048),cream)
	m.cone(Vector3(0.000,0.132,0.188),Vector3(0.000,0.168,0.198),0.034,0.042,green,8)
	m.box(Vector3(0.000,0.178,0.198),Vector3(0.078,0.062,0.078),green)
	m.box(Vector3(0.000,0.198,0.192),Vector3(0.062,0.028,0.062),green_lt)
	m.box(Vector3(0.000,0.168,0.188),Vector3(0.068,0.028,0.068),green_dk)
	m.box(Vector3(-0.028,0.178,0.218),Vector3(0.022,0.036,0.028),green_lt)
	m.box(Vector3(0.028,0.178,0.218),Vector3(0.022,0.036,0.028),green_lt)
	m.box(Vector3(-0.036,0.182,0.208),Vector3(0.012,0.014,0.014),iris)
	m.box(Vector3(0.036,0.182,0.208),Vector3(0.012,0.014,0.014),iris)
	m.box(Vector3(-0.040,0.182,0.212),Vector3(0.007,0.008,0.008),black)
	m.box(Vector3(0.040,0.182,0.212),Vector3(0.007,0.008,0.008),black)
	m.cone(Vector3(0.000,0.168,0.232),Vector3(0.000,0.158,0.312),0.022,0.016,yellow,7)
	m.box(Vector3(0.000,0.162,0.268),Vector3(0.038,0.014,0.062),yellow_dk)
	m.box(Vector3(0.000,0.156,0.308),Vector3(0.018,0.008,0.016),nail)
	m.beam(Vector3(-0.016,0.164,0.248),Vector3(-0.018,0.160,0.298),0.005,yellow)
	m.beam(Vector3(0.016,0.164,0.248),Vector3(0.018,0.160,0.298),0.005,yellow)
	m.box(Vector3(0.000,0.088,0.092),Vector3(0.118,0.028,0.072),grey_lt)
	for i:int in range(4):
		side=-1.0 if i<2 else 1.0
		zf=0.018-float(i%2)*0.042
		m.beam(Vector3(side*0.068,0.086,zf),Vector3(side*0.098,0.072,zf-0.028),0.012,grey_dk)
	if hen:
		m.box(Vector3(0,.211,.192),Vector3(.058,.008,.062),grey_dk)
		for sign_x:float in [-1.,1.]:
			m.beam(Vector3(.04*sign_x,.19,.159),Vector3(.04*sign_x,.18,.228),.009,grey_dk)
			for i:int in 8:
				var along:=-.125+i*.036
				var x:=sign_x*(.024+.007*(i%2))
				m.beam(Vector3(x,.103,along),Vector3(x*1.64,.103,along-.016),.008,grey_lt)
				m.beam(Vector3(x,.104,along),Vector3(x*.65,.104,along-.014),.006,chest_dk)

static func duckling(m:J)->void:
	var yellow:String="D4B85A"
	var yellow_lt:String="E4CC78"
	var yellow_dk:String="C4A448"
	var brown:String="8A6A38"
	var brown_dk:String="6A4E28"
	var brown_lt:String="A48448"
	var bill:String="C4A060"
	var bill_dk:String="A88848"
	var nail:String="3A3020"
	var eye:String="2A2418"
	var cream:String="E8D8A0"
	var side:float=0.0
	var zf:float=0.0
	var yf:float=0.0
	m.box(Vector3(0.000,0.032,0.000),Vector3(0.092,0.068,0.138),yellow)
	m.box(Vector3(0.000,0.022,0.004),Vector3(0.078,0.042,0.118),yellow_lt)
	m.box(Vector3(0.000,0.052,0.002),Vector3(0.076,0.032,0.112),brown)
	m.cone(Vector3(0.000,0.034,0.062),Vector3(0.000,0.042,0.092),0.038,0.026,yellow_lt,8)
	m.cone(Vector3(0.000,0.036,-0.062),Vector3(0.000,0.042,-0.092),0.034,0.018,brown_dk,8)
	m.box(Vector3(-0.048,0.034,0.002),Vector3(0.016,0.042,0.092),yellow_dk)
	m.box(Vector3(0.048,0.034,0.002),Vector3(0.016,0.042,0.092),yellow_dk)
	m.box(Vector3(-0.052,0.038,-0.008),Vector3(0.012,0.028,0.062),brown_lt)
	m.box(Vector3(0.052,0.038,-0.008),Vector3(0.012,0.028,0.062),brown_lt)
	for i:int in range(5):
		zf=-0.042+float(i)*0.022
		yf=0.058+float(i%2)*0.004
		m.box(Vector3(0.000,yf,zf),Vector3(0.048,0.012,0.016),brown_dk)
	for i:int in range(4):
		side=-1.0 if i<2 else 1.0
		zf=-0.018+float(i%2)*0.028
		m.box(Vector3(side*0.038,0.048,zf),Vector3(0.014,0.016,0.018),cream)
		m.cone(Vector3(side*0.042,0.028,zf),Vector3(side*0.056,0.022,zf-0.012),0.010,0.004,yellow_lt,5)
	m.beam(Vector3(-0.018,0.042,-0.078),Vector3(-0.022,0.048,-0.108),0.012,brown)
	m.beam(Vector3(0.000,0.044,-0.080),Vector3(0.000,0.052,-0.114),0.014,brown_dk)
	m.beam(Vector3(0.018,0.042,-0.078),Vector3(0.022,0.048,-0.108),0.012,brown)
	m.tri(Vector3(-0.014,0.046,-0.104),Vector3(0.000,0.050,-0.122),Vector3(0.014,0.046,-0.104),brown_lt)
	m.cone(Vector3(0.000,0.058,0.058),Vector3(0.000,0.078,0.068),0.024,0.028,yellow,7)
	m.box(Vector3(0.000,0.092,0.072),Vector3(0.052,0.042,0.052),yellow_lt)
	m.box(Vector3(0.000,0.108,0.068),Vector3(0.044,0.018,0.044),brown)
	m.box(Vector3(0.000,0.098,0.078),Vector3(0.046,0.022,0.028),yellow)
	m.box(Vector3(-0.018,0.092,0.086),Vector3(0.016,0.022,0.018),cream)
	m.box(Vector3(0.018,0.092,0.086),Vector3(0.016,0.022,0.018),cream)
	m.beam(Vector3(-0.022,0.098,0.062),Vector3(-0.016,0.094,0.092),0.006,brown_dk)
	m.beam(Vector3(0.022,0.098,0.062),Vector3(0.016,0.094,0.092),0.006,brown_dk)
	m.box(Vector3(-0.024,0.096,0.082),Vector3(0.010,0.012,0.010),eye)
	m.box(Vector3(0.024,0.096,0.082),Vector3(0.010,0.012,0.010),eye)
	m.box(Vector3(-0.026,0.097,0.086),Vector3(0.005,0.006,0.005),cream)
	m.box(Vector3(0.026,0.097,0.086),Vector3(0.005,0.006,0.005),cream)
	m.cone(Vector3(0.000,0.086,0.094),Vector3(0.000,0.080,0.132),0.014,0.010,bill,6)
	m.box(Vector3(0.000,0.082,0.112),Vector3(0.022,0.008,0.028),bill_dk)
	m.box(Vector3(0.000,0.078,0.130),Vector3(0.010,0.005,0.008),nail)
	m.box(Vector3(0.000,0.062,0.048),Vector3(0.042,0.018,0.028),yellow_dk)
	for i:int in range(6):
		side=-1.0 if i<3 else 1.0
		zf=-0.028+float(i%3)*0.024
		m.cone(Vector3(side*0.028,0.054,zf),Vector3(side*0.036,0.068,zf+0.006),0.008,0.003,yellow_lt,5)
	m.cone(Vector3(0.000,0.112,0.052),Vector3(-0.008,0.128,0.038),0.006,0.002,brown_lt,5)
	m.cone(Vector3(0.000,0.114,0.050),Vector3(0.006,0.130,0.036),0.005,0.002,brown,5)
	m.box(Vector3(-0.034,0.028,0.028),Vector3(0.018,0.016,0.028),yellow)
	m.box(Vector3(0.034,0.028,0.028),Vector3(0.018,0.016,0.028),yellow)
