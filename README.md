# ⚡ Cable360 — Complete Cable Engineering

**Offline Android electrical cable calculator: Phase • Neutral • Protective Earth (PE)**

**Designed & Developed by R. Ramanan M.E., Ph.D.,**

> **IMPORTANT — PRELIMINARY ENGINEERING ONLY.** Cable360 uses **illustrative** cable ampacity values obtained from the source `Cable_Sizing_PE_Neutral.xlsx` calculator. These are **not manufacturer-certified or IEC installation ratings**. A PASS result means only that the selected conductor satisfies the *simplified demonstration model*. It is **not electrical safety approval**.

## Features

| Feature | Status |
| --- | --- |
| 1-phase / 3-phase full-load current | ✅ |
| Automatic smallest qualifying single phase cable | ✅ |
| Copper and aluminium | ✅ — illustrative values |
| Voltage drop, percentage drop and power loss | ✅ — approximate |
| Manual cable size override and PASS / FAIL | ✅ |
| Mechanical output vs electrical input load basis | ✅ |
| Power factor, efficiency, derating and voltage drop limit | ✅ |
| **Neutral cable size** | ✅ — conservative full-size / 3-wire absent |
| **Protective earth cable size** | ✅ — simplified same-material rule |
| 19 cable sizes / cable comparison | ✅ |
| Offline history (last 30 calculations) | ✅ |
| **A4 PDF calculation report / share** | ✅ |
| Device light and dark appearance | ✅ |
| Internet / login required | ❌ |
| GitHub Actions automated tests and debug APK | ✅ — workflow configured |

## Build / download APK

1. Visit the repository **[Actions](https://github.com/Ramanan48/Cable360-Android/actions)** tab.
2. Open **Android APK / Flutter tests**, then select the latest **successful** workflow run. You can also click **Run workflow**.
3. In the workflow's **Artifacts** section, download `Cable360-debug-apk`.
4. Extract the ZIP, then install `app-debug.apk` on a trusted Android device. Android may ask you to permit local APK installation.

The workflow generates Android platform files with `flutter create`, installs dependencies, runs `flutter analyze` and `flutter test`, builds a debug APK and uploads the artifact. A successful workflow is necessary before the APK can be considered built. **This is a development/testing APK, not a signed Play Store release.**

### Local development

Install Flutter and Android SDK (see [Flutter install guide](https://docs.flutter.dev/get-started/install)), then:

```sh
git clone https://github.com/Ramanan48/Cable360-Android.git
cd Cable360-Android
flutter create --platforms=android --project-name cable360 --org com.ramanan.cable360 .
rm -f test/widget_test.dart
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk --debug
```

On Windows, delete `test/widget_test.dart` using File Explorer if `flutter create` added it.

## App pages

- **Calculator:** inputs for load, supply voltage/phase, one-way distance, PF, efficiency, derating, load basis, copper/aluminium, voltage-drop limit, manual override, neutral requirement, and mechanical PE protection. Results show phase, neutral, earth, current, capacity, voltage drop, losses and a complete cable-size comparison.
- **Cable Data:** read-only illustrative ampacity table.
- **History:** locally stored prior calculations and clear-history control.
- **About:** developer details and warnings.
- **A4 PDF:** produces a calculation summary through the platform PDF sharing/printing interface.

## Calculation equations — Excel-derived preliminary model

For supply voltage `V`, electrical input `P` in kW and power factor `pf`:

- Three-phase line current: `I = 1000P / (√3 × V × pf)`.
- Single-phase current: `I = 1000P / (V × pf)`.
- For mechanical output load, `P_input = P_output / efficiency`.
- Approximate resistance: `R_Cu = 22.3 / S` and `R_Al = 36.6 / S` (Ω/km; S in mm²).
- Assumed reactance: `X = 0.08 Ω/km` for all cable sizes.
- Estimated three-phase drop: `ΔV = √3 I L_km (R pf + X√(1-pf²))`.
- Estimated single-phase drop: `ΔV = 2 I L_km (R pf + X√(1-pf²))`.
- Three-phase loss: `P_loss(kW) = 3 I² R L_km / 1000`; single-phase loss: `2 I² R L_km / 1000`.
- Derated current capacity = illustrative ampacity × entered derating.
- Choose the **smallest** standard single cable that meets both derated capacity and configured voltage-drop limit; otherwise report **NO SUITABLE SINGLE CABLE**.
- No automatic parallel-run design.

### Reference data

Standard sizes in mm²: `1.5, 2.5, 4, 6, 10, 16, 25, 35, 50, 70, 95, 120, 150, 185, 240, 300, 400, 500, 630`.

Illustrative copper ampacity in A: `18, 24, 32, 41, 57, 76, 96, 119, 144, 184, 223, 259, 299, 341, 403, 464, 546, 620, 710`.

Illustrative aluminium ampacity: copper reference × **0.78**. This multiplier is a spreadsheet assumption, **not a universal material correction factor**.

### Neutral cable sizing

- Single-phase: neutral conductor equal to phase size.
- Three-phase with neutral: preliminary full-size neutral equal to phase conductor.
- Three-phase, 3-wire/no neutral: no neutral selected.
- Not yet calculated: triplen harmonics, unbalanced neutral current, neutral protection, reduced-neutral arrangements or special supply systems.

### Protective earth (PE) sizing

The same-material simplified IEC 60364-5-54-style sizing relationship is used:

| Phase size S | Simplified PE size |
| --- | --- |
| S ≤ 16 mm² | S |
| 16 < S ≤ 35 mm² | 16 mm² |
| S > 35 mm² | S / 2 rounded **up** to the next listed standard size |

A preliminary separate-PE minimum is also applied: 2.5 mm² copper with mechanical protection, 4 mm² copper without protection, and 16 mm² aluminium. These minimums do **not** replace the checks for routing and installation suitability.

**Critical:** PE thermal short-circuit withstand (`S ≥ I_f√t/k`), fault-loop impedance, protection device clearing time, conductor temperature, material equivalence and earthing system are **not verified**.

### Default example

| Parameter | Result |
| --- | --- |
| Load | 75 kW mechanical output |
| Supply | 415 V, 3-phase |
| Power factor / efficiency | 0.85 / 0.95 |
| Distance / derating | 100 m / 0.80 |
| Material / drop limit | Cu / 3% |
| Load current | approximately **129.21 A** |
| Preliminary phase cable | **70 mm² Cu** |
| Neutral with neutral selected | **70 mm² Cu** |
| Protective earth | **35 mm² Cu** |
| Derated illustrative ampacity | **147.20 A** |
| Model screening | **PASS (preliminary only)** |

## Limitations / roadmap

**Not implemented or verified:** manufacturer cable ampacities, selected installation methods, PVC/XLPE thermal corrections, bundling/grouping, soil and ambient corrections, neutral harmonics, parallel cable runs, earth-fault withstand and automatic disconnection, IEC 60287 thermal analysis, breaker coordination, motor starting, insulation temperature, armour/sheath effects, and signed production Android builds.

Reference standards for *future verification* include IEC 60364-5-52, IEC 60364-5-54, IEC 60364-4-41, IEC 60287, IEC 60228, IEC 60949 and IS 3043. **Mention of a standard does not imply compliance certification.**

## Project structure

```text
lib/main.dart                       Android Flutter app / theme
lib/core/cable_engine.dart          Pure calculation and input validation
lib/screens/calculator_screen.dart  Calculator, cable data, history, PDF, About
test/cable_engine_test.dart          Core validation and regression tests
.github/workflows/android-apk.yml   Automatic Flutter tests + debug APK artifact
pubspec.yaml                        App dependencies
analysis_options.yaml              Flutter lint configuration
```

## Developer and ownership

**Designed & Developed by:** R. Ramanan M.E., Ph.D.,  
**GitHub:** [@Ramanan48](https://github.com/Ramanan48)  
**App name:** Cable360  
**Version:** 1.0.0  
**© 2026 R. Ramanan.** All rights reserved unless a license is added.

Contributions: create a branch, include tests and references for any newly added electrical sizing tables, and propose a pull request. Do not commit Android keystores, API secrets or private documents.
