package com.jk.store;

/**
 * Terms aur Privacy ka poora text, app ke andar hi: bina internet bhi khulta hai.
 * Sirf wahi likho jo app sach me karti hai. TERMS badlo to VERSION 1 badhao, tab sabse ek baar phir Continue poocha jayega.
 */
final class Legal {
    static final int VERSION = 4;
    static final String UPDATED = "2027-01-02", DEVELOPER = "JK", EMAIL = "inoxticjaytailor@gmail.com";
    static final String[][] TERMS = {
        {"Sevaa kya hai", "JK Store se tum JK ki apps dekh, download, install aur update kar sakte ho. Istemal muft hai aur account ki zaroorat nahi."},
        {"Install aur update", "Har install aur har update par Android tumse poochta hai. JK Store bina pooche kuch install ya update nahi karta. Settings me Auto download on karo to naya version Wi-Fi par pehle se download hota hai; install phir bhi tumhare haan par hi hota hai."},
        {"Internet ka kharch", "List, photo, trailer aur apps internet se aate hain. Mobile data par iska kharch tumhare network plan se katta hai."},
        {"JK apps ki jaanch", "Kuch JK apps tabhi khulti hain jab wo JK Store se lagi hon, aur naya version aane par update maangti hain. JK Store khud par ye rok nahi hai."},
        {"Rating aur review", "Review ki suvidha on ho to sach likho. Gaali, spam ya kisi ki niji jaankari mat likho; aisa review hataya ja sakta hai."},
        {"Sahi istemal", "Store ya iski apps ko gair-kanooni kaam ke liye use mat karo, aur bina permission badal kar aage mat baanto."},
        {"Zimmedari", "Apps jaisi hain waisi di jaati hain. Koi app kabhi band ho sakti hai ya badal sakti hai. Kanoon se mile tumhare adhikar bane rehte hain."},
        {"Badlav", "Ye terms badle to JK Store khulte waqt tumse ek baar phir Continue poochega."},
    };
    static final String[][] PRIVACY = {
        {"Seedhi baat", "JK Store login, phone number ya email nahi maangta. Isme na vigyapan hain, na koi tracking ya bahari library."},
        {"Phone me kya rehta hai", "Profile ka naam aur photo, settings, search, lists, points, download ka hisaab aur App log. Ye sab sirf phone me rehta hai aur tabhi bahar jaata hai jab tum khud share karo."},
        {"Internet par kahan judta hai", "App ki list, photo, trailer aur APK files GitHub se aati hain. Naye version ke liye list background me bhi dekhi jaati hai; kitni baar, ye Settings me chuno. GitHub ko tumhara IP address aur phone ki aam jaankari dikh sakti hai, jaise har website ko dikhti hai."},
        {"Install aur update", "Kaunsi app installed hai, ye sirf phone me dekha jaata hai, taaki Install, Update ya Open sahi dikhe. Ye list kahin bheji nahi jaati. Har file lagne se pehle phone me hi jaanchi jaati hai."},
        {"Download ki ginti", "App ke page par dikhne wali ginti GitHub ka kul jod hai. Kisne download kiya, ye JK Store ko pata nahi chalta."},
        {"Rating aur review", "Ye suvidha abhi band hai, isliye koi review kahin nahi jaata. On hone par tumhare star, text aur likha hua naam Google Firebase par ek anjaan ID ke saath rahega aur sabko dikhega. Tum use app ke page se badal ya hata sakoge."},
        {"Notification", "Naye version, download aur JK ki khabar ki notification phone khud banata hai. Iske liye koi push service nahi hai. Settings me har tarah ki khabar alag se band hoti hai."},
        {"Permissions", "Internet aur network: list aur download. Apps install, update aur hatana: sirf tumhare button dabane aur Android ke poochne par. Installed apps dekhna: sahi button dikhane ke liye. Notification: khabar. Phone chalu hona aur background kaam: update ki jaanch aur chalta download. App usage: sirf tum on karo to, Game Zone ke liye."},
        {"Doosri services", "Mic dabane par awaaz tumhare phone ki voice service (jaise Google) samajhti hai; JK Store use record nahi karta. Security scan me phone github.com aur badssl.com se judta hai, bas ye dekhne ke liye ki nakli certificate rukta hai. WhatsApp ya email se bheja message us app ke apne niyam se chalta hai."},
        {"Data kaise hataye", "1. Phone ki Settings kholo, Apps me JK Store chuno.\n2. Storage me Clear storage dabao, ya app uninstall karo. Phone me rakha sab kuch turant hat jaata hai.\n3. Kabhi review diya ho to pehle app ke page se use hatao. Na hate to niche wale email par likho."},
    };

    private Legal() {}
}
