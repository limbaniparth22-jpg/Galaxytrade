# GALAXY TRADE for Android  +  GALAXY Key Maker for Android

This project builds **two separate phone apps** from one code base:

| App | Who gets it | What it is |
|---|---|---|
| **Galaxy Trade** (`GalaxyTrade-apk`) | your customers | The complete software on the phone: same screens, same engine, same model, same F&O AI, brokers, Telegram, subscription and licence as the PC version. |
| **Galaxy Key Maker** (`GalaxyKeyMaker-apk-PRIVATE`) | **only you** | The licence-key maker: paste a customer's Machine ID, choose the "valid until" date, generate the key. PIN-protected. |

Never send the Key Maker APK to anyone. Both are built from the same free project, at zero cost.

## How "same as the PC" works
* The Python engine of the PC app (FastAPI server, data refresh, signals, v4 model, back-tests, F&O AI, Telegram) runs **inside the phone app** (Chaquopy embeds Python in the APK). The screen is the same web UI, shown full-screen. A foreground notification keeps the engine alive in the background.
* **Or** the same app can simply show your PC/server: on first start choose *Connect to PC* and type the PC's address (the PC runs GALAXY TRADE with `HOST=0.0.0.0`). Heavy work (back-tests, model training) then happens on the PC. Change the mode any time in *Settings -> Phone app*.
* Data: Yahoo Finance (free, delayed) is read directly by the app (no `yfinance` needed on the phone), plus your own broker connections exactly like the PC.

## Build the APKs - Route A: GitHub (nothing to install on your PC)
1. Make a free account at github.com and create a **private** repository (for example `galaxy-android`). Upload the *contents* of this folder (drag-and-drop the files in the browser, or use GitHub Desktop).
2. Create the signing key once (this fixes every phone's Machine ID for good, so do not skip it): run `make_keystore.bat` (Windows, needs Java: install "Temurin JDK 17" from adoptium.net) or `./make_keystore.sh`. **Back up `keystore/galaxy.jks` and its password** (USB / password manager). Never upload the .jks file.
3. In the repository: *Settings -> Secrets and variables -> Actions -> New repository secret*. Add `ANDROID_KEYSTORE_PASSWORD` (your password) and `ANDROID_KEYSTORE_B64` (the long text the script printed / saved in `keystore/galaxy_b64.txt`).
4. *Actions* tab -> "Build Android apps" -> **Run workflow**. After ~10-15 minutes download the two files under *Artifacts*: `GalaxyTrade-apk` and `GalaxyKeyMaker-apk-PRIVATE` (unzip them to get the `.apk`).

## Build the APKs - Route B: Android Studio
Install Android Studio (free) -> *Open* this folder -> let it sync -> *Build -> Select Build Variant* -> `tradeRelease` or `vendorRelease` -> *Build -> Build APK(s)*. For a release build put `keystore/galaxy.jks` in place and set `GALAXY_KEYSTORE_PASSWORD` in `~/.gradle/gradle.properties`.

## Install on a phone
Copy the APK to the phone (WhatsApp to yourself, Drive, USB), open it, allow "Install unknown apps" for that app when Android asks, install. Requires a 64-bit phone with Android 7.0 or newer (all recent phones).

## First start of Galaxy Trade
1. Choose **Run on this phone** (or Connect to PC). The first start takes about a minute; it also asks to show notifications (allow it).
2. Create the admin user, as on the PC. The Subscription page shows the phone's **Machine ID**: send it to yourself/the vendor to get a licence key, exactly like on the PC.
3. *Settings -> Phone app -> Keep running in background*: choose "Unrestricted" battery. Without it Android may pause the engine when the screen is off (Telegram alerts then pause too).

## Using the Key Maker app (you only)
1. Open it, paste the full text of your `private_key.pem` (open the file in Notepad and copy everything), choose a PIN (6+ characters). The key is stored **encrypted with your PIN** on the phone only, it is never backed up to the cloud and screenshots are blocked. Keep your backup of `private_key.pem` elsewhere.
2. For each customer: name, paste their Machine ID (phone or PC), Pro/Elite, **Valid until** (any date, or +30 d / +90 d / +1 yr / Lifetime), *Generate*, then *Copy key* or *Share message* (WhatsApp etc.). Every key is listed under *Issued keys* (export as CSV).
3. The app locks itself when you leave it. Five wrong PINs = one-minute lockout.

## Things to know (honest list)
* **I could not compile or run the Android build in my sandbox** (no Android SDK / no access to the Android build servers). The Python code, the key-maker screen and the licence logic were tested on a PC-like setup; the Kotlin shell and the Gradle build are unverified until you build them. If the build or the app shows an error, send me the exact text and I will fix it.
* Most likely build snag: Android packages for `pydantic-core` (used by FastAPI). If the build log mentions it, open `app/build.gradle.kts` and swap `install("fastapi")` for the two commented lines (`fastapi==0.99.1` + `pydantic==1.10.13`).
* A phone is slower than a PC. Back-tests and model training can take several minutes and use a lot of memory; on a low-end phone use *Connect to PC* mode for those.
* **Machine ID = the phone's Android ID + the signing key.** It survives reinstalling the app *as long as you sign with the same keystore*. A factory reset gives a new ID. Trial/licence days are restored after reinstall only if Android's Google backup restored the app data; otherwise the trial restarts (offline licensing cannot prevent this on a phone any better than on a PC).
* Android lets other apps on the same phone reach `127.0.0.1`. GALAXY TRADE has its own login, and the Key Maker additionally uses a random per-launch token, so they stay protected.
* Offline licensing deters casual sharing but cannot stop someone who modifies the APK. This is the same as the PC version.
* Research/educational tool: no orders are ever placed, nothing is guaranteed.
