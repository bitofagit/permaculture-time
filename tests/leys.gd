extends SceneTree
const Model:=preload("res://sim/leys.gd")
func _initialize()->void:
    var failures:=run(func()->Model:return Model.new())
    print("LEYS failed=",failures)
    quit(int(failures>0))

static func run(make: Callable) -> int:
    var yard: Object = make.call()
    var tally: Array[int] = [0, 0]
    _initials(yard, tally)
    _first_bites(make, tally)
    _rejects(make, tally)
    _rest_unused(make, tally)
    _queries(make, tally)
    _order(make, tally)
    _bounds(make, tally)
    _clone(make, tally)
    _rewind(make, tally)
    _liveness(make, tally)
    _stress(make, tally)
    print("Ledger comparisons ",tally[0])
    return tally[1]

static func _mark(tally: Array[int], ok: bool) -> void:
    tally[0] = tally[0] + 1
    if not ok:
        if tally[1]<3:print_stack()
        tally[1] = tally[1] + 1

static func _cover(yard: Object, index: int, day: int) -> int:
    var value: int = yard.call("cover", index, day)
    return value

static func _available(yard: Object, day: int) -> bool:
    var value: bool = yard.call("available", day)
    return value

static func _graze(yard: Object, index: int, day: int, wet: bool) -> bool:
    var value: bool = yard.call("graze", index, day, wet)
    return value

static func _pack(yard: Object) -> PackedInt32Array:
    var record: PackedInt32Array = yard.call("pack")
    return record

static func _restore(yard: Object, record: PackedInt32Array) -> void:
    yard.call("restore", record)

static func _seed_cover(index: int) -> int:
    var seeds: Array[int] = [84, 67, 95]
    return seeds[index]

static func _bite(wet: bool) -> int:
    if wet:
        return 38
    return 32

static func _clamp_bite(before: int, wet: bool) -> int:
    var after: int = before - _bite(wet)
    if after < 0:
        return 0
    return after

static func _ranged(value: int) -> bool:
    return value >= 0 and value <= 100

static func _snap(yard: Object, day: int) -> Array[int]:
    var view: Array[int] = [0, 0, 0, 0]
    var i: int = 0
    while i < 3:
        view[i] = _cover(yard, i, day)
        i += 1
    if _available(yard, day):
        view[3] = 1
    return view

static func _same(a: Array[int], b: Array[int]) -> bool:
    var i: int = 0
    while i < a.size():
        if a[i] != b[i]:
            return false
        i += 1
    return true

static func _views_match(left: Object, right: Object, day: int, tally: Array[int]) -> void:
    var i: int = 0
    while i < 3:
        _mark(tally, _cover(left, i, day) == _cover(right, i, day))
        _mark(tally, _cover(left, i, day + 365) == _cover(right, i, day + 365))
        i += 1
    _mark(tally, _available(left, day) == _available(right, day))
    _mark(tally, _available(left, day + 1) == _available(right, day + 1))

static func _initials(yard: Object, tally: Array[int]) -> void:
    var i: int = 0
    while i < 3:
        _mark(tally, _cover(yard, i, 0) == _seed_cover(i))
        _mark(tally, _cover(yard, i, 40) == _seed_cover(i))
        _mark(tally, _ranged(_cover(yard, i, 0)))
        i += 1
    _mark(tally, _available(yard, 0))
    _mark(tally, _available(yard, 12))

static func _first_bites(make: Callable, tally: Array[int]) -> void:
    var dry_yard: Object = make.call()
    var before: int = _cover(dry_yard, 0, 0)
    _mark(tally, _graze(dry_yard, 0, 0, false))
    _mark(tally, _cover(dry_yard, 0, 0) == _clamp_bite(before, false))
    _mark(tally, not _available(dry_yard, 0))
    _mark(tally, _available(dry_yard, 1))
    _mark(tally, _cover(dry_yard, 1, 0) == 67)
    _mark(tally, _cover(dry_yard, 2, 0) == 95)
    var wet_yard: Object = make.call()
    before = _cover(wet_yard, 2, 3)
    _mark(tally, _graze(wet_yard, 2, 3, true))
    _mark(tally, _cover(wet_yard, 2, 3) == _clamp_bite(before, true))
    _mark(tally, _cover(wet_yard, 0, 3) == 84)
    _mark(tally, _cover(wet_yard, 1, 9) == 67)

static func _rejects(make: Callable, tally: Array[int]) -> void:
    var yard: Object = make.call()
    var start: Array[int] = _snap(yard, 0)
    _mark(tally, not _graze(yard, -1, 0, false))
    _mark(tally, not _graze(yard, 3, 0, true))
    _mark(tally, not _graze(yard, 1, -1, false))
    _mark(tally, _same(start, _snap(yard, 0)))
    _mark(tally, _available(yard, 0))
    _mark(tally, _graze(yard, 1, 4, false))
    var held: Array[int] = _snap(yard, 4)
    _mark(tally, not _graze(yard, 1, 4, true))
    _mark(tally, not _graze(yard, 0, 4, false))
    _mark(tally, not _graze(yard, 2, 3, false))
    _mark(tally, not _graze(yard, 8, 5, false))
    _mark(tally, _same(held, _snap(yard, 4)))
    _mark(tally, not _available(yard, 4))
    _mark(tally, _graze(yard, 0, 5, true))

static func _rest_unused(make: Callable, tally: Array[int]) -> void:
    var yard: Object = make.call()
    _mark(tally, _graze(yard, 1, 0, true))
    var after: int = _cover(yard, 1, 0)
    var prev: int = after
    var day: int = 1
    while day <= 16:
        var now: int = _cover(yard, 1, day)
        _mark(tally, now >= prev)
        _mark(tally, _ranged(now))
        prev = now
        day += 1
    _mark(tally, _cover(yard, 1, 365) == 100)
    _mark(tally, _cover(yard, 0, 365) == 84)
    _mark(tally, _cover(yard, 2, 800) == 95)
    _mark(tally, _cover(yard, 1, 0) == after)

static func _queries(make: Callable, tally: Array[int]) -> void:
    var yard: Object = make.call()
    _mark(tally, _graze(yard, 0, 2, false))
    var held: Array[int] = _snap(yard, 2)
    var i: int = 0
    while i < 3:
        _mark(tally, _ranged(_cover(yard, i, 2)))
        _mark(tally, _ranged(_cover(yard, i, 20)))
        i += 1
    _mark(tally, not _available(yard, 2))
    _mark(tally, _available(yard, 3))
    _mark(tally, _same(held, _snap(yard, 2)))
    _mark(tally, _graze(yard, 2, 3, false))

static func _order(make: Callable, tally: Array[int]) -> void:
    var yard: Object = make.call()
    _mark(tally, _graze(yard, 2, 1, true))
    var a0: int = _cover(yard, 0, 1)
    var a1: int = _cover(yard, 1, 1)
    var a2: int = _cover(yard, 2, 1)
    var ready: bool = _available(yard, 1)
    var b2: int = _cover(yard, 2, 1)
    var b0: int = _cover(yard, 0, 1)
    var later: bool = _available(yard, 2)
    var b1: int = _cover(yard, 1, 1)
    _mark(tally, a0 == b0)
    _mark(tally, a1 == b1)
    _mark(tally, a2 == b2)
    _mark(tally, not ready)
    _mark(tally, later)
    _mark(tally, _cover(yard, 2, 1) == a2)

static func _bounds(make: Callable, tally: Array[int]) -> void:
    var yard: Object = make.call()
    _mark(tally, not _graze(yard, -4, 0, false))
    _mark(tally, not _graze(yard, 4, 0, true))
    _mark(tally, _graze(yard, 1, 0, true))
    var day: int = 1
    while day <= 12:
        var before: int = _cover(yard, 1, day)
        _mark(tally, _ranged(before))
        _mark(tally, _graze(yard, 1, day, true))
        var after: int = _cover(yard, 1, day)
        _mark(tally, after == _clamp_bite(before, true))
        _mark(tally, after >= 0)
        day += 1
    _mark(tally, _cover(yard, 1, day + 364) == 100)
    _mark(tally, _ranged(_cover(yard, 0, day)))
    _mark(tally, _cover(yard, 0, day) == 84)

static func _clone(make: Callable, tally: Array[int]) -> void:
    var yard: Object = make.call()
    _mark(tally, _graze(yard, 0, 0, false))
    _mark(tally, _graze(yard, 2, 2, true))
    var record: PackedInt32Array = _pack(yard)
    var twin: Object = make.call()
    _restore(twin, record)
    _views_match(yard, twin, 2, tally)
    _mark(tally, _graze(yard, 1, 3, false) == _graze(twin, 1, 3, false))
    _views_match(yard, twin, 3, tally)

static func _rewind(make: Callable, tally: Array[int]) -> void:
    var yard: Object = make.call()
    _mark(tally, _graze(yard, 1, 1, false))
    var record: PackedInt32Array = _pack(yard)
    var held: Array[int] = _snap(yard, 1)
    _mark(tally, _graze(yard, 0, 2, true))
    _mark(tally, _graze(yard, 2, 4, false))
    _restore(yard, record)
    _mark(tally, _same(held, _snap(yard, 1)))
    _mark(tally, _cover(yard, 0, 1) == 84)
    _mark(tally, _graze(yard, 0, 2, true))
    _mark(tally, not _available(yard, 2))

static func _liveness(make: Callable, tally: Array[int]) -> void:
    var yard: Object = make.call()
    var day: int = 0
    while day < 24:
        _mark(tally, _available(yard, day))
        var index: int = day % 3
        var wet: bool = (day % 2) == 1
        var before: int = _cover(yard, index, day)
        _mark(tally, _graze(yard, index, day, wet))
        _mark(tally, _cover(yard, index, day) == _clamp_bite(before, wet))
        _mark(tally, not _available(yard, day))
        day += 1
    _mark(tally, _available(yard, 24))
    _mark(tally, _cover(yard, 0, 22 + 365) == 100)

static func _next_rng(rng: int) -> int:
    return (rng * 1103515245 + 12345) & 2147483647

static func _stress(make: Callable, tally: Array[int]) -> void:
    var yard: Object = make.call()
    var last_day: int = -1
    var used: Array[bool] = [false, false, false]
    var grazed_on: Array[int] = [-1, -1, -1]
    var after_bite: Array[int] = [0, 0, 0]
    var rng: int = 20261224
    var step: int = 0
    while step < 2400:
        rng = _next_rng(rng)
        var kind: int = rng % 6
        if kind == 0:
            rng = _next_rng(rng)
            var q_index: int = rng % 3
            rng = _next_rng(rng)
            var q_day: int = rng % 420
            var seen: int = _cover(yard, q_index, q_day)
            _mark(tally, _ranged(seen))
            if not used[q_index]:
                _mark(tally, seen == _seed_cover(q_index))
            elif q_day >= grazed_on[q_index]:
                _mark(tally, seen >= after_bite[q_index])
                if q_day >= grazed_on[q_index] + 365:
                    _mark(tally, seen == 100)
        elif kind == 1:
            rng = _next_rng(rng)
            var a_day: int = rng % 80
            if last_day < 0:
                _mark(tally, _available(yard, a_day))
            elif a_day == last_day:
                _mark(tally, not _available(yard, a_day))
            elif a_day == last_day + 1:
                _mark(tally, _available(yard, a_day))
        elif kind == 2 or kind == 3:
            rng = _next_rng(rng)
            var g_index: int = (rng % 5) - 1
            rng = _next_rng(rng)
            var g_day: int = last_day + (rng % 4) - 1
            if last_day < 0:
                g_day = rng % 3
            rng = _next_rng(rng)
            var wet: bool = (rng % 2) == 0
            var expect: bool = g_index >= 0 and g_index <= 2 and g_day >= 0 and (last_day < 0 or g_day > last_day)
            var watch_day: int = 0
            if last_day >= 0:
                watch_day = last_day
            var before_view: Array[int] = _snap(yard, watch_day)
            var before_cover: int = 0
            if g_index >= 0 and g_index <= 2 and g_day >= 0:
                before_cover = _cover(yard, g_index, g_day)
            var accepted: bool = _graze(yard, g_index, g_day, wet)
            _mark(tally, accepted == expect)
            if accepted:
                last_day = g_day
                used[g_index] = true
                grazed_on[g_index] = g_day
                after_bite[g_index] = _cover(yard, g_index, g_day)
                _mark(tally, after_bite[g_index] == _clamp_bite(before_cover, wet))
                _mark(tally, not _available(yard, g_day))
            else:
                _mark(tally, _same(before_view, _snap(yard, watch_day)))
        elif kind == 4:
            var record: PackedInt32Array = _pack(yard)
            var twin: Object = make.call()
            _restore(twin, record)
            var view_day: int = 0
            if last_day >= 0:
                view_day = last_day
            _views_match(yard, twin, view_day, tally)
        else:
            var snap: PackedInt32Array = _pack(yard)
            var view_day: int = 0
            if last_day >= 0:
                view_day = last_day
            var held: Array[int] = _snap(yard, view_day)
            if last_day >= 0:
                _graze(yard, 0, last_day + 1, false)
            else:
                _graze(yard, 0, 0, false)
            _restore(yard, snap)
            _mark(tally, _same(held, _snap(yard, view_day)))
        step += 1
