# JK Store: chalane ki guide

Ye page store chalane wale ke liye hai. App ki jaankari [README](../README.md) me hai.
Apna khud ka Android app store. Alag server nahi chahiye: APK GitHub Releases me rehti hain, app me sirf store dikhta hai.

## Ek baar ka setup
1. Repo **public** rakho (private hua to app APK download nahi kar payegi).
2. Settings > Secrets and variables > Actions > New repository secret. Name: `JK_SIGNING`, value: signing key file ka poora text.
3. Actions > **JK Store app build** > Run workflow. APK Releases me `JK-Store.apk` naam se milegi.

## Nayi app ya update daalna
1. Releases > Draft a new release.
2. Naya tag likho, jaise `my-app-1.0.0`. "What's new" text description me likho.
3. APK attach karke **Publish** dabao. 1-2 minute me list ban jati hai, app me dikhne me 5 minute aur lag sakte hain.

Naam, version, size aur icon APK se khud aate hain. Update ke liye APK ka `versionCode` bada aur signing key **wahi** honi chahiye.

App hatani ho to uski saari releases delete karo.

## Extra jaankari (optional)
`store/<package name>/` folder me:
- `info.json`: name, developer, category, summary, description (namoona: `store/com.jk.store/info.json`)
- `icon.png`: agar APK wala icon theek na aaye
- `screenshots/1.png`, `2.png` ...
- `trailer.mp4` (chhota, 20 MB se kam), ya `info.json` me `"video": "https://..."` (YouTube bhi)
- `before.png` aur `after.png`: "Pehle aur baad me" wala slider
- `info.json` me `"kids": true`: app bachchon ke mode me bhi dikhegi

Permission, size aur version history APK se khud aati hai.

## Beta version
Release banate waqt **Set as a pre-release** par tick karo. Wo version sirf unhe dikhega jinhone Settings > Updates me "Beta tester club" on kiya hai. Baad me tick hata doge to sabko milega.

## JK Store ka patch
Chhota sudhar bina naye APK ke: `docs/PATCH.md` dekho.

## Chhota update
Naya version aate hi store khud dekhta hai ki purane se kitna badla. Kam badla ho to `store/<package>/delta/` me chhoti file banti hai aur users ka data bachta hai. Tumhe kuch nahi karna.

## Update aur Patch: do alag cheezein, do alag history

| | Update (naya version) | Patch (chhota sudhar) |
|---|---|---|
| Kab | nayi tarah ka khel, nayi permission, icon, bada sudhar | chhoti galti, level balance, naya text, awaaz, kapde |
| Number | badalta hai (0.5.0 → 0.6.0) | wahi rehta hai, sirf "Patch 1" judta hai |
| Kaise aata hai | JK Store se install | game khulte hi apne aap |
| History | app ka page > Version history > **Updates** | wahin **Patches** |

Dono list website par bhi: https://jaytailor9395.github.io/history/

Updates ki list Releases se khud banti hai. Patches ki list `store/<package>/history.json` ke `"patches"` se aati hai; Cricket, Ludo aur Car ka naya patch us game ki patch file se khud jud jaata hai. Kya badla ye saaf likhna ho to:

```json
{"patches": [{"v": "1.0.1", "code": 2, "n": 3, "date": "2027-01-05", "en": ["..."], "hi": ["..."], "gu": ["..."]}]}
```

### JK Volleyball
- **Update**: Actions > **JK Volleyball release** > Run workflow. 10-15 minute me JK Store aur website par.
- **Patch**: Actions > **JK Volleyball patch** > Run workflow. Pehle `jk-volleyball` branch me badlav aur `patches/<code>-<number>.json` chahiye.
- Dono `JK_SIGNING` se sahi hote hain. Game sirf usi chaabi wala patch leti hai. Patch se game do baar na khule to patch khud hat jaata hai.
- **Sponsor**: Actions > **JK Volleyball sponsor** > Run workflow. `add` me naam, line, rang, tareekh aur link likho; `remove` se hatao; `contact` se apna WhatsApp link do, wo game ke Sponsor page par button ban jata hai. Photo lagani ho to pehle `store/com.jk.volleyball/sponsors/` me daalo (2:1, jaise 1024x512). Naya version ya patch nahi chahiye: game khulne par board, jhande aur banner badal jate hain. Paisa seedha aap aur sponsor ke beech, game me koi ad network nahi hai. Jo sponsor diya uska naam aur photo lagane ki ijazat unse lena.
- Band karni ho to `store/com.jk.volleyball/maintenance.json` me `"on": true`. Chalta match poora hota hai.
- Duniya ki yaadi (leaderboard) din me kai baar khud banti hai (GitHub der bhi kar sakta hai; turant chahiye to Actions > **JK Volleyball leaderboard** > Run workflow), branch `live` par. Kisi ka naam hatana ho to `store/com.jk.volleyball/top-block.json` me uski id: `["8a79c7617d91d874"]`.

## Khel ka profile
Profile me JK games ka level, rank aur pichhle match. Game me lagane ka tareeka: [`kit/game`](../kit/game/README.md).

## Dhyan rakho
- Signing key kho gayi to JK Store ka update kabhi install nahi hoga. Uska backup rakho aur kabhi repo me mat daalo.
- App ke andar GitHub ka naam nahi dikhta, par repo public hai, isliye link jaanne wala use khol sakta hai.
- Sirf wahi apps daalo jo tumhari hain ya jinhe baantne ki permission hai.

## Onboarding, terms aur tour
- Sirf pehli baar dikhte hain. Dobara dekhne ke liye phone ki Settings me JK Store ka data clear karo.
- Text: `Welcome.java` me `PAGES` aur `TERMS`; tour ka text `MainActivity.java` ke `startTour()` me.
- Terms badlo to `TERMS_VERSION` 1 badha do, tab sabse ek baar dobara sehmati li jayegi.

## Notifications aur auto update
- App band ho tab bhi lagbhag har ghante list check hoti hai. Naya version ya nayi app mile to notification aati hai. Battery saver me der ho sakti hai.
- Naya version Wi-Fi milte hi apne aap download hota hai. Android 12+ par screen band hone par khud lag bhi jaata hai (sirf un apps ka jo JK Store se install hui hain). Baaki me notification dabakar install karna hota hai.
- Jis app ka purana version khud lagaya ho, wo apne aap naya nahi hoti. Update button dikhta rehta hai.

## Banner
`store/banners.json` me list likho. Khali ho to sabse nayi app khud banner ban jaati hai.

```json
[
  { "app": "com.jk.store", "title": "JK Store aa gaya", "text": "Saari apps ek jagah", "image": "" },
  { "app": "com.jk.store", "title": "", "text": "", "image": "store/banners/offer.png" }
]
```
`app` = dabane par kaunsi app khule. `image` khali ho to laal banner app icon ke saath banta hai. Photo ka size 1600x700 achha rahega.

## Download ki ginti
GitHub har APK ke download ginta hai. Update aur dobara download bhi isme gine jaate hain. Har 3 ghante me badalti hai.

## Rating aur review (Firebase, free)
GitHub par bina login koi review likh nahi sakta, isliye reviews Firebase Firestore me rehte hain.
1. console.firebase.google.com par project banao.
2. Build > Authentication > Sign-in method me **Anonymous** on karo.
3. Build > Firestore Database > Create database (production mode). Rules tab me `store/firestore.rules` ka text daal kar Publish karo.
4. Project settings me ek Web app jodo. `projectId` aur `apiKey` ko `store/reviews.json` me likho.

Ye `apiKey` public hoti hai, repo me rakhna theek hai. Galat review Firestore console se delete kar sakte ho. APK dobara banane ki zaroorat nahi.

## Sampark, developer aur community links
Sab `store/contact.json` me. APK dobara banane ki zaroorat nahi.

```json
{
  "email": "",
  "whatsapp": "",
  "developer": "JK",
  "about": "",
  "links": { "whatsapp": "", "telegram": "", "discord": "", "instagram": "", "facebook": "", "twitter": "" }
}
```
- `email` ya `whatsapp` (country code ke saath, jaise 919876543210): "Problem batao" ka message seedha wahan jaata hai. Khali ho to phone poochta hai ki kis app se bhejna hai.
- `developer`, `about`: About page par naam aur ek line.
- `links`: `https://` wala link daalte hi "Coming soon" ki jagah "Kholo" aa jaata hai.

## Bhasha
Hinglish text code me hai; English, Hindi, Gujarati `app/src/main/res/raw/lang.json` me. Naya text jodo to teeno bhasha wahan likho.

## Share link ka page (ek baar)
Settings > Pages > Source: **Deploy from a branch**, Branch: `main`, folder: `/docs`, phir Save. Uske baad Actions > **Store list update** > Run workflow.
QR aur share link tab is page par khulte hain: JK Store ho to app ka page, na ho to download. Page band ho to link sirf un phone me khulta hai jinme JK Store hai.

## Sirf JK Store se install (check)
Apni app me check lagane ka taiyar code aur tareeka: [`kit/`](../kit/README.md). Bahar se lagi app nahi chalti, JK Store me "Verify" dabane par hi khulti hai. Naya version aane par update zaroori.

## Bina internet bhejna
App ka page > Share > **Bina internet bhejo**. Dost file JK Store se kholta hai, ya Settings > Madad > **Dost se aayi app lagao**. JK Store list ke SHA-256 ya JK ki signing key se asli file pehchanta hai. Nayi signing key ho to `Origin.java` ke `KEYS` me jodo.

## Broadcast (JK Channel)
`store/broadcast.json` kholo, pencil dabao, `[ ]` ke andar message likho, Commit karo. 1-2 minute me list banti hai. Samay hamesha **India time** hai.

```json
[
  {
    "id": "msg-1",
    "title": "Nayi app aa rahi hai",
    "text": "Is hafte JK Sport TV",
    "show": ["notification", "card", "popup", "patti"],
    "from": "2027-01-05 18:00",
    "to": "2027-01-08 23:59",
    "countdown": "2027-01-08 20:00",
    "button": "Dekho",
    "open": "app:com.jk.sport",
    "image": "",
    "festival": "",
    "apps": []
  }
]
```
- `id`: har message ka alag. Naya message = nayi id. Purani id dobara mat lagao.
- `show`: kahan dikhe. `[]` = sirf JK Channel me. Channel me har message aata hai.
- `from` zaroori hai. `to` khaali = 7 din. `countdown`, `button`, `image`, `festival`, `apps` chaho to.
- `open`: `app:package`, `https://...` ya `channel`.
- `festival`: jaise `"diwali"`, tab message tahevar ke card me dikhta hai.
- `apps`: khaali = sabko. Package likho to sirf unko jinke phone me wo app hai.
- Notification app band hone par lagbhag har ghante ki jaanch me aati hai, turant nahi.
- Kai message ek saath `,` se alag. Galti hui to Actions me laal nishan aayega aur purane message chalte rahenge.

## Tahevar
Design 5 din pehle se 5 din baad tak apne aap aati hai, server ke India time se. Tareekhein 2031 tak app me hain. Badalni ho to `store/festivals.json`:

```json
[ { "id": "diwali", "date": "2027-10-29", "end": "2027-10-30" } ]
```
`id`: newyear, uttarayan, republic, eid, shivratri, holi, independence, rakhi, janmashtami, ganesh, navratri, dussehra, diwali, christmas. 2031 ke baad ke saal bhi yahin jod sakte ho.

App test aur Festival ka Testing sirf test build me dikhte hain; Releases wali APK me nahi.

## Security aur App Health
Settings > **Security aur App Health**. Phone ke andar ki jaanch app khud karti hai. Source code, secret aur dependency ki jaanch GitHub par hoti hai (Actions > **Source code audit**, har badlav par aur hafte me ek baar); nateeja `store/audit.json` me aata hai aur app wahi dikhati hai.

Jo naapa nahi ja sakta wo NOT TESTED rehta hai aur score me nahi judta. Score ke niyam app me "Score ke niyam" me likhe hain.

Tumhare karne ke kaam: GitHub par 2-step login on rakho.

## Story, aane wali apps, vote

Naya version ya nayi app daalte hi home par uski story khud ban jaati hai, 24 ghante ke liye. Apni likhni ho to `store/stories.json`:

```json
[
  {"id": "diwali-1", "title": "Diwali par nayi game", "text": "Kal shaam 6 baje", "image": "store/img/diwali.jpg", "app": "com.jk.cargame", "from": "2027-10-28 18:00"}
]
```

`to` na likho to 24 ghante. `app` ki jagah `url` bhi de sakte ho.

Aane wali apps, countdown ke saath, `store/soon.json`. `date` na ho to countdown nahi dikhega. `app` me package likha ho to wo app store me aate hi card khud hat jaata hai:

```json
[
  {"id": "cricket", "name": "JK Cricket", "text": "Gali cricket, apne dosto ke saath", "date": "2027-01-26 10:00", "image": "", "app": "com.jk.cricket"}
]
```

Vote, `store/vote.json`. Vote WhatsApp par tumhare number par aata hai:

```json
[
  {"id": "agli-game", "ask": "Agli game kaunsi banau?", "choices": ["Cricket", "Patang", "Train"], "to": "2027-01-15"}
]
```

Teeno file me `[]` ho to app me wo hissa dikhta hi nahi.

## App ki aur jaankari

`store/<package>/info.json` me:

- `tags`: Mood wali khoj ke liye. `quick`, `long`, `friends`, `solo`, `offline`, `kids`
- `ram`: kam se kam RAM GB me, jaise `3`. "Mere phone par chalegi?" me kaam aata hai

`store/<package>/new/1.jpg`, `2.jpg`… naye version ki photo; update se pehle dikhti hain.
