package main

import "base:runtime"
import "core:fmt"
import win "core:sys/windows"

// 1. Register a Windows window class.
// 2. Create a native window.
// 3. Implement the message loop.
// 4. Implement our window procedure.
// 5. Draw using GDI.
// 6. Handle mouse input.
// 7. Build our first custom button.


UI :: struct {
	mouse: Mouse_Input,
	hovered: bool,
	active: bool,
}

// rectangle
ui: UI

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

rect := win.RECT{100, 100, 300, 160}
counter: int

handle_mouse :: proc(
	hwnd: win.HWND,
	event: Mouse_Event,
	lp: win.LPARAM = 0,
) {
	was_hovered := ui.hovered
	was_active := ui.active 

	ui.mouse = Mouse_Input{
		x = win.GET_X_LPARAM(lp),
		y = win.GET_Y_LPARAM(lp),
		event = event,
	}

	if button(&ui, rect) {
		counter += 1
		update_title(hwnd, counter)
	}

	ui.mouse.event = .None

	// Mouse capture
	if !was_active && ui.active {
		win.SetCapture(hwnd)
	} else if was_active && !ui.active && win.GetCapture() == hwnd {
		win.ReleaseCapture()
	}

	// mouse leave tracking
	if !was_hovered && ui.hovered {
		track := win.TRACKMOUSEEVENT{
			cbSize = size_of(win.TRACKMOUSEEVENT),
			dwFlags = win.TME_LEAVE,
			hwndTrack = hwnd,
		}

		win.TrackMouseEvent(&track)
	}

	// redraw only when visual state changes
	if was_hovered != ui.hovered || was_active != ui.active {
		win.InvalidateRect(hwnd, &rect, false) 
	}
}

button :: proc(ui: ^UI, rect: win.RECT) -> bool {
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

update_title :: proc(hwnd: win.HWND, count: int) {
	buffer: [64]byte
	wide_buffer: [64]u16

	title := fmt.bprintf(buffer[:], "Mado UI | Count: %d", count)
	wide_title := win.utf8_to_wstring(wide_buffer[:], title)

	win.SetWindowTextW(hwnd, wide_title)
}

// "contextless"  means the procedure doesnt require oding implicit runtime context
contains :: proc "contextless" (r: win.RECT, x, y: i32) -> bool {
	return x >= r.left && x < r.right &&
	       y >= r.top && y < r.bottom
}

// "system" the calling convention of the procedure, 
// making it compatible with what jwindows expects
window_proc :: proc "system" (
	hwnd: win.HWND,
	msg: win.UINT,
	wp: win.WPARAM,
	lp: win.LPARAM,
) -> win.LRESULT {
	
	context = runtime.default_context()
	switch msg {
		case win.WM_DESTROY:
			win.PostQuitMessage(0)
			return 0

		case win.WM_PAINT:
			ps: win.PAINTSTRUCT

			dc := win.BeginPaint(hwnd, &ps)
			defer win.EndPaint(hwnd, &ps)

			background := Draw_Rect{
				bounds = ps.rcPaint,
				color = {30, 30, 30}
			}

			gdi_draw_rect(dc, background)
			gdi_draw_rect(dc, button_visual(&ui, rect))
			
			return 0
			
		case win.WM_MOUSEMOVE:
			handle_mouse(hwnd, .Move, lp)
			return 0

		case win.WM_MOUSELEAVE:
			handle_mouse(hwnd, .Leave)
			return 0

		case win.WM_LBUTTONDOWN:
			handle_mouse(hwnd, .Press, lp)
			return 0

		case win.WM_LBUTTONUP:
			handle_mouse(hwnd, .Release, lp)
			return 0

		case win.WM_CAPTURECHANGED:
			handle_mouse(hwnd, .Cancel)
			return 0
	}

	return win.DefWindowProcW(hwnd, msg, wp, lp)
}

Color :: struct {
	r, g, b: u8
}

Draw_Rect :: struct {
	bounds: win.RECT,
	color: Color, 
}

button_visual :: proc(ui: ^UI, bounds: win.RECT) -> Draw_Rect {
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

gdi_draw_rect :: proc(dc: win.HDC, cmd: Draw_Rect) {
	brush := win.HBRUSH(win.GetStockObject(win.DC_BRUSH))

	c := cmd.color
	bounds := cmd.bounds

	win.SetDCBrushColor(dc, win.RGB(c.r, c.g, c.b))
	win.FillRect(dc, &bounds, brush)
}

main :: proc() {

	// windows class for handling window
	wc := win.WNDCLASSW {
		lpfnWndProc   = window_proc,
		hInstance     = win.HINSTANCE(win.GetModuleHandleW(nil)),
		hCursor       = win.LoadCursorA(nil, win.IDC_ARROW),
		lpszClassName = win.L("MadoWindow"),
	}

	if win.RegisterClassW(&wc) == 0 {
		panic("failed to register windows class")
	}

	hwnd := win.CreateWindowExW(
		0,                                        // extended styles
		wc.lpszClassName,                         // registered class
		win.L("Mado UI"),                         // window title
		win.WS_OVERLAPPEDWINDOW | win.WS_VISIBLE, // window styles
		win.CW_USEDEFAULT,
		win.CW_USEDEFAULT,                        // position (x, y)
		800,
		600,                                      // width, height
		nil,                                      // parent window
		nil,                                      // menu
		wc.hInstance,                             // module instance
		nil,                                      // additional data
	)

	if hwnd == nil {
		panic("failed to create window")
	}

	update_title(hwnd, counter)

	msg: win.MSG

	for {
		result := win.GetMessageW(&msg, nil, 0, 0)

		if result == -1 {
			panic("failed to retrieve message")
		}

		if result == 0 {
			break
		}

		win.TranslateMessage(&msg)
		win.DispatchMessageW(&msg)
	}
}
