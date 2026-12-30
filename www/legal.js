/* Terms and Privacy of JK Ludo, in English, Gujarati and Hindi. When the meaning of the terms changes, change the date
   here and raise TERMS in splash.js: every player is then asked to agree again. */
'use strict';
const Legal = (() => {
  const MAIL = 'inoxticjaytailor@gmail.com', DEV = 'Tailor Jaykumar Bhupendrabhai';
  const h = s => `<h2>${s}</h2>`, p = s => `<p>${s}</p>`, ul = (...l) => `<ul>${l.map(x => `<li>${x}</li>`).join('')}</ul>`;
  const mail = `<span class="sel">${MAIL}</span>`;
  const T = {
    en: {
      terms: `<p class="when">JK Ludo. Last updated: 30 December 2026</p>`
        + p(`These terms are between you and ${DEV}, the developer of JK Ludo. By tapping Continue you agree to them.`)
        + h('The game') + p('JK Ludo is a free Ludo game for your own fun. It has no ads, no purchases, no login and no real money. Points and wins have no money value. Please do not use the game for betting.')
        + h('Where it runs') + ul('The game opens only when it was installed through JK Store.', 'When JK Store has a newer version, you have to update before you can go on playing. A game that is already open can be finished first.')
        + h('Fair play') + ul('Every dice throw is random. Only when the custom rule "Six at the start" is on does a 6 come by a fixed roll. The computer players do not know the dice in advance.', 'Please do not change the app, spread a changed copy, or disturb other people\'s rooms.')
        + h('Rooms') + p('Anyone who has your 6 digit code can join your room, so share it only with people you know. Choose a name that does not offend anyone, and write and speak politely. Do not record or share what others say. You can mute or block a player, or turn chat off. Rooms use free public servers that we do not run, so a room can be slow or can stop.')
        + h('Your saved games') + p('Games are saved on your phone. You can make a backup from Saved. If the app is removed or its data is cleared, games without a backup are lost.')
        + h('No guarantee') + p('We try to keep the game working well, but it is given as it is. As far as the law allows, we are not responsible for loss caused by using it, such as a lost saved game.')
        + h('Changes') + p('If these terms change, the game shows them again and asks you to agree.')
        + h('Contact') + p(`${DEV}<br>${mail}`)
        + h('Credits') + ul('Game, drawings, sounds and music: made for JK Ludo. Made by JK Store.', 'Letters: Baloo Bhai 2 and Baloo 2 by Ek Type, SIL Open Font License 1.1.', 'Room connection: MQTT.js 5.18.1, MIT License.'),
      privacy: `<p class="when">JK Ludo. Last updated: 30 December 2026</p>`
        + p('In short: no account, no ads, no tracking. Your games stay on your phone. Only a room sends your name, moves and messages over the internet.')
        + h('What stays on your phone') + ul('The names you type, the pictures you choose, your own ready messages, the players you blocked, your settings, and your unfinished games.', 'A random number that lets a room recognise you. It is not your phone\'s ID.', 'Whether you agreed to the terms.', 'The last known time difference and newest version number.')
        + p('If backup is on in your phone\'s Google settings, Android may keep a copy of this in your Google account. We cannot see it.')
        + h('What goes over the internet') + ul(
          '<b>When you play in a room:</b> your player name, the random number, the room code, your picture (three small numbers), the moves and rules of the game, pauses, and the emojis, chat and voice messages you send. They pass through two free public servers, EMQX (broker.emqx.io) and HiveMQ (broker.hivemq.com). The connection is encrypted, but these servers are open to the public, so others could see the moves, names, emojis and ready messages. What you type or speak is locked on your phone for the players of your room, and a private message for that one player. Please use a nickname, not your full name, and never write phone numbers, addresses or passwords in the chat. Chat and voice messages are not saved: they are gone when you leave the room.',
          '<b>When the game opens or comes back:</b> it asks a Google or GitHub server for the time, for the festival theme, and reads JK Store\'s public app list on GitHub to see if there is a new version or a small fix (patch). A patch is downloaded by itself and is used only when it carries our signature. Nothing about you or your games is sent.')
        + p('Like any website, these servers can see your internet (IP) address. Their own privacy rules apply to that. We do not run them and do not get this information.')
        + h('What we do not do') + ul('We do not collect, keep or sell your information, and we have no server that stores it.', 'There are no ads, analytics or tracking tools in the game.', 'The game does not ask for your location, contacts, camera, photos or files.')
        + h('Permissions') + ul('<b>Internet:</b> for rooms, the time and the update check.', '<b>Vibration:</b> for the dice and moves. You can turn it off in Settings.', '<b>Microphone:</b> only for voice messages in a room. Your phone asks first, and the game listens only while you hold the microphone button. No one can switch it on for you.')
        + h('Sharing') + p('When you share a room code or a backup, your phone asks which app to use. A backup holds the player names and games, so send it only to someone you trust.')
        + h('How to delete your data') + ul('One game: open Saved and tap the bin.', 'Everything on the phone: phone Settings, Apps, JK Ludo, Storage, Clear data. Or remove the app.', 'A copy in Google backup: delete it in the backup settings of your Google account.', 'We hold no copy, so there is nothing to delete with us.')
        + h('Children') + p('The game asks for no personal details. For rooms, a parent should help a child choose a nickname, share the code only with people they know, and turn off chat in Settings if they wish.')
        + h('Changes and contact') + p(`If this policy changes, the new text and date appear here. Questions: ${DEV}<br>${mail}`)
    },
    gu: {
      terms: `<p class="when">JK Ludo. છેલ્લો સુધારો: 30 ડિસેમ્બર 2026</p>`
        + p(`આ શરતો તમારી અને JK Ludo ના ડેવલપર ${DEV} વચ્ચે છે. "આગળ વધો" દબાવો એટલે તમે આ શરતો સાથે સંમત છો.`)
        + h('ગેમ') + p('JK Ludo મજા માટેની મફત લુડો ગેમ છે. એમાં જાહેરાત, ખરીદી, લોગિન કે સાચા પૈસા નથી. પોઇન્ટ અને જીતની પૈસામાં કોઈ કિંમત નથી. ગેમનો ઉપયોગ શરત કે જુગાર માટે ન કરો.')
        + h('ક્યાં ચાલે છે') + ul('ગેમ JK Store માંથી ઇન્સ્ટોલ કરી હોય તો જ ખુલે છે.', 'JK Store માં નવું વર્ઝન આવે ત્યારે આગળ રમવા માટે અપડેટ કરવું પડે છે. ચાલુ ગેમ પહેલા પૂરી કરી શકાય છે.')
        + h('સાચી રમત') + ul('પાસાનો દરેક આંકડો નસીબથી આવે છે. ફક્ત કસ્ટમ નિયમ "શરૂઆતમાં છગ્ગો" ચાલુ હોય ત્યારે નક્કી દાવ સુધીમાં 6 આવે છે. કમ્પ્યુટરને પાસો પહેલેથી ખબર હોતી નથી.', 'એપમાં ફેરફાર ન કરો, બદલેલી કોપી ન ફેલાવો અને બીજાના રૂમમાં ખલેલ ન પાડો.')
        + h('રૂમ') + p('તમારો 6 આંકડાનો કોડ જેની પાસે હોય તે રૂમમાં જોડાઈ શકે છે, એટલે ઓળખીતાને જ આપો. કોઈને ખોટું ન લાગે એવું નામ રાખો અને ચેટ અને વોઇસમાં સારી ભાષા વાપરો. બીજા જે બોલે એ રેકોર્ડ કે શેર ન કરો. કોઈ ખેલાડીને મ્યૂટ કે બ્લોક કરી શકાય અને ચેટ બંધ પણ કરી શકાય. રૂમ મફત જાહેર સર્વર પર ચાલે છે જે અમે ચલાવતા નથી, એટલે રૂમ ધીમો થઈ શકે કે બંધ પડી શકે.')
        + h('તમારી સેવ ગેમ') + p('ગેમ તમારા ફોનમાં સેવ થાય છે. સેવ ગેમના પેજ પરથી બેકઅપ લઈ શકાય છે. એપ કાઢી નાખો કે એનો ડેટા ભૂંસો તો બેકઅપ વગરની ગેમ જતી રહે છે.')
        + h('ગેરંટી નથી') + p('ગેમ સારી ચાલે એ માટે અમે પ્રયત્ન કરીએ છીએ, પણ ગેમ જેવી છે તેવી આપવામાં આવે છે. કાયદો છૂટ આપે ત્યાં સુધી, ગેમ વાપરવાથી થતા નુકસાન માટે, જેમ કે સેવ ગેમ જતી રહે, અમે જવાબદાર નથી.')
        + h('ફેરફાર') + p('આ શરતો બદલાય તો ગેમ ફરી બતાવશે અને તમારી સંમતિ માંગશે.')
        + h('સંપર્ક') + p(`${DEV}<br>${mail}`)
        + h('ક્રેડિટ') + ul('ગેમ, ચિત્રો, અવાજ અને સંગીત: JK Ludo માટે બનાવેલા. બનાવનાર: JK Store.', 'અક્ષરો: Baloo Bhai 2 અને Baloo 2, Ek Type, SIL Open Font License 1.1.', 'રૂમનું જોડાણ: MQTT.js 5.18.1, MIT License.'),
      privacy: `<p class="when">JK Ludo. છેલ્લો સુધારો: 30 ડિસેમ્બર 2026</p>`
        + p('ટૂંકમાં: એકાઉન્ટ નથી, જાહેરાત નથી, ટ્રેકિંગ નથી. તમારી ગેમ તમારા ફોનમાં રહે છે. ફક્ત રૂમમાં રમો ત્યારે તમારું નામ, ચાલ અને મેસેજ ઇન્ટરનેટ પર જાય છે.')
        + h('ફોનમાં શું રહે છે') + ul('તમે લખેલા નામ, પસંદ કરેલા ચિત્ર, તમારા પોતાના તૈયાર મેસેજ, બ્લોક કરેલા ખેલાડી, સેટિંગ્સ અને અધૂરી ગેમ.', 'રૂમ તમને ઓળખે એ માટે એક રેન્ડમ નંબર. એ તમારા ફોનનો ID નથી.', 'તમે શરતો સાથે સંમત થયા કે નહીં.', 'છેલ્લે જાણેલો સમયનો તફાવત અને નવા વર્ઝનનો નંબર.')
        + p('ફોનના Google સેટિંગ્સમાં બેકઅપ ચાલુ હોય તો Android આની કોપી તમારા Google એકાઉન્ટમાં રાખી શકે છે. અમે એ જોઈ શકતા નથી.')
        + h('ઇન્ટરનેટ પર શું જાય છે') + ul(
          '<b>રૂમમાં રમો ત્યારે:</b> તમારું ખેલાડીનું નામ, રેન્ડમ નંબર, રૂમ કોડ, તમારું ચિત્ર (ત્રણ નાના નંબર), ગેમની ચાલ અને નિયમો, વિરામ, અને તમે મોકલેલા ઇમોજી, ચેટ તથા વોઇસ મેસેજ. એ બે મફત જાહેર સર્વર, EMQX (broker.emqx.io) અને HiveMQ (broker.hivemq.com) પરથી પસાર થાય છે. જોડાણ એન્ક્રિપ્ટેડ છે, પણ આ સર્વર બધા માટે ખુલ્લા છે, એટલે બીજા લોકો ચાલ, નામ, ઇમોજી અને તૈયાર મેસેજ જોઈ શકે. તમે જે લખો કે બોલો એ તમારા ફોનમાં જ લોક થાય છે અને ફક્ત રૂમના ખેલાડી ખોલી શકે છે, ખાનગી મેસેજ ફક્ત એ એક ખેલાડી. એટલે આખું નામ નહીં, હુલામણું નામ વાપરો, અને ચેટમાં ફોન નંબર, સરનામું કે પાસવર્ડ ક્યારેય ન લખો. ચેટ અને વોઇસ મેસેજ સેવ થતા નથી: રૂમ છોડો એટલે જતા રહે છે.',
          '<b>ગેમ ખુલે કે પાછી આવે ત્યારે:</b> તહેવારની થીમ માટે Google કે GitHub ના સર્વર પાસેથી સમય પૂછે છે, અને નવું વર્ઝન કે નાનો સુધારો (પેચ) જોવા GitHub પરની JK Store ની જાહેર એપ યાદી વાંચે છે. પેચ જાતે ડાઉનલોડ થાય છે અને અમારી સહી હોય તો જ વપરાય છે. તમારા કે તમારી ગેમ વિશે કંઈ મોકલાતું નથી.')
        + p('કોઈ પણ વેબસાઇટની જેમ આ સર્વર તમારું ઇન્ટરનેટ (IP) સરનામું જોઈ શકે છે. એના પર એમના પોતાના પ્રાઇવસી નિયમો લાગુ પડે છે. અમે એ ચલાવતા નથી અને આ માહિતી અમને મળતી નથી.')
        + h('અમે શું નથી કરતા') + ul('અમે તમારી માહિતી ભેગી કરતા, રાખતા કે વેચતા નથી, અને એ રાખતું અમારું કોઈ સર્વર નથી.', 'ગેમમાં જાહેરાત, એનાલિટિક્સ કે ટ્રેકિંગનું કોઈ સાધન નથી.', 'ગેમ તમારું લોકેશન, કોન્ટેક્ટ, કેમેરા, ફોટા કે ફાઇલ માંગતી નથી.')
        + h('પરવાનગી') + ul('<b>ઇન્ટરનેટ:</b> રૂમ, સમય અને અપડેટ જોવા માટે.', '<b>વાઇબ્રેશન:</b> પાસા અને ચાલ માટે. સેટિંગ્સમાં બંધ કરી શકાય છે.', '<b>માઇક:</b> ફક્ત રૂમમાં વોઇસ મેસેજ માટે. ફોન પહેલા પૂછે છે, અને તમે માઇકનું બટન દબાવી રાખો ત્યારે જ ગેમ સાંભળે છે. બીજું કોઈ એ ચાલુ કરી શકતું નથી.')
        + h('શેર કરવું') + p('રૂમ કોડ કે બેકઅપ શેર કરો ત્યારે કઈ એપ વાપરવી એ ફોન પૂછે છે. બેકઅપમાં ખેલાડીના નામ અને ગેમ હોય છે, એટલે વિશ્વાસુ વ્યક્તિને જ મોકલો.')
        + h('ડેટા કેવી રીતે ભૂંસવો') + ul('એક ગેમ: સેવ ગેમનું પેજ ખોલો અને કચરાપેટી દબાવો.', 'ફોનમાંનું બધું: ફોનના Settings, Apps, JK Ludo, Storage, Clear data. અથવા એપ કાઢી નાખો.', 'Google બેકઅપની કોપી: તમારા Google એકાઉન્ટના બેકઅપ સેટિંગ્સમાંથી ભૂંસો.', 'અમારી પાસે કોઈ કોપી નથી, એટલે અમારે ભૂંસવાનું કંઈ નથી.')
        + h('બાળકો') + p('ગેમ કોઈ અંગત માહિતી માંગતી નથી. રૂમ માટે મા-બાપે બાળકને હુલામણું નામ રાખવામાં અને કોડ ઓળખીતાને જ આપવામાં મદદ કરવી, અને ઇચ્છો તો સેટિંગ્સમાં ચેટ બંધ કરી દેવી.')
        + h('ફેરફાર અને સંપર્ક') + p(`આ પોલિસી બદલાય તો નવું લખાણ અને તારીખ અહીં દેખાશે. પ્રશ્ન હોય તો: ${DEV}<br>${mail}`)
    },
    hi: {
      terms: `<p class="when">JK Ludo. आख़िरी बदलाव: 30 दिसंबर 2026</p>`
        + p(`ये शर्तें आपके और JK Ludo के डेवलपर ${DEV} के बीच हैं. "आगे बढ़ें" दबाने पर आप इन शर्तों से सहमत होते हैं.`)
        + h('गेम') + p('JK Ludo मज़े के लिए मुफ़्त लूडो गेम है. इसमें विज्ञापन, ख़रीदारी, लॉगिन या असली पैसा नहीं है. अंक और जीत की पैसों में कोई कीमत नहीं. गेम का इस्तेमाल शर्त या जुए के लिए न करें.')
        + h('कहां चलता है') + ul('गेम JK Store से इंस्टॉल किया हो तभी खुलता है.', 'JK Store में नया वर्ज़न आने पर आगे खेलने के लिए अपडेट करना पड़ता है. चल रहा गेम पहले पूरा किया जा सकता है.')
        + h('सही खेल') + ul('पासे का हर अंक किस्मत से आता है. सिर्फ़ कस्टम नियम "शुरू में छक्का" चालू हो तब तय दांव तक 6 आता है. कंप्यूटर को पासा पहले से पता नहीं होता.', 'ऐप में बदलाव न करें, बदली हुई कॉपी न फैलाएं और दूसरों के रूम में दखल न दें.')
        + h('रूम') + p('जिसके पास आपका 6 अंकों का कोड हो वह रूम में जुड़ सकता है, इसलिए कोड जान-पहचान वालों को ही दें. ऐसा नाम रखें जिससे किसी को बुरा न लगे, और चैट और वॉइस में अच्छी भाषा रखें. दूसरे जो बोलें उसे रिकॉर्ड या शेयर न करें. किसी खिलाड़ी को म्यूट या ब्लॉक कर सकते हैं और चैट बंद भी कर सकते हैं. रूम मुफ़्त सार्वजनिक सर्वर पर चलते हैं जो हम नहीं चलाते, इसलिए रूम धीमा या बंद हो सकता है.')
        + h('आपके सेव गेम') + p('गेम आपके फ़ोन में सेव होते हैं. सेव गेम के पेज से बैकअप ले सकते हैं. ऐप हटाने या उसका डेटा मिटाने पर बिना बैकअप वाले गेम चले जाते हैं.')
        + h('गारंटी नहीं') + p('गेम ठीक चले इसके लिए हम कोशिश करते हैं, पर गेम जैसा है वैसा दिया जाता है. क़ानून जहां तक इजाज़त दे, गेम इस्तेमाल करने से हुए नुकसान के लिए, जैसे सेव गेम चला जाना, हम ज़िम्मेदार नहीं हैं.')
        + h('बदलाव') + p('ये शर्तें बदलें तो गेम इन्हें फिर दिखाएगा और आपकी सहमति मांगेगा.')
        + h('संपर्क') + p(`${DEV}<br>${mail}`)
        + h('क्रेडिट') + ul('गेम, चित्र, आवाज़ और संगीत: JK Ludo के लिए बनाए गए. बनाने वाले: JK Store.', 'अक्षर: Baloo Bhai 2 और Baloo 2, Ek Type, SIL Open Font License 1.1.', 'रूम का कनेक्शन: MQTT.js 5.18.1, MIT License.'),
      privacy: `<p class="when">JK Ludo. आख़िरी बदलाव: 30 दिसंबर 2026</p>`
        + p('संक्षेप में: न अकाउंट, न विज्ञापन, न ट्रैकिंग. आपके गेम आपके फ़ोन में रहते हैं. सिर्फ़ रूम में खेलने पर आपका नाम, चाल और मैसेज इंटरनेट पर जाते हैं.')
        + h('फ़ोन में क्या रहता है') + ul('आपके लिखे नाम, चुनी हुई तस्वीरें, आपके अपने तैयार मैसेज, ब्लॉक किए खिलाड़ी, सेटिंग्स और अधूरे गेम.', 'एक रैंडम नंबर जिससे रूम आपको पहचानता है. यह आपके फ़ोन का ID नहीं है.', 'आप शर्तों से सहमत हुए या नहीं.', 'आख़िरी बार जाना गया समय का फ़र्क और नए वर्ज़न का नंबर.')
        + p('फ़ोन की Google सेटिंग्स में बैकअप चालू हो तो Android इसकी कॉपी आपके Google अकाउंट में रख सकता है. हम उसे नहीं देख सकते.')
        + h('इंटरनेट पर क्या जाता है') + ul(
          '<b>रूम में खेलने पर:</b> आपका खिलाड़ी नाम, रैंडम नंबर, रूम कोड, आपकी तस्वीर (तीन छोटे नंबर), गेम की चाल और नियम, विराम, और आपके भेजे इमोजी, चैट तथा वॉइस मैसेज. ये दो मुफ़्त सार्वजनिक सर्वर, EMQX (broker.emqx.io) और HiveMQ (broker.hivemq.com) से होकर जाते हैं. कनेक्शन एन्क्रिप्टेड है, पर ये सर्वर सबके लिए खुले हैं, इसलिए दूसरे लोग चाल, नाम, इमोजी और तैयार मैसेज देख सकते हैं. आप जो लिखते या बोलते हैं वह आपके फ़ोन में ही लॉक होता है और सिर्फ़ रूम के खिलाड़ी खोल सकते हैं, निजी मैसेज सिर्फ़ वह एक खिलाड़ी. इसलिए पूरा नाम नहीं, उपनाम लिखें, और चैट में फ़ोन नंबर, पता या पासवर्ड कभी न लिखें. चैट और वॉइस मैसेज सेव नहीं होते: रूम छोड़ते ही चले जाते हैं.',
          '<b>गेम खुलने या वापस आने पर:</b> त्योहार की थीम के लिए Google या GitHub के सर्वर से समय पूछता है, और नया वर्ज़न या छोटा सुधार (पैच) देखने के लिए GitHub पर JK Store की सार्वजनिक ऐप सूची पढ़ता है. पैच अपने आप डाउनलोड होता है और हमारे हस्ताक्षर हों तभी इस्तेमाल होता है. आपके या आपके गेम के बारे में कुछ नहीं भेजा जाता.')
        + p('किसी भी वेबसाइट की तरह ये सर्वर आपका इंटरनेट (IP) पता देख सकते हैं. उस पर उनके अपने प्राइवेसी नियम लागू होते हैं. हम इन्हें नहीं चलाते और यह जानकारी हमें नहीं मिलती.')
        + h('हम क्या नहीं करते') + ul('हम आपकी जानकारी इकट्ठा नहीं करते, न रखते हैं, न बेचते हैं, और उसे रखने वाला हमारा कोई सर्वर नहीं है.', 'गेम में विज्ञापन, एनालिटिक्स या ट्रैकिंग का कोई साधन नहीं है.', 'गेम आपकी लोकेशन, कॉन्टैक्ट, कैमरा, फ़ोटो या फ़ाइल नहीं मांगता.')
        + h('अनुमतियां') + ul('<b>इंटरनेट:</b> रूम, समय और अपडेट देखने के लिए.', '<b>वाइब्रेशन:</b> पासे और चाल के लिए. सेटिंग्स में बंद कर सकते हैं.', '<b>माइक:</b> सिर्फ़ रूम में वॉइस मैसेज के लिए. फ़ोन पहले पूछता है, और आप माइक का बटन दबाकर रखें तभी गेम सुनता है. कोई और इसे चालू नहीं कर सकता.')
        + h('शेयर करना') + p('रूम कोड या बैकअप शेयर करने पर कौन सी ऐप इस्तेमाल करनी है, यह फ़ोन पूछता है. बैकअप में खिलाड़ियों के नाम और गेम होते हैं, इसलिए भरोसेमंद व्यक्ति को ही भेजें.')
        + h('डेटा कैसे मिटाएं') + ul('एक गेम: सेव गेम का पेज खोलें और कूड़ेदान दबाएं.', 'फ़ोन का सब कुछ: फ़ोन की Settings, Apps, JK Ludo, Storage, Clear data. या ऐप हटा दें.', 'Google बैकअप की कॉपी: अपने Google अकाउंट की बैकअप सेटिंग्स से मिटाएं.', 'हमारे पास कोई कॉपी नहीं है, इसलिए हमारे पास मिटाने को कुछ नहीं.')
        + h('बच्चे') + p('गेम कोई निजी जानकारी नहीं मांगता. रूम के लिए माता-पिता बच्चे को उपनाम चुनने और कोड जान-पहचान वालों को ही देने में मदद करें, और चाहें तो सेटिंग्स में चैट बंद कर दें.')
        + h('बदलाव और संपर्क') + p(`यह पॉलिसी बदलने पर नया लेख और तारीख यहां दिखेगी. सवाल हों तो: ${DEV}<br>${mail}`)
    }
  };
  return (k, lang) => (T[lang] || T.en)[k];
})();
