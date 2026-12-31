# JK Store check: apni app me kaise lagana hai

App sirf JK Store se lagne par chalti hai, ek din ki bhi chhoot nahi. Bahar se lagi ho to: "Please install this app from JK Store". JK Store par naya version aate hi: "Update required", update kiye bina app nahi khulti.

## Android Studio (Java ya Kotlin)
1. `JKCheck.java` apni app ke package folder me daalo. Pehli line me apna package likho.
2. `MainActivity` me jodo:
   ```java
   @Override protected void onResume() { super.onResume(); JKCheck.run(this); }
   ```
   Kotlin: `override fun onResume() { super.onResume(); JKCheck.run(this) }`

Manifest me `<uses-permission android:name="android.permission.INTERNET"/>` chahiye (update ki jaanch ke liye).

`Theme` koi bhi chalega. minSdk 21 se upar, koi library nahi chahiye.

## Godot
1. `jk_check.gd` project me daalo.
2. Project Settings > Globals > Autoload me jodo, naam `JKCheck`.
3. `VERSION_CODE` ko har release par export wale version code ke barabar rakho. Android export me INTERNET permission chalu karo.

## JK Store splash
Darek app nu splash `splash/` mathi: niche no bhag sarkho, vachche app nu potanu drishya. Rit, rang ane icon: [splash/README.md](splash/README.md).

## Game ka card
Game ka level, rank aur pichhle match JK Store ki Profile me: [game/README.md](game/README.md).

## Dhyan rakho
- Android Studio / Godot se seedha chalao to (debug build) check nahi hota.
- Pehle app ko JK Store me daalo, phir check wala version do. Warna user ke paas verify karne ki jagah nahi hogi.
- Internet na ho to pichhla jawab chalta hai: JK Store se lagi app bina internet bhi khulti hai.
- `CERT` chaho to bharo: `keytool -list -v -keystore tumhari.jks` me SHA256, chhote akshar, bina `:`. Tab badli hui APK turant band hoti hai.
- Naye app ki signing key ka SHA-256 `Origin.java` ke `KEYS` me bhi jodo. Tab JK Store use bina internet bhi pehchan lega.
- Ye check 100% taala nahi hai. App ka code badalne wala ise hata sakta hai, isliye paise ya zaroori cheezein sirf isi ke bharose mat chhodo.
