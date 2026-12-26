package main

Widget_ID :: distinct u32

rect_right_of :: proc "contextless" (r: Rect, gap: i32) -> Rect {
	width := r.right - r.left
	left := r.right + gap

	return Rect{
		left = left, 
		top = r.top,
		right = left + width,
		bottom = r.bottom,
	}
}

Button_Spec :: struct {
	id: Widget_ID,
	bounds: Rect,
}

Rect :: struct {
	left, top, right, bottom: i32,
}

UI :: struct {
	mouse: Mouse_Input,
	hovered: Widget_ID,
	active: Widget_ID,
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

button :: proc(ui: ^UI, spec: Button_Spec) -> bool {
	mouse := ui.mouse

	switch mouse.event {
		case .Move, .Press, .Release:
			inside := contains(spec.bounds, mouse.x, mouse.y)

			if inside {
				ui.hovered = spec.id
			} else if ui.hovered == spec.id {
				ui.hovered = 0
			}

			if mouse.event == .Press && inside {
				ui.active = spec.id
			}

			if mouse.event == .Release && ui.active == spec.id {
				ui.active = 0
				return inside
			}
		case .Leave:
			ui.hovered = 0
			
		case .Cancel:
			ui.active = 0

		case .None:
	}
	return false
}

button_visual :: proc(ui: ^UI, spec: Button_Spec) -> Draw_Rect {
	color := Color{40, 140, 180}

	if ui.active == spec.id && ui.hovered == spec.id {
		color = {20, 100, 140}
	} else if ui.hovered == spec.id {
		color = {60, 180, 220}
	}

	return Draw_Rect{
		bounds = spec.bounds, 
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