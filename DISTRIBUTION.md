# Distribution

This guide explains how to distribute **City Mobile** beyond the side-loaded
APK in this repository — either for personal large-scale distribution or a
Google Play Store release.

> **Important:** City Mobile is proprietary commercial software. Mass
> distribution to third parties requires the owner's authorisation. See the
> [LICENSE](LICENSE).

---

## 1. Direct APK (already in this repo)

The prebuilt release APK is committed at:

```
flutter_app/build/app/outputs/flutter-apk/app-release.apk
```

This build uses a **debug/auto-generated key**. It's fine for personal
installs but:

- Play Protect may show an "unknown developer" warning.
- It is **not** signed with a stable app-signing key, so it cannot receive
  automatic updates.

---

## 2. Properly signed release build (recommended)

Create an upload key, then build a signed release APK/AAB.

### Create a keystore

```powershell
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

### Configure Flutter to sign with it

In `flutter_app/android/key.properties` (never commit this file):

```properties
storePassword=<your-store-password>
keyPassword=<your-key-password>
keyAlias=upload
storeFile=<path-to-upload-keystore.jks>
```

Add the signing config to `flutter_app/android/app/build.gradle.kts`
(or `build.gradle`) so `assembleRelease` produces a signed artifact
(`signingConfigs` + `buildTypes.release.signingConfig`).

### Build signed bundle + APK

```bash
cd flutter_app
flutter build appbundle --release   # for Play Store (.aab)
flutter build apk --release         # for direct APK (.apk)
```

Outputs:

- `build/app/outputs/bundle/release/app-release.aab`
- `build/app/outputs/flutter-apk/app-release.apk`

---

## 3. Google Play Store

1. Create a [Google Play Console](https://play.google.com/console) developer
   account (one-time fee).
2. Create an app with package name `com.citymobile.service`.
3. Upload the `app-release.aab` in **Production / Internal testing**.
4. Complete the data-safety form and content rating.
5. Publish — Play protects your signing key via **App Signing**.

---

## 4. Hosting an APK for direct links

If you prefer to hand out links instead of side-loading files:

- **GitHub Releases** — attach the signed APK to a tagged release for a stable
  `latest` download URL (git LFS or the 100 MB file limit applies).
- **Firebase App Distribution** — invite testers with per-user links.

---

## 5. Version & update strategy

- Keep `pubspec.yaml` `version: MAJOR.MINOR.PATCH+BUILD` in sync with
  `CHANGELOG.md`.
- Bump `BUILD` for each release; Play requires monotonic build numbers.
- Announce every release in `CHANGELOG.md` under a dated heading.
