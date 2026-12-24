package main

import win "core:sys/windows"

gdi_draw_rect :: proc(dc: win.HDC, cmd: Draw_Rect) {
	brush := win.HBRUSH(win.GetStockObject(win.DC_BRUSH))

	c := cmd.color
	bounds := win.RECT(cmd.bounds)

	win.SetDCBrushColor(dc, win.RGB(c.r, c.g, c.b))
	win.FillRect(dc, &bounds, brush)
}