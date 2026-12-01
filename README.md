# Cable360 — Complete Cable Engineering
Designed & Developed by **R. Ramanan M.E., Ph.D.,**

Native Android Java + XML, version 1.1.0. No Flutter or Kotlin plugin. Offline calculator with phase, neutral and PE sizing, single/three phase, Cu/Al, automatic/manual sizing, voltage drop, loss, comparison, local history and A4 PDF save.

## APK
Open [Actions](https://github.com/Ramanan48/Cable360-Android/actions), select the latest successful Cable360 Native Android APK run and download Cable360-APK. Debug APK only. Build uses Java 17, Gradle 8.9, Android Gradle plugin 8.7.3, compile SDK 35. CI runs a Java regression test before building.

## Engineering limitations
Illustrative ampacity only, not certified installation ratings. Aluminium multiplier 0.78; resistance approximations Cu 22.3/S and Al 36.6/S ohm/km; reactance 0.08 ohm/km. Current uses electrical input or mechanical output divided by efficiency. Selection checks derated capacity and approximate voltage drop. Full-size neutral when required. Same-material PE rule: phase <=16 same size; up to 35 use 16; above 35 half rounded up; separate PE minimum Cu 2.5 protected/4 unprotected, Al 16. No fault withstand, harmonics, parallel runs or protection coordination. Verify actual manufacturer data and applicable standards before construction.

Default example: 75 kW mechanical, 415 V three-phase, PF .85, efficiency .95, 100 m, derating .8, Cu, 3% limit: phase 70, neutral 70, PE 35 mm2.

## Local build
Install Java 17, Gradle 8.9 and Android SDK 35. Run gradle :app:assembleDebug.
