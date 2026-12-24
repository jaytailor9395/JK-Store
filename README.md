# JK Store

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
