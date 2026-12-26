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

## JK Store splash (start par branding)
Badhi app start thatani j vaar batave: center ma app nu potanu icon + naam, niche "JK Store"
(logo + naam) ane tena niche "Verified" (checkmark sathe) - pachi khud ni asli pehli screen khole.

1. `splash/jk_store_logo.png` apni app ke `res/drawable-nodpi/jk_store_logo.png` ma, ane
   `splash/ic_verified.xml` apni app ke `res/drawable/ic_verified.xml` ma copy karo.
2. `splash/SplashActivity.kt` apna package folder ma daalo, pehli line (`package`) badlo, ane
   `MainActivity::class.java` jagya e apni asli pehli activity nu naam lakho (jem hoy e).
3. Manifest ma LAUNCHER (ane hoy to LEANBACK_LAUNCHER) intent-filter `MainActivity` parthi hatavi ne
   `SplashActivity` ma lagavo; `MainActivity` ne `android:exported="false"` karo:
   ```xml
   <activity android:name=".SplashActivity" android:exported="true" android:theme="@style/JK">
       <intent-filter>
           <action android:name="android.intent.action.MAIN" />
           <category android:name="android.intent.category.LAUNCHER" />
       </intent-filter>
   </activity>
   <activity android:name=".MainActivity" android:exported="false" />
   ```
4. Background color (`#121212` default) ane "Verified" text color apni app ni theme sathe match karo.

Nayi banti har app ma have thi shruaat ma j SplashActivity (JK Store branding) ane JKCheck.java
(upar) banne lagavi devu - pachi thi alag add karvani jarur na pade.

## Dhyan rakho
- Android Studio / Godot se seedha chalao to (debug build) check nahi hota.
- Pehle app ko JK Store me daalo, phir check wala version do. Warna user ke paas verify karne ki jagah nahi hogi.
- Internet na ho to pichhla jawab chalta hai: JK Store se lagi app bina internet bhi khulti hai.
- `CERT` chaho to bharo: `keytool -list -v -keystore tumhari.jks` me SHA256, chhote akshar, bina `:`. Tab badli hui APK turant band hoti hai.
- Naye app ki signing key ka SHA-256 `Origin.java` ke `KEYS` me bhi jodo. Tab JK Store use bina internet bhi pehchan lega.
- Ye check 100% taala nahi hai. App ka code badalne wala ise hata sakta hai, isliye paise ya zaroori cheezein sirf isi ke bharose mat chhodo.
