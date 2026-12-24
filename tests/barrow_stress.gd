extends SceneTree

const UNIT: int = 22
const CART_CAP: int = 6
const FLOOR_CAP: int = 8
const SEED0: int = 24012026
const RAND_SEEDS: int = 7
const RAND_STEPS: int = 5000
const PRINT_CAP: int = 6

static func run(adapter: SceneTree) -> int:
    var bag: Array[int] = [0, 0, 0]
    _boundaries(adapter, bag)
    _metamorphic(adapter, bag)
    _randomized(adapter, bag)
    print("stock conservation checks=", bag[1], " failures=", bag[0], " shown=", bag[2])
    return bag[0]

static func _boundaries(adapter: SceneTree, bag: Array[int]) -> void:
    var model: Array[int] = [0, 0, 0, 0]
    _setup(adapter, model, bag, 0, 0, 0, 0)
    _act(adapter, model, bag, 0, 1, 0, 0, 0)
    _act(adapter, model, bag, 0, 2, 2, 0, 0)
    _act(adapter, model, bag, 0, 3, 4, 0, 0)
    _setup(adapter, model, bag, 0, 21, 21, 10)
    _act(adapter, model, bag, 0, 11, 0, 0, 0)
    _act(adapter, model, bag, 0, 12, 0, 1, 0)
    _setup(adapter, model, bag, 0, 22, 23, 20)
    _act(adapter, model, bag, 0, 21, 0, 0, 0)
    _act(adapter, model, bag, 0, 22, 0, 1, 0)
    _act(adapter, model, bag, 0, 23, 0, 1, 0)
    _act(adapter, model, bag, 0, 24, 2, 0, 0)
    _act(adapter, model, bag, 0, 25, 2, 1, 0)
    _setup(adapter, model, bag, 0, UNIT * 10, UNIT * 10, 30)
    var i: int = 0
    while i < CART_CAP:
        _act(adapter, model, bag, 0, 31 + i, 0, 0, 0)
        i += 1
    _act(adapter, model, bag, 0, 40, 0, 0, 0)
    _act(adapter, model, bag, 0, 41, 0, 1, 0)
    i = 0
    while i < CART_CAP:
        _act(adapter, model, bag, 0, 42 + i, 4, 0, 0)
        i += 1
    _act(adapter, model, bag, 0, 50, 4, 0, 0)
    i = 0
    while i < CART_CAP:
        _act(adapter, model, bag, 0, 51 + i, 0, 1, 0)
        i += 1
    i = 0
    while i < 2:
        _act(adapter, model, bag, 0, 60 + i, 4, 0, 0)
        i += 1
    _act(adapter, model, bag, 0, 63, 4, 0, 0)
    _act(adapter, model, bag, 0, 64, 5, -1, 0)
    _act(adapter, model, bag, 0, 65, 5, 8, 0)
    _act(adapter, model, bag, 0, 66, 5, 99, 1)
    _act(adapter, model, bag, 0, 67, 5, 0, 0)
    i = 0
    while i < 3:
        _act(adapter, model, bag, 0, 68 + i, 5, 0, 1)
        i += 1
    _act(adapter, model, bag, 0, 72, 5, 0, 9)
    _act(adapter, model, bag, 0, 73, 5, 0, 0)
    _act(adapter, model, bag, 0, 74, 2, 0, 0)
    _act(adapter, model, bag, 0, 75, 2, 1, 0)
    _act(adapter, model, bag, 0, 76, 0, -1, 0)
    _act(adapter, model, bag, 0, 77, 0, 2, 0)
    _act(adapter, model, bag, 0, 78, 2, -1, 0)
    _act(adapter, model, bag, 0, 79, 2, 2, 0)
    _act(adapter, model, bag, 0, 80, 7, 0, 0)
    _act(adapter, model, bag, 0, 81, 7, 0, 0)
    _setup(adapter, model, bag, 0, 44, 1, 90)
    _act(adapter, model, bag, 0, 91, 0, 0, 0)
    _act(adapter, model, bag, 0, 92, 0, 0, 0)
    _act(adapter, model, bag, 0, 93, 2, 1, 0)
    _act(adapter, model, bag, 0, 94, 2, 1, 0)
    _expect_units(model, bag, 0, 94, 45)

static func _metamorphic(adapter: SceneTree, bag: Array[int]) -> void:
    var model: Array[int] = [0, 0, 0, 0]
    _setup(adapter, model, bag, 1, 66, 44, 100)
    var before_a: int = model[0]
    var before_b: int = model[1]
    _act(adapter, model, bag, 1, 101, 0, 0, 0)
    _act(adapter, model, bag, 1, 102, 2, 0, 0)
    if model[0] != before_a or model[2] != 0:
        _fail(bag, "meta load-unload seed=1 step=102")
    _act(adapter, model, bag, 1, 103, 0, 0, 0)
    _act(adapter, model, bag, 1, 104, 2, 1, 0)
    if model[0] != before_a - UNIT or model[1] != before_b + UNIT:
        _fail(bag, "meta transfer seed=1 step=104")
    _act(adapter, model, bag, 1, 105, 0, 1, 0)
    _act(adapter, model, bag, 1, 106, 4, 0, 0)
    var heads_after_spill: int = model[2]
    var spilled_after: int = model[3]
    _act(adapter, model, bag, 1, 107, 5, 0, 0)
    if model[2] != heads_after_spill + 1 or model[3] != spilled_after - 1:
        _fail(bag, "meta spill-recover seed=1 step=107")
    _act(adapter, model, bag, 1, 108, 7, 0, 0)
    var snap0: int = model[0]
    var snap1: int = model[1]
    var snap2: int = model[2]
    var snap3: int = model[3]
    _act(adapter, model, bag, 1, 109, 7, 0, 0)
    if model[0] != snap0 or model[1] != snap1 or model[2] != snap2 or model[3] != snap3:
        _fail(bag, "meta round-trip idempotent seed=1 step=109")
    _setup(adapter, model, bag, 1, UNIT * 8, UNIT * 2, 120)
    var k: int = 0
    while k < CART_CAP:
        _act(adapter, model, bag, 1, 121 + k, 0, 0, 0)
        k += 1
    _act(adapter, model, bag, 1, 130, 4, 0, 0)
    _act(adapter, model, bag, 1, 131, 0, 0, 0)
    var store_b: int = model[1]
    _act(adapter, model, bag, 1, 132, 5, 0, 1)
    if model[2] != CART_CAP or model[1] != store_b + UNIT or model[3] != 0:
        _fail(bag, "meta full-cart recover-to-store seed=1 step=132")
    _setup(adapter, model, bag, 1, 21, 43, 140)
    _act(adapter, model, bag, 1, 141, 0, 0, 0)
    _act(adapter, model, bag, 1, 142, 0, 1, 0)
    _act(adapter, model, bag, 1, 143, 0, 1, 0)
    if model[0] != 21 or model[1] != 21 or model[2] != 1:
        _fail(bag, "meta remainder seed=1 step=143")
    _setup(adapter, model, bag, 1, UNIT * 3, UNIT * 3, 150)
    _act(adapter, model, bag, 1, 151, 0, 0, 0)
    _act(adapter, model, bag, 1, 152, 0, 1, 0)
    var left_a: int = model[0]
    var left_b: int = model[1]
    var left_h: int = model[2]
    _setup(adapter, model, bag, 1, UNIT * 3, UNIT * 3, 153)
    _act(adapter, model, bag, 1, 154, 0, 1, 0)
    _act(adapter, model, bag, 1, 155, 0, 0, 0)
    if model[0] != left_a or model[1] != left_b or model[2] != left_h:
        _fail(bag, "meta commute loads seed=1 step=155")
    _expect_units(model, bag, 1, 156, UNIT * 6)

static func _randomized(adapter: SceneTree, bag: Array[int]) -> void:
    var rng: RandomNumberGenerator = RandomNumberGenerator.new()
    var model: Array[int] = [0, 0, 0, 0]
    var s: int = 0
    while s < RAND_SEEDS:
        var seed: int = SEED0 + s * 997
        rng.seed = seed
        var a: int = rng.randi_range(0, 220)
        var b: int = rng.randi_range(0, 220)
        _setup(adapter, model, bag, seed, a, b, 0)
        var start_units: int = a + b
        var step: int = 1
        while step <= RAND_STEPS:
            var kind: int = rng.randi_range(0, 7)
            var x: int = rng.randi_range(-1, 2)
            var y: int = rng.randi_range(-1, 9)
            if kind == 5:
                x = rng.randi_range(-1, model[3] + 1)
                y = rng.randi_range(0, 1)
            elif kind == 0 or kind == 2:
                x = rng.randi_range(0, 1)
            _act(adapter, model, bag, seed, step, kind, x, y)
            if step % 250 == 0:
                _expect_units(model, bag, seed, step, start_units)
                _act(adapter, model, bag, seed, step, 7, 0, 0)
            step += 1
        _expect_units(model, bag, seed, RAND_STEPS, start_units)
        s += 1

static func _setup(adapter: SceneTree, model: Array[int], bag: Array[int], seed: int, a: int, b: int, step: int) -> void:
    adapter.call("setup", a, b)
    model[0] = a
    model[1] = b
    model[2] = 0
    model[3] = 0
    _compare(adapter, model, bag, seed, step, "setup")

static func _act(adapter: SceneTree, model: Array[int], bag: Array[int], seed: int, step: int, kind: int, x: int, y: int) -> void:
    var predicted: bool = false
    var got: bool = false
    var label: String = "op"
    if kind == 0:
        label = "load_head"
        predicted = _can_load(model, x)
        got = adapter.call("load_head", x)
        if predicted:
            model[x] = model[x] - UNIT
            model[2] = model[2] + 1
    elif kind == 2:
        label = "unload_head"
        predicted = _can_unload(model, x)
        got = adapter.call("unload_head", x)
        if predicted:
            model[2] = model[2] - 1
            model[x] = model[x] + UNIT
    elif kind == 4:
        label = "spill"
        predicted = model[2] > 0 and model[3] < FLOOR_CAP
        got = adapter.call("spill")
        if predicted:
            model[2] = model[2] - 1
            model[3] = model[3] + 1
    elif kind == 5:
        label = "recover"
        predicted = _can_recover(model, x, y)
        got = adapter.call("recover", x, y)
        if predicted:
            model[3] = model[3] - 1
            if model[2] < CART_CAP:
                model[2] = model[2] + 1
            else:
                model[y] = model[y] + UNIT
    else:
        label = "round_trip"
        predicted = true
        adapter.call("round_trip")
        got = true
    bag[1] = bag[1] + 1
    if got != predicted:
        _fail(bag, "mismatch seed=" + str(seed) + " step=" + str(step) + " " + label + " x=" + str(x) + " y=" + str(y) + " pred=" + str(predicted) + " got=" + str(got) + " model=" + str(model))
    _compare(adapter, model, bag, seed, step, label)

static func _can_load(model: Array[int], store: int) -> bool:
    return store >= 0 and store < 2 and model[store] >= UNIT and model[2] < CART_CAP

static func _can_unload(model: Array[int], store: int) -> bool:
    return store >= 0 and store < 2 and model[2] > 0

static func _can_recover(model: Array[int], index: int, store: int) -> bool:
    if index < 0 or index >= model[3]:
        return false
    return store >= 0 and store < 2

static func _compare(adapter: SceneTree, model: Array[int], bag: Array[int], seed: int, step: int, label: String) -> void:
    bag[1] = bag[1] + 1
    var raw: Variant = adapter.call("counts")
    if not (raw is PackedInt32Array):
        _fail(bag, "counts type seed=" + str(seed) + " step=" + str(step) + " " + label)
        return
    var got: PackedInt32Array = raw
    if got.size() != 4 or got[0] != model[0] or got[1] != model[1] or got[2] != model[2] or got[3] != model[3]:
        _fail(bag, "state seed=" + str(seed) + " step=" + str(step) + " " + label + " exp=" + str(model) + " got=" + str(got))
        return
    if got[2] < 0 or got[2] > CART_CAP or got[3] < 0 or got[3] > FLOOR_CAP or got[0] < 0 or got[1] < 0:
        _fail(bag, "bounds seed=" + str(seed) + " step=" + str(step) + " got=" + str(got))

static func _expect_units(model: Array[int], bag: Array[int], seed: int, step: int, start_units: int) -> void:
    bag[1] = bag[1] + 1
    var total: int = model[0] + model[1] + (model[2] + model[3]) * UNIT
    if total != start_units:
        _fail(bag, "conserve seed=" + str(seed) + " step=" + str(step) + " total=" + str(total) + " start=" + str(start_units))

static func _fail(bag: Array[int], msg: String) -> void:
    bag[0] = bag[0] + 1
    if bag[2] < PRINT_CAP:
        bag[2] = bag[2] + 1
        print(msg)

# Cursor drafted the independent reference model above from the rules.
# The adapter exercises Mossbeck's actual storage and serialization.
const Cart:=preload("res://sim/barrow.gd")
const Trade:=preload("res://sim/trade.gd")
var c:=Cart.new()
var stores:=PackedInt32Array()

func setup(a:int,b:int)->void:
    stores=PackedInt32Array([a,b])
    c=Cart.new()
    c.pushing=true

func load_head(k:int)->bool:
    return k in [0,1] and c.transfer(stores,k,Trade.need(0),true)

func unload_head(k:int)->bool:
    return k in [0,1] and c.transfer(stores,k,Trade.need(0),false)

func spill()->bool:
    var n:=c.heads
    c.spill(Vector2(n,1))
    return c.heads<n

func recover(index:int,k:int)->bool:
    return k in [0,1] and c.recover(index,stores,k,Trade.need(0))

func round_trip()->void:
    var record:Array=bytes_to_var(var_to_bytes(c.pack()))
    c=Cart.new()
    c.restore(record)

func counts()->PackedInt32Array:
    return PackedInt32Array([stores[0],stores[1],c.heads,c.fallen.size()])

func _initialize()->void:
    Trade.Garden.new(false)
    var errors:=run(self)
    print("BARROW STRESS failed=",errors)
    quit(int(errors!=0))
