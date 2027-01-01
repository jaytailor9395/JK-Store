// The sponsor page: photos of the 12 places in JK Volleyball with the visitor's own board on them, and a form that is filled while looking.
// Nothing is sent from here by itself: the visitor sends a message, or the owner opens the ready filled form on GitHub.
import { draw, SIGNS, STYLES, PAIRS, RATIO } from "./board.js";
const KEYS = ["wall", "ring", "floor", "led", "hand", "flag", "ump", "gate", "start", "break", "replay", "result"],
  COUNT = { wall: 6, ring: 15, floor: 4, led: 3, hand: 4, gate: 2 },
  SMALL = ["gate", "ump", "floor"],
  MID = [...SMALL, "ring", "hand", "flag"],
  BIG = [...MID, "wall", "led", "replay"],
  PACKS = [SMALL, MID, BIG, KEYS],
  DAYS = [1, 7, 15, 30, 90, 365],
  ASK = ["1 divas", "7 divas", "15 divas", "30 divas", "3 mahina", "1 varas"],
  FORM = "https://github.com/jaytailor9395/JK-Store/issues/new",
  W = 960,
  H = 540;
const T = {
  gu: {
    title: "તમારી દુકાન, ગેમના મેદાનમાં",
    lead: "JK Volleyball માં 12 જગ્યાએ તમારું બોર્ડ લાગી શકે. નામ લખો, નીચે દરેક ફોટામાં એ જ નામ દેખાશે. ગમે એ ફોટો દબાવો.",
    name: "દુકાનનું નામ",
    sample: "તમારી દુકાન",
    sampleLine: "અહીં દેખાશે",
    nameEg: "જેમ કે શ્રી ગણેશ મોબાઇલ",
    line: "નાની લાઇન",
    lineEg: "રિપેર અને રિચાર્જ, ઉત્રાણ",
    phone: "ફોન નંબર",
    phoneEg: "ન લખો તો નહીં દેખાય",
    offer: "ઓફર",
    offerEg: "20% off",
    packs: "એકસાથે પસંદ કરો",
    pack: ["નાનું", "મધ્યમ", "મોટું", "બધી"],
    places: "{n} જગ્યા",
    open: "ફોર્મ ખોલો",
    form: "જાહેરાતનું ફોર્મ",
    close: "બધા ફોટા",
    where: "ક્યાં દેખાડવું છે",
    boards: "{a} માંથી {n} બોર્ડ",
    less: "એક ઓછું",
    more: "એક વધારે",
    words: "બોર્ડ પર શું લખવું",
    look: "રંગ અને નિશાન",
    colour: "રંગ",
    sign: "નિશાન",
    style: "ડિઝાઇન",
    days: "કેટલા દિવસ",
    day: ["1 દિવસ", "7 દિવસ", "15 દિવસ", "30 દિવસ", "3 મહિના", "1 વર્ષ"],
    send: "WhatsApp પર મોકલો",
    photo: "ફોટો મોકલો",
    copy: "લિંક કોપી કરો",
    copied: "કોપી થઈ ગઈ",
    github: "ગેમમાં લગાવો",
    githubNote: "GitHub નું ભરેલું ફોર્મ ખૂલશે. ત્યાં Create દબાવો. આ બટન ફક્ત JK ના એકાઉન્ટથી ચાલે છે.",
    owner: "JK માટે: ગેમમાં લગાવો",
    sendNote: "ભરેલું ફોર્મ અને ફોટાની લિંક જશે. ભાવ એ પછી નક્કી થશે. આ પેજ જેણે મોકલ્યું એને મોકલો.",
    sendNoteTo: "ભરેલું ફોર્મ અને ફોટાની લિંક સીધી JK ને જશે. ભાવ એ પછી નક્કી થશે.",
    needName: "પહેલાં દુકાનનું નામ લખો",
    needPlace: "ઓછામાં ઓછી એક જગ્યા પસંદ કરો",
    add: "{p} પસંદ કરો",
    remove: "{p} કાઢો",
    msg: "JK Volleyball માં જાહેરાત",
    msgName: "નામ",
    msgWhere: "જગ્યા",
    msgDays: "કેટલા દિવસ",
    msgLink: "ફોટામાં જુઓ",
    tag: "સ્પોન્સર",
    fine: "જાહેરાત ક્યારેય મેચ રોકતી નથી. એક જગ્યાએ બે દુકાન હોય તો વારાફરતી દેખાય.",
    loading: "ફોટો આવે છે…",
    fail: "ફોટો ન આવ્યો. ઇન્ટરનેટ તપાસીને પેજ ફરી ખોલો.",
    signs: ["દુકાન", "મોબાઇલ", "નેટવર્ક", "ખાવાનું", "ચા-કોફી", "કપડાં", "ક્લાસ", "મેડિકલ", "સલૂન", "ગાડી", "ઝવેરાત", "જિમ", "મકાન", "ઇવેન્ટ", "રિપેર", "સ્ટાર"],
    styles: ["પટ્ટો", "કિરણ", "કાર્ડ", "મોટું નામ"],
    p: {
      wall: ["બિલ્ડિંગ પર મોટાં બોર્ડ", "6 બોર્ડ, આખી મેચ"],
      ring: ["મેદાનની ચારે બાજુ", "15 બોર્ડ, આખી મેચ"],
      floor: ["મેદાનની જમીન પર", "4 જગ્યા, આખી મેચ"],
      led: ["મોટી સ્ક્રીન", "3 સ્ક્રીન, બે રેલી વચ્ચે"],
      hand: ["લોકોના હાથમાં બેનર", "4 બેનર, આખી મેચ"],
      flag: ["લોકોના ઝંડા", "ઘણા ઝંડા, આખી મેચ"],
      ump: ["અમ્પાયર પાસે", "1 બોર્ડ, આખી મેચ"],
      gate: ["ગેટ પાસે", "2 બોર્ડ, અંદર આવતાં"],
      start: ["મેચ શરૂ થાય ત્યારે", "આખું કાર્ડ, દરેક મેચ"],
      break: ["ટાઇમ આઉટમાં", "કાર્ડ અને 3 સ્ક્રીન"],
      replay: ["રીપ્લેમાં", "ઉપરનો પટ્ટો, દરેક રીપ્લે"],
      result: ["મેચ પૂરી થાય ત્યારે", "પરિણામના પાના પર"],
    },
  },
  hi: {
    title: "आपकी दुकान, गेम के मैदान में",
    lead: "JK Volleyball में 12 जगह आपका बोर्ड लग सकता है। नाम लिखें, नीचे हर फ़ोटो में वही नाम दिखेगा। जो फ़ोटो पसंद आए उसे दबाएँ।",
    name: "दुकान का नाम",
    sample: "आपकी दुकान",
    sampleLine: "यहाँ दिखेगी",
    nameEg: "जैसे श्री गणेश मोबाइल",
    line: "छोटी लाइन",
    lineEg: "रिपेयर और रिचार्ज, उत्राण",
    phone: "फ़ोन नंबर",
    phoneEg: "न लिखें तो नहीं दिखेगा",
    offer: "ऑफ़र",
    offerEg: "20% off",
    packs: "एक साथ चुनें",
    pack: ["छोटा", "मध्यम", "बड़ा", "सारी"],
    places: "{n} जगह",
    open: "फ़ॉर्म खोलें",
    form: "विज्ञापन का फ़ॉर्म",
    close: "सारे फ़ोटो",
    where: "कहाँ दिखाना है",
    boards: "{a} में से {n} बोर्ड",
    less: "एक कम",
    more: "एक ज़्यादा",
    words: "बोर्ड पर क्या लिखना है",
    look: "रंग और निशान",
    colour: "रंग",
    sign: "निशान",
    style: "डिज़ाइन",
    days: "कितने दिन",
    day: ["1 दिन", "7 दिन", "15 दिन", "30 दिन", "3 महीने", "1 साल"],
    send: "WhatsApp पर भेजें",
    photo: "फ़ोटो भेजें",
    copy: "लिंक कॉपी करें",
    copied: "कॉपी हो गई",
    github: "गेम में लगाएँ",
    githubNote: "GitHub का भरा हुआ फ़ॉर्म खुलेगा। वहाँ Create दबाएँ। यह बटन सिर्फ़ JK के अकाउंट से चलता है।",
    owner: "JK के लिए: गेम में लगाएँ",
    sendNote: "भरा हुआ फ़ॉर्म और फ़ोटो की लिंक जाएगी। दाम उसके बाद तय होगा। यह पेज जिसने भेजा उसी को भेजें।",
    sendNoteTo: "भरा हुआ फ़ॉर्म और फ़ोटो की लिंक सीधे JK को जाएगी। दाम उसके बाद तय होगा।",
    needName: "पहले दुकान का नाम लिखें",
    needPlace: "कम से कम एक जगह चुनें",
    add: "{p} चुनें",
    remove: "{p} हटाएँ",
    msg: "JK Volleyball में विज्ञापन",
    msgName: "नाम",
    msgWhere: "जगह",
    msgDays: "कितने दिन",
    msgLink: "फ़ोटो में देखें",
    tag: "स्पॉन्सर",
    fine: "विज्ञापन कभी मैच नहीं रोकता। एक जगह दो दुकानें हों तो बारी-बारी दिखती हैं।",
    loading: "फ़ोटो आ रही है…",
    fail: "फ़ोटो नहीं आई। इंटरनेट देखकर पेज फिर खोलें।",
    signs: ["दुकान", "मोबाइल", "नेटवर्क", "खाना", "चाय-कॉफ़ी", "कपड़े", "क्लास", "मेडिकल", "सैलून", "गाड़ी", "ज़ेवर", "जिम", "मकान", "इवेंट", "रिपेयर", "स्टार"],
    styles: ["पट्टी", "किरण", "कार्ड", "बड़ा नाम"],
    p: {
      wall: ["बिल्डिंग पर बड़े बोर्ड", "6 बोर्ड, पूरा मैच"],
      ring: ["मैदान के चारों ओर", "15 बोर्ड, पूरा मैच"],
      floor: ["मैदान की ज़मीन पर", "4 जगह, पूरा मैच"],
      led: ["बड़ी स्क्रीन", "3 स्क्रीन, दो रैली के बीच"],
      hand: ["लोगों के हाथ में बैनर", "4 बैनर, पूरा मैच"],
      flag: ["लोगों के झंडे", "कई झंडे, पूरा मैच"],
      ump: ["अंपायर के पास", "1 बोर्ड, पूरा मैच"],
      gate: ["गेट के पास", "2 बोर्ड, अंदर आते समय"],
      start: ["मैच शुरू होने पर", "पूरा कार्ड, हर मैच"],
      break: ["टाइम आउट में", "कार्ड और 3 स्क्रीन"],
      replay: ["रीप्ले में", "ऊपर की पट्टी, हर रीप्ले"],
      result: ["मैच ख़त्म होने पर", "नतीजे के पन्ने पर"],
    },
  },
  en: {
    title: "Your shop, on the ground of the game",
    lead: "Your board can stand in 12 places in JK Volleyball. Type the name and see it in every photo below. Tap the photo you like.",
    name: "Name of the shop",
    sample: "Your shop",
    sampleLine: "is seen here",
    nameEg: "like Shree Ganesh Mobile",
    line: "Small line",
    lineEg: "Repair and recharge, Utran",
    phone: "Phone number",
    phoneEg: "leave empty to hide it",
    offer: "Offer",
    offerEg: "20% off",
    packs: "Choose several at once",
    pack: ["Small", "Medium", "Large", "All"],
    places: "{n} places",
    open: "Open the form",
    form: "Sponsor form",
    close: "All photos",
    where: "Where it is seen",
    boards: "{n} of {a} boards",
    less: "One less",
    more: "One more",
    words: "What the board says",
    look: "Colour and sign",
    colour: "Colour",
    sign: "Sign",
    style: "Design",
    days: "For how long",
    day: ["1 day", "7 days", "15 days", "30 days", "3 months", "1 year"],
    send: "Send on WhatsApp",
    photo: "Send the photo",
    copy: "Copy the link",
    copied: "Copied",
    github: "Put it in the game",
    githubNote: "The filled form opens on GitHub. Tap Create there. This button only works from JK's account.",
    owner: "For JK: put it in the game",
    sendNote: "The filled form goes with a link to these photos. The price is settled after that. Send it to the person who sent you this page.",
    sendNoteTo: "The filled form goes straight to JK with a link to these photos. The price is settled after that.",
    needName: "Type the name of the shop first",
    needPlace: "Choose at least one place",
    add: "Choose {p}",
    remove: "Remove {p}",
    msg: "An ad in JK Volleyball",
    msgName: "Name",
    msgWhere: "Places",
    msgDays: "For",
    msgLink: "See it in the photos",
    tag: "SPONSOR",
    fine: "An ad never stops a match. When two shops share a place they take turns.",
    loading: "The photo is coming…",
    fail: "The photo did not load. Check the internet and open the page again.",
    signs: ["Shop", "Mobile", "Network", "Food", "Tea, coffee", "Clothes", "Classes", "Medical", "Salon", "Garage", "Jewellery", "Gym", "Property", "Events", "Repair", "Star"],
    styles: ["Band", "Rays", "Card", "Big name"],
    p: {
      wall: ["Big boards on buildings", "6 boards, the whole match"],
      ring: ["All round the court", "15 boards, the whole match"],
      floor: ["On the ground", "4 places, the whole match"],
      led: ["Big screens", "3 screens, between rallies"],
      hand: ["Banners in the crowd", "4 banners, the whole match"],
      flag: ["Flags in the crowd", "many flags, the whole match"],
      ump: ["By the umpire", "1 board, the whole match"],
      gate: ["At the gate", "2 boards, on the way in"],
      start: ["When a match starts", "a full card, every match"],
      break: ["In a time-out", "a card and 3 screens"],
      replay: ["During replays", "a strip on top, every replay"],
      result: ["When a match ends", "on the result page"],
    },
  },
};
const $ = (i) => document.getElementById(i),
  el = (t, c, x) => {
    const e = document.createElement(t);
    if (c) e.className = c;
    if (x != null) e.textContent = x;
    return e;
  },
  fill = (s, o) => s.replace(/\{(\w)\}/g, (_, k) => o[k]),
  clip = (s, n) => String(s || "").replace(/[\n\r|<>]/g, " ").slice(0, n),
  store = (k, v) => {
    try {
      return v === undefined ? localStorage.getItem(k) : localStorage.setItem(k, v);
    } catch {
      return null;
    }
  };
// ---------- what the visitor has chosen
const S = { name: "", line: "", ph: "", off: "", ic: "shop", st: "band", c: 1, d: 3, at: {} };
let lang = T[store("jk-lang")] ? store("jk-lang") : "gu",
  show = "wall",
  owner = store("jk-malik") === "1",
  whats = "";
const q = new URLSearchParams(location.hash.slice(1)),
  SHORT = ["n", "l", "p", "o", "i", "s", "c", "d", "j", "g"]; // everything in one short word, so that the link stays small in a message
if (q.has("z"))
  try {
    const b = atob(q.get("z").replace(/-/g, "+").replace(/_/g, "/")),
      v = new TextDecoder().decode(Uint8Array.from(b, (c) => c.charCodeAt(0))).split("|");
    SHORT.forEach((k, i) => v[i] && q.set(k, v[i]));
  } catch {
    /* a cut link: the page opens empty */
  }
const asked = q.has("n") || q.has("j");
if (q.has("malik")) {
  owner = true;
  store("jk-malik", "1");
}
if (T[q.get("g")] && !store("jk-lang")) lang = q.get("g");
S.name = clip(q.get("n"), 28);
S.line = clip(q.get("l"), 44);
S.ph = clip(q.get("p"), 14);
S.off = clip(q.get("o"), 14);
if (SIGNS.includes(q.get("i"))) S.ic = q.get("i");
if (STYLES.includes(q.get("s"))) S.st = q.get("s");
if (PAIRS[+q.get("c")] && q.has("c")) S.c = +q.get("c");
if (DAYS.includes(+q.get("d"))) S.d = DAYS.indexOf(+q.get("d"));
for (const x of (q.get("j") || "").split(".")) {
  const [k, n] = x.split(":");
  if (KEYS.includes(k)) S.at[k] = Math.max(1, Math.min(COUNT[k] || 1, +n || COUNT[k] || 1));
}
const chosen = () => KEYS.filter((k) => S.at[k]),
  t = () => T[lang],
  ad = () => {
    const [c1, c2] = PAIRS[S.c].split(" ");
    return { name: S.name.trim() || t().sample, line: S.name.trim() || S.line.trim() ? S.line.trim() : t().sampleLine, off: S.off.trim(), ph: S.ph.trim(), ic: S.ic, st: S.st, c1, c2 };
  };
// ---------- the board, drawn once for each shape and a few sizes
const SIZE = [1024, 512, 256, 128];
let tex = {};
const face = (kind, w) => {
  const k = kind + "," + w;
  if (!tex[k]) {
    const c = el("canvas");
    c.width = w;
    c.height = Math.round(w / RATIO[kind]);
    draw(c, ad(), kind, t().tag);
    tex[k] = c.getContext("2d", { willReadFrequently: true }).getImageData(0, 0, c.width, c.height);
  }
  return tex[k];
};
const plain = new ImageData(1, 1); // a board that is not taken: dark and empty
plain.data.set([46, 56, 66, 255]);
// ---------- one photo: the board is laid on it where the game has it, under the light and behind the people of the photo
const ready = {};
let data;
const pic = (s) =>
  new Promise((ok, no) => {
    const i = new Image();
    i.onload = () => ok(i);
    i.onerror = no;
    i.src = s;
  });
function load(k) {
  return (ready[k] ||= Promise.all([pic(k + ".webp"), pic(k + "-m.png"), (data ||= fetch("places.json").then((r) => r.json()))]).then(([photo, m, d]) => {
    const c = el("canvas");
    c.width = W;
    c.height = H;
    const g = c.getContext("2d", { willReadFrequently: true });
    g.drawImage(m, 0, 0, W, H);
    return { photo, mask: g.getImageData(0, 0, W, H).data, boards: d[k] };
  }));
}
// the game's light and film curve: a colour on paper -> the same colour under that sun (B.L: the light on white and on black paper)
const curve = (x) => (x * (0.88 * x + 0.06) + 0.002) / (x * (0.88 * x + 0.6) + 0.06) - 0.01 / 0.3,
  TOP = curve(4),
  toLin = (v) => (v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4),
  film = (x) => {
    const v = Math.max(0, Math.min(1, curve(x) / TOP));
    return 0.5 + ((v <= 0.0031308 ? 12.92 * v : 1.055 * v ** (1 / 2.4) - 0.055) - 0.5) * 1.06;
  },
  light = (L) => {
    const C = [0, 1, 2].map((c) => Float32Array.from({ length: 257 }, (_, i) => film(L[c + 3] + toLin(Math.min(255, i) / 255) * (L[c] - L[c + 3])))),
      w = C.map((t) => t[255]),
      m = (w[0] + w[1] + w[2]) / 3;
    return [...C, ...w.map((v) => 255 / Math.max(0.02, Math.min(1, m + (v - m) * 1.08)))];
  };
function lay(g, P, on) {
  g.globalCompositeOperation = "source-over";
  g.drawImage(P.photo, 0, 0, W, H);
  P.boards.forEach((B, no) => {
    const [x0, y0, x1, y1] = B.b,
      w = x1 - x0,
      h = y1 - y0,
      o = new ImageData(w, h),
      D = o.data,
      A = no < on ? face(B.k, SIZE.findLast((s) => s >= w * 1.1) || 1024) : plain,
      tw = A.width,
      th = A.height,
      a = A.data,
      E = B.L && (B.E ||= light(B.L)),
      N = B.g,
      R = B.H;
    for (let y = 0; y < h; y++)
      for (let x = 0; x < w; x++) {
        const i = (y * w + x) * 4,
          m = P.mask[((y + y0) * W + x + x0) * 4] / 255;
        D[i + 3] = 255;
        if (m < 0.01) {
          D[i] = D[i + 1] = D[i + 2] = 255;
          continue;
        }
        let r = 0,
          gr = 0,
          b = 0;
        for (let s = 0; s < 4; s++) {
          // four points of every pixel, so that small letters stay calm
          const px = x + x0 + (s & 1 ? 0.75 : 0.25),
            py = y + y0 + (s & 2 ? 0.75 : 0.25);
          let u, v;
          if (N) {
            const fx = (px - x0 - 0.5) / 12,
              fy = (py - y0 - 0.5) / 12,
              ix = Math.max(0, Math.min(N[0] - 2, fx | 0)),
              iy = Math.max(0, Math.min(N[1] - 2, fy | 0)),
              ax = fx - ix,
              ay = fy - iy,
              j = 2 + (iy * N[0] + ix) * 2,
              l = N[0] * 2;
            u = ((N[j] * (1 - ax) + N[j + 2] * ax) * (1 - ay) + (N[j + l] * (1 - ax) + N[j + l + 2] * ax) * ay) / 4096;
            v = ((N[j + 1] * (1 - ax) + N[j + 3] * ax) * (1 - ay) + (N[j + l + 1] * (1 - ax) + N[j + l + 3] * ax) * ay) / 4096;
          } else {
            const X = px / W,
              Y = py / H,
              z = R[6] * X + R[7] * Y + 1;
            u = (R[0] * X + R[1] * Y + R[2]) / z;
            v = (R[3] * X + R[4] * Y + R[5]) / z;
          }
          const sx = Math.max(0, Math.min(tw - 1.001, u * tw - 0.5)),
            sy = Math.max(0, Math.min(th - 1.001, v * th - 0.5)),
            ux = sx | 0,
            uy = sy | 0,
            bx = sx - ux,
            by = sy - uy,
            j = (uy * tw + ux) * 4,
            rt = ux + 1 < tw ? 4 : 0,
            dn = uy + 1 < th ? tw * 4 : 0,
            k0 = (1 - bx) * (1 - by),
            k1 = bx * (1 - by),
            k2 = (1 - bx) * by,
            k3 = bx * by;
          r += a[j] * k0 + a[j + rt] * k1 + a[j + dn] * k2 + a[j + dn + rt] * k3;
          gr += a[j + 1] * k0 + a[j + rt + 1] * k1 + a[j + dn + 1] * k2 + a[j + dn + rt + 1] * k3;
          b += a[j + 2] * k0 + a[j + rt + 2] * k1 + a[j + dn + 2] * k2 + a[j + dn + rt + 2] * k3;
        }
        const e = 255 * (1 - m);
        if (E) {
          const cr = E[0][(r / 4 + 0.5) | 0],
            cg = E[1][(gr / 4 + 0.5) | 0],
            cb = E[2][(b / 4 + 0.5) | 0],
            k = (cr + cg + cb) / 3;
          D[i] = e + m * Math.max(0, k + (cr - k) * 1.08) * E[3];
          D[i + 1] = e + m * Math.max(0, k + (cg - k) * 1.08) * E[4];
          D[i + 2] = e + m * Math.max(0, k + (cb - k) * 1.08) * E[5];
        } else {
          D[i] = e + (m * r) / 4;
          D[i + 1] = e + (m * gr) / 4;
          D[i + 2] = e + (m * b) / 4;
        }
      }
    const c = el("canvas");
    c.width = w;
    c.height = h;
    c.getContext("2d").putImageData(o, 0, 0);
    g.globalCompositeOperation = "multiply";
    g.drawImage(c, x0, y0);
  });
  g.globalCompositeOperation = "source-over";
}
const part = (k, n) => {
  // of the boards that the photo shows, as many as are paid for
  const a = COUNT[k] || 1;
  return n >= a ? 99 : n;
};
async function paint(cv, k) {
  const no = (cv._no = (cv._no || 0) + 1);
  let P;
  try {
    P = await load(k);
  } catch {
    delete ready[k];
    cv.parentNode?.classList.add("bad");
    return;
  }
  if (cv._no !== no) return;
  lay(cv.getContext("2d"), P, part(k, S.at[k] || COUNT[k] || 1));
  cv.parentNode?.classList.add("ok");
}
// ---------- the page
const seen = new Set(),
  cards = {};
const look = new IntersectionObserver(
  (L) => {
    for (const e of L) {
      const k = e.target.dataset.k;
      e.isIntersecting ? seen.add(k) : seen.delete(k);
      if (e.isIntersecting && cards[k].old) paintCard(k);
    }
  },
  { rootMargin: "300px" },
);
const paintCard = (k) => {
  cards[k].old = false;
  paint(cards[k].cv, k);
};
const TICK = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="m5 12.5 4.5 4.5L19 7.5" fill="none" stroke="currentColor" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  PLUS = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 5v14M5 12h14" fill="none" stroke="currentColor" stroke-width="3.2" stroke-linecap="round"/></svg>';
const form = $("form"),
  big = $("big");
for (const k of KEYS) {
  const li = el("li", "pl"),
    a = el("button", "ph"),
    cv = el("canvas"),
    b = el("button", "tk"),
    d = el("div", "tx"),
    h = el("h2"),
    p = el("p");
  cv.width = W;
  cv.height = H;
  a.type = b.type = "button";
  a.append(cv);
  a.dataset.k = k;
  a.onclick = () => {
    if (!S.at[k]) S.at[k] = COUNT[k] || 1;
    openForm(k);
  };
  b.onclick = () => toggle(k);
  d.append(h, p);
  li.append(a, d, b);
  $("grid").append(li);
  cards[k] = { li, a, cv, b, h, p, old: true };
  look.observe(a);
}
const toggle = (k) => {
  S.at[k] ? delete S.at[k] : (S.at[k] = COUNT[k] || 1);
  save();
  words();
  cards[k].old = true;
  seen.has(k) && paintCard(k);
};
// chips, colours, signs
const chip = (box, n, tap, cls = "chip") => {
  const L = [];
  for (let i = 0; i < n; i++) {
    const b = el("button", cls);
    b.type = "button";
    b.onclick = () => tap(i);
    box.append(b);
    L.push(b);
  }
  return L;
};
const same = (A) => A.length === chosen().length && A.every((k) => S.at[k] === (COUNT[k] || 1)),
  take = (i) => {
    const off = same(PACKS[i]);
    for (const k of KEYS) cards[k].old = true;
    S.at = {};
    if (!off) for (const k of PACKS[i]) S.at[k] = COUNT[k] || 1;
    if (form.open && !S.at[show] && !off) show = PACKS[i][0];
    save();
    words();
    repaint();
  },
  packA = chip($("packs"), 4, take),
  packB = chip($("packs2"), 4, take),
  spots = chip($("spots"), 12, (i) => {
    const k = KEYS[i];
    if (show === k && S.at[k]) delete S.at[k];
    else if (!S.at[k]) S.at[k] = COUNT[k] || 1;
    show = k;
    cards[k].old = true;
    save();
    words();
    repaint();
  }),
  cols = [$("cols"), $("cols2")].map((b) => chip(b, PAIRS.length, (i) => set("c", i), "dot")),
  sgn = chip($("signs"), SIGNS.length, (i) => set("ic", SIGNS[i]), "sg"),
  sty = chip($("styles"), STYLES.length, (i) => set("st", STYLES[i]), "sy"),
  day = chip($("days"), DAYS.length, (i) => ((S.d = i), save(), words()));
for (const L of cols)
  L.forEach((b, i) => {
    const [a, c] = PAIRS[i].split(" ");
    b.style.background = `linear-gradient(115deg,#${a} 58%,#${c} 58%)`;
  });
const small = (b, w, h, o, kind) => {
  let c = b.firstChild;
  if (!c || c.nodeName !== "CANVAS") {
    c = el("canvas");
    c.width = w;
    c.height = h;
    b.prepend(c);
  }
  draw(c, { ...ad(), ...o }, kind);
};
function signPics() {
  sgn.forEach((b, i) => {
    let c = b.firstChild;
    if (!c || c.nodeName !== "CANVAS") {
      c = el("canvas");
      c.width = c.height = 96;
      b.prepend(c);
    }
    // the sign alone: a flag without words, only its round badge
    const f = el("canvas");
    f.width = 480;
    f.height = 320;
    draw(f, { ...ad(), name: " ", line: "", off: "", ph: "", st: "rays", ic: SIGNS[i] }, 2);
    c.getContext("2d").clearRect(0, 0, 96, 96);
    c.getContext("2d").drawImage(f, 240 - 66, 320 * 0.29 - 66, 132, 132, 0, 0, 96, 96);
  });
  sty.forEach((b, i) => small(b, 240, 120, { st: STYLES[i] }, 0));
}
function set(k, v) {
  S[k] = v;
  save();
  words();
  fresh();
}
// the board has changed: letters first, then every photo that is in sight
let wait = 0;
function fresh() {
  clearTimeout(wait);
  wait = setTimeout(async () => {
    const a = ad();
    try {
      await document.fonts.load('800 40px "Baloo Bhai 2"', a.name + a.line + a.off + a.ph + t().tag);
      await document.fonts.load('700 40px "Baloo Bhai 2"', a.line);
    } catch {
      /* the phone's own letters then */
    }
    tex = {};
    for (const k of KEYS) cards[k].old = true;
    repaint();
    if (form.open) signPics();
  }, 60);
}
let turn = 0;
async function queue() {
  const no = ++turn;
  for (const k of KEYS) {
    if (!seen.has(k) || !cards[k].old) continue;
    paintCard(k);
    await new Promise((r) => setTimeout(r, 30));
    if (no !== turn || form.open) return;
  }
}
function repaint() {
  if (form.open) {
    paint(big, show);
    small($("flat"), 720, 360, {}, 0);
  } else queue();
}
// ---------- words in the chosen language, and what is pressed
function words() {
  const x = t(),
    C = chosen();
  document.documentElement.lang = lang;
  document.title = x.title + " | JK Store";
  for (const e of document.querySelectorAll("[data-w]")) e.textContent = x[e.dataset.w];
  for (const e of document.querySelectorAll("[data-e]")) e.placeholder = x[e.dataset.e];
  for (const k of KEYS) {
    const c = cards[k],
      on = !!S.at[k];
    c.h.textContent = x.p[k][0];
    c.p.textContent = x.p[k][1];
    c.a.setAttribute("aria-label", x.p[k][0]);
    c.b.innerHTML = on ? TICK : PLUS;
    c.b.setAttribute("aria-pressed", on);
    c.b.setAttribute("aria-label", fill(on ? x.remove : x.add, { p: x.p[k][0] }));
    c.li.classList.toggle("on", on);
  }
  for (const L of [packA, packB])
    L.forEach((b, i) => {
      b.textContent = `${x.pack[i]} · ${PACKS[i].length}`;
      b.setAttribute("aria-pressed", same(PACKS[i]));
    });
  spots.forEach((b, i) => {
    const k = KEYS[i];
    b.innerHTML = S.at[k] ? TICK : "";
    b.append(x.p[k][0]);
    b.setAttribute("aria-pressed", !!S.at[k]);
    b.classList.toggle("now", k === show);
  });
  for (const L of cols) L.forEach((b, i) => (b.setAttribute("aria-pressed", S.c === i), b.setAttribute("aria-label", `${x.colour} ${i + 1}`)));
  sgn.forEach((b, i) => {
    (b.querySelector("span") || b.appendChild(el("span"))).textContent = x.signs[i];
    b.setAttribute("aria-pressed", S.ic === SIGNS[i]);
  });
  sty.forEach((b, i) => {
    (b.querySelector("span") || b.appendChild(el("span"))).textContent = x.styles[i];
    b.setAttribute("aria-pressed", S.st === STYLES[i]);
  });
  day.forEach((b, i) => ((b.textContent = x.day[i]), b.setAttribute("aria-pressed", S.d === i)));
  $("bar").hidden = !C.length;
  $("n").textContent = fill(x.places, { n: C.length });
  $("cap").textContent = x.p[show][0];
  $("cap2").textContent = x.p[show][1];
  const a = COUNT[show];
  $("step").hidden = !a || !S.at[show];
  if (a) $("sn").textContent = fill(x.boards, { a, n: S.at[show] || a });
  $("down").disabled = S.at[show] <= 1;
  $("up").disabled = S.at[show] >= a;
  $("down").setAttribute("aria-label", x.less);
  $("up").setAttribute("aria-label", x.more);
  $("sendNote").textContent = whats ? x.sendNoteTo : x.sendNote;
  $("gh").textContent = owner ? x.github : x.owner;
  $("gh").className = owner ? "btn" : "btn plain";
  $("wa").className = owner ? "btn plain" : "btn";
  $("acts").classList.toggle("malik", owner);
  $("gh").href = github();
}
// ---------- where it goes
const link = () => {
    const v = [S.name, S.line, S.ph, S.off].map((x) => clip(x, 44).trim());
    v.push(S.ic, S.st, S.c, DAYS[S.d], chosen().map((k) => (S.at[k] >= (COUNT[k] || 1) ? k : `${k}:${S.at[k]}`)).join("."), lang);
    const z = btoa(String.fromCharCode(...new TextEncoder().encode(v.join("|")))).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
    return `${location.origin}${location.pathname}#z=${z}`;
  },
  github = () => {
    const a = ad(),
      n = S.name.trim(),
      c = (s) => s.replace(/\|/g, " ");
    return `${FORM}?${new URLSearchParams({
      template: "sponsor-photo.yml",
      title: `Sponsor muko: ${n}`,
      naam: n,
      kya: chosen().length === 12 && same(KEYS) ? "badhi" : chosen().map((k) => (S.at[k] >= (COUNT[k] || 1) ? k : `${k}:${S.at[k]}`)).join(" "),
      ketla: ASK[S.d],
      line: S.line.trim(),
      offer: S.off.trim(),
      phone: S.ph.trim(),
      code: ["JKAD", c(n), c(S.line.trim()), c(S.off.trim()), c(S.ph.trim()), a.ic, a.st, a.c1, a.c2, ""].join("|"),
    })
      .toString()
      .replace(/\+/g, "%20")}`;
  },
  message = () => {
    const x = t();
    return [x.msg, `${x.msgName}: ${S.name.trim()}`, S.line.trim(), S.ph.trim(), `${x.msgWhere}: ${chosen().map((k) => x.p[k][0] + (S.at[k] < (COUNT[k] || 1) ? ` (${fill(x.boards, { a: COUNT[k], n: S.at[k] })})` : "")).join(", ")}`, `${x.msgDays}: ${x.day[S.d]}`, `${x.msgLink}: ${link()}`].filter(Boolean).join("\n");
  };
const save = () => history.replaceState(history.state || { p: 1 }, "", chosen().length || S.name.trim() ? link() : location.pathname);
const say = (s) => {
  $("err").textContent = s;
  $("err").hidden = !s;
};
const good = () => {
  if (!S.name.trim()) {
    say(t().needName);
    $("fname").focus();
    return false;
  }
  if (!chosen().length) {
    say(t().needPlace);
    $("spots").scrollIntoView({ block: "center" });
    return false;
  }
  say("");
  return true;
};
$("wa").onclick = () => good() && open(`https://wa.me/${whats}?text=${encodeURIComponent(message())}`, "_blank", "noopener");
$("gh").onclick = (e) => {
  good() ? ($("gh").href = github()) : e.preventDefault();
};
$("cp").onclick = async () => {
  if (!good()) return;
  try {
    await navigator.clipboard.writeText(link());
  } catch {
    const a = el("textarea");
    a.value = link();
    form.append(a);
    a.select();
    document.execCommand("copy");
    a.remove();
  }
  $("cp").textContent = t().copied;
  setTimeout(() => ($("cp").textContent = t().copy), 1800);
};
$("im").onclick = () =>
  good() &&
  big.toBlob(
    async (b) => {
      const f = new File([b], "jk-volleyball-sponsor.jpg", { type: "image/jpeg" });
      try {
        if (navigator.canShare?.({ files: [f] })) return await navigator.share({ files: [f], text: `${S.name.trim()}: ${t().p[show][0]}` });
      } catch (e) {
        if (e.name === "AbortError") return;
      }
      const a = el("a");
      a.href = URL.createObjectURL(b);
      a.download = f.name;
      a.click();
      setTimeout(() => URL.revokeObjectURL(a.href), 9000);
    },
    "image/jpeg",
    0.9,
  );
// ---------- opening, closing, typing
function openForm(k) {
  show = k;
  for (const x of KEYS) cards[x].old = true;
  save();
  if (!form.open) {
    form.showModal();
    form.focus();
    history.pushState({ form: 1 }, "", location.href);
  }
  form.scrollTop = 0;
  say("");
  words();
  repaint();
  signPics();
}
const closed = () => {
  words();
  repaint();
};
$("x").onclick = () => history.back();
form.addEventListener("cancel", (e) => {
  e.preventDefault();
  history.back();
});
addEventListener("popstate", () => {
  if (!history.state) return location.reload(); // somebody has opened another link in this window
  if (form.open) {
    form.close();
    closed();
    save();
  }
});
$("go").onclick = () => openForm(chosen()[0]);
const step = (d) => {
  S.at[show] = Math.max(1, Math.min(COUNT[show], (S.at[show] || COUNT[show]) + d));
  save();
  words();
  repaint();
};
$("down").onclick = () => step(-1);
$("up").onclick = () => step(1);
for (const [id, k, n] of [
  ["tname", "name", 28],
  ["fname", "name", 28],
  ["fline", "line", 44],
  ["fph", "ph", 14],
  ["foff", "off", 14],
]) {
  const i = $(id);
  i.maxLength = n;
  i.value = S[k];
  i.oninput = () => {
    S[k] = clip(i.value, n);
    if (k === "name") for (const o of ["tname", "fname"]) if (o !== id) $(o).value = S.name;
    say("");
    save();
    words();
    fresh();
  };
}
$("lang").value = lang;
$("lang").onchange = (e) => {
  lang = e.target.value;
  store("jk-lang", lang);
  save();
  words();
  fresh();
};
$("mode").onclick = () => {
  const d = document.documentElement.dataset.mode === "dark";
  document.documentElement.dataset.mode = d ? "light" : "dark";
  store("jk-mode", d ? "light" : "dark");
};
for (const e of ["contextmenu", "dragstart"]) addEventListener(e, (x) => x.target.closest?.("input") || x.preventDefault(), true);
history.replaceState({ p: 1 }, "");
words();
fresh();
fetch("../data/site.json")
  .then((r) => r.json())
  .then((d) => {
    whats = String(d.contact?.whatsapp || "").replace(/\D/g, "");
    words();
  })
  .catch(() => {});
if (asked && chosen().length) openForm(chosen()[0]);
