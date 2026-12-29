# Google Play Store Listing — PrimeBuild (`com.primebuild.constructioncalculator`)

---

## 1. App Name *(≤ 30 characters)*

- **Recommended (29/30 chars):**
  `PrimeBuild: Construction Calc`
- **Alternative Options (all ≤ 30 chars):**
  - `PrimeBuild Construction Calc` *(28 chars)*
  - `PrimeBuild: Civil & Build Calc` *(30 chars)*
  - `PrimeBuild: Material Estimator` *(30 chars)*

---

## 2. Short Description *(79 / 80 characters)*

```text
22 offline construction & civil calculators: concrete, brick, rebar, roof & EMI
```

---

## 3. Full Description *(~1,950 / 4,000 characters — Clean Plain Text)*

```text
PrimeBuild is an offline construction and civil engineering calculator designed for site engineers, contractors, quantity surveyors, architects, carpenters, and homeowners.

Quickly estimate concrete volumes, mix ratios, bricks, plaster, paint, tiles, steel rebar weight, roof pitch, staircases, earthwork, and project costs. Switch anytime between Metric (m, mm) and Imperial (ft, in) units, view blueprint schematic diagrams, and copy formatted estimates to your clipboard.

Key Features:
- Works completely offline on remote job sites and indoors without internet.
- Supports both Metric (m, mm) and Imperial (ft, in) measurement systems.
- Includes visual blueprint diagrams for slabs, columns, walls, stairs, roofs, beams, trenches, and tanks.
- Shows clear material mix breakdowns, bag counts, and waste factors.
- Pin frequently used tools, save session estimates, and switch between Light and Dark themes.
- Requires no account, no login, and collects no personal data.

Included Calculators:
- Concrete and Mix: Concrete Slab and Mix (M10 to M25), Round and Rectangular Columns, Staircase and Stringer Layout.
- Masonry and Walls: Brick Wall and Mortar, Concrete Block (CMU) Wall.
- Finishing and Interiors: Wall Plastering, Paint and Primer, Floor and Wall Tiles, Drywall and Gypsum Sheets.
- Steel and Reinforcement: Steel Rebar Weight, Structural Steel Sections (Round, Square, Flat, Pipe), Slab Rebar Mesh.
- Structure and Roofing: RCC Beam Estimator, Isolated Footing, Roof Pitch and Shingles, Timber Wall Framing and Studs.
- Earthwork and Site: Excavation and Fill with Swell Factor, Trench and Pipe Bedding.
- Area, Volume, and Cost: Plot and Shape Area (sq m, sq ft, acres, hectares), Tank and 3D Storage Capacity (liters, US gallons), Building Cost Estimator, and Loan EMI Calculator.

Built-in Unit Converter:
Convert Length, Area, Volume, Weight, Pressure, and Temperature with one-tap copy for every unit equivalent.

Disclaimer: All calculations are intended for general material quantity and budget estimation only. Always verify structural designs and local building codes with a licensed engineer before construction.
```

---

## 4. Release Notes — v1.1.0 *(≤ 500 characters)*

```text
What's new in PrimeBuild v1.1.0 (based on tester feedback):
- Offline persistence: theme, units, currency, pinned tools & saved estimates now stay saved across restarts
- Smart unit switching: entered dimensions auto-convert between Metric & Imperial without resetting
- Currency selector: choose $, £, €, ₹, Rs, AED, SAR, A$, or C$ in Settings
- Named saved estimates: label projects & tap to reload exact inputs
- Share formatted estimates directly + new 3-4-5 Square & Diagonal calculator + More Apps
```

---

## 5. Google Play Console Form Answers

- **Package ID:** `com.primebuild.constructioncalculator`
- **App / Game:** App
- **Free or Paid:** Free
- **Category:** `Tools`
- **Tags (up to 5):** `Tools`, `Productivity`, `Calculators`, `Construction`
- **Target Audience:** `18 and over` (or `13–15, 16–17, 18+` — do **not** select under 13)
- **Ads:** `Yes, my app contains ads` *(ready for future AdMob integration)*
- **Data Safety (v1.0.0):** *Does your app collect or share any of the required user data types?* → **No** *(update this and Advertising ID to Yes in the release where you add the AdMob SDK)*
- **Financial Features:** **No** (offline math formula only)
- **Privacy Policy:** Host `store_assets/privacy_policy.html` (e.g., on GitHub Pages) and paste its HTTPS URL in Play Console.

---

## 6. Promo Video Script & Upload Guide

Upload `store_assets/video/promo_video_1080p.mp4` (1920×1080, 30fps, 18.4s) to YouTube (Public or Unlisted, monetization off) and paste the URL into **Play Console → Main Store Listing → Video**.

Optional voiceover timing:
- `0:00–0:03`: *"Meet PrimeBuild — 22 offline construction calculators in your pocket."*
- `0:03–0:07`: *"Estimate concrete slabs, mix ratios, cement bags, and aggregates with live 3D blueprint diagrams."*
- `0:07–0:11`: *"Calculate roof pitch, rafters, stairs, steel rebar, and brickwork in Metric or Imperial."*
- `0:11–0:15`: *"Convert engineering units across six categories with one tap."*
- `0:15–0:18`: *"Built for every job site — 100% offline with Dark Blueprint Mode. Download PrimeBuild today."*

---

## 7. Asset Checklist in `store_assets/`

| Asset | Dimensions / Format | Path |
|---|---|---|
| Signed Release AAB | `.aab` (signed with `wishpool`) | `../build/app/outputs/bundle/release/app-release.aab` |
| App Icon | `512 × 512` PNG | `store_assets/icon_512x512.png` |
| Feature Graphic | `1024 × 500` PNG | `store_assets/feature_graphic_1024x500.png` |
| Phone Screenshots (×6) | `1080 × 1920` PNG | `store_assets/phone/01_home_dashboard.png` … `06_settings_workspace.png` |
| Foldable Screenshots (×4) | `1812 × 2176` PNG | `store_assets/foldable/01_foldable_home.png` … `04_foldable_converter.png` |
| 7-inch Tablet (×4) | `1200 × 1920` PNG | `store_assets/tablet_7inch/01_home.png` … `04_converter.png` |
| 10-inch Tablet (×4) | `1600 × 2560` PNG | `store_assets/tablet_10inch/01_home.png` … `04_converter.png` |
| Promo Video | `1920 × 1080` MP4 (18.4s) | `store_assets/video/promo_video_1080p.mp4` |
| Privacy Policy | HTML | `store_assets/privacy_policy.html` |
