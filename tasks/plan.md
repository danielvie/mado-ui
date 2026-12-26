# Mado UI learning plan after 10.6

Keep working in `step4/`, one buildable change at a time. Daniel writes the application. `AGENTS.md` records the current checkpoint. See [the checklist](todo.md) for the next lessons.

## Next milestones

1. **11. Keyboard input.** Separate focus from hover and press ownership. Use Tab to select a button and Space to activate it. A held key or a canceled press must not produce extra clicks.
2. **12. Button identity and accessibility.** Give each action a visible symbol and a descriptive name. Explore how Windows UI Automation exposes names, roles and actions. A painted symbol alone does not make a custom widget accessible.

## Proposed later topics

- **13. Immediate-mode drawing.** Produce a short list of drawing commands and replay it with GDI. Keep Win32 input handling separate from painting so a repaint never repeats a click.
- **14. Direct3D 11.** Start with a clear and present, handle resizing, then draw the same buttons. Compare the results with GDI without changing counter logic.
- **15. Text and display scaling.** Explore DirectWrite, text measurement and DPI changes using the counter as an example.
- **16. Clipping and scrolling.** Clip drawing to a viewport and keep pointer coordinates aligned with scrolled content.
- **Optional experiment.** Move a small piece of counter logic behind a C-compatible interface, possibly using Zig. Keep the UI in Odin.

Choose the UI Automation integration approach and the details of later lessons when those steps become current. No renderer rewrite is needed to start keyboard navigation.
