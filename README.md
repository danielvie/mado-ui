# mado-ui

A study project for learning Odin by building a custom immediate-mode UI on Windows. Rex terminal is the architectural reference. The goal is to explain how a button works, from mouse input to pixels, rather than build a terminal or ship a UI library.

Start with all application and UI code in Odin. Use Windows APIs directly and write the widgets ourselves. Later, try moving a small piece of application logic into another language, possibly Zig, while keeping the UI in Odin.

## Run the counter

From the repository root on Windows, run `odin run step4` or `task run`. Click the plus button or press Space to increment the count in the title bar. Drag outside the button before releasing to cancel.

Continue building the app in `step4/`. Keep `step1/` through `step3/` as earlier examples. Explain Odin and Win32 decisions as they come up and leave exercises and quizzes for when the learner asks.

## How a button works

A frame is one update of what the window shows. In immediate mode, the application calls a `button` procedure each frame that it wants the button to appear. The procedure checks the input, describes what to draw and tells the application whether the user clicked. Stop calling it and the button disappears on the next redraw.

Imagine a button that adds one to a counter. The mouse starts over it:

| Frame | Input | What happens | Count |
| --- | --- | --- | --- |
| 1 | Press | The UI remembers which button received the press. | 0 |
| 2 | Hold | The button still looks pressed. | 0 |
| 3 | Release inside | The button reports a click once. The application adds one. | 1 |
| 4 | No new input | The button reports no click. | 1 |

Release outside instead and the UI clears the press without reporting a click. This is why immediate mode still needs memory. The application owns the count. The UI remembers which button is active. The renderer only needs to know what to draw this frame.

## Suggested learning order

1. **Run a small Odin program.** Print a counter before and after calling a procedure. Learn where execution starts, how to store a value and how to run the program again after an edit.
2. **Try the button on paper, then in the console.** Feed a few made-up mouse positions and press or release events to an Odin procedure. Reproduce the table above, then change the release position. This isolates the click rules from Windows and graphics code.
3. **Open a native window.** Use Odin's `core:sys/windows` bindings. Learn how Windows delivers messages, how to request a redraw and how to close cleanly. Draw a solid rectangle with a simple Windows drawing call first.
4. **Connect real input.** Reuse the click rules. Change the rectangle's color on hover and press. Show the count in the window title so we can see the result before learning to draw text.
5. **Add a second button.** Give each button a stable identity. Press one and release over the other. Neither should fire. Use this example to explore layout, keyboard focus and how controls get names for accessibility.
6. **Change how we draw.** Try Direct3D 11 with the same buttons. The click rules and counter should stay the same. Then study text, clipping, scrolling and more advanced drawing one topic at a time.

## What to take from Rex

The reference is a user-provided Grok research note, not a verified account of Rex internals. Its most useful idea here is to keep application logic, interaction and drawing separate. Start with ordinary procedures. A second language or a library boundary can wait until there's a concrete piece of logic to move.

The note puts graphics first. That would make a first click depend on learning several unrelated systems. Keep these topics for later experiments:

- **Rendering.** Direct3D 11 can draw many rectangles together. A signed distance field lets a shader compute effects such as rounded edges. Neither batching nor a single GPU pass defines immediate mode. Measure before optimizing.
- **Text.** Shaping chooses and positions glyphs. Rasterization turns their outlines into pixels. Explore DirectWrite first. The note also suggests ClearType, a glyph atlas and `kb_text_shape.h`. Treat those as separate choices, not prerequisites for a label.
- **Windows integration.** Keep native window controls and dialogs where useful. Explore display scaling and how to expose custom controls to Windows UI Automation. AccessKit is one possible bridge.
- **Build and language boundaries.** Consider `build.odin` when shader compilation or foreign builds justify it. In a later phase, try calling a separate core through a small C-compatible interface. No separate server is needed for the exercises.

[Handoff for the first lesson](handoff/handoff-1-odin-basics.md)
