# Google Play Production Access — Closed Testing Summary (v1.1.0 / versionCode 2)

Use these factual notes (directly matching the commits and v1.1.0+2 release bundle) when answering Google Play Console's Closed Testing → Production Access questions.

---

## 1. Feedback Received During Closed Testing
- Testers reported that theme preference (Dark Mode), Metric/Imperial unit selection, pinned tools, and saved calculation history reset after closing and reopening the app.
- International testers outside the US requested support for local currency symbols (GBP, EUR, INR, PKR, AED, SAR, AUD, CAD) instead of only `$`.
- Several testers noticed that toggling between Metric and Imperial inside a calculator reset their typed measurements back to default values.
- In multi-shape calculators (Columns, Structural Steel, Plot Area, and Tanks), irrelevant dimension inputs (such as Rectangular Depth when Round/Circle was selected) remained visible and caused confusion.
- Contractors asked for a direct **Share** option to send formatted material estimates via WhatsApp/email, plus the ability to label saved estimates by room/project and restore exact inputs when reopening them.
- Testers requested stricter numeric validation (preventing accidental negative/malformed entries), easier keyboard dismissal, a quick **3-4-5 Square & Diagonal** layout check tool, and a **More Apps** option in Settings.

---

## 2. Changes Made in v1.1.0 (`versionCode: 2`) Based on Tester Feedback
1. **Added Offline Local Persistence (`8144e71`):** Implemented on-device JSON storage (`filesDir`) so theme mode, unit system, currency symbol, pinned calculators, and saved estimates persist reliably across app restarts without requiring internet or permissions.
2. **Added Selectable Currency Symbol (`b14269a`):** Added a 9-currency picker (`$`, `£`, `€`, `₹`, `Rs`, `AED`, `SAR`, `A$`, `C$`) in Settings applied dynamically across Rebar Cost, Building Cost Estimator, and Construction Loan EMI.
3. **Smart Unit Conversion & Dynamic Shape Inputs (`676ba9f`):** Switching Metric ↔ Imperial now automatically converts the user's current entered values instead of wiping them; irrelevant fields hide automatically and labels adapt when switching shapes in Columns, Steel Sections, Plot Area, and Tanks.
4. **Input Validation, Keyboard UX & Native Share Report (`6d3a9ec`):** Added numeric input formatters to block negative/invalid entries, zero-dimension warning indicators, tap-outside/scroll keyboard dismissal, and a one-tap **Share** button generating a formatted material report via Android's native share sheet.
5. **Named Saved Estimates with Exact Input Restore (`1f125a0`):** Users can now label saved estimates (e.g., *Garage Slab*, *Master Bedroom*), and tapping any saved entry in Saved Workspace restores the exact saved inputs and unit system.
6. **New 3-4-5 Square & Diagonal Calculator + More Apps (`fe23440` + `v1.1.0+2`):** Added a 23rd offline calculator for corner-squaring diagonal layout checks with a live blueprint schematic, plus a **More Apps** link in Settings.

---

## 3. How We Verified Stability Before Production
- Verified static analysis (`flutter analyze`) with 0 errors or warnings.
- Built and verified the signed release bundle (`app-release.aab`, `versionName: 1.1.0`, `versionCode: 2`) and confirmed zero regressions across Metric/Imperial switching, Dark/Light themes, and responsive phone/tablet/foldable layouts.
