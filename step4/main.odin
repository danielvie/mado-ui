package main

import win "core:sys/windows"

// 1. Register a Windows window class.
// 2. Create a native window.
// 3. Implement the message loop.
// 4. Implement our window procedure.
// 5. Draw using GDI.
// 6. Handle mouse input.
// 7. Build our first custom button.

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

			// background
			win.SetDCBrushColor(dc, win.RGB(30, 30, 30))
			win.FillRect(dc, &ps.rcPaint, brush)

			// rectangle
			rect := win.RECT{100, 100, 300, 160}

			win.SetDCBrushColor(dc, win.RGB(40, 140, 180))
			win.FillRect(dc, &rect, brush)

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
