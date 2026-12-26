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

Increment_ID :: Widget_ID(1)
Decrement_ID :: Widget_ID(2)

// rectangle
ui: UI

btn_increment := Button_Spec{id = Increment_ID}
btn_decrement := Button_Spec{id = Decrement_ID}

counter: int

layout_buttons :: proc(client_width: i32) {
	max_width :: 100
	height    :: 60
	gap       :: 20

	width := clamp((client_width - gap) / 2, 0, max_width)

	total_width := width * 2 + gap
	left := max(0, (client_width - total_width) / 2)
	top: i32 = 100

	btn_increment.bounds = Rect{
		left, top, left + width, top + height,
	}

	btn_decrement.bounds = rect_right_of(
		btn_increment.bounds, gap,
	)
}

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

	if button(&ui, btn_increment) {
		counter += 1
		update_title(hwnd, counter)
	}
	
	if button(&ui, btn_decrement) {
		counter -= 1
		update_title(hwnd, counter)
	}

	ui.mouse.event = .None

	// Mouse capture
	if was_active == 0 && ui.active != 0 {
		win.SetCapture(hwnd)
	} else if was_active != 0 && ui.active == 0 && win.GetCapture() == hwnd {
		win.ReleaseCapture()
	}

	// mouse leave tracking
	if was_hovered == 0 && ui.hovered != 0 {
		track := win.TRACKMOUSEEVENT{
			cbSize = size_of(win.TRACKMOUSEEVENT),
			dwFlags = win.TME_LEAVE,
			hwndTrack = hwnd,
		}

		win.TrackMouseEvent(&track)
	}

	// redraw only when visual state changes
	if was_hovered != ui.hovered || was_active != ui.active {
		bounds := win.RECT(btn_increment.bounds)
		win.InvalidateRect(hwnd, &bounds, false) 
		
		bounds = win.RECT(btn_decrement.bounds)
		win.InvalidateRect(hwnd, &bounds, false) 
	}
}

update_title :: proc(hwnd: win.HWND, count: int) {
	buffer: [64]byte
	wide_buffer: [64]u16

	title := fmt.bprintf(buffer[:], "Mado UI | Count: %d", count)
	wide_title := win.utf8_to_wstring(wide_buffer[:], title)

	win.SetWindowTextW(hwnd, wide_title)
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

		case win.WM_SIZE:
			client: win.RECT
			win.GetClientRect(hwnd, &client)

			layout_buttons(client.right - client.left)
			win.InvalidateRect(hwnd, nil, false)
			return 0
			
		case win.WM_PAINT:
			ps: win.PAINTSTRUCT

			dc := win.BeginPaint(hwnd, &ps)
			defer win.EndPaint(hwnd, &ps)

			background := Draw_Rect{
				bounds = Rect(ps.rcPaint),
				color = {30, 30, 30}
			}

			gdi_draw_rect(dc, background)
			gdi_draw_rect(dc, button_visual(&ui, btn_increment))
			gdi_draw_rect(dc, button_visual(&ui, btn_decrement))
			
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
