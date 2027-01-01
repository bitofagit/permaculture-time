extends RefCounted
## One indexed, double-sided surface for the entire murmuration. Forward is -Z.
## The slight enlargement keeps the pointed wings legible against a bright sky.
const FLIGHT:=preload("res://render_3d/starling_wings.gdshader")

static func build()->ArrayMesh:
    # Four points per cross section, from the base of the bill to the breast.
    var points:=PackedVector3Array([
        Vector3(0,.028,-.126),Vector3(.012,.018,-.126),Vector3(0,.010,-.126),Vector3(-.012,.018,-.126),
        Vector3(0,.049,-.092),Vector3(.032,.014,-.092),Vector3(0,-.019,-.092),Vector3(-.032,.014,-.092),
        Vector3(0,.044,-.025),Vector3(.048,0,-.025),Vector3(0,-.047,-.025),Vector3(-.048,0,-.025),
        Vector3(0,.004,.123),
        Vector3(-.019,.006,.064),Vector3(.019,.006,.064),Vector3(.044,.008,.164),Vector3(-.044,.008,.164)
    ])
    var faces:=PackedInt32Array([13,14,15,13,15,16])
    for i:int in 4:
        var j:=(i+1)%4
        for k:int in [0,4]:
            faces.append_array(PackedInt32Array([k+i,k+j,k+i+4,k+j,k+j+4,k+i+4]))
        faces.append_array(PackedInt32Array([i+8,j+8,12]))
    # UV.x marks the bill. UV.y selects the articulated wing vertices.
    var marks:=PackedVector2Array()
    marks.resize(points.size())
    var base:=points.size()
    for i:int in 4:
        points.append(points[i])
        marks.append(Vector2.RIGHT)
        faces.append_array(PackedInt32Array([base+i,base+(i+1)%4,base+4]))
    points.append(Vector3(0,.016,-.167))
    marks.append(Vector2.RIGHT)
    for side:float in [-1.,1.]:
        base=points.size()
        points.append_array(PackedVector3Array([
            Vector3(.019*side,.011,-.074),Vector3(.019*side,.010,.057),
            Vector3(.139*side,.012,-.093),Vector3(.139*side,.001,.047),
            Vector3(.224*side,.005,.036),Vector3(.310*side,0,.012)
        ]))
        for i:int in 6:marks.append(Vector2.DOWN)
        for i:int in [0,1,2,2,1,3,2,3,4,2,4,5]:faces.append(base+i)
    var arrays:=[]
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=points
    arrays[Mesh.ARRAY_TEX_UV]=marks
    arrays[Mesh.ARRAY_INDEX]=faces
    var mesh:=ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    var plumage:=ShaderMaterial.new()
    plumage.shader=FLIGHT
    mesh.surface_set_material(0,plumage)
    mesh.custom_aabb=AABB(Vector3(-.32,-.30,-.18),Vector3(.64,.62,.37))
    return mesh
