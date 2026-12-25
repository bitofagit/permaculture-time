extends RefCounted

const J:=preload("res://render_3d/joinery.gd")

static func ruin(m:J)->void:
	_site(m)
	_west_wall(m)
	_east_wall(m)
	_north_wall(m)
	_south_wall(m)
	_quoins(m)
	_passages(m)
	_windows(m)
	_rooms(m)
	_hearth_chimney(m)
	_upper_floor(m)
	_rafters(m)
	_ivy(m)
	_scatter(m)
	_moss(m)

static func _u(a:int,b:int)->float:
	var n:int=a*1103515245+b*12345+1013904223
	n=n&2147483647
	return float(n%10000)/10000.0

static func _pal(cols:Array[String],i:int)->String:
	var n:int=cols.size()
	var k:int=i%n
	if k<0:
		k+=n
	return cols[k]

static func _site(m:J)->void:
	var earth:Array[String]=["5A4A38","4E4032","635240","564636"]
	var flag:Array[String]=["7A7064","6E665C","84786C","756C60"]
	var ix:int=0
	while ix<7:
		var iz:int=0
		while iz<6:
			var cx:float=-4.2+float(ix)*1.4
			var cz:float=-3.15+float(iz)*1.26
			var skip:bool=absf(cx)<1.35 and absf(cz)>2.55
			if not skip:
				var hsh:float=_u(ix+3,iz+9)
				if hsh>0.22:
					var yf:float=0.018+hsh*0.012
					var sx:float=1.18+_u(ix,iz)*0.16
					var sz:float=1.04+_u(iz,ix)*0.14
					m.box(Vector3(cx,yf,cz),Vector3(sx,0.036,sz),_pal(flag,ix+iz*3))
				else:
					m.box(Vector3(cx,0.012,cz),Vector3(1.22,0.024,1.08),_pal(earth,ix+iz))
			iz+=1
		ix+=1
	m.box(Vector3(0.0,0.016,0.0),Vector3(2.28,0.03,6.7),"5C4E40")
	m.box(Vector3(-3.15,0.02,-0.15),Vector3(3.4,0.028,6.4),"534638")
	m.box(Vector3(3.2,0.019,0.2),Vector3(3.3,0.026,6.2),"4F4336")
	m.box(Vector3(0.0,0.022,3.72),Vector3(2.42,0.04,0.52),"8A7E70")
	m.box(Vector3(0.0,0.022,-3.72),Vector3(2.42,0.04,0.52),"84786A")
	m.box(Vector3(-1.42,0.03,3.78),Vector3(0.28,0.05,0.46),"6E665C")
	m.box(Vector3(1.42,0.03,3.78),Vector3(0.28,0.05,0.46),"756C60")
	m.box(Vector3(-1.42,0.03,-3.78),Vector3(0.28,0.05,0.46),"6A6258")
	m.box(Vector3(1.42,0.03,-3.78),Vector3(0.28,0.05,0.46),"7A7064")

static func _stack_block(m:J,cx:float,cz:float,sx:float,sz:float,y0:float,y1:float,seed:int,cols:Array[String])->void:
	var y:float=y0
	var course:int=0
	while y<y1-0.03:
		var h:float=0.30+_u(seed,course)*0.11
		if y+h>y1:
			h=y1-y
		if h<0.05:
			break
		var jx:float=(_u(seed+2,course+11)-0.5)*0.05
		var jz:float=(_u(seed+5,course+19)-0.5)*0.05
		var swell:float=0.02 if course%2==0 else 0.0
		m.box(Vector3(cx+jx,y+h*0.5,cz+jz),Vector3(sx+swell,h,sz+swell),_pal(cols,seed+course*3))
		y+=h-0.018
		course+=1

static func _cap_rubble(m:J,cx:float,cz:float,sx:float,sz:float,top:float,seed:int,cols:Array[String])->void:
	var k:int=0
	while k<4:
		var ox:float=(_u(seed,k+40)-0.5)*sx*0.7
		var oz:float=(_u(seed,k+55)-0.5)*sz*0.7
		var hh:float=0.10+_u(seed,k+70)*0.12
		var ww:float=0.18+_u(seed,k+80)*0.16
		var dd:float=0.16+_u(seed,k+90)*0.14
		m.box(Vector3(cx+ox,top+hh*0.35,cz+oz),Vector3(ww,hh,dd),_pal(cols,seed+k))
		k+=1

static func _face_stones_x(m:J,xface:float,zc:float,top:float,seed:int,cols:Array[String],outward:float)->void:
	var k:int=0
	while k<6:
		var fy:float=0.38+float(k)*0.52+_u(seed,k)*0.08
		if fy<top-0.22:
			var fz:float=zc+(_u(seed,k+4)-0.5)*0.55
			var hh:float=0.18+_u(seed,k+8)*0.08
			var dd:float=0.28+_u(seed,k+12)*0.12
			m.box(Vector3(xface+outward*0.045,fy,fz),Vector3(0.09,hh,dd),_pal(cols,seed+k*2))
		k+=1

static func _face_stones_z(m:J,zface:float,xc:float,top:float,seed:int,cols:Array[String],outward:float)->void:
	var k:int=0
	while k<5:
		var fy:float=0.36+float(k)*0.54+_u(seed,k)*0.07
		if fy<top-0.22:
			var fx:float=xc+(_u(seed,k+6)-0.5)*0.5
			var hh:float=0.17+_u(seed,k+9)*0.08
			var ww:float=0.26+_u(seed,k+13)*0.12
			m.box(Vector3(fx,fy,zface+outward*0.045),Vector3(ww,hh,0.09),_pal(cols,seed+k*2))
		k+=1

static func _west_wall(m:J)->void:
	var cols:Array[String]=["8A8178","7A7268","6E675E","9A9084","5C564E","847A70","756C62"]
	var heights:Array[float]=[5.55,6.05,6.55,7.05,6.85,6.25,5.45,5.15]
	var i:int=0
	while i<8:
		var zc:float=-3.5+float(i)*1.0
		var top:float=heights[i]
		var win_g:bool=i==1 or i==6
		var win_u:bool=(i==3 or i==4) and top>5.4
		if win_g:
			_stack_block(m,-4.76,zc,0.50,0.96,0.04,0.92,10+i,cols)
			_stack_block(m,-4.76,zc,0.50,0.96,2.28,top,20+i,cols)
			m.box(Vector3(-4.76,0.98,zc),Vector3(0.56,0.10,0.98),"9A9084")
			m.box(Vector3(-4.78,2.22,zc),Vector3(0.58,0.14,1.04),"6E675E")
		elif win_u:
			_stack_block(m,-4.76,zc,0.50,0.96,0.04,3.72,10+i,cols)
			_stack_block(m,-4.76,zc,0.50,0.96,5.05,top,20+i,cols)
			m.box(Vector3(-4.76,3.78,zc),Vector3(0.56,0.10,0.92),"948A7C")
			m.box(Vector3(-4.78,4.98,zc),Vector3(0.58,0.13,1.00),"6A6258")
		else:
			_stack_block(m,-4.76,zc,0.50,0.96,0.04,top,10+i,cols)
		_face_stones_x(m,-5.0,zc,top,30+i,cols,-1.0)
		_cap_rubble(m,-4.76,zc,0.46,0.90,top,40+i,cols)
		i+=1
	m.box(Vector3(-4.52,1.55,-3.5),Vector3(0.04,2.6,0.88),"6B5E52")
	m.box(Vector3(-4.52,1.62,0.5),Vector3(0.04,2.4,0.86),"65584C")
	m.box(Vector3(-4.51,4.35,-0.5),Vector3(0.035,1.15,0.82),"5E5348")

static func _east_wall(m:J)->void:
	var cols:Array[String]=["7E756A","6F675E","8A8074","5A534C","746C62","918678"]
	var heights:Array[float]=[3.35,2.55,1.85,2.95,3.65,2.15,1.55,2.75]
	var i:int=0
	while i<8:
		var zc:float=-3.5+float(i)*1.0
		var top:float=heights[i]
		var win_g:bool=i==2 and top>2.3
		if win_g:
			_stack_block(m,4.76,zc,0.50,0.96,0.04,0.90,50+i,cols)
			_stack_block(m,4.76,zc,0.50,0.96,2.22,top,60+i,cols)
			m.box(Vector3(4.76,0.96,zc),Vector3(0.56,0.10,0.96),"8E8478")
			m.box(Vector3(4.80,2.16,zc),Vector3(0.54,0.12,1.00),"655C54")
		else:
			_stack_block(m,4.76,zc,0.50,0.96,0.04,top,50+i,cols)
		_face_stones_x(m,5.0,zc,top,70+i,cols,1.0)
		_cap_rubble(m,4.76,zc,0.46,0.90,top,80+i,cols)
		i+=1
	m.box(Vector3(4.52,1.35,-2.5),Vector3(0.04,2.1,0.84),"5C534A")
	m.box(Vector3(4.85,0.55,1.5),Vector3(0.22,0.28,0.42),"6A6258")
	m.box(Vector3(5.18,0.16,2.35),Vector3(0.38,0.22,0.30),"746C62")
	m.box(Vector3(5.42,0.12,0.85),Vector3(0.32,0.18,0.28),"5E564E")

static func _north_wall(m:J)->void:
	var cols:Array[String]=["868076","746C64","948A7E","5E5850","7C746A","6A625A"]
	var left_h:Array[float]=[5.25,4.85,5.55]
	var right_h:Array[float]=[4.65,3.95,4.35]
	var i:int=0
	while i<3:
		var xc:float=-4.15+float(i)*1.15
		var top:float=left_h[i]
		var win_g:bool=i==1
		if win_g:
			_stack_block(m,xc,-3.76,1.08,0.50,0.04,0.94,90+i,cols)
			_stack_block(m,xc,-3.76,1.08,0.50,2.26,top,100+i,cols)
			m.box(Vector3(xc,-3.76,0.99),Vector3(1.10,0.10,0.56),"908678")
			m.box(Vector3(xc,-3.80,2.20),Vector3(1.16,0.13,0.58),"655C54")
		else:
			_stack_block(m,xc,-3.76,1.08,0.50,0.04,top,90+i,cols)
		_face_stones_z(m,-4.0,xc,top,110+i,cols,-1.0)
		_cap_rubble(m,xc,-3.76,1.00,0.46,top,120+i,cols)
		i+=1
	i=0
	while i<3:
		var xc2:float=1.85+float(i)*1.15
		var top2:float=right_h[i]
		var win_u:bool=i==1 and top2>3.7
		if win_u:
			_stack_block(m,xc2,-3.76,1.08,0.50,0.04,top2,130+i,cols)
		else:
			_stack_block(m,xc2,-3.76,1.08,0.50,0.04,top2,130+i,cols)
		_face_stones_z(m,-4.0,xc2,top2,140+i,cols,-1.0)
		_cap_rubble(m,xc2,-3.76,1.00,0.46,top2,150+i,cols)
		i+=1
	_stack_block(m,-1.55,-3.76,0.52,0.50,2.78,4.95,160,cols)
	_stack_block(m,1.55,-3.76,0.52,0.50,2.78,4.55,161,cols)
	m.box(Vector3(-3.0,-3.52,1.48),Vector3(0.86,2.35,0.04),"5F564C")
	m.box(Vector3(3.0,-3.52,1.42),Vector3(0.84,2.15,0.04),"5A5248")

static func _south_wall(m:J)->void:
	var cols:Array[String]=["80786C","6C645C","8C8276","58524A","746C62","9A9084"]
	var left_h:Array[float]=[4.75,5.15,4.35]
	var right_h:Array[float]=[3.55,2.85,3.25]
	var i:int=0
	while i<3:
		var xc:float=-4.15+float(i)*1.15
		var top:float=left_h[i]
		var win_g:bool=i==0
		if win_g:
			_stack_block(m,xc,3.76,1.08,0.50,0.04,0.93,170+i,cols)
			_stack_block(m,xc,3.76,1.08,0.50,2.24,top,180+i,cols)
			m.box(Vector3(xc,3.76,0.98),Vector3(1.08,0.10,0.56),"8E8478")
			m.box(Vector3(xc,3.80,2.18),Vector3(1.14,0.13,0.58),"625A52")
		else:
			_stack_block(m,xc,3.76,1.08,0.50,0.04,top,170+i,cols)
		_face_stones_z(m,4.0,xc,top,190+i,cols,1.0)
		_cap_rubble(m,xc,3.76,1.00,0.46,top,200+i,cols)
		i+=1
	i=0
	while i<3:
		var xc2:float=1.85+float(i)*1.15
		var top2:float=right_h[i]
		_stack_block(m,xc2,3.76,1.08,0.50,0.04,top2,210+i,cols)
		_face_stones_z(m,4.0,xc2,top2,220+i,cols,1.0)
		_cap_rubble(m,xc2,3.76,1.00,0.46,top2,230+i,cols)
		i+=1
	_stack_block(m,-1.55,3.76,0.52,0.50,2.78,4.45,240,cols)
	_stack_block(m,1.55,3.76,0.52,0.50,2.78,3.85,241,cols)
	m.box(Vector3(-3.05,3.52,1.40),Vector3(0.84,2.2,0.04),"5C534A")
	m.box(Vector3(3.05,3.52,1.22),Vector3(0.82,1.85,0.04),"564E46")
	m.box(Vector3(4.55,0.18,4.28),Vector3(0.36,0.24,0.30),"6E665C")
	m.box(Vector3(2.15,0.14,4.42),Vector3(0.30,0.18,0.26),"7A7064")

static func _quoins(m:J)->void:
	var cols:Array[String]=["9A9084","8A8178","7A7268","A3988A"]
	var corners:Array[Vector3]=[Vector3(-4.92,0.0,-3.92),Vector3(-4.92,0.0,3.92),Vector3(4.92,0.0,-3.92),Vector3(4.92,0.0,3.92)]
	var tops:Array[float]=[5.45,5.05,3.25,2.65]
	var c:int=0
	while c<4:
		var y:float=0.08
		var q:int=0
		var base:Vector3=corners[c]
		while y<tops[c]-0.12:
			var h:float=0.32+_u(c,q)*0.06
			var ox:float=0.04 if base.x<0.0 else -0.04
			var oz:float=0.04 if base.z<0.0 else -0.04
			if q%2==0:
				m.box(Vector3(base.x+ox,y+h*0.5,base.z),Vector3(0.28,h,0.42),_pal(cols,c+q))
			else:
				m.box(Vector3(base.x,y+h*0.5,base.z+oz),Vector3(0.42,h,0.28),_pal(cols,c+q+2))
			y+=h-0.02
			q+=1
		c+=1

static func _passages(m:J)->void:
	m.box(Vector3(-1.42,1.35,3.76),Vector3(0.28,2.62,0.54),"7A7268")
	m.box(Vector3(1.42,1.35,3.76),Vector3(0.28,2.62,0.54),"746C62")
	m.box(Vector3(-1.42,1.35,-3.76),Vector3(0.28,2.62,0.54),"756C60")
	m.box(Vector3(1.42,1.35,-3.76),Vector3(0.28,2.62,0.54),"6E665C")
	m.box(Vector3(0.0,2.86,3.76),Vector3(2.92,0.28,0.58),"8A8178")
	m.box(Vector3(0.0,2.86,-3.76),Vector3(2.92,0.28,0.58),"847A70")
	m.box(Vector3(0.0,3.08,3.78),Vector3(2.55,0.12,0.50),"6E675E")
	m.box(Vector3(0.0,3.08,-3.78),Vector3(2.55,0.12,0.50),"6A6258")
	m.box(Vector3(-1.38,2.55,3.52),Vector3(0.16,0.22,0.10),"5C564E")
	m.box(Vector3(1.38,2.55,3.52),Vector3(0.16,0.22,0.10),"5C564E")
	m.box(Vector3(-1.38,2.55,-3.52),Vector3(0.16,0.22,0.10),"58524A")
	m.box(Vector3(1.38,2.55,-3.52),Vector3(0.16,0.22,0.10),"58524A")
	m.rod(Vector3(-1.28,0.08,3.52),Vector3(-1.28,2.62,3.52),0.035,"4A3328",6)
	m.rod(Vector3(1.28,0.08,-3.52),Vector3(1.28,2.58,-3.52),0.032,"4A3328",6)
	m.beam(Vector3(-1.22,2.48,3.50),Vector3(-0.72,2.42,3.50),0.07,"5C4030")
	m.beam(Vector3(1.22,2.46,-3.50),Vector3(0.78,2.38,-3.50),0.07,"4A3328")

static func _windows(m:J)->void:
	m.box(Vector3(-5.06,1.58,-2.5),Vector3(0.08,1.22,0.10),"6E675E")
	m.box(Vector3(-5.06,1.58,2.5),Vector3(0.08,1.22,0.10),"6A6258")
	m.rod(Vector3(-5.04,1.02,-2.5),Vector3(-5.04,2.18,-2.5),0.035,"8A8178",6)
	m.box(Vector3(-5.05,4.38,-0.5),Vector3(0.08,1.12,0.09),"655C54")
	m.box(Vector3(-5.05,4.38,0.5),Vector3(0.08,1.12,0.09),"6E675E")
	m.rod(Vector3(-5.03,3.86,-0.5),Vector3(-5.03,4.92,-0.5),0.03,"847A70",6)
	m.box(Vector3(5.06,1.54,-1.5),Vector3(0.08,1.16,0.10),"655C54")
	m.box(Vector3(-3.0,-4.06,1.58),Vector3(0.10,1.18,0.08),"6A6258")
	m.rod(Vector3(-3.0,-4.04,1.04),Vector3(-3.0,-4.04,2.16),0.032,"8A8178",6)
	m.box(Vector3(-4.15,4.06,1.56),Vector3(0.10,1.08,0.08),"5E564E")
	m.box(Vector3(3.0,3.76,1.48),Vector3(0.10,1.05,0.08),"625A52")
	m.tri(Vector3(-5.08,1.12,-2.72),Vector3(-5.08,1.38,-2.55),Vector3(-5.08,1.08,-2.48),"6A7A62")
	m.tri(Vector3(5.08,1.10,-1.72),Vector3(5.08,1.32,-1.52),Vector3(5.08,1.06,-1.46),"5E6E58")
	m.box(Vector3(-4.70,1.02,-2.5),Vector3(0.22,0.06,0.86),"5A534C")
	m.box(Vector3(-4.70,1.00,2.5),Vector3(0.22,0.06,0.86),"564E46")
	m.box(Vector3(4.70,1.00,-1.5),Vector3(0.22,0.06,0.84),"524A42")

static func _rooms(m:J)->void:
	var cols:Array[String]=["7A7268","6E675E","847A70","5C564E","756C62"]
	_stack_block(m,-1.62,-2.35,0.28,2.15,0.04,2.85,300,cols)
	_stack_block(m,-1.62,2.15,0.28,2.05,0.04,2.35,301,cols)
	_stack_block(m,-1.62,-0.15,0.28,0.72,0.04,1.15,302,cols)
	_stack_block(m,1.62,-2.25,0.28,2.25,0.04,2.15,303,cols)
	_stack_block(m,1.62,2.05,0.28,2.15,0.04,1.75,304,cols)
	_stack_block(m,1.62,-0.05,0.28,0.68,0.04,0.95,305,cols)
	m.box(Vector3(-1.62,2.18,-0.85),Vector3(0.32,0.16,0.92),"8A8178")
	m.box(Vector3(1.62,1.92,-0.75),Vector3(0.32,0.14,0.88),"847A70")
	m.box(Vector3(-1.48,1.05,-0.85),Vector3(0.08,1.95,0.12),"6A5A48")
	m.box(Vector3(-1.48,1.05,0.55),Vector3(0.08,1.85,0.12),"5C4C3C")
	m.box(Vector3(1.48,0.92,-0.75),Vector3(0.08,1.72,0.12),"5A4A3A")
	_stack_block(m,-3.15,0.05,2.55,0.26,0.04,1.65,310,cols)
	_stack_block(m,3.20,-0.85,2.45,0.26,0.04,1.35,311,cols)
	m.box(Vector3(-3.2,0.08,-2.4),Vector3(2.6,0.05,2.3),"6A5C4C")
	m.box(Vector3(-3.15,0.07,2.35),Vector3(2.5,0.046,2.15),"655848")
	m.box(Vector3(3.15,0.075,-2.45),Vector3(2.45,0.048,2.2),"5E5244")
	m.box(Vector3(3.2,0.07,2.2),Vector3(2.4,0.044,2.05),"5A4E42")
	m.box(Vector3(-4.42,1.55,-2.4),Vector3(0.05,2.4,2.1),"6B5E52")
	m.box(Vector3(-4.42,1.48,2.35),Vector3(0.05,2.2,2.0),"65584C")
	m.box(Vector3(4.42,1.15,-2.35),Vector3(0.05,1.85,2.05),"5A5248")
	m.box(Vector3(-3.15,1.22,0.22),Vector3(2.3,0.04,0.05),"5E5348")
	var step:int=0
	while step<5:
		var sy:float=0.12+float(step)*0.22
		var sz:float=-2.85+float(step)*0.28
		var sw:float=0.72-float(step)*0.04
		m.box(Vector3(2.55,sy,sz),Vector3(sw,0.16,0.30),_pal(cols,step+4))
		step+=1
	m.beam(Vector3(2.18,0.18,-2.95),Vector3(2.18,1.22,-1.55),0.08,"5C4030")
	m.beam(Vector3(2.92,0.18,-2.95),Vector3(2.92,1.18,-1.58),0.08,"4A3328")
	m.box(Vector3(-3.55,0.42,-3.15),Vector3(1.15,0.72,0.42),"6E5A46")
	m.box(Vector3(-3.55,0.82,-3.15),Vector3(1.22,0.08,0.48),"5C4A38")
	m.box(Vector3(3.45,0.28,3.05),Vector3(0.85,0.42,0.55),"655848")
	m.cone(Vector3(-2.35,0.04,-3.15),Vector3(-2.35,0.38,-3.15),0.16,0.12,"6A6258",7)
	m.cone(Vector3(2.85,0.04,2.85),Vector3(2.85,0.32,2.85),0.14,0.10,"625A50",7)

static func _hearth_chimney(m:J)->void:
	var cols:Array[String]=["6A6258","5C564E","4A433C","746C62","3E3832"]
	m.box(Vector3(-4.18,0.06,0.15),Vector3(1.15,0.10,1.55),"7A7064")
	m.box(Vector3(-4.22,0.10,0.15),Vector3(0.95,0.06,1.28),"5A4A3C")
	m.box(Vector3(-4.48,0.85,0.15),Vector3(0.42,1.55,1.42),"4A433C")
	m.box(Vector3(-4.28,0.78,0.15),Vector3(0.18,1.35,1.05),"2A2420")
	m.box(Vector3(-4.18,0.72,-0.48),Vector3(0.55,1.28,0.22),"6E675E")
	m.box(Vector3(-4.18,0.72,0.78),Vector3(0.55,1.28,0.22),"6A6258")
	m.box(Vector3(-4.16,1.48,0.15),Vector3(0.62,0.22,1.52),"8A8178")
	m.beam(Vector3(-4.05,1.62,-0.62),Vector3(-4.05,1.62,0.92),0.14,"5C4030")
	m.box(Vector3(-4.20,0.22,0.15),Vector3(0.55,0.08,0.85),"3A342E")
	m.box(Vector3(-4.32,0.28,0.12),Vector3(0.28,0.10,0.42),"2A2420")
	m.cone(Vector3(-4.30,0.18,-0.05),Vector3(-4.22,0.42,0.02),0.05,0.02,"3A2A22",5)
	m.box(Vector3(-4.55,1.85,0.15),Vector3(0.62,0.55,1.62),"5C564E")
	m.box(Vector3(-4.52,2.55,0.15),Vector3(0.58,0.85,1.48),"655C54")
	var y:float=3.05
	var course:int=0
	while y<7.35:
		var h:float=0.34+_u(400,course)*0.08
		var jx:float=(_u(401,course)-0.5)*0.04
		var jz:float=(_u(402,course)-0.5)*0.05
		var sx:float=0.72-float(course)*0.012
		var sz:float=1.22-float(course)*0.018
		if sx<0.52:
			sx=0.52
		if sz<0.78:
			sz=0.78
		m.box(Vector3(-4.78+jx,y+h*0.5,0.15+jz),Vector3(sx,h,sz),_pal(cols,course+2))
		y+=h-0.016
		course+=1
	m.box(Vector3(-4.78,7.48,0.15),Vector3(0.62,0.16,0.88),"4A433C")
	m.box(Vector3(-4.78,7.62,0.15),Vector3(0.70,0.10,0.96),"3E3832")
	m.cone(Vector3(-4.78,7.66,-0.08),Vector3(-4.78,8.12,-0.10),0.13,0.10,"5A4034",8)
	m.cone(Vector3(-4.76,7.66,0.38),Vector3(-4.70,7.92,0.42),0.12,0.08,"4A342C",8)
	m.box(Vector3(-4.42,3.55,0.15),Vector3(0.08,1.4,0.95),"3A342E")
	m.box(Vector3(-4.40,5.15,0.15),Vector3(0.07,1.2,0.88),"342E28")
	m.tri(Vector3(-4.08,0.55,-0.22),Vector3(-4.08,1.15,0.15),Vector3(-4.08,0.48,0.42),"2A2420")
	m.box(Vector3(-3.55,0.05,0.15),Vector3(0.55,0.04,1.15),"4A4036")

static func _upper_floor(m:J)->void:
	var wood:Array[String]=["5C4030","4A3328","6B4A38","534028"]
	var zlist:Array[float]=[-3.15,-2.35,-1.55,-0.75,0.05,0.85,1.65,2.45,3.15]
	var i:int=0
	while i<zlist.size():
		var zc:float=zlist[i]
		var keep:bool=_u(500,i)>0.18
		if keep:
			var yj:float=3.10+_u(501,i)*0.04
			var x0:float=-4.48
			var x1:float=4.42
			if i==2 or i==6:
				x1=1.15
			if i==4:
				x0=-1.05
			m.beam(Vector3(x0,yj,zc),Vector3(x1,yj-0.04,zc),0.12,_pal(wood,i))
			m.box(Vector3(-4.42,yj-0.02,zc),Vector3(0.16,0.14,0.16),"6E675E")
			m.box(Vector3(4.38,yj-0.04,zc),Vector3(0.16,0.14,0.16),"655C54")
		i+=1
	var b:int=0
	while b<8:
		var bz:float=-3.05+float(b)*0.42
		var bx:float=-3.15+_u(510,b)*0.2
		if _u(511,b)>0.25:
			m.box(Vector3(bx,3.20,bz),Vector3(2.35,0.05,0.36),_pal(wood,b+1))
		b+=1
	m.box(Vector3(-3.05,3.22,1.85),Vector3(2.15,0.048,1.15),"5A4030")
	m.beam(Vector3(-2.4,3.18,-0.4),Vector3(-0.2,2.15,0.55),0.10,"4A3328")
	m.beam(Vector3(-1.8,3.16,1.1),Vector3(0.4,1.85,1.65),0.09,"5C4030")
	m.box(Vector3(-3.2,4.55,-2.4),Vector3(2.2,0.04,0.05),"5A5248")
	_stack_block(m,-4.76,-2.5,0.46,0.90,3.28,5.95,520,["7A7268","6E675E","847A70"])
	m.box(Vector3(-1.62,3.85,-2.2),Vector3(0.26,1.35,1.85),"6E675E")
	m.box(Vector3(-1.62,4.55,-2.2),Vector3(0.22,0.18,1.55),"7A7268")
	m.box(Vector3(1.62,3.55,1.9),Vector3(0.26,0.85,1.45),"655C54")
	m.box(Vector3(-3.15,3.55,0.05),Vector3(2.15,0.85,0.24),"6A6258")
	m.box(Vector3(-4.50,4.15,-0.5),Vector3(0.04,1.05,0.78),"5C534A")
	m.box(Vector3(-4.50,4.15,0.5),Vector3(0.04,1.05,0.78),"585048")
	m.beam(Vector3(-4.4,5.55,-3.4),Vector3(-4.4,5.85,3.3),0.14,"5C4030")
	m.beam(Vector3(-3.6,6.55,-0.2),Vector3(-4.5,6.85,0.15),0.11,"4A3328")
	m.box(Vector3(-4.55,6.15,0.0),Vector3(0.42,0.55,0.85),"6E675E")
	m.tri(Vector3(-4.48,5.95,-0.55),Vector3(-4.48,6.85,0.0),Vector3(-4.48,5.95,0.55),"655C54")

static func _rafters(m:J)->void:
	var wood:Array[String]=["5C4030","4A3328","6B4A38","3E2C22"]
	var i:int=0
	while i<9:
		var x:float=-4.0+float(i)*1.0
		if absf(x)>1.35:
			var sag:float=_u(600,i)*0.18
			var reach:float=0.62+_u(601,i)*0.22
			if _u(602,i)>0.12:
				m.beam(Vector3(x,3.12,-3.62),Vector3(x+(_u(603,i)-0.5)*0.08,2.92-sag,-3.62-reach),0.11,_pal(wood,i))
			if _u(604,i)>0.22:
				m.beam(Vector3(x,3.10,3.62),Vector3(x+(_u(605,i)-0.5)*0.08,2.88-sag,3.62+reach),0.11,_pal(wood,i+3))
		i+=1
	i=0
	while i<6:
		var x2:float=-3.5+float(i)*1.15
		if absf(x2)>1.4 and _u(610,i)>0.28:
			m.beam(Vector3(x2,5.42,-3.58),Vector3(x2,5.18,-4.28),0.10,_pal(wood,i+1))
		if absf(x2)>1.4 and _u(611,i)>0.45:
			m.beam(Vector3(x2,5.28,3.58),Vector3(x2,5.02,4.22),0.10,_pal(wood,i+2))
		i+=1
	m.beam(Vector3(-4.55,3.18,-3.55),Vector3(-4.55,3.05,3.5),0.13,"4A3328")
	m.beam(Vector3(4.52,2.55,-3.4),Vector3(4.52,2.35,2.1),0.12,"5C4030")
	m.beam(Vector3(-2.2,3.08,-3.7),Vector3(-1.55,2.15,-4.35),0.10,"3E2C22")
	m.beam(Vector3(2.4,2.95,3.68),Vector3(3.15,1.55,4.45),0.10,"4A3328")
	m.beam(Vector3(-4.7,6.05,-1.2),Vector3(-5.35,5.72,-1.35),0.10,"5C4030")
	m.beam(Vector3(-4.7,6.15,1.15),Vector3(-5.28,5.85,1.28),0.10,"4A3328")
	m.box(Vector3(-4.76,3.22,0.0),Vector3(0.22,0.12,7.15),"5A4030")
	m.box(Vector3(4.76,2.42,0.0),Vector3(0.20,0.10,5.4),"4A3328")

static func _ivy_leaf(m:J,p:Vector3,yaw:float,col:String)->void:
	var c:float=cos(yaw)
	var s:float=sin(yaw)
	var a:Vector3=p+Vector3(c*0.02,0.07,s*0.02)
	var b:Vector3=p+Vector3(-s*0.06,-0.02,c*0.06)
	var d:Vector3=p+Vector3(s*0.06,-0.03,-c*0.06)
	m.tri(a,b,d,col)

static func _ivy(m:J)->void:
	var leaf:Array[String]=["3D5A32","4A6B38","2F4A28","5A7A40","456334"]
	var stem:Array[String]=["3A4A28","2E3C22","465832"]
	var vines:int=0
	while vines<7:
		var z0:float=-3.4+float(vines)*1.05
		var x0:float=-5.08
		var y:float=0.12
		var k:int=0
		while k<8:
			var y2:float=y+0.42+_u(700+vines,k)*0.12
			var z2:float=z0+(_u(710+vines,k)-0.5)*0.28
			var x2:float=x0-0.02-_u(720+vines,k)*0.04
			m.rod(Vector3(x0,y,z0),Vector3(x2,y2,z2),0.018,_pal(stem,vines+k),5)
			_ivy_leaf(m,Vector3(x2-0.03,y2-0.08,z2),1.2+float(k)*0.4,_pal(leaf,vines+k))
			_ivy_leaf(m,Vector3(x2-0.02,y2+0.04,z2+0.05),2.1+float(k)*0.3,_pal(leaf,vines+k+2))
			x0=x2
			y=y2
			z0=z2
			k+=1
		vines+=1
	var n:int=0
	while n<5:
		var x:float=-3.6+float(n)*0.7
		var yb:float=0.15
		var zb:float=-4.08
		var t:int=0
		while t<6:
			var yb2:float=yb+0.38
			var xb2:float=x+(_u(800+n,t)-0.5)*0.22
			m.rod(Vector3(x,yb,zb),Vector3(xb2,yb2,zb-0.03),0.016,_pal(stem,n+t),5)
			_ivy_leaf(m,Vector3(xb2,yb2-0.06,zb-0.05),0.4+float(t)*0.5,_pal(leaf,n+t))
			x=xb2
			yb=yb2
			t+=1
		n+=1
	var e:int=0
	while e<4:
		var ze:float=-2.8+float(e)*1.6
		m.rod(Vector3(5.08,0.2,ze),Vector3(5.12,1.55+float(e)*0.2,ze+0.25),0.017,"3A4A28",5)
		_ivy_leaf(m,Vector3(5.14,0.85,ze+0.1),-1.1,_pal(leaf,e))
		_ivy_leaf(m,Vector3(5.13,1.25,ze+0.18),-0.6,_pal(leaf,e+2))
		e+=1
	m.rod(Vector3(-4.2,0.2,4.08),Vector3(-3.4,2.15,4.12),0.018,"2E3C22",5)
	m.rod(Vector3(-3.4,2.15,4.12),Vector3(-2.6,3.35,4.10),0.015,"3A4A28",5)
	_ivy_leaf(m,Vector3(-3.7,1.2,4.14),0.2,"4A6B38")
	_ivy_leaf(m,Vector3(-3.2,2.4,4.14),0.8,"3D5A32")
	_ivy_leaf(m,Vector3(-2.8,3.1,4.13),1.1,"5A7A40")
	m.rod(Vector3(-4.55,1.7,0.85),Vector3(-4.35,2.85,0.55),0.016,"3A4A28",5)
	_ivy_leaf(m,Vector3(-4.32,2.2,0.62),2.4,"456334")
	_ivy_leaf(m,Vector3(-4.28,2.65,0.48),2.8,"2F4A28")

static func _scatter(m:J)->void:
	var cols:Array[String]=["7A7268","6E675E","847A70","5C564E","8A8074","655C54"]
	var i:int=0
	while i<18:
		var ang:float=float(i)*0.72
		var rad:float=5.35+_u(900,i)*1.15
		var px:float=cos(ang)*rad*0.85
		var pz:float=sin(ang)*rad*0.72
		if absf(px)<1.4 and absf(pz)>3.6:
			px+=2.2 if px>=0.0 else -2.2
		var hh:float=0.10+_u(901,i)*0.14
		m.box(Vector3(px,hh*0.5,pz),Vector3(0.22+_u(902,i)*0.2,hh,0.18+_u(903,i)*0.16),_pal(cols,i))
		i+=1
	var j:int=0
	while j<10:
		var ix:float=-3.8+_u(910,j)*7.4
		var iz:float=-3.2+_u(911,j)*6.2
		if absf(ix)<1.2:
			ix+=1.8 if ix>=0.0 else -1.8
		m.box(Vector3(ix,0.08,iz),Vector3(0.20+_u(912,j)*0.16,0.12,0.16+_u(913,j)*0.12),_pal(cols,j+3))
		j+=1
	m.box(Vector3(4.95,0.18,-0.4),Vector3(0.55,0.28,0.85),"6E675E")
	m.box(Vector3(5.35,0.14,-0.15),Vector3(0.42,0.20,0.55),"7A7268")
	m.box(Vector3(5.15,0.32,-0.55),Vector3(0.32,0.18,0.38),"655C54")
	m.box(Vector3(-5.45,0.12,2.85),Vector3(0.38,0.18,0.32),"746C62")
	m.box(Vector3(1.85,0.10,4.55),Vector3(0.34,0.16,0.28),"6A6258")
	m.box(Vector3(-2.15,0.11,-4.55),Vector3(0.30,0.16,0.26),"756C60")
	m.beam(Vector3(3.4,0.12,4.7),Vector3(4.6,0.18,5.15),0.10,"4A3328")
	m.beam(Vector3(-4.8,0.10,-4.6),Vector3(-3.6,0.16,-5.05),0.09,"5C4030")
	m.beam(Vector3(0.4,0.14,-1.2),Vector3(1.6,0.22,-0.4),0.08,"3E2C22")
	m.cone(Vector3(4.7,0.04,3.6),Vector3(4.85,0.28,3.75),0.16,0.08,"6E675E",6)
	m.cone(Vector3(-5.2,0.04,-1.8),Vector3(-5.35,0.24,-1.65),0.14,0.07,"655C54",6)
	m.box(Vector3(2.95,0.22,-3.15),Vector3(0.48,0.36,0.22),"5C4030")
	m.box(Vector3(-2.55,0.18,3.05),Vector3(0.36,0.28,0.42),"4A3328")

static func _moss(m:J)->void:
	var moss:Array[String]=["4A5A38","3E4E30","556644","465838"]
	var lichen:Array[String]=["8A9070","7A8464","949878"]
	var i:int=0
	while i<8:
		var zc:float=-3.4+float(i)*0.95
		m.box(Vector3(-5.04,0.10,zc),Vector3(0.06,0.12,0.42),_pal(moss,i))
		m.box(Vector3(-4.98,0.55+float(i%3)*0.4,zc+0.1),Vector3(0.04,0.10,0.22),_pal(lichen,i))
		i+=1
	i=0
	while i<6:
		var xc:float=-4.2+float(i)*1.5
		if absf(xc)>1.4:
			m.box(Vector3(xc,0.09,-4.04),Vector3(0.40,0.10,0.06),_pal(moss,i+2))
			m.box(Vector3(xc,0.09,4.04),Vector3(0.38,0.10,0.06),_pal(moss,i+4))
		i+=1
	m.box(Vector3(5.04,0.10,-2.2),Vector3(0.06,0.12,0.55),"3E4E30")
	m.box(Vector3(5.04,0.10,1.6),Vector3(0.06,0.11,0.48),"4A5A38")
	m.box(Vector3(-4.2,0.08,0.15),Vector3(0.7,0.05,1.2),"3A342E")
	m.tri(Vector3(-5.06,2.4,-3.2),Vector3(-5.06,2.62,-3.05),Vector3(-5.06,2.35,-2.95),"8A9070")
	m.tri(Vector3(-5.06,3.8,1.8),Vector3(-5.06,4.02,1.95),Vector3(-5.06,3.75,2.05),"7A8464")
	m.tri(Vector3(4.2,-0.0,0.0),Vector3(4.35,0.02,0.12),Vector3(4.18,0.02,0.18),"556644")
	m.box(Vector3(0.0,0.014,3.15),Vector3(2.1,0.02,0.55),"4A4036")
	m.box(Vector3(0.0,0.014,-3.15),Vector3(2.1,0.02,0.55),"463C32")
	m.box(Vector3(-4.55,0.07,-0.85),Vector3(0.35,0.08,0.55),"4A5A38")
	m.box(Vector3(4.55,0.07,2.4),Vector3(0.32,0.07,0.48),"3E4E30")
