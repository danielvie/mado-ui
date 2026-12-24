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

			brush := win.HBRUSH(win.GetStockObject(win.DC_BRUSH))

			// draw background
			win.SetDCBrushColor(dc, win.RGB(30, 30, 30))
			win.FillRect(dc, &ps.rcPaint, brush)
			
			// draw rectangle
			color := win.RGB(40, 140, 180)
			if ui.active && ui.hovered {
				color = win.RGB(20, 100, 140)
			} else if ui.hovered {
				color = win.RGB(60, 180, 220)
			} 
			
			win.SetDCBrushColor(dc, color)
			win.FillRect(dc, &rect, brush)

			return 0
			
		case win.WM_MOUSEMOVE:
			x := win.GET_X_LPARAM(lp)
			y := win.GET_Y_LPARAM(lp)

			is_hovered := contains(rect, x, y)

			if ui.hovered != is_hovered {
				ui.hovered = is_hovered

				if ui.hovered {
					track := win.TRACKMOUSEEVENT{
						cbSize    = size_of(win.TRACKMOUSEEVENT),
						dwFlags   = win.TME_LEAVE,
						hwndTrack = hwnd,
					}

					win.TrackMouseEvent(&track)
				}
				
				win.InvalidateRect(hwnd, &rect, false)
			}

			return 0

		case win.WM_MOUSELEAVE:
			if ui.hovered {
				ui.hovered = false
				win.InvalidateRect(hwnd, &rect, false)
			}

			return 0

		case win.WM_LBUTTONDOWN:
			x := win.GET_X_LPARAM(lp)
			y := win.GET_Y_LPARAM(lp)

			if contains(rect, x, y) {
				ui.active = true
				win.SetCapture(hwnd)
				win.InvalidateRect(hwnd, &rect, false)
			}

			return 0

		case win.WM_LBUTTONUP:
			x := win.GET_X_LPARAM(lp)
			y := win.GET_Y_LPARAM(lp)
			
			if  ui.active {
				ui.hovered = contains(rect, x, y)
				ui.active = false
				
				win.ReleaseCapture()

				if ui.hovered {
					counter += 1
					update_title(hwnd, counter)
				}
				
				win.InvalidateRect(hwnd, &rect, false)
			}
			
			return 0

		case win.WM_CAPTURECHANGED:
			if ui.active {
				ui.active = false
				win.InvalidateRect(hwnd, &rect, false)
			}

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
