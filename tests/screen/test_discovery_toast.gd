extends GutTest
## The new-piece toast: one tap opens one card, whatever events the platform sends for it.


func _toast() -> DiscoveryToast:
	var t := DiscoveryToast.new()
	add_child_autofree(t)
	t.show_piece(3)
	t.show_piece(4)
	return t


func _mouse(pressed: bool, button := MOUSE_BUTTON_LEFT) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = pressed
	return e


func _touch(pressed: bool) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.pressed = pressed
	return e


func test_a_tap_sent_as_touch_and_mouse_opens_one_card() -> void:
	var t := _toast()
	watch_signals(t)
	# Android: one tap arrives as a touch and an emulated mouse click.
	t._gui_input(_touch(true))
	t._gui_input(_mouse(true))
	t._gui_input(_touch(false))
	t._gui_input(_mouse(false))
	assert_signal_emit_count(t, "pressed", 1)
	assert_eq(t.queued(), [4] as Array[int], "the second discovery is still waiting")


func test_a_release_without_a_press_does_nothing() -> void:
	var t := _toast()
	watch_signals(t)
	t._gui_input(_mouse(false))
	assert_signal_not_emitted(t, "pressed")


func test_the_mouse_wheel_does_not_open_a_card() -> void:
	var t := _toast()
	watch_signals(t)
	t._gui_input(_mouse(true, MOUSE_BUTTON_WHEEL_DOWN))
	t._gui_input(_mouse(false, MOUSE_BUTTON_WHEEL_DOWN))
	assert_signal_not_emitted(t, "pressed")


func test_a_plain_tap_opens_the_first_card() -> void:
	var t := _toast()
	watch_signals(t)
	t._gui_input(_mouse(true))
	t._gui_input(_mouse(false))
	assert_signal_emitted_with_parameters(t, "pressed", [3])
