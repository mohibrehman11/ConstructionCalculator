# Complete Google Play Console Upload Guide — PrimeBuild (`v1.1.2+4`)

**Package ID:** `com.primebuild.constructioncalculator`  
**Release Bundle:** `build/app/outputs/bundle/release/app-release.aab`  
**Version:** `1.1.2` (`versionCode: 4`)  
**Developer Website:** `https://wishpool-arcade.pages.dev/`  
**AdMob App ID:** `ca-app-pub-2680165054071022~5331439336`

---

## Step 1: Verify Privacy Policy & `app-ads.txt`

1. **Privacy Policy:** Ensure `store_assets/privacy_policy.html` is hosted at a public **HTTPS** URL (e.g., on `https://wishpool-arcade.pages.dev/privacy-policy.html` or GitHub Pages) and opens with HTTP 200 without login.
2. **AdMob `app-ads.txt`:** Confirm `https://wishpool-arcade.pages.dev/app-ads.txt` contains:
   ```text
   google.com, pub-2680165054071022, DIRECT, f08c47fec0942fa0
   ```
   And ensure `https://wishpool-arcade.pages.dev/` is entered as your **Website** under **Play Console → Store settings**.

---

## Step 2: Upload the Promo Video to YouTube (Recommended)

1. Upload `store_assets/video/promo_video_1080p.mp4` (1920×1080, 18.4s) to YouTube Studio.
2. Set visibility to **Public** or **Unlisted** (never Private).
3. Keep **Monetization OFF** and **Allow embedding ON**.
4. Copy the standard YouTube link (`https://www.youtube.com/watch?v=...`).

---

## Step 3: Complete / Update "App Content" Declarations (Required for AdMob Build)

Go to **Policy and programmes → App content** and verify every item:

1. **Privacy Policy:** Live HTTPS URL to `privacy_policy.html` → **Save**.
2. **App Access:** *All functionality in my app is available without any access restrictions* → **Save**.
3. **Ads:** **Yes, my app contains ads** → **Save**.
4. **Advertising ID:** **Yes** → Select **Advertising or marketing** → **Save**.
5. **Data Safety (CRITICAL — Matches `google_mobile_ads` SDK in v1.1.2+4):**
   - *Does your app collect or share any of the required user data types?* → **Yes**
   - *Is all of the user data collected by your app encrypted in transit?* → **Yes**
   - *Do you provide a way for users to request that their data is deleted?* → **No** *(app has no accounts; only ad SDK ephemeral signals)*
   - Select the standard **Google Mobile Ads SDK** data types:
     - **Device or other IDs** → Collected & Shared • *Advertising or marketing, Analytics, Fraud prevention, security, and compliance*
     - **App activity → App interactions** → Collected & Shared • *Advertising or marketing, Analytics*
     - **App info and performance → Crash logs & Diagnostics** → Collected • *Analytics, Fraud prevention, security, and compliance*
     - **Location → Approximate location** *(IP-derived for ad serving)* → Collected & Shared • *Advertising or marketing*
   - Review preview → **Save**.
6. **Content Ratings (IARC):** Category *Utility, Productivity, Communication, or Other* → **Everyone / PEGI 3**.
7. **Target Audience & Content:** Select **18 and over** (or **13–15, 16–17, 18+**; never under 13). Appeal to children: **No**.
8. **News / COVID / Government / Health / Financial Features:** All **No** (EMI is an offline math formula only).

---

## Step 4: Store Settings & Main Store Listing (Complete ASO)

### A. Store Settings (**Grow users → Store presence → Store settings**)
- **App category:** `Tools`
- **Tags (5/5):** `Tools`, `Productivity`, `Calculators`, `Construction`, `Engineering` *(select closest 5 available)*
- **Website:** `https://wishpool-arcade.pages.dev/` *(required so AdMob verifies `app-ads.txt`)*
- **Email:** Your active monitored support email → **Save**.

### B. Main Store Listing (**Grow users → Store presence → Main store listing**)
Paste copy from `store_assets/STORE_LISTING.md`:
- **App name:** `PrimeBuild: Construction Calc` *(or `Construction Calculator: Civil` for max exact-match SEO)*
- **Short description:** `23 offline construction calculator tools: concrete, brick, rebar, tiles & roof`
- **Full description:** Paste the updated ~3,340-char ASO Full Description from `store_assets/STORE_LISTING.md`

Upload refreshed v1.1.2 graphics from `store_assets/`:
- **App icon (`512×512`):** `store_assets/icon_512x512.png`
- **Feature graphic (`1024×500`):** `store_assets/feature_graphic_1024x500.png`
- **Video:** YouTube URL from Step 2
- **Phone screenshots (8/8):** `store_assets/phone/phone_01_home_dashboard.png` … `phone_08_currencies_settings.png`
- **Foldable screenshots (8/8 — exact Play ratios `1:1` unfolded, `4:3` unfolded, `10:16` folded cover):** `store_assets/foldable/foldable_01_unfolded_1x1_home.png` … `foldable_08_folded_10x16_currencies.png`
- **7-inch tablet screenshots (8/8):** `store_assets/tablet_7inch/tablet_7inch_01_home.png` … `tablet_7inch_08_currencies.png`
- **10-inch tablet screenshots (8/8 — 4 portrait + 4 landscape in one folder):** `store_assets/tablet_10inch/tablet_10inch_01_portrait_home.png` … `tablet_10inch_08_landscape_currencies.png`
- **Chromebook screenshots (8/8, `1920×1080`, 16:9):** `store_assets/chromebook/chromebook_01_home.png` … `chromebook_08_currencies.png`
- **Desktop screenshots (8/8, `2560×1440`, 16:9):** `store_assets/desktop/desktop_01_home.png` … `desktop_08_currencies.png`
- **Android XR screenshots (8/8, `2560×1440`, 16:9):** `store_assets/android_xr/android_xr_01_home.png` … `android_xr_08_currencies.png`

### C. Localized Listings (Zero-Code ASO Growth Multiplier)
Click **Manage translations → Manage your own translations** and add the 6 ready-to-paste languages from `store_assets/LOCALIZED_STORE_LISTINGS.md`:
- Spanish (`es-419` / `es-ES`), Hindi (`hi-IN`), Arabic (`ar`), Portuguese (`pt-BR`), Urdu (`ur`), and French (`fr-FR`).

Click **Save**.

---

## Step 5: Upload Your Signed `.aab` Release Bundle

1. Go to **Test and release → Production** *(or your active Testing track)*.
2. Click **Create new release**.
3. Upload:
   ```text
   build/app/outputs/bundle/release/app-release.aab
   ```
4. Verify bundle metadata: `com.primebuild.constructioncalculator`, `versionCode: 4`, `versionName: 1.1.2`.
5. Paste the **v1.1.2** Release Notes from `store_assets/STORE_LISTING.md`.
6. Click **Next → Save → Go to overview → Send changes for review**.

---

## Step 6: Publishing Future Updates

1. Increment `version:` in `pubspec.yaml` (e.g., `1.1.3+5`) and update `AppActionsService.appVersion` in `lib/services/app_actions_service.dart`.
2. Rebuild with R8 shrinking enabled:
   ```bash
   cd /Users/mohib/development/Wishpool/ConstructionCalculator
   flutter build appbundle --release
   ```
3. Upload `build/app/outputs/bundle/release/app-release.aab` in Play Console.
