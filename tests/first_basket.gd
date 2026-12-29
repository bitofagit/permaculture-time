extends SceneTree
## A small experiment with the real sharing rules. No window or save files.
## From the project folder, run this after the first Godot import.
## godot --headless --script res://tests/first_basket.gd

const Farm := preload("res://sim/walk.gd")
var mistakes := 0


# Try adding check_basket(10, 7) below. The first number is the number
# of apples we store. The second is your prediction for what stays at home.
func _initialize() -> void:
    check_basket(7, 7)    # One apple above the reserve stays on the shelf.
    check_basket(8, 6)    # Two spare apples are enough for a visit.
    check_basket(12, 9)   # A neighbour takes at most three at a time.

    # A non-zero exit code tells a test runner that something went wrong.
    if mistakes > 0:
        quit(1)
        return
    print("PASS First basket")
    quit(0)


func check_basket(stored: int, expected_left: int) -> void:
    # Each example starts with a fresh farm so one visit cannot use up
    # the next example's weekly allowance.
    var farm := Farm.new()
    var apple: int = farm.garden.ids["apple"]
    farm.trade.barn[apple] = stored

    # These are the same calls used by the barn and the farm clock.
    # Run just the chores due in the next two game minutes.
    farm.common.invite(farm.trade, farm.minute)
    farm.chores(farm.minute, 2)

    var left: int = farm.trade.barn[apple]
    print(stored, " stored, ", stored - left, " shared, ", left, " left")
    if left != expected_left:
        mistakes += 1
        printerr("FAIL With ", stored, " apples, expected ", expected_left, " left but found ", left)
