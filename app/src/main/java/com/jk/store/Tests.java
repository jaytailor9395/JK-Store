package com.jk.store;

import android.app.job.JobInfo;
import android.app.job.JobScheduler;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import java.io.File;
import java.net.HttpURLConnection;
import java.net.URL;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import org.json.JSONArray;
import org.json.JSONObject;

/** App test ki list. Auto wale app khud jaanchti hai; baaki user dekh kar pass ya fail karta hai. */
final class Tests {
    static final int NEW = 0, PASS = 1, FAIL = 2, SKIP = 3;
    private static final String CERT = "9647f06d8f8315f9dc9d9fb7966b8bb9e9ef0eff347a490a0acf4e4b9e174511";

    interface Check { String run(Context c) throws Exception; }

    /** Jaanch laagu nahi: na pass, na fail. */
    static final class Skip extends Exception { Skip(String s) { super(s); } }
    static final class Bad extends Exception { Bad(String s) { super(s); } }

    static final class Test {
        final String id, group, name, how;
        final Check check; // null = user khud dekhe
        Test(String id, String group, String name, String how, Check check) { this.id = id; this.group = group; this.name = name; this.how = how; this.check = check; }
    }

    static final List<Test> ALL = new ArrayList<>();
    /** Abhi kaunsa test dekhne bheja hai; uski patti har screen par rehti hai. */
    static String active;

    private static void auto(String id, String group, String name, Check c) { ALL.add(new Test(id, group, name, "", c)); }
    private static void see(String id, String group, String name, String how) { ALL.add(new Test(id, group, name, how, null)); }

    private static void need(boolean ok, String bad) throws Bad { if (!ok) throw new Bad(bad); }

    static {
        String g = "Internet aur server";
        auto("net", g, "Internet aur store ki list", c -> { long t = System.currentTimeMillis(); List<App> l = Catalog.fetch(c); return l.size() + " apps, " + (System.currentTimeMillis() - t) + " ms"; });
        auto("time", g, "Server ka India samay", c -> { need(Clock.now() > 0, "Server se samay nahi mila"); return Clock.text(Clock.now()); });
        auto("saved", g, "List phone me save", c -> { File f = new File(c.getFilesDir(), "apps.json"); need(f.length() > 0, "File nahi bani"); return Shelf.size(f.length()); });
        auto("cast", g, "Broadcast file padhna", c -> Cast.all.size() + " message");
        auto("links", g, "Har app ki download link", c -> {
            need1(c);
            int n = 0;
            for (App a : Catalog.apps) {
                HttpURLConnection h = (HttpURLConnection) new URL(a.apk).openConnection();
                h.setRequestMethod("HEAD");
                h.setConnectTimeout(15000);
                h.setReadTimeout(20000);
                int code = h.getResponseCode(), size = h.getContentLength();
                h.disconnect();
                need(code == 200, a.name + ": HTTP " + code);
                need(BuildConfig.DEBUG || size < 0 || size == a.size, a.name + ": size alag hai");
                n++;
            }
            return n + " link theek";
        });
        auto("icons", g, "App ke icon", c -> {
            need1(c);
            for (App a : Catalog.apps) { need(!a.icon.isEmpty(), a.name + ": icon nahi"); Images.load(c, a.icon, 64); }
            return Catalog.apps.size() + " icon khule";
        });
        auto("banner", g, "Banner ki photo", c -> {
            if (Catalog.banners.isEmpty()) throw new Skip("Koi khaas banner nahi, nayi app khud banner banti hai");
            for (Banner.Item b : Catalog.banners) {
                need(!b.title.isEmpty() || !b.image.isEmpty(), "Ek banner khaali hai");
                if (!b.image.isEmpty()) try { Images.load(c, b.image, 64); } catch (java.io.IOException e) { throw new Bad("Photo nahi mili: " + b.image.substring(b.image.lastIndexOf('/') + 1)); }
                need(Catalog.apps.isEmpty() || Catalog.find(b.pkg) != null, "Banner ki app store me nahi: " + b.pkg);
            }
            return Catalog.banners.size() + " banner";
        });
        auto("download", g, "Asli download aur fingerprint", c -> {
            need1(c);
            App s = null;
            for (App a : Catalog.apps) if (a.size <= 30 * 1048576L && !(BuildConfig.DEBUG && a.size > 1048576) && (s == null || a.size < s.size)) s = a;
            if (s == null) throw new Skip("Sab apps 30 MB se badi hain");
            byte[] b = Catalog.get(s.apk);
            StringBuilder x = new StringBuilder();
            for (byte v : MessageDigest.getInstance("SHA-256").digest(b)) x.append(String.format("%02x", v));
            need(x.toString().equalsIgnoreCase(s.sha256), s.name + ": fingerprint alag hai");
            return s.name + ", " + s.sizeText() + ", asli file";
        });

        g = "Phone ki permission";
        auto("allow", g, "App install karne ki permission", c -> { need(Compat.canInstall(c), "Band hai. Pehli app install karte waqt Allow karo"); return "On hai"; });
        auto("notify", g, "Notification ki permission", c -> { need(c.getSystemService(android.app.NotificationManager.class).areNotificationsEnabled(), "Phone ki Settings me band hai"); need(UpdateJob.prefs(c).getBoolean("notify", true), "JK Store ki Settings me band hai"); return "On hai"; });
        auto("job", g, "Background jaanch", c -> { for (JobInfo j : ((JobScheduler) c.getSystemService(Context.JOB_SCHEDULER_SERVICE)).getAllPendingJobs()) return "Har " + j.getIntervalMillis() / 3600000 + " ghante"; throw new Bad("Laga hua nahi hai"); });
        auto("space", g, "Khali jagah", c -> { long n = c.getFilesDir().getUsableSpace(); need(n > 200 * 1048576L, "Sirf " + Shelf.size(n) + " bachi hai"); return Shelf.size(n); });
        auto("voiceapp", g, "Voice search ki service", c -> { if (c.getPackageManager().queryIntentActivities(new Intent(android.speech.RecognizerIntent.ACTION_RECOGNIZE_SPEECH), 0).isEmpty()) throw new Skip("Is phone me voice app nahi hai"); return "Mil gayi"; });
        auto("picker", g, "Backup ke liye file chunna", c -> { need(new Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("application/json").resolveActivity(c.getPackageManager()) != null, "File chunne wali app nahi hai"); return "Mil gaya"; });
        auto("widget", g, "Widget lag sakta hai", c -> { if (!Compat.canPin(c)) throw new Skip("Is launcher me seedha nahi, ungli dabakar lagao"); return "Haan"; });

        g = "App ke andar ke hisse";
        auto("cert", g, "JK Store ki asli signing key", c -> {
            if (BuildConfig.DEBUG) throw new Skip("Test build");
            PackageInfo p = c.getPackageManager().getPackageInfo(c.getPackageName(), PackageManager.GET_SIGNATURES);
            StringBuilder x = new StringBuilder();
            for (byte v : MessageDigest.getInstance("SHA-256").digest(p.signatures[0].toByteArray())) x.append(String.format("%02x", v));
            need(x.toString().equals(CERT), "Ye APK JK ki key se nahi bani");
            return "Asli hai";
        });
        auto("fest", g, "Tahevar ki tareekhein 2031 tak", c -> {
            for (int y = 2027; y <= 2031; y++) for (int id = 0; id < Fest.ID.length; id++) {
                boolean ok = false;
                for (Fest.Day d : Fest.all()) ok |= d.id == id && Clock.date(d.from, "yyyy").equals(String.valueOf(y));
                need(ok, Fest.NAME[id] + " " + y + " nahi hai");
            }
            return Fest.all().size() + " tareekhein";
        });
        auto("window", g, "5 din pehle aur 5 din baad", c -> {
            int d = Clock.day(2027, 1, 14);
            need(Fest.at(d - 5) != null && Fest.at(d + 5) != null && Fest.at(d + 6) == null && Fest.at(d - 5).id == Scenery.UTTARAYAN, "Ginti galat hai");
            return "9 se 19 January 2027 sahi";
        });
        auto("art", g, "Saari 14 design banna", c -> {
            Bitmap b = Bitmap.createBitmap(240, 420, Bitmap.Config.ARGB_8888);
            Scenery s = new Scenery(1);
            for (int id = 0; id < Scenery.ALL; id++) {
                b.eraseColor(0);
                Canvas k = new Canvas(b);
                s.scene(id, k, 240, 420, 3, 1, true);
                s.fly(id, k, 240, 420, 20, 12, 18, 1);
                s.garland(id, k, 240, 32, 2);
                int n = 0;
                for (int y = 0; y < 420; y += 6) for (int x = 0; x < 240; x += 6) if (b.getPixel(x, y) != 0) n++;
                need(n > 40, Fest.NAME[id] + " khaali hai");
            }
            b.recycle();
            return "14 design bani";
        });
        auto("lang", g, "Charon bhasha", c -> {
            try (java.io.InputStream in = c.getResources().openRawResource(R.raw.lang)) {
                JSONObject o = new JSONObject(new String(Catalog.read(in), "UTF-8"));
                for (Iterator<String> i = o.keys(); i.hasNext(); ) { String k = i.next(); JSONArray a = o.getJSONArray(k); for (int n = 0; n < 3; n++) need(!a.getString(n).trim().isEmpty(), k); }
                return o.length() + " line, 4 bhasha";
            }
        });
        auto("spell", g, "Galat spelling ki search", c -> { need(Shelf.distance("crikcet", "cricket") == 1 && Shelf.distance("sprt", "sport") == 1, "Hisaab galat"); return "crikcet → cricket"; });
        auto("qr", g, "QR banna", c -> { boolean[][] q = Qr.make("https://jk.store/?a=com.jk.sample.app"); need(q != null && q.length == 29 && q[0][0] && q[6][6] && !q[7][7], "QR galat"); return q.length + " x " + q.length; });
        auto("save", g, "App save karna aur hatana", c -> { boolean was = Shelf.saved(c, "test.jk"); need(Shelf.flip(c, "test.jk") != was && Shelf.saved(c, "test.jk") != was && Shelf.flip(c, "test.jk") == was, "Yaad nahi raha"); return "Theek"; });
        auto("backup", g, "Backup banna aur padhna", c -> { String s = Shelf.backup(c); return Shelf.restore(c, s).size() + " apps ki list"; });
        auto("log", g, "App log banna", c -> { java.util.concurrent.CountDownLatch w = new java.util.concurrent.CountDownLatch(1); File[] o = new File[1]; Diary.generate(c, (x, n) -> { o[0] = x; w.countDown(); }); w.await(15, java.util.concurrent.TimeUnit.SECONDS); File f = o[0]; need(f != null && f.length() > 100, "Khaali hai"); return Shelf.size(f.length()); });
        auto("icon", g, "Store ka icon aur shortcut", c -> { need(Compat.face(c) >= 0 && c.getPackageManager().getLaunchIntentForPackage(c.getPackageName()) != null, "Icon band hai"); return new String[] {"Laal", "Kaala", "Tiranga"}[Compat.face(c)]; });

        g = "Shuruaat";
        see("splash", g, "Splash animation", "Shubhkamna, tiranga aur bag se home tak lagataar chale");
        see("tour", g, "App ka tour", "Har kadam sahi jagah roshni dale");
        g = "Home";
        see("home", g, "Home ki screen", "Search patti, banner, New and updated, Aaj ki app aur Top 10 dikhe");
        see("pull", g, "Neeche khinch kar refresh", "JK bag uchhle aur list nayi ho");
        see("morph", g, "Search patti ka morph", "Scroll karte hi patti gol button bane, upar aate hi wapas");
        see("hold", g, "App dabaye rakhna", "Install, Share aur Save ka menu khule");
        see("card", g, "Suchna card aur chalti patti", "Dono Home par upar dikhein, × se card hate");
        g = "Category aur Search";
        see("cats", g, "Category", "Dabbe khulein, andar baaju me khiskane se agli category aaye, chhantna chale");
        see("search", g, "Search", "Naam likho, phir galat spelling likho, dono me app mile");
        see("voice", g, "Bol kar search", "Mic dabao, app ka naam bolo");
        g = "App install aur update";
        see("page", g, "App ka page", "JK Verified, dil aur share dabakar dekho, back par wapas card bane");
        see("install", g, "Install", "Button gola bane, ring bhare, tick aaye aur rang-birange tukde udein");
        see("mine", g, "My apps", "Version, jagah aur update history sahi dikhe");
        see("update", g, "Update", "1.0 → 2.0 chale, ek, chuni hui aur Update all teeno chalein");
        see("remove", g, "Uninstall", "App hate aur button wapas Install ho");
        see("restore", g, "Backup aur restore", "File save ho aur wahi file khole to apps dikhein");
        see("share", g, "QR se share", "QR dikhe, doosre phone se scan karke dekho");
        g = "Broadcast";
        see("ping", g, "Notification", "Abhi ek namoona notification aayegi, use dabao");
        see("popup", g, "Popup", "Ghanti se nikal kar beech me khule");
        see("channel", g, "JK Channel", "Message aur countdown dikhe, reaction par Coming soon");
        g = "Tahevar";
        see("festival", g, "Tahevar ki design", "Kuch tahevar dabao, rang, toran aur logo badle, phir Automatic");
        see("clock", g, "Phone ki tareekh badalna", "Phone ki tareekh aage karo, design na badle. Baad me tareekh theek kar lena");
        g = "Dikhawat aur suraksha";
        see("theme", g, "Theme, rang aur bhasha", "Dark, koi rang, Gujarati aur bada akshar lagakar dekho");
        see("buzz", g, "Halka vibration", "Abhi phone halka sa hila?");
        see("party", g, "Install ki khushi", "Rang-birange tukde ude?");
        see("faces", g, "Store ka icon", "Kaala ya Tiranga chuno, phone ki home screen par badle");
        see("pin", g, "Widget", "Phone ki home screen par lage aur Aaj ki app dikhaye");
        see("jump", g, "Icon ke shortcut", "Phone par JK Store ka icon dabaye rakho: Search, My apps, Update all");
        see("lock", g, "App lock", "On karo, app band karke kholo, phone ka lock maange");
        see("shots", g, "Screenshot band karna", "Band karke screenshot lo, na aaye. Phir wapas on karo");
        g = "Aakhri nazar";
        see("turn", g, "Phone aada karna", "Kuch kate nahi, wahi screen rahe");
        see("offline", g, "Bina internet", "Internet band karke app kholo, pichli list dikhe");
        see("speed", g, "Speed", "Kahin atke nahi, animation smooth chale");
    }

    private static void need1(Context c) throws Skip { if (Catalog.apps.isEmpty()) throw new Skip("Store me abhi koi app nahi hai"); }

    static Test find(String id) {
        for (Test t : ALL) if (t.id.equals(id)) return t;
        return null;
    }

    private static SharedPreferences p(Context c) { return c.getSharedPreferences("tests", Context.MODE_PRIVATE); }
    static int state(Context c, String id) { return p(c).getInt(id, NEW); }
    static String note(Context c, String id) { return p(c).getString("n_" + id, ""); }

    static void mark(Context c, String id, int state, String note) {
        p(c).edit().putInt(id, state).putString("n_" + id, note).apply();
        Diary.note("TEST", id + " = " + new String[] {"baaki", "PASS", "FAIL", "chhoda"}[state] + (note.isEmpty() ? "" : ", " + note));
    }

    static void clear(Context c) { p(c).edit().clear().apply(); active = null; }

    /** Background thread par. */
    static void run(Context c, Test t) {
        try {
            mark(c, t.id, PASS, t.check.run(c));
        } catch (Skip e) {
            mark(c, t.id, SKIP, e.getMessage());
        } catch (Bad e) {
            mark(c, t.id, FAIL, e.getMessage());
        } catch (Exception e) {
            Diary.fail("test " + t.id, e);
            mark(c, t.id, FAIL, e.getClass().getSimpleName() + ": " + e.getMessage());
        }
    }

    static String report(Context c) {
        int[] n = new int[4];
        StringBuilder b = new StringBuilder();
        String g = "";
        for (Test t : ALL) {
            int s = state(c, t.id);
            n[s]++;
            if (!g.equals(t.group)) b.append("\n").append(g = t.group).append("\n");
            b.append(new String[] {"⬜", "✅", "❌", "➖"}[s]).append(' ').append(t.name);
            if (!note(c, t.id).isEmpty()) b.append(" (").append(note(c, t.id)).append(')');
            b.append("\n");
        }
        return "JK Store " + BuildConfig.VERSION_NAME + " ki test report\n" + android.os.Build.MANUFACTURER + " " + android.os.Build.MODEL + ", Android " + android.os.Build.VERSION.RELEASE
                + String.format(Locale.US, "\nPass %d, Fail %d, Chhoda %d, Baaki %d\n", n[PASS], n[FAIL], n[SKIP], n[NEW]) + b;
    }

    private Tests() {}
}
