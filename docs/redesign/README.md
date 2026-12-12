# The dial redesign: drawings and notes (D52)

What to build is in `../MASTER_PLAN.md` (D52 and Appendix D) and `../BUILD_ORDER.md` (Phase R). Where these notes differ, those win.

- **The canvas:** https://claude.ai/artifact/UXM7aPRsf5CoBJx4GXGV4t, private to Ahmad. Build to its pages "The whole app" and "Dial at the bottom".
- **`src/`** is the SwiftUI the pictures were made from: `Road.swift` is Home, `Dial.swift` the Add screen, `Screens.swift` the other tabs and Settings. Sketches with fixed sizes and made-up numbers: copy the look, not the code. It isn't part of the app.
- **`build.sh`** installs it as "Draft" on the iPhone 17 Pro simulator, once that is booted. `shot.sh NAME -tab 0..3 [-dark YES]` takes a picture into the temporary folder's `out/`.
- **`HANDOVER.md`** (the dial, and what Ahmad said each round) and **`WHOLE-APP.md`** (the other tabs) are the notes as written on 11 December, before he locked the design in.
