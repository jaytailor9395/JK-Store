# JK Store: chalane ki guide

Ye page store chalane wale ke liye hai. App ki jaankari [README](../README.md) me hai.
Apna khud ka Android app store. Alag server nahi chahiye: APK GitHub Releases me rehti hain, app me sirf store dikhta hai.

## Ek baar ka setup
1. Repo **public** rakho (private hua to app APK download nahi kar payegi).
2. Settings > Secrets and variables > Actions > New repository secret. Name: `JK_SIGNING`, value: signing key file ka poora text.
3. Actions > **JK Store app build** > Run workflow. APK Releases me `JK-Store.apk` naam se milegi.

## Nayi app ya update daalna
1. Releases > Draft a new release.
2. Naya tag likho, jaise `my-app-1.0`. "What's new" text description me likho.
3. APK attach karke **Publish** dabao. 1-2 minute me list ban jati hai, app me dikhne me 5 minute aur lag sakte hain.

Naam, version, size aur icon APK se khud aate hain. Update ke liye APK ka `versionCode` bada aur signing key **wahi** honi chahiye.

App hatani ho to uski saari releases delete karo.

## Extra jaankari (optional)
`store/<package name>/` folder me:
- `info.json`: name, developer, category, summary, description (namoona: `store/com.jk.store/info.json`)
- `icon.png`: agar APK wala icon theek na aaye
- `screenshots/1.png`, `2.png` ...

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
- Auto update Android 12+ par, Wi-Fi par, screen band hone par, aur sirf un apps ka jo JK Store se install hui hain. Baaki me notification dabakar Update karna hota hai.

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
