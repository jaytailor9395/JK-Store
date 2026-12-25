# JK Store check: apni app me kaise lagana hai

App bahar se lagi ho to 7 din chalti hai aur message aata hai: "Please install this app from JK Store". JK Store se lagte hi message band.

## Android Studio (Java ya Kotlin)
1. `JKCheck.java` apni app ke package folder me daalo. Pehli line me apna package likho.
2. `MainActivity` me jodo:
   ```java
   @Override protected void onResume() { super.onResume(); JKCheck.run(this); }
   ```
   Kotlin: `override fun onResume() { super.onResume(); JKCheck.run(this) }`

`Theme` koi bhi chalega. minSdk 21 se upar, koi library nahi chahiye.

## Godot
1. `jk_check.gd` project me daalo.
2. Project Settings > Globals > Autoload me jodo, naam `JKCheck`.

## Dhyan rakho
- Android Studio / Godot se seedha chalao to (debug build) check nahi hota.
- Pehle app ko JK Store me daalo, phir check wala version do. Warna user ke paas verify karne ki jagah nahi hogi.
- Ek baar pass hone ke baad internet ya JK Store na ho tab bhi app chalti hai.
- `CERT` chaho to bharo: `keytool -list -v -keystore tumhari.jks` me SHA256, chhote akshar, bina `:`. Tab badli hui APK turant band hoti hai.
- Naye app ki signing key ka SHA-256 `Origin.java` ke `KEYS` me bhi jodo. Tab JK Store use bina internet bhi pehchan lega.
- Ye check 100% taala nahi hai. App ka code badalne wala ise hata sakta hai, isliye paise ya zaroori cheezein sirf isi ke bharose mat chhodo.
