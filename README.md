# 🖼️ Photo Resizer

<div align="center">

  <img src="assets/app%20icon/foreground.png" alt="Photo-Resizer Logo" width="120" height="120" />
  <br/>
  <br/>

**Photo resizer and compressor with advanced scaling**

[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?style=flat-square&logo=android)](https://www.android.com/)
[![Platform](https://img.shields.io/badge/Platform-iOS-000000?style=flat-square&logo=apple)](https://www.apple.com/ios/)
[![Platform](https://img.shields.io/badge/Platform-Web-4285F4?style=flat-square&logo=google-chrome&logoColor=white)](https://www.google.com/)
[![License](https://img.shields.io/badge/License-All%20Rights%20Reserved-red?style=flat-square)](LICENSE)

</div>

A Flutter application that resizes, crops, and optimizes images to fit strict file-size (KB/MB) and pixel-dimension requirements. The UI is built with **Flutter** and **Material Design 3**; on Android a small **Kotlin/MethodChannel** bridge uses the native `Bitmap` API for fast cropping, EXIF handling, and compression. All image processing runs **on-device** — your photos are never uploaded to a server.

---

## ✨ Features

- 🖼️ **Flexible Source Options**: Choose images from the system gallery or capture a photo directly with the device camera.
- 📐 **Interactive Cropping & Rotation**: Precise crop adjustment, aspect-ratio locks (1:1, 4:3, 16:9, etc.), fine rotation, perspective correction, and lossless 90-degree rotations.
- 🟡 **Freeform Cropping Mode**: An advanced, unrestricted cropping mode with draggable corner handles and preset shape masks (square, circle, triangle).
- 📑 **Advanced Sizing Modes & Resolution Preservation**: Three user-focused workflows:
  - **Custom Size**: Target resolutions entered directly in pixels.
  - **Preset Size**: Standard document sizes in physical dimensions. Choose **Maximum Resolution** (keeps original pixel detail and matches only the aspect ratio) or **Original Preset Size** (rescales to exact dimensions).
  - **Aspect Ratio**: Restricts proportions to classic scales.
- 📏 **Passport & Document Presets**: Dimensions for visas, passports, and ID cards in millimeters (e.g., 25x35, 35x45, 50x50, 51x51 mm / 2x2 in) plus custom millimeter sizing.
- ⚖️ **Target KB/MB Compressor**: Enter a strict upper limit (e.g., *under 100 KB*) and the background engine binary-searches for the highest quality that satisfies it. Supports both KB and MB.
- 💾 **Source Format Detection & Multi-Format Export**: Detects the imported image format (JPG, PNG, WEBP) and defaults to it. Export in **JPG**, lossless **PNG**, or efficient **WEBP**.
- 📊 **Comparative Statistics**: Side-by-side metrics of the original and optimized image — resolution, aspect ratio, format, and exact output size.
- 🚀 **Dynamic Launcher Shortcuts**: Long-press shortcuts for **Open Main Screen** and **Open Settings**, wired through native Android `shortcuts.xml`.
- 🌈 **Theme Engine**: System/Light/Dark modes, pitch-black **AMOLED** mode, five accent palettes (Emerald, Blossom, Ocean, Amber, Coral), and Material 3 Dynamic Color.
- 📖 **Readable Typography**: Larger text in settings categories, item cards, dialogs, buttons, and switch labels for easier scanning and accessibility.
- 🔄 **Safe Navigation & Maximum Quality**: Back navigation is intercepted on sub-screens via `Navigator.maybePop` so gestures/hardware back do not close the app unexpectedly. When no size limit is set, images are encoded at quality **100** for maximum fidelity.
- ⬆️ **In-App Update Checker**: Checks the Google Play / Apple App Store for newer versions from the Settings screen.
- 🔥 **Firebase Analytics**: Automatic `screen_view` events for every named route plus custom events such as image selection, crop start, and save result.
- 🪵 **Firebase Crashlytics**: Automatic collection of fatal Flutter framework errors and uncaught asynchronous errors.
- ⚡ **Fast & Private Processing**: No servers or external APIs are involved in image processing — photos stay on your device.

---

## 🖼️ Screenshots

| ![ss-1] | ![ss-2] | ![ss-3] | ![ss-4] |
| :-----: | :-----: | :-----: | :-----: |
| ![ss-5] | ![ss-6] | ![ss-7] | ![ss-8] |

[ss-1]: screenshots/1.jpg
[ss-2]: screenshots/2.jpg
[ss-3]: screenshots/3.jpg
[ss-4]: screenshots/4.jpg
[ss-5]: screenshots/5.jpg
[ss-6]: screenshots/6.jpg
[ss-7]: screenshots/7.jpg
[ss-8]: screenshots/8.jpg

---

## 🛠️ Stack & Technologies

- **Framework / Language:** Flutter (Dart); Android, iOS, and Web configurations included
- **UI:** Flutter widgets with Material Design 3 and `dynamic_color` (Material You)
- **Native bridge (Android):** Kotlin `MainActivity` + `MethodChannel`s for `Bitmap` cropping, EXIF rotation, shape clipping, and compression
- **State management:** `ChangeNotifier` and `ValueNotifier`
- **Concurrency:** Dart `async`/`await` and background `Isolate`s
- **Local preferences:** `shared_preferences`
- **Imaging & files:** `image`, `image_picker`, `file_picker`, `path_provider`, `share_plus`, `pointycastle`
- **Firebase:** `firebase_core`, `firebase_analytics`, `firebase_crashlytics` (configured with FlutterFire CLI)
- **Utilities:** `package_info_plus`, `url_launcher`, `material_ui`

---

## 🔐 Privacy & Telemetry

- **Photos stay on the device.** Cropping, resizing, and compression run locally (Dart isolates and the native Android `Bitmap` path). No image bytes or file contents are sent anywhere.
- **Firebase Analytics** collects usage events (screen views and the actions listed above) — never your photos.
- **Firebase Crashlytics** collects crash diagnostics to help fix bugs.
- The **in-app update checker** contacts the Google Play / Apple App Store to compare versions. These are the only network features in the app.

---

## 📫 Feedback & Support

- Suggestions or feature requests? [Open an issue](https://github.com/ShafiqulIslamShamim/Photo-Resizer/issues), message on [Telegram](https://t.me/md_shamim12), or contact the developer.

---

## 🪪 License

Copyright © 2026 Shafiqul Islam Shamim. All Rights Reserved.

This repository and all of its contents, including source code, documentation, configuration files, and other assets, are protected by copyright.

No permission is granted to use, copy, modify, merge, publish, distribute, sublicense, sell, create derivative works from, or otherwise exploit any part of this repository without the prior written permission of the copyright holder.

The repository is publicly accessible on GitHub for viewing and collaboration only. Public availability does not grant any license or permission to use or redistribute the source code.

For licensing inquiries or permission requests, please contact the copyright holder.

---

## 🙌 Contributions

Issues and suggestions are welcome. Pull requests are considered at the maintainer's discretion and remain subject to the repository license above.

---

## Get it from

<div align="center">

<a href="https://play.google.com/store/apps/details?id=com.shamim.photoresizer"><img src="assets/logo/play.png" height="50"></a>

</div>

---
