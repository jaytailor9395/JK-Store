package com.jk.store;

import android.content.Context;
import android.content.pm.PackageManager;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** Android ki permission, aam bhasha me. */
final class Perms {
    // hissa, naam, matlab, 1 = dhyan dene layak
    private static final String[][] WORDS = {
        {"CAMERA", "Camera", "Photo ya video lene, ya QR scan karne ke liye", "1"},
        {"RECORD_AUDIO", "Mic", "Awaaz sunne ya record karne ke liye", "1"},
        {"ACCESS_BACKGROUND_LOCATION", "Location, app band hone par bhi", "Tum kahan ho, ye har waqt dekh sakti hai", "1"},
        {"LOCATION", "Location", "Tum kahan ho, ye jaanne ke liye", "1"},
        {"CONTACTS", "Contacts", "Phone me save naam aur number dekhne ke liye", "1"},
        {"SMS", "SMS", "Message padhne ya bhejne ke liye", "1"},
        {"CALL_LOG", "Call history", "Kisko kab call kiya, ye dekhne ke liye", "1"},
        {"CALL_PHONE", "Call karna", "App ke andar se seedhe call lagane ke liye", "1"},
        {"READ_PHONE", "Phone ki jaankari", "Call chal raha hai ya nahi, ye jaanne ke liye", "1"},
        {"CALENDAR", "Calendar", "Calendar ke kaam dekhne ya jodne ke liye", "1"},
        {"MANAGE_EXTERNAL_STORAGE", "Saari files", "Phone ki har file dekh aur badal sakti hai", "1"},
        {"EXTERNAL_STORAGE", "Photo aur files", "Phone ki photo, video aur files ke liye", "1"},
        {"READ_MEDIA", "Photo, video aur gaane", "Phone ki media files kholne ke liye", "1"},
        {"BODY_SENSORS", "Sehat ke sensor", "Dhadkan jaisi jaankari ke liye", "1"},
        {"ACTIVITY_RECOGNITION", "Chalna aur daudna", "Kadam ginne ke liye", "1"},
        {"SYSTEM_ALERT_WINDOW", "Doosri apps ke upar", "Baaki apps ke upar apni khidki dikha sakti hai", "1"},
        {"REQUEST_INSTALL_PACKAGES", "App install karna", "Doosri app install karwa sakti hai, tumse pooch kar", "1"},
        {"PACKAGE_USAGE_STATS", "App ka istemal", "Kaunsi app kitni chali. Phone ki Settings me khud on karna padta hai", "1"},
        {"QUERY_ALL_PACKAGES", "Phone ki apps ki list", "Kaunsi apps lagi hain, ye dekhne ke liye", "1"},
        {"BLUETOOTH", "Bluetooth", "Paas ke device se judne ke liye", "0"},
        {"POST_NOTIFICATIONS", "Notification", "Khabar dikhane ke liye", "0"},
        {"BIOMETRIC", "Fingerprint", "Ungli se kholne ke liye. Fingerprint app ko nahi milta", "0"},
        {"FINGERPRINT", "Fingerprint", "Ungli se kholne ke liye. Fingerprint app ko nahi milta", "0"},
        {"INTERNET", "Internet", "Online kaam karne ke liye", "0"},
        {"NETWORK_STATE", "Internet hai ya nahi", "Wi-Fi ya mobile data pehchaanne ke liye", "0"},
        {"WIFI_STATE", "Internet hai ya nahi", "Wi-Fi ya mobile data pehchaanne ke liye", "0"},
        {"VIBRATE", "Vibration", "Phone hilane ke liye", "0"},
        {"BOOT_COMPLETED", "Phone on hote hi", "Restart ke baad apna kaam phir shuru karne ke liye", "0"},
        {"WAKE_LOCK", "Screen ya phone jagaye rakhna", "Kaam beech me na ruke isliye", "0"},
        {"FOREGROUND_SERVICE", "Peeche chalna", "Jaise gaana ya download chalta rahe", "0"},
        {"ALARM", "Alarm", "Sahi samay par yaad dilane ke liye", "0"},
        {"NFC", "NFC", "Phone sata kar kaam karne ke liye", "0"},
        {"BILLING", "In-app khareedari", "App ke andar paise wale feature ho sakte hain", "1"},
    };

    static final class Line { String name, why; boolean care; }

    /** Dhyan dene layak pehle. Jo pehchaan me nahi, unki ginti rest[0] me. */
    static List<Line> of(Context c, App a, int[] rest) {
        List<String> raw = new ArrayList<>(a.perms);
        if (raw.isEmpty()) try { // list me na ho to phone wali app se
            String[] p = c.getPackageManager().getPackageInfo(a.pkg, PackageManager.GET_PERMISSIONS).requestedPermissions;
            if (p != null) for (String s : p) raw.add(s);
        } catch (PackageManager.NameNotFoundException e) {
            return null;
        }
        Map<String, Line> care = new LinkedHashMap<>(), other = new LinkedHashMap<>();
        for (String s : raw) {
            String[] hit = null;
            for (String[] w : WORDS) if (s.contains(w[0])) { hit = w; break; }
            if (hit == null) { rest[0]++; continue; }
            Line l = new Line();
            l.name = hit[1];
            l.why = hit[2];
            l.care = hit[3].equals("1");
            (l.care ? care : other).put(l.name, l);
        }
        List<Line> out = new ArrayList<>(care.values());
        out.addAll(other.values());
        return out;
    }

    private Perms() {}
}
