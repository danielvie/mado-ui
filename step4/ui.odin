package main

Rect :: struct {
	left, top, right, bottom: i32,
}

UI :: struct {
	mouse: Mouse_Input,
	hovered: bool,
	active: bool,
}

Mouse_Event :: enum {
	None,
	Move,
	Press,
	Release,
	Leave,
	Cancel,
}

Mouse_Input :: struct {
	x, y: i32,
	event: Mouse_Event
}

// "contextless"  means the procedure doesnt require oding implicit runtime context
contains :: proc "contextless" (r: Rect, x, y: i32) -> bool {
	return x >= r.left && x < r.right &&
	       y >= r.top && y < r.bottom
}

button :: proc(ui: ^UI, rect: Rect) -> bool {
	mouse := ui.mouse

	switch mouse.event {
		case .Move:
			ui.hovered = contains(rect, mouse.x, mouse.y)

		case .Press:
			ui.hovered = contains(rect, mouse.x, mouse.y)
			ui.active = ui.hovered

		case .Release:
			ui.hovered = contains(rect, mouse.x, mouse.y)
			clicked := ui.active && ui.hovered
			ui.active = false

			return clicked

		case .Leave:
			ui.hovered = false
			
		case .Cancel:
			ui.active = false

		case .None:
	}
	return false
}

button_visual :: proc(ui: ^UI, bounds: Rect) -> Draw_Rect {
	color := Color{40, 140, 180}

	if ui.active && ui.hovered {
		color = {20, 100, 140}
	} else if ui.hovered {
		color = {60, 180, 220}
	}

	return Draw_Rect{
		bounds = bounds, 
		color = color,
	}
}

Color :: struct {
	r, g, b: u8
}

Draw_Rect :: struct {
	bounds: Rect,
	color: Color, 
}