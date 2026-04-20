# QR Generator — Flutter App

A modern, minimal QR Code Generator built with **Flutter + Material 3**.

---

## ✨ Features

| Feature | Details |
|---|---|
| 6 QR types | URL · Text · Email · Phone · Wi-Fi · Location |
| Customisation | Foreground colour, size slider, optional centre logo |
| Export | Share, Save to Documents, Copy data to clipboard |
| Theming | Full light & dark theme with system-aware switching |
| Animations | Chip selection, fade+scale QR entrance, button press scale |
| Architecture | Clean Architecture — Domain / Data / Presentation |
| DI | GetIt + manual factory registration |
| State | Provider (ChangeNotifier) |

---

## 🗂 Project Structure

```
lib/
├── main.dart                  ← Entry point, theme wiring
├── injection.dart             ← GetIt DI configuration
│
├── core/
│   ├── constants/
│   │   └── app_constants.dart ← Theme, colors, spacing, shadows
│   └── utils/
│       └── qr_encoder.dart    ← Encode + validate each QR type
│
├── domain/
│   ├── entities/
│   │   ├── qr_input_type.dart
│   │   ├── qr_options.dart
│   │   └── qr_code.dart
│   ├── repositories/
│   │   ├── i_qr_repository.dart
│   │   └── i_export_repository.dart
│   └── use_cases/
│       ├── generate_qr_code.dart
│       └── export_qr_image.dart
│
├── data/
│   └── repositories/
│       ├── qr_repository_impl.dart
│       └── export_repository_impl.dart
│
└── presentation/
    ├── providers/
    │   ├── qr_provider.dart
    │   └── export_provider.dart
    ├── screens/
    │   ├── home_screen.dart
    │   └── qr_result_screen.dart
    └── widgets/
        ├── qr_preview_widget.dart  ← fade+scale entrance, shimmer, error fallback
        ├── input_type_form.dart    ← dynamic forms for all 6 types
        └── action_bar.dart         ← share / save / copy with RepaintBoundary capture
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK ≥ 3.0.0  
- Dart SDK ≥ 3.0.0

### 1. Install dependencies

```bash
flutter pub get
```

### 2. Run on device / emulator

```bash
flutter run
```

### 3. Build release APK

```bash
flutter build apk --release
```

---

## 📦 Dependencies

| Package | Purpose |
|---|---|
| `qr_flutter` | QR code rendering |
| `provider` | State management |
| `get_it` | Dependency injection |
| `shimmer` | Skeleton loading shimmer |
| `flutter_colorpicker` | Colour picker dialog |
| `share_plus` | Native share sheet |
| `path_provider` | Temp & documents directory access |

### Optional (not included)

Add `image_picker: ^1.0.7` to `pubspec.yaml` and implement `_pickLogo()` in `home_screen.dart` to enable logo upload.

---

## 🎨 Design System

| Token | Value |
|---|---|
| Primary | `#6750A4` |
| Gradient | `#6750A4 → #4F8CFF` |
| Border radius | 20 px (cards 24 px) |
| Animation | 300 ms ease-in-out |
| Outer padding | 16 px |
| Section spacing | 20 px |

---

## 🏗 Architecture Flow

```
UI (Screen / Widget)
  └── Provider (ChangeNotifier)
        └── Use Case
              └── Repository Interface
                    └── Repository Implementation
                          └── QrEncoder / path_provider / share_plus
```

---

## 📱 Supported Platforms

- ✅ Android (minSdk 21+)
- ✅ iOS (12.0+)
- ✅ Responsive for phones and tablets

---

## 🔐 Permissions

| Permission | Reason |
|---|---|
| `WRITE_EXTERNAL_STORAGE` | Save QR to Downloads (Android ≤ 9) |
| `READ_EXTERNAL_STORAGE` | Read saved file for sharing |

---

## 🧩 Extending

**Add a new QR type:**
1. Add a value to `QrInputType` enum.
2. Add encode logic in `QrEncoder.encode()`.
3. Add validation in `QrEncoder.validationError()`.
4. Add a new form class in `input_type_form.dart`.
5. Add a `case` in `InputTypeForm._buildForm()`.

---

## 📄 License

MIT
