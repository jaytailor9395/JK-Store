<p align="center"><picture><img src="../../docs/md/head-splash.svg" width="100%" alt="Splash kit: darek app nu potanu drishya, niche no bhag ek"></picture></p>

<p align="center"><a href="../../docs/../README.md"><picture><img src="../../docs/md/n-store.svg" height="34" alt="JK Store"></picture></a> <a href="../../docs/GUIDE.md"><picture><img src="../../docs/md/n-guide.svg" height="34" alt="Guide"></picture></a> <a href="../../docs/SPONSOR.md"><picture><img src="../../docs/md/n-sponsor.svg" height="34" alt="Sponsor"></picture></a> <a href="../../docs/PATCH.md"><picture><img src="../../docs/md/n-patch.svg" height="34" alt="Patch"></picture></a> <a href="../../docs/../kit/README.md"><picture><img src="../../docs/md/n-kit.svg" height="34" alt="Kit"></picture></a> <a href="../../docs/../store/com.jk.volleyball/ROADMAP.md"><picture><img src="../../docs/md/n-road.svg" height="34" alt="Roadmap"></picture></a> <a href="../../docs/../CHANGELOG.md"><picture><img src="../../docs/md/n-new.svg" height="34" alt="Kya naya hai"></picture></a> <a href="https://jaytailor9395.github.io/"><picture><img src="../../docs/md/n-web.svg" height="34" alt="Website"></picture></a></p>

Har app nu splash **alag drishya** rakhe che, pan niche no bhag badha ma **ek sarkho**:

`from` → JK Store icon + naam + blue tick → `Terms & Conditions • Privacy Policy`

## <picture><img src="../../docs/md/i-box.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;File

| File | Shu che |
|---|---|
| `JKSplash.java` | Akhu splash: icon kholvu, niche no bhag, paheli vaar Continue, 2 second, home ma morph. Java ane Kotlin banne ma chale, koi library nathi |
| `jk_store_logo.png` | Niche dekhato JK Store icon (`res/drawable-nodpi/`) |
| `colors.json` | Pakka rang |
| `icons/` | Final icon. Navi app nu final icon ahi `<app>.png` (512) ane `<app>.svg` tarike mukvu |

## <picture><img src="../../docs/md/i-photo.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;Icon

<table><tr><td align="center" width="25%"><picture><img src="icons/jk-store.png" width="84" alt="JK Store"></picture><br><sub>JK Store</sub></td><td align="center" width="25%"><picture><img src="icons/jk-car-game.png" width="84" alt="JK Car Game"></picture><br><sub>JK Car Game</sub></td><td align="center" width="25%"><picture><img src="icons/jk-ludo.png" width="84" alt="JK Ludo"></picture><br><sub>JK Ludo</sub></td><td align="center" width="25%"><picture><img src="icons/jk-calculator.png" width="84" alt="JK Calculator"></picture><br><sub>JK Calculator</sub></td></tr></table>

## <picture><img src="../../docs/md/i-code.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;Android app ma lagavo

1. `JKSplash.java` package folder ma, paheli line ma potanu package. `jk_store_logo.png` ne `res/drawable-nodpi/` ma.
2. Home (MainActivity) na `onCreate` ma, `setContentView` pachi. Alag SplashActivity **nahi**: to j logo ma morph thay ane double splash na ave.

   ```java
   if (b == null) splash = JKSplash.show(this, logo, new MyScene(), privacy -> openPage(privacy), () -> splash = null);
   @Override protected void onResume() { super.onResume(); if (splash != null) splash.resume(); JKCheck.run(this); }
   ```

   `logo` = header no icon view. `openPage` = app ni andar no offline Terms / Privacy page.
3. Android 12+ mate theme ma, jethi pahelo pal pan sarkho lage:

   ```xml
   <item name="android:windowSplashScreenBackground">#FBE6E0</item>
   <item name="android:windowSplashScreenAnimatedIcon">@mipmap/ic_launcher_foreground</item>
   ```
4. Terms badlay to `termsVersion` 1 vadharo: badha ne ek vaar fari Continue puchhase.

## <picture><img src="../../docs/md/i-color.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;App nu potanu drishya: khali aa ek jagya

`JKSplash.Scene` ma app je **kare che** e batavo. Koi be app nu drishya sarkhu na hovu joie.

```java
class MyScene implements JKSplash.Scene {
    public void draw(Canvas c, RectF box, float t, float in, boolean dark) {
        // t = second, box = title ane niche na bhag vachche ni khali jagya, in = 0..1
    }
}
```

- Game: gaadi road par ave, paasa pade. Calculator: ank screen par lakhay. Music: button mathi lahar nikle.
- `box` ni bahar na doro. 0.4 thi 1.8 second ma vaat puri karo. Badhu code thi doro, video nahi.
- Har frame ma navo `Paint` / `Bitmap` na banavo.

## <picture><img src="../../docs/md/i-ball.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;Godot ma

`JKSplash` Android view che, etle Godot game ma e j maap thi scene banavo:

<table>
<tr><td>Samay</td><td>2 second</td></tr>
<tr><td>Niche no bhag</td><td><code>#5A1A0C</code></td></tr>
<tr><td><code>from</code></td><td>12</td></tr>
<tr><td><code>JK Store</code></td><td>18 bold</td></tr>
<tr><td>Link</td><td>13</td></tr>
<tr><td>Continue</td><td><code>#F5A524</code>, 52dp uncho</td></tr>
</table>

## <picture><img src="../../docs/md/i-two.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;List no icon

Navo icon list ma juni app sathe na dekhay e mate `store/<package>/icon-from-<versionCode>.png` mukvo. E version publish thay tyare j list ma jate badlay.

<p align="center"><picture><img src="../../docs/md/kolam.svg" width="360" alt=""></picture></p>
