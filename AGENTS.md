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

**Completed: 9.5, separate UI geometry from Win32.** The working app is in `step4/`. One custom rectangle increments the title-bar counter when pressed and released inside. The UI uses its own `Rect`, `Color` and `Draw_Rect` types.

- `step4/main.odin`: Win32 message loop, mouse translation and capture, counter, title and paint dispatch. `handle_mouse` calls `button` on input; `WM_PAINT` calls `button_visual` separately.
- `step4/ui.odin`: platform-independent hit testing, input, button behavior and visual description. `UI.hovered` and `UI.active` are `Widget_ID` values. Zero means no widget.
- `step4/gdi.odin`: `gdi_draw_rect` converts the UI bounds to `win.RECT` and draws with GDI.

**10.1, stable widget IDs: implemented, runtime check pending.** Daniel uses `Increment_ID` for input and painting. The mouse leave tracking condition is already correct in `step4/main.odin` in `handle_mouse`, below `// mouse leave tracking`. `odin check step4` passed. The current code draws a plain rectangle and handles mouse input, despite the README mentioning a plus sign and Space.

**Next:** Verify the first button still hovers and clicks correctly at runtime. Then add a second button with its own ID and redraw both when state changes. Pressing one and releasing over the other must fire neither.
