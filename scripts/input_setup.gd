class_name InputSetup
## Builds the input map in code so keyboard, any gamepad (Xbox/GameSir/Leadjoy layout)
## and touch all drive the same actions.
##   A = sword / talk / open    B = merge (also RB)
##   X = use item               Y = switch item (also LB)    Start = pause
##   RT = shield (hold; tap just before a hit to parry)
##   LT = lock on (hold)        B while moving = dodge roll


static func setup() -> void:
	_action("move_left", [_key(KEY_A), _key(KEY_LEFT), _axis(JOY_AXIS_LEFT_X, -1.0), _btn(JOY_BUTTON_DPAD_LEFT)])
	_action("move_right", [_key(KEY_D), _key(KEY_RIGHT), _axis(JOY_AXIS_LEFT_X, 1.0), _btn(JOY_BUTTON_DPAD_RIGHT)])
	_action("move_up", [_key(KEY_W), _key(KEY_UP), _axis(JOY_AXIS_LEFT_Y, -1.0), _btn(JOY_BUTTON_DPAD_UP)])
	_action("move_down", [_key(KEY_S), _key(KEY_DOWN), _axis(JOY_AXIS_LEFT_Y, 1.0), _btn(JOY_BUTTON_DPAD_DOWN)])
	_action("item", [_key(KEY_L), _key(KEY_E), _btn(JOY_BUTTON_X)])
	_action("cycle_item", [_key(KEY_Q), _key(KEY_TAB), _btn(JOY_BUTTON_Y), _btn(JOY_BUTTON_LEFT_SHOULDER)])
	_action("shield", [_key(KEY_R), _key(KEY_C), _axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)])
	_action("target", [_key(KEY_F), _key(KEY_CTRL), _axis(JOY_AXIS_TRIGGER_LEFT, 1.0), _btn(JOY_BUTTON_LEFT_STICK)])
	_action("pause", [_key(KEY_ESCAPE), _key(KEY_P), _key(KEY_ENTER), _btn(JOY_BUTTON_START)])
	apply_swap(false)


## Swaps which face button swings the sword and which one merges.
static func apply_swap(swap: bool) -> void:
	var a := _btn(JOY_BUTTON_B if swap else JOY_BUTTON_A)
	var b := _btn(JOY_BUTTON_A if swap else JOY_BUTTON_B)
	_action("attack", [_key(KEY_J), _key(KEY_SPACE), a])
	_action("merge", [_key(KEY_K), _key(KEY_SHIFT), b, _btn(JOY_BUTTON_RIGHT_SHOULDER)])


static func _action(name: StringName, events: Array) -> void:
	if InputMap.has_action(name):
		InputMap.erase_action(name)
	InputMap.add_action(name, 0.25)
	for e in events:
		InputMap.action_add_event(name, e)


static func _key(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
	return e


static func _btn(b: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.device = -1
	e.button_index = b
	return e


static func _axis(a: JoyAxis, v: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.device = -1
	e.axis = a
	e.axis_value = v
	return e
