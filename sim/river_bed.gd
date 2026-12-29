extends RefCounted
## Depth is measured in game metres. The bed changes along each reach
## while the water surface keeps the original downstream gradient.
## Put the shallow shelves on the map as well as in the terrain.
const BECK:=[-102.,-159.,-217.]
const ARM:=[-39.,-127.,-227.]
const LOW:=[-72.,51.,185.]

static func depth(station:float,places:Array,base:float)->float:
    var near:=INF
    for mark:float in places:near=minf(near,absf(station-mark))
    # A broad shallow strip, a gravel shoulder, then a pool. Allow a
    # driver some steering error rather than testing an exact waypoint.
    return lerpf(.235,base+.19*sin(station*.146),smoothstep(3.8,12.4,near))

static func main(z:float)->float:
    # The top of the beck is shallow as it leaves the orchard.
    return lerpf(.28,depth(z,BECK,2.13),smoothstep(55.,79.,-z))

static func branch(x:float)->float:return depth(x,ARM,1.96)
static func reserve(z:float)->float:return depth(z,LOW,2.06)
