# Mado UI lesson checklist

Start from 10.6. Work in order. For each step, run `odin check step4`, then `task run` and perform the check below. Paths are relative to `step4/`.

## 11. Keyboard input

- [ ] **11.1 Tab focus** (`ui.odin`, `main.odin`, `gdi.odin`). Track `UI.focused` and draw an outline. Tab cycles between buttons without changing the counter. Hovering the other button leaves focus visible.
- [ ] **11.2 Mouse and reverse navigation** (`ui.odin`, `main.odin`). A mouse press gives the button focus. With no initial selection, Shift+Tab selects the last button. Subsequent presses cycle backward.
- [ ] **Checkpoint:** Verify the focus indicator follows the selected button through resize and remains distinct from hover.
- [ ] **11.3 Space activation** (`ui.odin`, `main.odin`). Holding Space shows a pressed state. Releasing fires the focused action once, regardless of key repeat. Keyboard input does not capture the mouse.
- [ ] **11.4 Cancellation** (`ui.odin`, `main.odin`). Changing focus or switching windows during a Space press cancels it. Returning to the app leaves no stuck press.
- [ ] **Checkpoint:** Exercise both buttons with keyboard and mouse. Neither cross-button drag changes the count.

## 12. Button identity and accessibility

- [ ] **12.1 Visible symbols** (`ui.odin`, `main.odin`, `gdi.odin`). Draw plus and minus marks centered in the respective buttons. Resize and verify alignment.
- [ ] **12.2 Accessible names** (`ui.odin`, `main.odin`). Associate each ID with a descriptive action name. Inspect the mapping and compare it with what Windows currently exposes.
- [ ] **Checkpoint:** Confirm symbols and names correspond to the actual counter actions. Distinguish internal metadata from information available to assistive tools.
- [ ] **12.3 Windows accessibility** (`main.odin` and a Windows accessibility module). Choose a provider approach, then split implementation into small lessons. Verify both controls in an accessibility inspector and invoke each once.

See [the roadmap](plan.md) for later topics.
