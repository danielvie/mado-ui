# mado-ui tutoring guide

## Resume here

Read **Current checkpoint** below before giving the next instruction. Inspect the named files on disk, including uncommitted edits. Daniel may have continued between sessions. Use `README.md` for the project goals, not as a progress tracker. `handoff/handoff-1-odin-basics.md` is historical. Do not restart lesson 1.

If Daniel says "next", continue from the first unfinished change. If he says "check", review his saved work and report concrete issues before advancing. If the files disagree with the checkpoint, reconcile them first. Ask about unsaved edits if needed.

## How to teach

- Daniel knows C++, Python, Rust and TypeScript. Focus on Odin, Win32 and immediate-mode UI design. Skip programming basics, quizzes and separate labs unless requested.
- Daniel writes the application. Guide him through one buildable change at a time. Name the file and procedure, and say whether to add, replace or move code. Do not edit his implementation unless he explicitly asks.
- Continue in `step4/`. Keep `step1/` through `step3/` as earlier examples. From the repository root, use `odin check step4` for type checking and `odin run step4` or `task run` to run the app.

## Keep the checkpoint current

After **every teaching step or review**, update the section below in this file before replying. This documentation update is expected even when Daniel writes all the code. Replace stale details rather than appending a session log.

Record the last completed change, any work in progress or blocker, the relevant files, what was actually checked, and the next concrete action. If you only gave instructions, mark them as awaiting Daniel's implementation. Do not mark a step complete just because you showed the code. Distinguish a successful type check from verified runtime behavior. Re-read the checkpoint before editing it if another session may have updated it.

## Current checkpoint

**Completed: 10.6, responsive sizing.** The working app is in `step4/`. The left rectangle increments the title-bar counter and the right decrements it. The UI uses its own `Rect`, `Color` and `Draw_Rect` types.

- `step4/main.odin`: Win32 message loop, mouse translation and capture, counter, title and paint dispatch. `handle_mouse` calls `button` on input; `WM_PAINT` calls `button_visual` separately.
- `step4/ui.odin`: platform-independent hit testing, input, button behavior and visual description. `UI.hovered` and `UI.active` are `Widget_ID` values. Zero means no widget.
- `step4/gdi.odin`: `gdi_draw_rect` converts the UI bounds to `win.RECT` and draws with GDI.

`WM_SIZE` calls `layout_buttons` in `step4/main.odin`. Daniel now clamps each button's width to 0–100 pixels after reserving the 20-pixel gap. `rect_right_of` in `step4/ui.odin` places the second button. `odin check step4` passed. Runtime pixel scans at y = 130 confirmed 82-pixel buttons at client widths 184 and 185, and 100-pixel buttons at 220 and 434. Synthetic clicks on both sides of each gap boundary confirmed both buttons fire correctly and the gap does not.

**Next: 11.1, Tab focus.** Introduce `UI.focused` as a separate `Widget_ID` and show a visible focus indicator as Tab cycles between buttons. No keyboard changes yet. `tasks/plan.md` outlines the proposed roadmap and `tasks/todo.md` lists checks for lessons 11 and 12.
