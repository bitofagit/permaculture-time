extends RefCounted

const J:=preload("res://render_3d/joinery.gd")

const ASH0:String="C9B89A"
const ASH1:String="BBA98A"
const ASH2:String="A89474"
const ASH3:String="D2C4A8"
const ASH4:String="9A8668"
const ASH5:String="C0AE90"
const FND0:String="7A6854"
const FND1:String="6B5A48"
const FND2:String="8A7660"
const QUOIN:String="D4C6AA"
const MOULD:String="DDD0B4"
const SILL:String="CDB892"
const FRAME:String="8B7358"
const MULL:String="A89070"
const HOOD:String="C8B89C"
const SL0:String="4E5964"
const SL1:String="3F4A54"
const SL2:String="5A6570"
const SL3:String="46525C"
const SL4:String="55606A"
const SL5:String="38434C"
const RIDGE:String="3A444E"
const CHIM0:String="8A7058"
const CHIM1:String="7A624C"
const CHIM2:String="9A8064"
const POT0:String="B45A38"
const POT1:String="9A4A2C"
const GUT:String="5C5348"
const LEAD:String="6E7276"
const COPING:String="C4B496"
const TIMBER:String="6A4A30"
const DATE:String="B8A888"


static func _ash(k:int)->String:
	var i:int=k%6
	if i<0:
		i+=6
	if i==0:
		return ASH0
	if i==1:
		return ASH1
	if i==2:
		return ASH2
	if i==3:
		return ASH3
	if i==4:
		return ASH4
	return ASH5


static func _fnd(k:int)->String:
	var i:int=k%3
	if i<0:
		i+=3
	if i==0:
		return FND0
	if i==1:
		return FND1
	return FND2


static func _slt(k:int)->String:
	var i:int=k%6
	if i<0:
		i+=6
	if i==0:
		return SL0
	if i==1:
		return SL1
	if i==2:
		return SL2
	if i==3:
		return SL3
	if i==4:
		return SL4
	return SL5


static func _skip_long(xa:float,xb:float,ya:float,yb:float)->bool:
	if yb<=1.2 or ya>=2.8:
		return false
	if xb>-7.82 and xa<-6.18:
		return true
	if xb>-0.82 and xa<0.82:
		return true
	if xb>6.18 and xa<7.82:
		return true
	return false


static func _skip_door(za:float,zb:float,ya:float,yb:float)->bool:
	if yb<=0.0 or ya>=2.7:
		return false
	if zb>-1.12 and za<1.12:
		return true
	return false


static func _clip(v:float,lo:float,hi:float)->float:
	if v<lo:
		return lo
	if v>hi:
		return hi
	return v


static func _ashlar_long(m:J,z_face:float,outward:float)->void:
	var nx:int=20
	var ny:int=9
	var dx:float=21.0/float(nx)
	var dy:float=4.4/float(ny)
	var y_base:float=-0.9
	for iy:int in range(ny):
		var ya:float=y_base+float(iy)*dy
		var yb:float=ya+dy*0.90
		var yc:float=(ya+yb)*0.5
		var stagger:float=0.0
		if iy%2==1:
			stagger=dx*0.5
		var nxs:int=nx+1
		for ix:int in range(nxs):
			var xa:float=-10.5+float(ix)*dx-stagger
			var xb:float=xa+dx*0.92
			xa=_clip(xa,-10.5,10.5)
			xb=_clip(xb,-10.5,10.5)
			if xb-xa<0.14:
				continue
			if absf(xa+10.5)<0.22 or absf(xb-10.5)<0.22:
				if xb-xa<0.55:
					continue
			if _skip_long(xa,xb,ya,yb):
				continue
			var thick:float=0.11+0.014*float((ix+iy)%3)
			if ya<0.0:
				thick=0.16+0.012*float((ix+iy)%3)
			var zc:float=z_face+outward*(0.028+thick*0.5)
			var col:String=_ash(ix*17+iy*31+int(outward*3.0))
			if ya<0.0:
				col=_fnd(ix*11+iy*7)
			m.box(Vector3((xa+xb)*0.5,yc,zc),Vector3(xb-xa,yb-ya,thick),col)


static func _ashlar_end(m:J,x_face:float,outward:float)->void:
	var nz:int=16
	var ny:int=9
	var dz:float=16.0/float(nz)
	var dy:float=4.4/float(ny)
	var y_base:float=-0.9
	for iy:int in range(ny):
		var ya:float=y_base+float(iy)*dy
		var yb:float=ya+dy*0.90
		var yc:float=(ya+yb)*0.5
		var stagger:float=0.0
		if iy%2==1:
			stagger=dz*0.5
		var nzs:int=nz+1
		for iz:int in range(nzs):
			var za:float=-8.0+float(iz)*dz-stagger
			var zb:float=za+dz*0.92
			za=_clip(za,-8.0,8.0)
			zb=_clip(zb,-8.0,8.0)
			if zb-za<0.14:
				continue
			if absf(za+8.0)<0.22 or absf(zb-8.0)<0.22:
				if zb-za<0.55:
					continue
			if _skip_door(za,zb,ya,yb):
				continue
			var thick:float=0.11+0.014*float((iz+iy)%3)
			if ya<0.0:
				thick=0.16+0.012*float((iz+iy)%3)
			var xc:float=x_face+outward*(0.028+thick*0.5)
			var col:String=_ash(iz*19+iy*29+int(outward*5.0))
			if ya<0.0:
				col=_fnd(iz*13+iy*5)
			m.box(Vector3(xc,yc,(za+zb)*0.5),Vector3(thick,yb-ya,zb-za),col)


static func _quoins(m:J)->void:
	var ny:int=9
	var dy:float=4.4/float(ny)
	var xs:Array[float]=[-10.5,10.5]
	var zs:Array[float]=[-8.0,8.0]
	for iy:int in range(ny):
		var ya:float=-0.9+float(iy)*dy
		var yb:float=ya+dy*0.90
		var yc:float=(ya+yb)*0.5
		var h:float=yb-ya
		var long_q:bool=iy%2==0
		var wx:float=0.62
		var wz:float=0.48
		if long_q:
			wx=0.48
			wz=0.62
		var thick:float=0.15
		if ya<0.0:
			thick=0.18
		for sx:int in range(2):
			for sz:int in range(2):
				var x_face:float=xs[sx]
				var z_face:float=zs[sz]
				var ox:float=1.0
				if x_face<0.0:
					ox=-1.0
				var oz:float=1.0
				if z_face<0.0:
					oz=-1.0
				var col:String=QUOIN
				if ya<0.0:
					col=_fnd(iy+sx+sz)
				m.box(Vector3(x_face+ox*(0.03+thick*0.5),yc,z_face-oz*wz*0.42),Vector3(thick,h,wz),col)
				m.box(Vector3(x_face-ox*wx*0.42,yc,z_face+oz*(0.03+thick*0.5)),Vector3(wx,h,thick),col)


static func _string_courses(m:J)->void:
	m.box(Vector3(0.0,0.06,8.14),Vector3(20.7,0.10,0.16),MOULD)
	m.box(Vector3(0.0,0.06,-8.14),Vector3(20.7,0.10,0.16),MOULD)
	m.box(Vector3(10.64,0.06,0.0),Vector3(0.16,0.10,15.7),MOULD)
	m.box(Vector3(-10.64,0.06,0.0),Vector3(0.16,0.10,15.7),MOULD)
	m.box(Vector3(0.0,3.38,8.13),Vector3(20.8,0.12,0.15),HOOD)
	m.box(Vector3(0.0,3.38,-8.13),Vector3(20.8,0.12,0.15),HOOD)
	m.box(Vector3(10.63,3.38,0.0),Vector3(0.15,0.12,15.8),HOOD)
	m.box(Vector3(-10.63,3.38,0.0),Vector3(0.15,0.12,15.8),HOOD)
	m.box(Vector3(0.0,-0.86,8.16),Vector3(21.1,0.12,0.18),FND1)
	m.box(Vector3(0.0,-0.86,-8.16),Vector3(21.1,0.12,0.18),FND1)
	m.box(Vector3(10.66,-0.86,0.0),Vector3(0.18,0.12,16.1),FND1)
	m.box(Vector3(-10.66,-0.86,0.0),Vector3(0.18,0.12,16.1),FND1)


static func _window_long(m:J,cx:float,z_face:float,outward:float)->void:
	var zo:float=z_face+outward*0.10
	var zs:float=z_face+outward*0.16
	var zh:float=z_face+outward*0.13
	m.box(Vector3(cx,1.14,zs),Vector3(1.78,0.11,0.24),SILL)
	m.box(Vector3(cx,1.08,z_face+outward*0.12),Vector3(1.70,0.06,0.18),MOULD)
	m.box(Vector3(cx-0.84,2.00,zo),Vector3(0.12,1.62,0.14),FRAME)
	m.box(Vector3(cx+0.84,2.00,zo),Vector3(0.12,1.62,0.14),FRAME)
	m.box(Vector3(cx,2.86,zh),Vector3(1.78,0.12,0.16),FRAME)
	m.box(Vector3(cx,2.96,z_face+outward*0.15),Vector3(1.92,0.08,0.18),HOOD)
	m.box(Vector3(cx-0.28,2.00,zo+outward*0.02),Vector3(0.08,1.56,0.10),MULL)
	m.box(Vector3(cx+0.28,2.00,zo+outward*0.02),Vector3(0.08,1.56,0.10),MULL)
	m.box(Vector3(cx,2.00,zo+outward*0.015),Vector3(1.52,0.07,0.09),MULL)
	m.box(Vector3(cx-0.56,1.58,zo+outward*0.01),Vector3(0.42,0.04,0.06),TIMBER)
	m.box(Vector3(cx,1.58,zo+outward*0.01),Vector3(0.42,0.04,0.06),TIMBER)
	m.box(Vector3(cx+0.56,1.58,zo+outward*0.01),Vector3(0.42,0.04,0.06),TIMBER)
	m.box(Vector3(cx-0.56,2.42,zo+outward*0.01),Vector3(0.42,0.04,0.06),TIMBER)
	m.box(Vector3(cx,2.42,zo+outward*0.01),Vector3(0.42,0.04,0.06),TIMBER)
	m.box(Vector3(cx+0.56,2.42,zo+outward*0.01),Vector3(0.42,0.04,0.06),TIMBER)
	m.box(Vector3(cx-0.92,1.22,zs),Vector3(0.10,0.08,0.20),SILL)
	m.box(Vector3(cx+0.92,1.22,zs),Vector3(0.10,0.08,0.20),SILL)


static func _door_end(m:J,x_face:float,outward:float)->void:
	var xo:float=x_face+outward*0.11
	var xs:float=x_face+outward*0.15
	m.box(Vector3(xo,1.35,-1.16),Vector3(0.16,2.70,0.14),FRAME)
	m.box(Vector3(xo,1.35,1.16),Vector3(0.16,2.70,0.14),FRAME)
	m.box(Vector3(xs,2.78,0.0),Vector3(0.20,0.16,2.52),FRAME)
	m.box(Vector3(x_face+outward*0.17,2.92,0.0),Vector3(0.18,0.10,2.68),HOOD)
	m.box(Vector3(x_face+outward*0.08,0.04,0.0),Vector3(0.14,0.08,2.28),SILL)
	m.box(Vector3(xo,2.42,-1.16),Vector3(0.18,0.18,0.18),QUOIN)
	m.box(Vector3(xo,2.42,1.16),Vector3(0.18,0.18,0.18),QUOIN)
	m.box(Vector3(x_face+outward*0.13,3.18,0.0),Vector3(0.12,0.28,0.72),DATE)
	m.box(Vector3(x_face+outward*0.18,3.18,0.0),Vector3(0.04,0.20,0.56),MOULD)
	var jz:float=-0.92
	for ji:int in range(5):
		m.box(Vector3(xo,0.28+float(ji)*0.50,-1.16),Vector3(0.18,0.42,0.16),_ash(ji+3))
		m.box(Vector3(xo,0.28+float(ji)*0.50,1.16),Vector3(0.18,0.42,0.16),_ash(ji+8))
		jz+=0.46
	m.box(Vector3(x_face+outward*0.12,2.78,-0.70),Vector3(0.14,0.14,0.36),QUOIN)
	m.box(Vector3(x_face+outward*0.12,2.78,0.70),Vector3(0.14,0.14,0.36),QUOIN)
	m.rod(Vector3(x_face+outward*0.20,2.55,-0.95),Vector3(x_face+outward*0.20,2.55,0.95),0.035,LEAD,6)


static func facade(m:J)->void:
	_ashlar_long(m,8.0,1.0)
	_ashlar_long(m,-8.0,-1.0)
	_ashlar_end(m,10.5,1.0)
	_ashlar_end(m,-10.5,-1.0)
	_quoins(m)
	_string_courses(m)
	var wxs:Array[float]=[-7.0,0.0,7.0]
	for wi:int in range(3):
		_window_long(m,wxs[wi],8.0,1.0)
		_window_long(m,wxs[wi],-8.0,-1.0)
	_door_end(m,10.5,1.0)
	_door_end(m,-10.5,-1.0)
	m.box(Vector3(10.62,0.22,2.05),Vector3(0.14,0.44,0.36),FND0)
	m.box(Vector3(10.62,0.22,-2.05),Vector3(0.14,0.44,0.36),FND0)
	m.box(Vector3(-10.62,0.22,2.05),Vector3(0.14,0.44,0.36),FND0)
	m.box(Vector3(-10.62,0.22,-2.05),Vector3(0.14,0.44,0.36),FND0)
	m.box(Vector3(3.4,0.18,8.15),Vector3(0.55,0.36,0.14),FND2)
	m.box(Vector3(-3.4,0.18,-8.15),Vector3(0.55,0.36,0.14),FND2)


static func _slate_quad(m:J,ax:float,ay:float,az:float,bx:float,by:float,bz:float,cx:float,cy:float,cz:float,dx:float,dy:float,dz:float,col:String)->void:
	m.tri(Vector3(ax,ay,az),Vector3(bx,by,bz),Vector3(cx,cy,cz),col)
	m.tri(Vector3(ax,ay,az),Vector3(cx,cy,cz),Vector3(dx,dy,dz),col)


static func _roof_slope(m:J,sign_z:float)->void:
	var n_courses:int=9
	var n_slates:int=18
	var ny:float=0.916515
	var nz:float=0.400000
	var run:float=8.04
	var rise:float=3.48
	for c:int in range(n_courses):
		var t0:float=float(c)/float(n_courses)
		var t1:float=float(c+1)/float(n_courses)+0.035
		if t1>1.0:
			t1=1.0
		var z0:float=sign_z*run*t0
		var y0:float=7.0-rise*t0
		var z1:float=sign_z*run*t1
		var y1:float=7.0-rise*t1
		var off:float=0.048+0.010*float(c%3)
		var oy:float=ny*off
		var oz:float=sign_z*nz*off
		var stagger:float=0.0
		if c%2==1:
			stagger=0.42
		for s:int in range(n_slates+1):
			var xa:float=-10.52+float(s)* (21.04/float(n_slates))-stagger
			var xb:float=xa+(21.04/float(n_slates))*0.93
			xa=_clip(xa,-10.58,10.58)
			xb=_clip(xb,-10.58,10.58)
			if xb-xa<0.16:
				continue
			var col:String=_slt(c*23+s*11+int(sign_z*4.0))
			_slate_quad(m,xa,y0+oy,z0+oz,xb,y0+oy,z0+oz,xb,y1+oy,z1+oz,xa,y1+oy,z1+oz,col)


static func _gable(m:J,x_face:float,outward:float)->void:
	var n_gc:int=7
	var y0:float=3.52
	var y1:float=6.96
	var dy:float=(y1-y0)/float(n_gc)
	m.tri(Vector3(x_face,3.50,-8.00),Vector3(x_face,3.50,8.00),Vector3(x_face,7.00,0.00),ASH2)
	for iy:int in range(n_gc):
		var ya:float=y0+float(iy)*dy
		var yb:float=ya+dy*0.88
		var ym:float=(ya+yb)*0.5
		var half:float=7.82*(7.00-ym)/3.48
		if half<0.18:
			continue
		var z:float=-half
		var si:int=0
		var stagger:float=0.0
		if iy%2==1:
			stagger=0.28
		z-=stagger
		while z<half-0.08:
			var w:float=0.78+0.08*float((si+iy)%3)
			var za:float=z
			var zb:float=z+w*0.90
			za=_clip(za,-half,half)
			zb=_clip(zb,-half,half)
			if zb-za>=0.16:
				var thick:float=0.10+0.012*float((si+iy)%3)
				var xc:float=x_face+outward*(0.03+thick*0.5)
				m.box(Vector3(xc,(ya+yb)*0.5,(za+zb)*0.5),Vector3(thick,yb-ya,zb-za),_ash(si*9+iy*14+int(outward)))
			z+=w
			si+=1
	m.beam(Vector3(x_face+outward*0.08,3.56,-8.06),Vector3(x_face+outward*0.08,7.04,0.00),0.16,COPING)
	m.beam(Vector3(x_face+outward*0.08,3.56,8.06),Vector3(x_face+outward*0.08,7.04,0.00),0.16,COPING)
	m.box(Vector3(x_face+outward*0.10,3.58,-8.10),Vector3(0.22,0.22,0.28),QUOIN)
	m.box(Vector3(x_face+outward*0.10,3.58,8.10),Vector3(0.22,0.22,0.28),QUOIN)
	m.box(Vector3(x_face+outward*0.10,7.02,0.00),Vector3(0.20,0.16,0.22),QUOIN)
	m.box(Vector3(x_face+outward*0.07,5.20,0.00),Vector3(0.08,0.55,0.42),DATE)


static func _chimney(m:J,cx:float)->void:
	var yb:float=6.28
	for i:int in range(8):
		var ya:float=yb+float(i)*0.28
		var yc:float=ya+0.13
		var w:float=0.92
		if i>=6:
			w=0.98
		m.box(Vector3(cx,yc,0.0),Vector3(w,0.26,w),_ash(i*5+int(cx)))
	m.box(Vector3(cx,8.58,0.0),Vector3(1.08,0.12,1.08),CHIM2)
	m.box(Vector3(cx,8.68,0.0),Vector3(1.16,0.08,1.16),MOULD)
	m.box(Vector3(cx,6.42,0.0),Vector3(1.12,0.10,1.12),LEAD)
	m.box(Vector3(cx,6.52,0.46),Vector3(0.96,0.08,0.10),LEAD)
	m.box(Vector3(cx,6.52,-0.46),Vector3(0.96,0.08,0.10),LEAD)
	m.cone(Vector3(cx-0.22,8.72,0.16),Vector3(cx-0.22,9.18,0.16),0.15,0.12,POT0,8)
	m.cone(Vector3(cx+0.22,8.72,0.16),Vector3(cx+0.22,9.18,0.16),0.15,0.12,POT1,8)
	m.cone(Vector3(cx,8.72,-0.20),Vector3(cx,9.22,-0.20),0.16,0.13,POT0,8)
	m.rod(Vector3(cx-0.22,9.16,0.16),Vector3(cx-0.22,9.20,0.16),0.13,CHIM1,8)
	m.rod(Vector3(cx+0.22,9.16,0.16),Vector3(cx+0.22,9.20,0.16),0.13,CHIM1,8)
	m.rod(Vector3(cx,9.20,-0.20),Vector3(cx,9.24,-0.20),0.14,CHIM1,8)
	m.box(Vector3(cx,7.10,0.48),Vector3(0.70,0.08,0.06),CHIM0)
	m.box(Vector3(cx,7.10,-0.48),Vector3(0.70,0.08,0.06),CHIM0)


static func _gutters(m:J)->void:
	m.beam(Vector3(-10.62,3.54,8.16),Vector3(10.62,3.54,8.16),0.12,GUT)
	m.beam(Vector3(-10.62,3.54,-8.16),Vector3(10.62,3.54,-8.16),0.12,GUT)
	m.box(Vector3(-10.62,3.54,8.16),Vector3(0.14,0.14,0.14),GUT)
	m.box(Vector3(10.62,3.54,8.16),Vector3(0.14,0.14,0.14),GUT)
	m.box(Vector3(-10.62,3.54,-8.16),Vector3(0.14,0.14,0.14),GUT)
	m.box(Vector3(10.62,3.54,-8.16),Vector3(0.14,0.14,0.14),GUT)
	var bxs:Array[float]=[-8.4,-4.2,0.0,4.2,8.4]
	for i:int in range(5):
		var bx:float=bxs[i]
		m.box(Vector3(bx,3.50,8.10),Vector3(0.08,0.10,0.16),TIMBER)
		m.box(Vector3(bx,3.50,-8.10),Vector3(0.08,0.10,0.16),TIMBER)
	m.rod(Vector3(10.42,3.50,8.16),Vector3(10.42,0.18,8.16),0.045,GUT,6)
	m.rod(Vector3(-10.42,3.50,-8.16),Vector3(-10.42,0.18,-8.16),0.045,GUT,6)
	m.cone(Vector3(10.42,3.50,8.16),Vector3(10.42,3.28,8.16),0.08,0.05,GUT,6)
	m.cone(Vector3(-10.42,3.50,-8.16),Vector3(-10.42,3.28,-8.16),0.08,0.05,GUT,6)
	m.box(Vector3(10.42,0.12,8.16),Vector3(0.16,0.10,0.16),FND1)
	m.box(Vector3(-10.42,0.12,-8.16),Vector3(0.16,0.10,0.16),FND1)


static func roof(m:J)->void:
	_roof_slope(m,1.0)
	_roof_slope(m,-1.0)
	_gable(m,10.52,1.0)
	_gable(m,-10.52,-1.0)
	m.beam(Vector3(-10.64,7.02,0.0),Vector3(10.64,7.02,0.0),0.18,RIDGE)
	m.beam(Vector3(-10.58,7.12,0.0),Vector3(10.58,7.12,0.0),0.12,SL5)
	var n_ridge:int=18
	for i:int in range(n_ridge):
		var xa:float=-10.5+float(i)*(21.0/float(n_ridge))
		var xb:float=xa+(21.0/float(n_ridge))*0.90
		var xc:float=(xa+xb)*0.5
		var col:String=_slt(i*7+2)
		m.box(Vector3(xc,7.08,0.0),Vector3(xb-xa,0.08,0.28),col)
	_chimney(m,-7.6)
	_chimney(m,7.6)
	_gutters(m)
	m.beam(Vector3(-10.50,3.56,8.02),Vector3(10.50,3.56,8.02),0.10,TIMBER)
	m.beam(Vector3(-10.50,3.56,-8.02),Vector3(10.50,3.56,-8.02),0.10,TIMBER)
	m.box(Vector3(0.0,3.52,8.06),Vector3(21.0,0.06,0.10),LEAD)
	m.box(Vector3(0.0,3.52,-8.06),Vector3(21.0,0.06,0.10),LEAD)
