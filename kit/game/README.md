# Game ka card: JK Store ki Profile aur doosri JK games ke liye

JK Volleyball me ye laga hua hai. Cricket, Ludo aur Car me lagte hi:
- JK Store > Profile > **Khel ka profile** me us game ka level, rank aur pichhle match dikhenge.
- JK Volleyball me "JK ગેમ્સ" page par us game ka level judega.

Server nahi, internet nahi: sab ek hi phone ke andar. Sirf JK Store aur JK ki games padh sakti hain.

## Lagana (naya version banana padega, patch se nahi hoga)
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
   `level` zaroori hai, baaki jo game me ho. `rank`: bronze, silver, gold, platinum, diamond. `hist`: naya upar, 20 tak. `d` tareekh, `t` samay, `a` `b` teams, `s` score, `w` jeete ya nahi, `x` XP.
4. Doosri game ka inaam: `JKGame.read(context, "com.jk.volleyball")` se level pata karo aur apni game me kuch kholo (jaise volleyball wala bat). Ek hi baar do.

Naam me sirf khilaadi ka naam ya upnaam rakho, phone number ya email kabhi nahi.

## Us game ki chat me ye likho
> JK-Store repo ka `kit/game/README.md` padho aur JKGame is game me lagao: har match ke baad level, rank aur pichhle 20 match save karo, aur JK Volleyball phone me ho to ek khaas inaam kholo. Ye naye version me jayega, patch me nahi.
