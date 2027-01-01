<p align="center"><picture><img src="../../docs/md/head-card.svg" width="100%" alt="Game ka card: level, rank aur match, JK Store ki Profile me"></picture></p>

<p align="center"><a href="../../docs/../README.md"><picture><img src="../../docs/md/n-store.svg" height="34" alt="JK Store"></picture></a> <a href="../../docs/GUIDE.md"><picture><img src="../../docs/md/n-guide.svg" height="34" alt="Guide"></picture></a> <a href="../../docs/SPONSOR.md"><picture><img src="../../docs/md/n-sponsor.svg" height="34" alt="Sponsor"></picture></a> <a href="../../docs/PATCH.md"><picture><img src="../../docs/md/n-patch.svg" height="34" alt="Patch"></picture></a> <a href="../../docs/../kit/README.md"><picture><img src="../../docs/md/n-kit.svg" height="34" alt="Kit"></picture></a> <a href="../../docs/../store/com.jk.volleyball/ROADMAP.md"><picture><img src="../../docs/md/n-road.svg" height="34" alt="Roadmap"></picture></a> <a href="../../docs/../CHANGELOG.md"><picture><img src="../../docs/md/n-new.svg" height="34" alt="Kya naya hai"></picture></a> <a href="https://jaytailor9395.github.io/"><picture><img src="../../docs/md/n-web.svg" height="34" alt="Website"></picture></a></p>

JK Volleyball me ye laga hua hai. Cricket, Ludo aur Car me lagte hi:

- JK Store > Profile > **Khel ka profile** me us game ka level, rank aur pichhle match dikhenge.
- JK Volleyball me "JK ગેમ્સ" page par us game ka level judega.

Server nahi, internet nahi: sab ek hi phone ke andar. Sirf JK Store aur JK ki games padh sakti hain.

## <picture><img src="../../docs/md/i-setup.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;Lagana

> [!IMPORTANT]
> Naya version banana padega, patch se nahi hoga.

1. `JKGame.java` game ke package folder me daalo, pehli line me apna package likho.
2. Manifest me `<application>` ke andar:

   ```xml
   <provider android:name=".JKGame" android:authorities="${applicationId}.jk" android:exported="true" />
   ```

   aur `<application>` ke bahar (doosri JK games dikhne ke liye):

   ```xml
   <queries>
     <package android:name="com.jk.store" />
     <package android:name="com.jk.cricket" />
     <package android:name="com.jk.ludo" />
     <package android:name="com.jk.cargame" />
     <package android:name="com.jk.volleyball" />
   </queries>
   ```
3. Har match ke baad `JKGame.save(context, card)`:

   ```json
   {"v":1,"game":"JK Cricket","level":7,"rank":"gold","points":820,"coins":350,"play":40,"win":26,"streak":3,"trophies":5,
    "stats":[["six",31],["four",58]],
    "hist":[{"d":"31/12","t":"20:15","a":"Govind Park","b":"Maroli","s":"42/2 - 38/4","w":true,"x":120,"hero":"JAY"}]}
   ```
4. Doosri game ka inaam: `JKGame.read(context, "com.jk.volleyball")` se level pata karo aur apni game me kuch kholo (jaise volleyball wala bat). Ek hi baar do.

## <picture><img src="../../docs/md/i-card.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;Card me kya likhna hai

`level` zaroori hai, baaki jo game me ho.

| Naam | Kya |
|---|---|
| `rank` | bronze, silver, gold, platinum, diamond |
| `hist` | naya upar, 20 tak |
| `d`, `t` | tareekh, samay |
| `a`, `b`, `s` | teams, score |
| `w` | jeete ya nahi |
| `x` | XP |

> [!CAUTION]
> Naam me sirf khilaadi ka naam ya upnaam rakho, phone number ya email kabhi nahi.

## <picture><img src="../../docs/md/i-robot.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;Us game ki chat me ye likho

```text
JK-Store repo ka kit/game/README.md padho aur JKGame is game me lagao: har match ke baad level, rank aur pichhle 20 match save karo, aur JK Volleyball phone me ho to ek khaas inaam kholo. Ye naye version me jayega, patch me nahi.
```

<p align="center"><picture><img src="../../docs/md/kolam.svg" width="360" alt=""></picture></p>
