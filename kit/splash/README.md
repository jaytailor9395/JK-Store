# JK Store splash kit

Har app nu splash **alag drishya** rakhe che, pan niche no bhag badha ma **ek sarkho**: `from` → JK Store icon + naam + blue tick → `Terms & Conditions • Privacy Policy`.

| File | Shu che |
|---|---|
| `JKSplash.java` | Akhu splash: icon kholvu, niche no bhag, paheli vaar Continue, 2 second, home ma morph. Java ane Kotlin banne ma chale, koi library nathi |
| `jk_store_logo.png` | Niche dekhato JK Store icon (`res/drawable-nodpi/`) |
| `colors.json` | Pakka rang |
| `icons/` | Final icon. Navi app nu final icon ahi `<app>.png` (512) ane `<app>.svg` tarike mukvu |

Atyare `icons/` ma khali JK Store che. JK Car Game, JK Ludo, JK Calculator ane JK Player na final icon haju avva na baki che.

## Android app ma lagavo
1. `JKSplash.java` package folder ma, paheli line ma potanu package. `jk_store_logo.png` ne `res/drawable-nodpi/` ma.
2. Home (MainActivity) na `onCreate` ma, `setContentView` pachi. Alag SplashActivity **nahi**: to j logo ma morph thay ane double splash na ave.
   ```java
   if (b == null) splash = JKSplash.show(this, logo, new MyScene(), privacy -> openPage(privacy), () -> splash = null);
   ```
   ```java
   @Override protected void onResume() { super.onResume(); if (splash != null) splash.resume(); JKCheck.run(this); }
   ```
   `logo` = header no icon view. `openPage` = app ni andar no offline Terms / Privacy page.
3. Android 12+ mate theme ma, jethi pahelo pal pan sarkho lage:
   ```xml
   <item name="android:windowSplashScreenBackground">#FBE6E0</item>
   <item name="android:windowSplashScreenAnimatedIcon">@mipmap/ic_launcher_foreground</item>
   ```
4. Terms badlay to `termsVersion` 1 vadharo: badha ne ek vaar fari Continue puchhase.

## App nu potanu drishya: khali aa ek jagya
`JKSplash.Scene` ma app je **kare che** e batavo. Koi be app nu drishya sarkhu na hovu joie.
```java
class MyScene implements JKSplash.Scene {
    public void draw(Canvas c, RectF box, float t, float in, boolean dark) {
        // t = second, box = title ane niche na bhag vachche ni khali jagya, in = 0..1
    }
}
```
- Game: gaadi road par ave, paasa pade. Calculator: ank screen par lakhay. Player: play button mathi lahar nikle.
- `box` ni bahar na doro. 0.4 thi 1.8 second ma vaat puri karo. Badhu code thi doro, video nahi.
- Har frame ma navo `Paint` / `Bitmap` na banavo.

## Godot ma
`JKSplash` Android view che, etle Godot game ma e j maap thi scene banavo: 2 second, niche no bhag `#5A1A0C`, `from` 12, `JK Store` 18 bold, link 13, Continue `#F5A524` 52dp uncho.

## List no icon
Navo icon list ma juni app sathe na dekhay e mate `store/<package>/icon-from-<versionCode>.png` mukvo. E version publish thay tyare j list ma jate badlay.
