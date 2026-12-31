# JK Store: patch ya naya version?

| Kya badalna hai | Kaise |
|---|---|
| Galat likha shabd, spelling, bhasha | Patch |
| App ka rang | Patch |
| Home ka hissa shuru se on ya off | Patch |
| Kisi hisse me gadbad: use kuch din band karna | Patch |
| Banner, broadcast, tahevar, story, vote | Pehle se live: `store/` ki file badlo |
| Naya feature, naya page, naya button | Naya version |
| Code ki galti, crash, install ya download ki gadbad | Naya version |
| Icon, splash, permission, suraksha | Naya version |

Patch me sirf data jaata hai, code kabhi nahi. Lock, PIN, auto update aur suraksha patch se badal hi nahi sakte.

## Patch banana
1. `patch/patch.json` badlo:

```json
{
  "words": {"Settings": ["Settings", "Settings", "सेटिंग", "સેટિંગ"]},
  "colors": {"accent": ["#0E6E78", "#6CD0DB"]},
  "normal": {"z_reels": true},
  "off": ["z_check"],
  "news": [["Spelling theek ki", "Fixed a spelling", "वर्तनी ठीक की", "જોડણી સુધારી"]]
}
```

- `words`: app me jo Hinglish likha hai wahi naam, phir 4 roop: Hinglish, English, Hindi, Gujarati. `""` = jaisa tha waisa.
- `colors`: `["din", "raat"]`. Jisne apna rang chuna hai uska rang nahi badalta.
- `normal`: hissa shuru se on ya off. Jisne khud on/off kiya hai uski pasand hi chalti hai.
- `off`: hissa sabke liye band, Settings me "Sudhar chal raha hai" dikhega.
- `news`: "Kya naya hai" me dikhne wali line.

2. Actions > **JK Store patch** > Run workflow. Galti ho to laal nishan aur wajah dikhegi, kuch live nahi hoga.
3. Patch number khud badhta hai: 1.0.8 · Patch 1, phir Patch 2. App khulte hi ya ghante bhar me khud lag jaata hai, install nahi karna padta.

## JK Store ko thodi der band karna (maintenance)
`store/com.jk.store/maintenance.json` me `"on": true` karo. Do-chaar minute me sabko "JK Store me kaam chal raha hai" dikhega, chalte download poore honge. `"until": "2027-01-05 18:30"` likho to us samay (India) khud khul jayega. `en`, `hi`, `gu` me apna message, khaali ho to app ka apna. Wapas chalu karne ke liye `false`.

## Yaad rakho
- Naya patch purane ki jagah leta hai. Purani line rakhni ho to file me rehne do.
- Patch wapas lena ho to file ke saare khane khaali karke phir Run karo.
- Patch usi version par lagta hai jo us waqt live tha. Naya version aaye to wahi sudhar code me daalo aur `patch/patch.json` khaali kar do.
- Patch JK Store ki signing key se sign hota hai (secret `JK_SIGNING`). Bina sign ya chheda hua patch phone par lagta hi nahi.
- Patch lagne ke baad app khulte hi 2 baar crash ho to phone wo patch khud hata deta hai.
