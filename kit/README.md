<p align="center"><picture><img src="../docs/md/head-kit.svg" width="100%" alt="JK Store check: apni app me lagane ka taiyar code"></picture></p>

<p align="center"><a href="../docs/../README.md"><picture><img src="../docs/md/n-store.svg" height="34" alt="JK Store"></picture></a> <a href="../docs/GUIDE.md"><picture><img src="../docs/md/n-guide.svg" height="34" alt="Guide"></picture></a> <a href="../docs/SPONSOR.md"><picture><img src="../docs/md/n-sponsor.svg" height="34" alt="Sponsor"></picture></a> <a href="../docs/PATCH.md"><picture><img src="../docs/md/n-patch.svg" height="34" alt="Patch"></picture></a> <a href="../docs/../store/com.jk.volleyball/ROADMAP.md"><picture><img src="../docs/md/n-road.svg" height="34" alt="Roadmap"></picture></a> <a href="../docs/../CHANGELOG.md"><picture><img src="../docs/md/n-new.svg" height="34" alt="Kya naya hai"></picture></a> <a href="https://jaytailor9395.github.io/"><picture><img src="../docs/md/n-web.svg" height="34" alt="Website"></picture></a></p>

App sirf JK Store se lagne par chalti hai, ek din ki bhi chhoot nahi.

| Kab | App me kya dikhta hai |
|---|---|
| Bahar se lagi ho | "Please install this app from JK Store" |
| JK Store par naya version aate hi | "Update required", update kiye bina app nahi khulti |

<table>
<tr><td width="50%"><a href="#android-studio-java-ya-kotlin"><picture><img src="../docs/md/i-code.svg" width="26" height="26" align="absmiddle" alt=""></picture></a>&nbsp; <a href="#android-studio-java-ya-kotlin">Android Studio</a></td><td width="50%"><a href="#godot"><picture><img src="../docs/md/i-ball.svg" width="26" height="26" align="absmiddle" alt=""></picture></a>&nbsp; <a href="#godot">Godot</a></td></tr>
<tr><td width="50%"><a href="../kit/splash/README.md"><picture><img src="../docs/md/i-play.svg" width="26" height="26" align="absmiddle" alt=""></picture></a>&nbsp; <a href="../kit/splash/README.md">JK Store splash</a></td><td width="50%"><a href="../kit/game/README.md"><picture><img src="../docs/md/i-trophy.svg" width="26" height="26" align="absmiddle" alt=""></picture></a>&nbsp; <a href="../kit/game/README.md">Game ka card</a></td></tr>
</table>

## <picture><img src="../docs/md/i-code.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;Android Studio (Java ya Kotlin)

1. `JKCheck.java` apni app ke package folder me daalo. Pehli line me apna package likho.
2. `MainActivity` me jodo:

   ```java
   @Override protected void onResume() { super.onResume(); JKCheck.run(this); }
   ```

   Kotlin:

   ```kotlin
   override fun onResume() { super.onResume(); JKCheck.run(this) }
   ```
3. Manifest me (update ki jaanch ke liye):

   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```

`Theme` koi bhi chalega. minSdk 21 se upar, koi library nahi chahiye.

## <picture><img src="../docs/md/i-ball.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;Godot

1. `jk_check.gd` project me daalo.
2. **Project Settings > Globals > Autoload** me jodo, naam `JKCheck`.
3. `VERSION_CODE` ko har release par export wale version code ke barabar rakho. Android export me INTERNET permission chalu karo.

## <picture><img src="../docs/md/i-play.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;JK Store splash

Darek app nu splash `splash/` mathi: niche no bhag sarkho, vachche app nu potanu drishya. Rit, rang ane icon: [Splash kit](splash/README.md).

## <picture><img src="../docs/md/i-trophy.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;Game ka card

Game ka level, rank aur pichhle match JK Store ki Profile me: [Game ka card](game/README.md).

## <picture><img src="../docs/md/i-warn.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;Dhyan rakho

- Android Studio / Godot se seedha chalao to (debug build) check nahi hota.
- Pehle app ko JK Store me daalo, phir check wala version do. Warna user ke paas verify karne ki jagah nahi hogi.
- Internet na ho to pichhla jawab chalta hai: JK Store se lagi app bina internet bhi khulti hai.
- `CERT` chaho to bharo: `keytool -list -v -keystore tumhari.jks` me SHA256, chhote akshar, bina `:`. Tab badli hui APK turant band hoti hai.
- Naye app ki signing key ka SHA-256 `Origin.java` ke `KEYS` me bhi jodo. Tab JK Store use bina internet bhi pehchan lega.

> [!WARNING]
> Ye check 100% taala nahi hai. App ka code badalne wala ise hata sakta hai, isliye paise ya zaroori cheezein sirf isi ke bharose mat chhodo.

<p align="center"><picture><img src="../docs/md/kolam.svg" width="360" alt=""></picture></p>
