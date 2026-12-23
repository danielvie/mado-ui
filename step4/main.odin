package main

import win "core:sys/windows"

// 1. Register a Windows window class.
// 2. Create a native window.
// 3. Implement the message loop.
// 4. Implement our window procedure.
// 5. Draw using GDI.
// 6. Handle mouse input.
// 7. Build our first custom button.

// rectangle
rect := win.RECT{100, 100, 300, 160}
hovered: bool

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
			color := hovered ? win.RGB(60, 180, 220) : win.RGB(40, 140, 180)
			win.SetDCBrushColor(dc, color)
			win.FillRect(dc, &rect, brush)

			return 0
			
		case win.WM_MOUSEMOVE:
			x := win.GET_X_LPARAM(lp)
			y := win.GET_Y_LPARAM(lp)

			is_hovered := contains(rect, x, y)

			if hovered != is_hovered {
				hovered = is_hovered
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
