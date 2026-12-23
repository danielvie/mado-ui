package main

import "core:fmt"

Mouse_Event :: enum {
	None,
	Press,
	Release,
}

Frame :: struct {
	x:     int,
	event: Mouse_Event,
}

Button_State :: struct {
	active: bool,
}

button :: proc(state: ^Button_State, input: Frame) -> bool {
	hovered := input.x >= 0 && input.x < 100

	switch input.event {
	case .Press:
		state.active = hovered
	case .Release:
		clicked := state.active && hovered
		state.active = false
		return clicked
	case .None:
		// Moving the pointer doesn't change which button received the press.
	}
	return false
}

main :: proc() {
	frames := [?]Frame{
		{50,  .Press},
		{120, .None},
		{50,  .None},
		{50,  .Release},
		{50,  .None},
	}

	state: Button_State
	count := 0
	for input in frames {
		clicked := button(&state, input)
		if clicked {
			count += 1
		}
		fmt.println(input.event, "x:", input.x, "active:", state.active, "clicked:", clicked, "count:", count)
	}
}
