# Complete Google Play Console Upload Guide — PrimeBuild

**Package ID:** `com.primebuild.constructioncalculator`  
**Release Bundle:** `build/app/outputs/bundle/release/app-release.aab`  
**Version:** `1.0.0` (`versionCode: 1`)

---

## Step 1: Host Your Privacy Policy (2 Minutes)

Google Play requires a public **HTTPS** URL for your Privacy Policy before you can publish.

1. Upload `store_assets/privacy_policy.html` to a public URL (easiest free options):
   - **GitHub Pages:** Create a public repo (or use an existing site repo), add `privacy_policy.html`, enable **Settings → Pages**, and copy the `https://<user>.github.io/<repo>/privacy_policy.html` URL.
   - **Your own website / Netlify Drop / Cloudflare Pages:** Drag and drop `store_assets/privacy_policy.html` and copy the `https://...` URL.
2. Open the URL in your browser to confirm it loads with HTTP 200 (no login required).

---

## Step 2: Upload the Promo Video to YouTube (Optional, Recommended)

1. Go to YouTube Studio and upload `store_assets/video/promo_video_1080p.mp4`.
2. Set visibility to **Public** or **Unlisted** (do **not** set to Private).
3. Disable monetization/ads on the video and keep **Allow embedding** enabled.
4. Copy the standard YouTube link (`https://www.youtube.com/watch?v=...`).

---

## Step 3: Create the App in Google Play Console

1. Open [Google Play Console](https://play.google.com/console) and click **Create app**.
2. Fill in the details:
   - **App name:** `PrimeBuild: Construction Calc`
   - **Default language:** `English (United States)` (or your preference)
   - **App or game:** `App`
   - **Free or paid:** `Free`
3. Check the **Developer Program Policies** and **US export laws** boxes and click **Create app**.

---

## Step 4: Complete "App Content" Declarations (Required First)

In the left sidebar, go to **Policy and programmes → App content** (or follow the Dashboard checklist) and complete every item:

1. **Privacy Policy:** Paste your live `https://...` Privacy Policy URL from Step 1 → **Save**.
2. **App Access:** Select **All functionality in my app is available without any access restrictions** → **Save**.
3. **Ads:** Select **Yes, my app contains ads** (shows the "Contains ads" badge on Play Store so you're ready when you enable AdMob) → **Save**.
4. **Content Ratings (IARC):**
   - Click **Start questionnaire**, enter your email, and choose **Utility, Productivity, Communication, or Other**.
   - Answer **No** to violence, sexuality, language, controlled substances, user-to-user sharing, location sharing, digital purchases, and unrestricted web access.
   - Click **Save → Next → Apply rating** (result: **Everyone / PEGI 3**).
5. **Target Audience & Content:**
   - Select **18 and over** (or **13–15, 16–17, 18 and over**).
   - *Tip:* Do **not** check ages under 13 unless specifically targeting children, as that triggers extra Families Policy checks.
   - Appeal to children: **No** → **Save**.
6. **News Apps:** **No** → **Save**.
7. **COVID-19 Contact Tracing / Status:** **My app is not a publicly available COVID-19 contact tracing or status app** → **Save**.
8. **Data Safety:**
   - *Does your app collect or share any of the required user data types?* → **No**
   - Review the preview ("No data collected / No data shared with third parties") → **Save**.
9. **Government Apps:** **No** → **Save**.
10. **Financial Features:**
    - Scroll to the bottom and select **My app doesn't provide any financial features** (the built-in EMI tool is a pure offline math calculator, not a lending or financial service) → **Save**.
11. **Health Apps:** Select **My app does not have any health features** → **Save**.
12. **Advertising ID:**
    - **For v1.0.0 (before AdMob SDK is added):** Select **No** (matches the current `.aab` manifest which has no `AD_ID` permission yet).
    - **When you integrate AdMob (`google_mobile_ads`) in a future update:** Switch **Advertising ID** to **Yes** (purpose: *Advertising or marketing*) and update **Data Safety** to declare the standard Google Mobile Ads SDK data types (*Device or other IDs*, *App interactions*, *Diagnostics* — collected for *Advertising or marketing*).

---

## Step 5: Store Settings & Main Store Listing

### A. Store Settings (**Grow users → Store presence → Store settings**)
- **App category:** `Tools`
- **Tags (choose up to 5):** `Tools`, `Productivity`, `Calculators`, `Construction`
- **Contact details:** Enter your support email (e.g., `support@primebuild.app` or your real developer email) → **Save**.

### B. Main Store Listing (**Grow users → Store presence → Main store listing**)
Open `store_assets/STORE_LISTING.md` and copy/paste:
- **App name:** `PrimeBuild: Construction Calc`
- **Short description:** `22 offline construction & civil calculators: concrete, brick, rebar, roof & EMI`
- **Full description:** Paste the clean plain-text Full Description from `store_assets/STORE_LISTING.md`

Upload graphics from `store_assets/`:
- **App icon (512×512):** `store_assets/icon_512x512.png`
- **Feature graphic (1024×500):** `store_assets/feature_graphic_1024x500.png`
- **Video (optional):** Paste your YouTube URL from Step 2
- **Phone screenshots:** Upload all 6 files in `store_assets/phone/` (`01_home_dashboard.png` … `06_settings_workspace.png`)
- **Foldable screenshots:** Upload all 4 files in `store_assets/foldable/` (`01_foldable_home.png` … `04_foldable_converter.png`)
- **7-inch tablet screenshots:** Upload all 4 files in `store_assets/tablet_7inch/`
- **10-inch tablet screenshots:** Upload all 4 files in `store_assets/tablet_10inch/`

Click **Save**.

---

## Step 6: Upload Your Signed `.aab` Release Bundle

> **Personal Developer Accounts created after Nov 2023:** Google Play requires a **Closed Testing** track (12+ testers opted in for 14 continuous days) before Production unlocks. Organization accounts and older accounts can publish straight to **Production**.

### Option A: Production Track (or Option B: Closed Testing Track)
1. Go to **Test and release → Production** *(or **Testing → Closed testing → Manage track** if required by your account)*.
2. Under **Countries / regions**, select the countries where you want PrimeBuild available (e.g., **All countries/regions**) → **Save**.
3. Click **Create new release**.
4. **Play App Signing:** Accept Google's default **Let Google manage and protect your app signing key** (recommended). Your local `wishpool.jks` acts as your upload key.
5. Under **App bundles**, drag and drop:
   ```text
   build/app/outputs/bundle/release/app-release.aab
   ```
6. Wait for Play Console to finish verifying the bundle (`com.primebuild.constructioncalculator`, Version `1 (1.0.0)`).
7. **Release name:** `1.0.0`
8. **Release notes:** Paste the v1.0.0 release notes from `store_assets/STORE_LISTING.md`.
9. Click **Next** → check for any warnings/errors → click **Save** → **Go to overview** → **Send changes for review**.

---

## Step 7: Review Timeline & What Happens Next

- Initial review typically takes **1–7 days** for a brand-new app.
- Check **Publishing overview** in Play Console to monitor status (`In review` → `Available on Google Play`).

---

## Step 8: Publishing Future Updates

Whenever you update PrimeBuild later:
1. Bump `version:` in `pubspec.yaml` (e.g., `1.0.0+1` → `1.0.1+2` — the number after `+` is `versionCode` and **must increase every upload**).
2. Rebuild the signed release bundle:
   ```bash
   cd /Users/mohib/development/Wishpool/ConstructionCalculator
   flutter clean
   flutter pub get
   flutter build appbundle --release
   ```
3. Upload the new `build/app/outputs/bundle/release/app-release.aab` in **Production → Create new release** and submit for review.
