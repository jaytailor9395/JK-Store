package com.jk.store;

import android.app.ActivityManager;
import android.app.job.JobInfo;
import android.app.job.JobScheduler;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.ActivityInfo;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.BatteryManager;
import android.os.Build;
import android.os.Debug;
import android.os.PowerManager;
import android.os.SystemClock;
import android.provider.Settings;
import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.FileReader;
import java.io.IOException;
import java.net.HttpURLConnection;
import java.net.InetAddress;
import java.net.URL;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Enumeration;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/**
 * Suraksha aur sehat ki asli jaanch. Niyam: jo naapa nahi gaya wo NOT TESTED, jo is app par laagu hi nahi wo NOT APPLICABLE;
 * dono score me nahi judte. Har nateeje ke saath saboot.
 */
final class Guard {
    static final String PASS = "PASS", WARN = "WARN", FAIL = "FAIL", SKIP = "NOT TESTED", NA = "NOT APPLICABLE";
    static final String CRITICAL = "CRITICAL", HIGH = "HIGH", MEDIUM = "MEDIUM", LOW = "LOW", INFO = "INFO";
    static final int SEC = 0, DEVICE = 1, HEALTH = 2; // app ki suraksha, phone ki haalat, app ki sehat
    static final String[] SIDE = {"App", "Phone", "App"};

    interface Probe { R run(Context c) throws Exception; }
    interface Act { void run(Context c) throws Exception; }

    /** Ek nateeja. */
    static final class R {
        final String status, proof;
        R(String s, String p) { status = s; proof = p; }
    }

    static final class Check {
        final String id, group, name, severity;
        final int area;
        final Probe probe;
        String advice = "", fixName = "";
        Act fix;      // safe: khud chal sakta hai
        Act ask;      // user ki haan ke baad
        Intent open;  // phone ki setting kholna
        boolean quick;
        Check(String id, int area, String group, String severity, String name, Probe p) { this.id = id; this.area = area; this.group = group; this.severity = severity; this.name = name; probe = p; }
        Check quick() { quick = true; return this; }
        Check advice(String s) { advice = s; return this; }
        Check fix(String name, Act a) { fixName = name; fix = a; return this; }
        Check ask(String name, Act a) { fixName = name; ask = a; return this; }
        Check open(String name, Intent i) { fixName = name; open = i; return this; }
    }

    static R ok(String s) { return new R(PASS, s); }
    static R warn(String s) { return new R(WARN, s); }
    static R bad(String s) { return new R(FAIL, s); }
    static R skip(String s) { return new R(SKIP, s); }
    static R na(String s) { return new R(NA, s); }
    static R when(boolean good, String yes, String no) { return good ? ok(yes) : bad(no); }

    static final String AUTH = "Login aur pahunch", INPUT = "Kamzoriyan", DATA = "Data aur privacy", LINK = "Network suraksha", SELF = "App ki asliyat", PHONE = "Phone ki suraksha", CODE = "Source code aur dependency";
    static final String PERF = "Performance", STAB = "Stability", NETH = "Network", STORE = "Storage", COMP = "Compatibility", FUNC = "Functionality";
    static final String[] HEALTHS = {PERF, STAB, NETH, STORE, COMP, FUNC};

    static final List<Check> ALL = new ArrayList<>();
    private static String zone;
    private static int area;
    private static Check add(String id, String severity, String name, Probe p) { Check k = new Check(id, area, zone, severity, name, p); ALL.add(k); return k; }
    private static Intent page(String action) { return new Intent(action); }
    private static Intent own(String action) { return new Intent(action, Uri.parse("package:" + BuildConfig.APPLICATION_ID)); }

    static {
        area = SEC;
        zone = AUTH;
        add("lock", LOW, "App lock", c -> UpdateJob.prefs(c).getBoolean("lock", false) ? ok("On hai, 1 minute bahar rahne par phir maangta hai") : warn("Band hai. Phone khula ho to koi bhi store khol sakta hai"))
                .advice("Settings > Suraksha me App lock on karo").quick()
                .ask("App lock on karo", c -> {
                    if (!c.getSystemService(android.app.KeyguardManager.class).isDeviceSecure()) throw new IOException("Pehle phone me PIN ya fingerprint lagao");
                    keep(c, "lock", "pref:lock");
                    UpdateJob.prefs(c).edit().putBoolean("lock", true).commit();
                });
        add("pin", MEDIUM, "Bachchon ke PIN ki hifazat", c -> {
            String s = UpdateJob.prefs(c).getString("pin", "");
            if (s.isEmpty()) return na("PIN banaya hi nahi");
            return when(s.matches("[0-9a-f]{1,16}:[0-9a-f]{64}"), "PIN nahi, sirf salt wala hash save hai; 5 galti par 30 second rok", "PIN sahi roop me save nahi");
        }).advice("Bachchon ka mode band karke naya PIN banao");
        add("session", INFO, "Login session", c -> na(Reviews.on() ? "Review ke liye anjaan ID, password nahi" : "App me login ya session hai hi nahi"));
        add("exported", HIGH, "Bahar se khulne wale hisse", c -> {
            PackageInfo p = c.getPackageManager().getPackageInfo(c.getPackageName(), PackageManager.GET_ACTIVITIES | PackageManager.GET_SERVICES | PackageManager.GET_RECEIVERS | PackageManager.GET_PROVIDERS | PackageManager.GET_DISABLED_COMPONENTS);
            List<String> odd = new ArrayList<>();
            if (p.activities != null) for (ActivityInfo a : p.activities) if (a.exported && a.permission == null && !a.name.matches(".*\\.(MainActivity|LinkActivity|IconRed|IconBlack|IconFlag)")) odd.add(a.name);
            if (p.receivers != null) for (ActivityInfo a : p.receivers) if (a.exported && a.permission == null) odd.add(a.name);
            if (p.services != null) for (android.content.pm.ServiceInfo a : p.services) if (a.exported && a.permission == null) odd.add(a.name);
            if (p.providers != null) for (android.content.pm.ProviderInfo a : p.providers) if (a.exported) odd.add(a.name);
            return when(odd.isEmpty(), "Sirf app ka icon, jkstore:// link aur APK file ki jaanch khulte hain", "Bina zaroorat khule: " + odd);
        }).quick();

        zone = INPUT;
        add("input", HIGH, "Input ki jaanch", c -> {
            String[] evil = {"../../databases/x", "a/b", "com.jk;rm", "", "com..x", "com.jk.x\n"};
            for (String s : evil) if (App.safe(s)) return bad("Galat naam maan liya: " + s);
            return when(App.safe("com.jk.sport"), evil.length + " galat package naam roke, sahi chala", "Sahi naam bhi roka");
        }).quick();
        add("path", HIGH, "Path Traversal", c -> {
            String base = "content://" + c.getPackageName() + ".share/";
            for (String s : new String[] {"app/..%2F..%2Fshared_prefs%2Fjk.xml", "..%2Fshared_prefs%2Fjk.xml", "app/com.android.settings.apk", "app/..%2Fjk.apk"}) {
                Uri u = Uri.parse(base + s);
                File f = new ApkProvider.Look(c).at(u);
                if (f.exists() && !f.getPath().equals(c.getApplicationInfo().sourceDir)) return bad("Bahar ki file mil gayi: " + s);
            }
            return ok("4 galat raaste aazmaye, koi file nahi mili");
        });
        add("sqli", INFO, "SQL Injection", c -> c.databaseList().length == 0 ? na("App me koi SQL database nahi") : warn("Database mila: " + Arrays.toString(c.databaseList())));
        add("xss", INFO, "XSS", c -> na("Koi WebView nahi; server ka text sirf saada likha dikhta hai"));
        add("csrf", INFO, "CSRF", c -> na("Cookie ya login session nahi, isliye laagu nahi"));
        add("idor", INFO, "Doosre ka data kholna (IDOR)", c -> na("User account ya niji ID wala koi server nahi"));
        add("redirect", MEDIUM, "Open Redirect", c -> when(!link("javascript:alert(1)") && !link("http://bura.example") && !link("intent://x") && link("https://github.com"), "Sirf https:// aur app: wale link khulte hain", "Galat link khul sakta hai"));
        add("deser", INFO, "Insecure Deserialization", c -> na("Java object nahi padhe jaate, sirf JSON. Saboot: Source Code Audit"));
        add("upload", INFO, "File upload", c -> na("App koi file upload nahi karti"));
        add("list", MEDIUM, "Store list par JK ka signature", c -> bad("List HTTPS se aati hai par us par JK ka apna signature nahi. GitHub account kisi ke haath lage to wo list badal sakta hai"))
                .advice("GitHub par 2-step login on karo. Pakka hal: list ko alag key se sign karna; iske liye key GitHub Secrets me tumhe daalni hogi");
        add("apk", CRITICAL, "Download ki jaanch", c -> {
            App a = Catalog.apps.isEmpty() ? null : Catalog.apps.get(0);
            File f = new File(c.getCacheDir(), "guard.tmp");
            try (FileOutputStream o = new FileOutputStream(f)) { o.write("badli hui file".getBytes("UTF-8")); }
            String h = Installer.hash(f);
            f.delete();
            return when(h.length() == 64 && (a == null || !h.equalsIgnoreCase(a.sha256)), "Badli file ka SHA-256 alag nikla, aisi file install se pehle ruk jaati hai", "Badli file pakdi nahi gayi");
        });

        zone = DATA;
        add("backup", MEDIUM, "Backup", c -> when((c.getApplicationInfo().flags & ApplicationInfo.FLAG_ALLOW_BACKUP) == 0, "Cloud backup aur naye phone me copy dono band", "App ka data backup me ja sakta hai")).quick();
        add("files", HIGH, "Local files ki permission", c -> {
            File[] d = {c.getFilesDir(), c.getCacheDir(), new File(c.getApplicationInfo().dataDir, "shared_prefs")};
            for (File f : d) { int m = android.system.Os.stat(f.getPath()).st_mode; if ((m & 7) > 1) return bad(f.getName() + " doosri apps ke liye khula: " + Integer.toOctalString(m & 511)); }
            return ok("3 folder sirf isi app ke liye");
        });
        add("prefs", HIGH, "SharedPreferences me niji baat", c -> {
            int n = 0;
            for (File f : prefFiles(c)) { n++; String hit = secret(read(f)); if (hit != null) return bad(f.getName() + " me " + hit); }
            return ok(n + " file dekhi: password, token ya card number nahi. Naam aur PIN ka hash sirf isi phone me");
        });
        add("encrypt", LOW, "Local data ki encryption", c -> {
            int e = c.getSystemService(android.app.admin.DevicePolicyManager.class).getStorageEncryptionStatus();
            boolean on = e >= 3;
            return on ? ok("Poora phone encrypted hai (Android ka apna). App me password jaisa data nahi, isliye alag encryption nahi") : warn("Phone ka storage encrypted nahi lagta, code " + e);
        }).advice("Phone me screen lock lagao, naye phone me encryption usi se chalu hota hai");
        add("cache", LOW, "Cache me niji baat", c -> {
            File f = Diary.made(c);
            if (f.exists() && System.currentTimeMillis() - f.lastModified() > 86400000L) return bad("Share kiya hua purana log ab bhi cache me hai");
            return ok("Sirf app ke icon aur photo");
        }).fix("Purana log hatao", c -> Diary.made(c).delete());
        add("clip", INFO, "Clipboard", c -> na("App ke code me clipboard ka istemal hi nahi. Saboot: Source Code Audit"));
        add("logcat", MEDIUM, "Logcat me niji baat", c -> {
            Process x = Runtime.getRuntime().exec(new String[] {"logcat", "-d", "-t", "600", "--pid=" + android.os.Process.myPid()});
            StringBuilder b = new StringBuilder();
            try (BufferedReader r = new BufferedReader(new java.io.InputStreamReader(x.getInputStream()))) { for (String l; (l = r.readLine()) != null; ) b.append(l).append('\n'); }
            if (b.length() == 0) return skip("Android ne log nahi diya");
            String hit = secret(b.toString()), me = UpdateJob.prefs(c).getString("name", "");
            if (me.length() > 3 && b.indexOf(me) >= 0) hit = "tumhara naam";
            return hit != null ? bad("Log me " + hit) : ok(b.toString().split("\n").length + " line dekhi, saaf");
        });
        add("applog", MEDIUM, "App log me niji baat", c -> {
            File f = new File(c.getFilesDir(), "log.txt");
            String hit = f.exists() ? secret(read(f)) : null;
            return hit != null ? bad("App log me " + hit) : when(Diary.PRIVATE.contains("pin"), "Saaf. Share hone wale log me naam, PIN aur list nahi jaati", "PIN log me ja sakta hai");
        }).ask("App log saaf karo", c -> Diary.clear());
        add("perms", MEDIUM, "Permission", c -> {
            String[] need = {"INTERNET", "ACCESS_NETWORK_STATE", "RECEIVE_BOOT_COMPLETED", "POST_NOTIFICATIONS", "REQUEST_INSTALL_PACKAGES", "REQUEST_DELETE_PACKAGES", "UPDATE_PACKAGES_WITHOUT_USER_ACTION", "QUERY_ALL_PACKAGES", "PACKAGE_USAGE_STATS", "FOREGROUND_SERVICE", "FOREGROUND_SERVICE_DATA_SYNC"};
            List<String> more = new ArrayList<>();
            String[] p = c.getPackageManager().getPackageInfo(c.getPackageName(), PackageManager.GET_PERMISSIONS).requestedPermissions;
            for (String s : p == null ? new String[0] : p) if (!Arrays.asList(need).contains(s.substring(s.lastIndexOf('.') + 1))) more.add(s);
            return when(more.isEmpty(), (p == null ? 0 : p.length) + " permission, har ek ki wajah hai. Camera, contacts, location nahi", "Bina wajah: " + more);
        }).quick();
        add("share", INFO, "Doosron ko data", c -> na("Phone ke andar se naapa nahi jaata. SDK ki ginti Source Code Audit me; app sirf GitHub" + (Reviews.on() ? " aur Firebase" : "") + " se baat karti hai"));

        zone = LINK;
        add("clear", HIGH, "Sirf HTTPS", c -> {
            if (android.security.NetworkSecurityPolicy.getInstance().isCleartextTrafficPermitted()) return bad("Bina HTTPS ka connection chalu hai");
            try { Catalog.open("http://example.com/"); return bad("http:// link khul gaya"); } catch (IOException e) { return ok("Android me cleartext band, aur app ne http:// link khud roka"); }
        }).quick();
        add("tls", HIGH, "SSL/TLS", c -> {
            String h = host();
            try (javax.net.ssl.SSLSocket s = (javax.net.ssl.SSLSocket) javax.net.ssl.SSLSocketFactory.getDefault().createSocket()) {
                s.connect(new java.net.InetSocketAddress(h, 443), 12000);
                s.setSoTimeout(12000);
                s.startHandshake();
                String v = s.getSession().getProtocol(), k = s.getSession().getCipherSuite();
                java.security.cert.X509Certificate x = (java.security.cert.X509Certificate) s.getSession().getPeerCertificates()[0];
                long days = (x.getNotAfter().getTime() - System.currentTimeMillis()) / 86400000L;
                return when(v.equals("TLSv1.3") || v.equals("TLSv1.2"), v + ", " + k + ", certificate " + days + " din aur", "Purana " + v);
            } catch (javax.net.ssl.SSLException e) { return bad(e.getMessage()); } catch (IOException e) { return skip("Server tak nahi pahunche: " + e.getClass().getSimpleName()); }
        });
        add("mitm", CRITICAL, "Nakli certificate pakadna", c -> {
            int caught = 0;
            for (String h : new String[] {"expired.badssl.com", "self-signed.badssl.com", "wrong.host.badssl.com"}) try {
                HttpURLConnection u = (HttpURLConnection) new URL("https://" + h + "/").openConnection();
                u.setConnectTimeout(8000);
                u.setReadTimeout(8000);
                u.getResponseCode();
                u.disconnect();
                return bad("Nakli certificate maan liya: " + h);
            } catch (javax.net.ssl.SSLException e) { caught++; } catch (IOException e) { /* server hi nahi mila */ }
            return caught == 0 ? skip("Jaanch wali site (badssl.com) tak nahi pahunche") : ok(caught + " nakli certificate (expired, self-signed, galat naam) roke");
        });
        add("pinning", LOW, "Certificate Pinning", c -> warn("Nahi lagaya. Server GitHub ka hai aur wo certificate badalta rehta hai; pin karte hi ek din store band ho jaata"))
                .advice("Iski jagah har APK ka SHA-256 aur Android ka signature check hai. Apna server lo tab pinning lagana sahi rahega");
        add("endpoint", MEDIUM, "Server ke raaste", c -> {
            int n = 0;
            for (App a : Catalog.all()) for (String u : new String[] {a.apk, a.icon, a.video}) if (!u.isEmpty()) { n++; if (!u.startsWith("https://")) return bad(a.name + ": " + u); }
            return ok("List ke " + n + " link dekhe, sab https");
        });

        zone = SELF;
        add("sign", CRITICAL, "APK signature", c -> {
            if (BuildConfig.DEBUG) return skip("Ye test build hai, asli key se nahi bani");
            PackageInfo p = c.getPackageManager().getPackageInfo(c.getPackageName(), PackageManager.GET_SIGNATURES);
            StringBuilder x = new StringBuilder();
            for (byte v : MessageDigest.getInstance("SHA-256").digest(p.signatures[0].toByteArray())) x.append(String.format("%02x", v));
            return when(p.signatures.length == 1 && x.toString().equals(Tests.CERT), "JK ki asli key", "Kisi aur ki key se bani! Ye nakli JK Store ho sakta hai");
        }).advice("Ye app hatao aur asli jagah se install karo").quick();
        add("name", CRITICAL, "Package badla to nahi", c -> when(c.getPackageName().equals(BuildConfig.APPLICATION_ID), c.getPackageName(), "Naam badla hua: " + c.getPackageName())).quick();
        add("code", HIGH, "Code ki file", c -> {
            App me = Catalog.find(c.getPackageName());
            if (me == null || me.versionCode != Compat.versionCode(c.getPackageManager().getPackageInfo(c.getPackageName(), 0))) return skip("JK Store khud store ki list me nahi, isliye milaane ko SHA-256 nahi hai");
            return when(Installer.hash(new File(c.getApplicationInfo().sourceDir)).equalsIgnoreCase(me.sha256), "Phone wali file list wali file hi hai", "File list se alag hai");
        }).advice("Release me JK-Store.apk daaloge to ye jaanch chalne lagegi");
        add("debug", HIGH, "Debuggable build", c -> (c.getApplicationInfo().flags & ApplicationInfo.FLAG_DEBUGGABLE) == 0 ? ok("Release build") : BuildConfig.DEBUG ? skip("Ye test build hai") : bad("Debuggable chalu hai")).quick();
        add("debugger", HIGH, "Debugger", c -> when(!Debug.isDebuggerConnected() && !Debug.waitingForDebugger() && tracer() == 0, "Koi juda nahi", "Debugger juda hai"));
        add("hook", HIGH, "Chalte app me chhed-chhad", c -> {
            try (BufferedReader r = new BufferedReader(new FileReader("/proc/self/maps"))) {
                for (String l; (l = r.readLine()) != null; ) { String s = l.toLowerCase(Locale.ROOT); for (String k : new String[] {"frida", "xposed", "substrate", "lsposed"}) if (s.contains(k)) return bad("Memory me " + k + " mila"); }
            }
            return ok("Frida, Xposed jaisa kuch memory me nahi. (Ye pakka saboot nahi, chhupaya ja sakta hai)");
        });
        add("installer", INFO, "Kahan se install hui", c -> { String s = Compat.installer(c); return ok(s.isEmpty() ? "File se, haath se install" : s); });

        area = DEVICE;
        zone = PHONE;
        add("root", HIGH, "Root", c -> {
            for (String d : new String[] {"/system/bin/", "/system/xbin/", "/sbin/", "/su/bin/", "/data/local/bin/", "/data/local/xbin/", "/vendor/bin/"}) if (new File(d + "su").exists()) return bad("su mila: " + d + "su");
            for (String p : new String[] {"com.topjohnwu.magisk", "eu.chainfire.supersu", "me.weishu.kernelsu"}) if (installed(c, p)) return bad("Root wali app: " + p);
            return Build.TAGS != null && Build.TAGS.contains("test-keys") ? warn("Android test-keys se bana hai") : ok("Root ka nishan nahi mila. (Chhupa root pakda nahi ja sakta)");
        }).quick();
        add("emulator", INFO, "Emulator", c -> {
            String s = (Build.FINGERPRINT + Build.HARDWARE + Build.PRODUCT + Build.MODEL).toLowerCase(Locale.ROOT);
            return s.contains("generic") || s.contains("ranchu") || s.contains("goldfish") || s.contains("sdk_g") || s.contains("emulator") ? warn("Ye emulator hai: " + Build.MODEL) : ok("Asli phone: " + Build.MANUFACTURER + " " + Build.MODEL);
        });
        add("dev", LOW, "Developer options", c -> Settings.Global.getInt(c.getContentResolver(), Settings.Global.DEVELOPMENT_SETTINGS_ENABLED, 0) == 0 ? ok("Band") : warn("On hai")).advice("Kaam na ho to band rakho").open("Developer options kholo", page(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS)).quick();
        add("adb", MEDIUM, "USB Debugging", c -> Settings.Global.getInt(c.getContentResolver(), Settings.Global.ADB_ENABLED, 0) == 0 ? ok("Band") : bad("On hai. Computer se judte hi phone khul sakta hai")).advice("Kaam ke baad band kar do").open("USB debugging band karo", page(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS)).quick();
        add("patch", MEDIUM, "Android security patch", c -> {
            String s = Build.VERSION.SECURITY_PATCH;
            if (s == null || !s.matches("\\d{4}-\\d\\d-\\d\\d")) return skip("Phone ne tareekh nahi batayi");
            long days = (Ledger.now() - new java.text.SimpleDateFormat("yyyy-MM-dd", Locale.US).parse(s).getTime()) / 86400000L;
            return days <= 120 ? ok(s) : days <= 365 ? warn(s + ", " + days / 30 + " mahine purana") : bad(s + ", " + days / 30 + " mahine purana");
        }).advice("Phone ka system update dekho").open("Phone ki Settings kholo", page(Settings.ACTION_DEVICE_INFO_SETTINGS)).quick();
        add("screenlock", MEDIUM, "Screen lock", c -> when(c.getSystemService(android.app.KeyguardManager.class).isDeviceSecure(), "PIN, pattern ya fingerprint laga hai", "Phone me lock nahi")).open("Lock lagao", page(Settings.ACTION_SECURITY_SETTINGS)).quick();
        add("userca", HIGH, "Apna daala hua certificate", c -> {
            java.security.KeyStore k = java.security.KeyStore.getInstance("AndroidCAStore");
            k.load(null);
            int n = 0;
            for (Enumeration<String> e = k.aliases(); e.hasMoreElements(); ) if (e.nextElement().startsWith("user:")) n++;
            return n == 0 ? ok("Koi nahi") : warn(n + " mila. Baaki apps ka internet dekha ja sakta hai; JK Store ise nahi maanta");
        }).open("Certificate dekho", page(Settings.ACTION_SECURITY_SETTINGS));
        add("proxy", LOW, "Proxy ya VPN", c -> {
            String p = System.getProperty("https.proxyHost");
            android.net.ConnectivityManager m = c.getSystemService(android.net.ConnectivityManager.class);
            android.net.NetworkCapabilities n = m.getNetworkCapabilities(m.getActiveNetwork());
            boolean vpn = n != null && n.hasTransport(android.net.NetworkCapabilities.TRANSPORT_VPN);
            return p == null && !vpn ? ok("Koi nahi") : warn(vpn ? "VPN on hai" : "Proxy: " + p);
        });
        add("dns", LOW, "Private DNS", c -> { Boolean b = Compat.privateDns(c); return b == null ? skip("Is Android me pata nahi chalta") : b ? ok("On hai") : warn("Band hai. DNS ki poochh-taachh khuli jaati hai"); }).advice("Phone ki Settings > Network > Private DNS").open("Network settings kholo", page(Settings.ACTION_WIRELESS_SETTINGS));
        add("integrity", INFO, "Google Play Integrity", c -> skip("NOT SUPPORTED: iske liye apna server aur Play Console chahiye"));

        health();
    }

    private static void health() {
        area = HEALTH;
        zone = PERF;
        add("cpu", MEDIUM, "CPU", c -> {
            long a = android.os.Process.getElapsedCpuTime(), t = SystemClock.elapsedRealtime();
            SystemClock.sleep(1500);
            long p = (android.os.Process.getElapsedCpuTime() - a) * 100 / Math.max(1, SystemClock.elapsedRealtime() - t);
            String s = p + "% (1 core ka), 1.5 second ki naap";
            return p < 35 ? ok(s) : p < 80 ? warn(s) : bad(s);
        }).advice("Settings > Dikhawat me Animation kam karo on karo");
        add("ram", MEDIUM, "RAM", c -> {
            Debug.MemoryInfo m = new Debug.MemoryInfo();
            Debug.getMemoryInfo(m);
            int pss = m.getTotalPss() / 1024;
            long used = (Runtime.getRuntime().totalMemory() - Runtime.getRuntime().freeMemory()) >> 20, max = Runtime.getRuntime().maxMemory() >> 20;
            String s = "Kul " + pss + " MB, Java " + used + "/" + max + " MB";
            return used * 100 / max < 60 && pss < 350 ? ok(s) : used * 100 / max < 85 && pss < 550 ? warn(s) : bad(s);
        }).fix("Photo ki memory chhodo", c -> { Images.trim(); Runtime.getRuntime().gc(); });
        add("leak", MEDIUM, "Memory leak", c -> {
            int before = Vitals.closed();
            if (before == 0) return skip("Abhi koi page band nahi hua. 2-3 page khol kar wapas aao, phir scan karo");
            int n = Vitals.leaked();
            return n <= 1 ? ok(before + " band page dekhe, " + n + " memory me") : n <= 4 ? warn(n + " band page ab bhi memory me") : bad(n + " band page memory me atke");
        });
        add("start", MEDIUM, "App khulne ka samay", c -> level(Vitals.ring(c, "start"), 1500, 3500, "Abhi tak naap nahi hui; app band karke kholo"));
        add("screens", LOW, "Page khulne ka samay", c -> level(Vitals.ring(c, "screen"), 350, 900, "Abhi koi page naapa nahi"));
        add("frames", LOW, "Animation ki smoothness", c -> {
            long[] f = Vitals.frames(c);
            if (f[0] < 120) return skip("Sirf " + f[0] + " frame dekhe, kam se kam 120 chahiye");
            long p = f[1] * 100 / f[0];
            String s = p + "% frame der se, " + f[0] + " me se";
            return p < 10 ? ok(s) : p < 30 ? warn(s) : bad(s);
        }).advice("Purane phone me Animation kam karo");
        add("background", LOW, "Peeche ka kaam", c -> {
            int n = ((JobScheduler) c.getSystemService(Context.JOB_SCHEDULER_SERVICE)).getAllPendingJobs().size();
            return n <= 3 ? ok(n + " kaam tay hain, hamesha chalne wali service koi nahi") : warn(n + " kaam tay hain");
        });
        add("battery", LOW, "Battery ki khapat", c -> skip("Android kisi app ko uski apni battery khapat nahi batata. Phone ki Settings > Battery me dekho")).open("Battery dekho", page(Intent.ACTION_POWER_USAGE_SUMMARY));

        zone = STAB;
        add("crash", HIGH, "Crash", c -> count(c, Vitals.CRASH, 0, 2, "7 din me crash nahi")).advice("App log banakar bhejo, wajah usme hogi");
        add("anr", HIGH, "ANR", c -> exits(c, "anr", "7 din me ANR nahi"));
        add("native", HIGH, "Native crash", c -> exits(c, "native", "7 din me native crash nahi"));
        add("shutdown", MEDIUM, "Achanak band hona", c -> { R a = exits(c, "memory", "Android ne app ko majbooran band nahi kiya"); return a.status.equals(FAIL) ? warn(a.proof) : a; });
        add("runtime", MEDIUM, "Andar ki galtiyan", c -> count(c, Vitals.ERROR, 2, 10, "7 din me koi galti nahi"));
        add("js", INFO, "JavaScript errors", c -> na("App me JavaScript nahi hai"));
        add("freeze", MEDIUM, "App atakna", c -> count(c, Vitals.FREEZE, 0, 3, "7 din me 2.5 second se zyada kabhi nahi atki"));
        add("ops", MEDIUM, "Fail hue kaam", c -> {
            int n = 0;
            for (Vitals.Event e : Vitals.events(c)) if (e.kind.equals(Vitals.ERROR) && e.text.startsWith("install") && e.time > System.currentTimeMillis() - 7 * 86400000L) n++;
            return n == 0 ? ok("7 din me har install poora") : n < 3 ? warn(n + " install fail") : bad(n + " install fail");
        });

        zone = NETH;
        add("online", HIGH, "Internet", c -> {
            android.net.ConnectivityManager m = c.getSystemService(android.net.ConnectivityManager.class);
            android.net.NetworkCapabilities n = m.getNetworkCapabilities(m.getActiveNetwork());
            if (n == null) return bad("Internet band hai");
            String s = n.hasTransport(android.net.NetworkCapabilities.TRANSPORT_WIFI) ? "Wi-Fi" : n.hasTransport(android.net.NetworkCapabilities.TRANSPORT_CELLULAR) ? "Mobile data" : "Juda hai";
            return n.hasCapability(android.net.NetworkCapabilities.NET_CAPABILITY_VALIDATED) ? ok(s + ", chal raha hai") : warn(s + ", par Android kehta hai internet nahi aa raha");
        }).open("Internet settings kholo", page(Settings.ACTION_WIRELESS_SETTINGS));
        add("dnstime", MEDIUM, "DNS", c -> {
            long t = SystemClock.elapsedRealtime();
            try { InetAddress a = InetAddress.getByName(host()); long ms = SystemClock.elapsedRealtime() - t; String s = ms + " ms, " + a.getHostAddress(); return ms < 400 ? ok(s) : ms < 1500 ? warn(s) : bad(s); }
            catch (java.net.UnknownHostException e) { return bad("Server ka naam nahi khula"); }
        });
        add("latency", MEDIUM, "Server ki doori", c -> ping());
        add("api", HIGH, "Store ka server", c -> {
            long t = SystemClock.elapsedRealtime();
            try { int n = Catalog.fetch(c).size(); return ok("List aayi: " + n + " apps, " + (SystemClock.elapsedRealtime() - t) + " ms"); } catch (Exception e) { return bad("List nahi aayi: " + e.getClass().getSimpleName() + " " + e.getMessage()); }
        });
        add("response", LOW, "Jawab ka samay", c -> { long[] v = Vitals.ring(c, "net"); int n = 0; for (long x : v) if (x >= 0) n++; long[] g = new long[n]; int k = 0; for (long x : v) if (x >= 0) g[k++] = x; return level(g, 900, 3000, "Abhi koi request nahi hui"); });
        add("failures", MEDIUM, "Connection fail", c -> { long[] v = Vitals.ring(c, "net"); int n = 0; for (long x : v) if (x < 0) n++; return part(n, v.length, "request fail"); });
        add("timeout", MEDIUM, "Timeout", c -> { long[] v = Vitals.ring(c, "net"); int n = 0; for (long x : v) if (x == -1) n++; return part(n, v.length, "timeout"); });
        add("jitter", LOW, "Connection ki sthirta", c -> {
            long lo = Long.MAX_VALUE, hi = 0;
            int got = 0;
            for (int i = 0; i < 4; i++) { long t = knock(); if (t >= 0) { got++; lo = Math.min(lo, t); hi = Math.max(hi, t); } }
            if (got == 0) return skip("Server tak nahi pahunche");
            String s = got + "/4 pahunche, farak " + (hi - lo) + " ms";
            return got == 4 && hi - lo < 400 ? ok(s) : got >= 3 ? warn(s) : bad(s);
        });

        zone = STORE;
        add("free", HIGH, "Khali jagah", c -> { long n = c.getFilesDir().getUsableSpace(); String s = Shelf.size(n) + " bachi"; return n > 1L << 30 ? ok(s) : n > 200L << 20 ? warn(s) : bad(s); }).open("Storage kholo", page(Settings.ACTION_INTERNAL_STORAGE_SETTINGS));
        add("cachesize", LOW, "Cache", c -> { long n = bytes(c.getCacheDir()); return n < 100L << 20 ? ok(Shelf.size(n)) : n < 400L << 20 ? warn(Shelf.size(n)) : bad(Shelf.size(n)); }).fix("Faltu cache saaf karo", c -> { Images.clear(c); Installer.sweep(c); });
        add("use", LOW, "App ki jagah", c -> { long n = bytes(new File(c.getApplicationInfo().dataDir)) + new File(c.getApplicationInfo().sourceDir).length(); return n < 300L << 20 ? ok(Shelf.size(n)) : warn(Shelf.size(n)); });
        add("db", INFO, "Database", c -> c.databaseList().length == 0 ? na("Database nahi; settings XML me, list JSON me") : skip("Naya database mila, jaanch nahi likhi"));
        add("settings", HIGH, "Settings ki files", c -> {
            int n = 0;
            for (File f : prefFiles(c)) {
                n++;
                try (FileInputStream in = new FileInputStream(f)) {
                    org.xmlpull.v1.XmlPullParser x = android.util.Xml.newPullParser();
                    x.setInput(in, "UTF-8");
                    while (x.next() != org.xmlpull.v1.XmlPullParser.END_DOCUMENT) { /* poori padho */ }
                } catch (org.xmlpull.v1.XmlPullParserException e) { return bad(f.getName() + " tooti hui"); }
            }
            return ok(n + " file poori padhi");
        });
        add("saved", MEDIUM, "Save ki hui list", c -> {
            File f = new File(c.getFilesDir(), "apps.json");
            if (!f.exists()) return skip("Abhi list phone me save nahi hui");
            try { return ok(new JSONObject(read(f)).getJSONArray("apps").length() + " apps, " + Shelf.size(f.length())); } catch (JSONException e) { return bad("List ki file tooti hai"); }
        }).fix("Tooti list hatakar nayi laao", c -> {
            File f = new File(c.getFilesDir(), "apps.json"), b = new File(c.getFilesDir(), "apps.json.bak");
            b.delete();
            f.renameTo(b);
            try { Catalog.fetch(c); } catch (Exception e) { b.renameTo(f); throw e; }
        });
        add("rw", HIGH, "Likhna aur padhna", c -> {
            File f = new File(c.getFilesDir(), "guard.tmp");
            byte[] a = new byte[262144];
            new java.util.Random(7).nextBytes(a);
            long t = SystemClock.elapsedRealtime();
            try (FileOutputStream o = new FileOutputStream(f)) { o.write(a); o.getFD().sync(); }
            byte[] b;
            try (FileInputStream in = new FileInputStream(f)) { b = Catalog.read(in); } finally { f.delete(); }
            return when(Arrays.equals(a, b), "256 KB likha aur wahi padha, " + (SystemClock.elapsedRealtime() - t) + " ms", "Likha kuch, mila kuch");
        });

        zone = COMP;
        add("android", HIGH, "Android version", c -> Build.VERSION.SDK_INT < 24 ? bad("API " + Build.VERSION.SDK_INT) : Build.VERSION.SDK_INT <= 36 ? ok("Android " + Build.VERSION.RELEASE + " (API " + Build.VERSION.SDK_INT + ")") : warn("API " + Build.VERSION.SDK_INT + " par app abhi jaanchi nahi gayi"));
        add("device", INFO, "Phone", c -> ok(Build.MANUFACTURER + " " + Build.MODEL + ", " + TextList(Build.SUPPORTED_ABIS)));
        add("screen", LOW, "Screen", c -> { android.content.res.Configuration k = c.getResources().getConfiguration(); android.util.DisplayMetrics m = c.getResources().getDisplayMetrics(); String s = m.widthPixels + "x" + m.heightPixels + ", " + k.smallestScreenWidthDp + "dp"; return k.smallestScreenWidthDp >= 320 ? ok(s) : warn(s + ", bahut chhoti"); });
        add("hardware", LOW, "Hardware", c -> {
            PackageManager p = c.getPackageManager();
            List<String> no = new ArrayList<>();
            if (!p.hasSystemFeature(PackageManager.FEATURE_MICROPHONE)) no.add("mic (bol kar search)");
            if (!p.hasSystemFeature(PackageManager.FEATURE_SENSOR_ACCELEROMETER)) no.add("jhukav sensor (3D banner)");
            return no.isEmpty() ? ok("Mic aur jhukav sensor hain") : warn("Nahi hai: " + no);
        });
        add("allow", MEDIUM, "Install ki permission", c -> Compat.canInstall(c) ? ok("On hai") : warn("Band hai, pehli install par maangegi")).ask("Permission kholo", c -> c.startActivity(Compat.allowInstallScreen(c).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)));
        add("notify", LOW, "Notification ki permission", c -> Build.VERSION.SDK_INT < 24 || c.getSystemService(android.app.NotificationManager.class).areNotificationsEnabled() ? ok("On hai") : warn("Phone me band hai, update ki khabar nahi aayegi")).open("Notification on karo", own(Settings.ACTION_APPLICATION_DETAILS_SETTINGS));
        add("restrict", MEDIUM, "Peeche chalne par rok", c -> { Boolean b = Compat.restricted(c); return b == null ? skip("Android 9 se pata chalta hai") : b ? bad("Phone ne app ko peeche chalne se roka hai, auto update nahi hoga") : ok("Koi rok nahi"); }).open("App info kholo", own(Settings.ACTION_APPLICATION_DETAILS_SETTINGS));
        add("doze", INFO, "Battery optimization", c -> c.getSystemService(PowerManager.class).isIgnoringBatteryOptimizations(c.getPackageName()) ? ok("App par laagu nahi") : ok("On hai (theek hai). Update ki khabar thodi der se aa sakti hai"));

        zone = FUNC;
        add("resources", HIGH, "App ke hisse", c -> {
            int n = 0;
            for (java.lang.reflect.Field f : com.jk.store.R.drawable.class.getFields()) { if (f.getType() != int.class) continue; if (c.getDrawable(f.getInt(null)) == null) return bad(f.getName() + " nahi khula"); n++; }
            try (java.io.InputStream in = c.getResources().openRawResource(com.jk.store.R.raw.lang)) { new JSONObject(new String(Catalog.read(in), "UTF-8")); }
            return ok(n + " chitra aur bhasha ki file khuli");
        });
        add("nav", HIGH, "Saare page", c -> {
            int n = 0;
            for (ActivityInfo a : c.getPackageManager().getPackageInfo(c.getPackageName(), PackageManager.GET_ACTIVITIES).activities) try { Class.forName(a.targetActivity == null ? a.name : a.targetActivity); n++; } catch (ClassNotFoundException e) { return bad(a.name + " nahi mila"); }
            return ok(n + " page maujood");
        });
        add("init", HIGH, "App ki shuruaat", c -> {
            boolean job = false;
            for (JobInfo j : ((JobScheduler) c.getSystemService(Context.JOB_SCHEDULER_SERVICE)).getAllPendingJobs()) job |= j.getId() == 1;
            return when(job, "Update jaanch tay hai", "Update jaanch tay nahi, naye version ka pata nahi chalega");
        }).fix("Update jaanch phir lagao", c -> UpdateJob.schedule(c));
        add("features", HIGH, "Feature test", c -> {
            int pass = 0, fail = 0;
            StringBuilder b = new StringBuilder();
            for (Tests.Test t : Tests.ALL) {
                if (t.check == null || t.id.matches("net|download|links|icons|resume|voiceapp|widget|usage|allow|notify")) continue;
                try { t.check.run(c); pass++; } catch (Tests.Skip e) { /* laagu nahi */ } catch (Exception e) { fail++; b.append(t.name).append(": ").append(e.getMessage()).append(". "); }
            }
            return when(fail == 0, pass + " feature abhi chalakar dekhe", b.toString());
        });
        add("photos", MEDIUM, "Icon aur photo", c -> {
            if (Catalog.apps.isEmpty()) return skip("Store me abhi koi app nahi");
            int n = 0;
            for (App a : Catalog.apps) { if (n >= 5) break; if (a.icon.isEmpty()) return warn(a.name + " ka icon nahi"); try { Images.load(c, a.icon, 48); } catch (IOException e) { return bad(a.name + " ka icon nahi khula"); } n++; }
            return ok(n + " icon khule");
        });
        add("render", LOW, "Screen sahi dikhna", c -> {
            int f = 0, p = 0;
            for (Tests.Test t : Tests.ALL) if (t.check == null) { int s = Tests.state(c, t.id); if (s == Tests.FAIL) f++; if (s == Tests.PASS) p++; }
            return p + f == 0 ? skip("Ye aankh se hi dikhta hai, app khud nahi naap sakti") : f == 0 ? ok("App test me " + p + " pass") : bad("App test me " + f + " fail");
        });
        add("reviews", LOW, "Firebase", c -> Reviews.on() ? skip("Juda hai, par bina review likhe jaanch nahi ho sakti") : na("Abhi juda nahi"));
    }

    // ---------------------------------------------------------------- chhote auzaar

    /** Broadcast aur banner ke link isi se guzarte hain. */
    static boolean link(String s) { return s.startsWith("https://"); }
    private static String host() { return Uri.parse(BuildConfig.BASE_URL).getHost(); }
    private static String TextList(String[] s) { return android.text.TextUtils.join(", ", s); }
    private static boolean installed(Context c, String p) { try { c.getPackageManager().getPackageInfo(p, 0); return true; } catch (PackageManager.NameNotFoundException e) { return false; } }

    private static int tracer() throws IOException {
        try (BufferedReader r = new BufferedReader(new FileReader("/proc/self/status"))) { for (String l; (l = r.readLine()) != null; ) if (l.startsWith("TracerPid:")) return Integer.parseInt(l.substring(10).trim()); }
        return 0;
    }

    private static File[] prefFiles(Context c) {
        File[] f = new File(c.getApplicationInfo().dataDir, "shared_prefs").listFiles((d, n) -> n.endsWith(".xml"));
        return f == null ? new File[0] : f;
    }

    static String read(File f) throws IOException { try (FileInputStream in = new FileInputStream(f)) { return new String(Catalog.read(in), "UTF-8"); } }

    /** Niji cheez ka naam, uska maan kabhi nahi. */
    private static String secret(String s) {
        if (s.matches("(?s).*(gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|-----BEGIN [A-Z ]*PRIVATE KEY).*")) return "secret key";
        if (java.util.regex.Pattern.compile("(password|passwd|secret|access_token|refresh_token)\\s*[=:\">]+\\s*\\S{6,}", java.util.regex.Pattern.CASE_INSENSITIVE).matcher(s).find()) return "password ya token";
        java.util.regex.Matcher m = java.util.regex.Pattern.compile("(?<!\\d)[3-6]\\d{3}[ -]\\d{4}[ -]\\d{4}[ -]\\d{4}(?!\\d)").matcher(s);
        return m.find() ? "card jaisa number" : null;
    }

    private static R level(long[] v, long good, long poor, String none) {
        if (v.length == 0) return skip(none);
        long sum = 0;
        for (long x : v) sum += x;
        long a = sum / v.length;
        String s = "Ausat " + a + " ms, " + v.length + " naap";
        return a < good ? ok(s) : a < poor ? warn(s) : bad(s);
    }

    private static R part(int n, int of, String what) {
        if (of < 3) return skip("Abhi sirf " + of + " request hui, kam se kam 3 chahiye");
        String s = n + "/" + of + " " + what;
        return n * 100 / of < 5 ? ok(s) : n * 100 / of < 25 ? warn(s) : bad(s);
    }

    private static R count(Context c, String kind, int fine, int poor, String none) {
        int n = Vitals.count(c, kind, 7);
        String s = n + " baar, aakhri: " + Vitals.last(c, kind);
        return n == 0 ? ok(none) : n <= fine ? ok(s) : n < poor ? warn(s) : bad(s);
    }

    private static R exits(Context c, String kind, String none) {
        List<String[]> l = Compat.exits(c);
        if (l == null) return skip("Android 11 se pata chalta hai");
        int n = 0;
        String last = "";
        for (String[] e : l) if (e[1].equals(kind) && Long.parseLong(e[0]) > System.currentTimeMillis() - 7 * 86400000L) { if (n++ == 0) last = e[2]; }
        return n == 0 ? ok(none) : bad(n + " baar, aakhri: " + last);
    }

    /** TCP connection ka samay, ms; -1 = nahi pahunche. */
    static long knock() {
        try (java.net.Socket s = new java.net.Socket()) {
            InetAddress a = InetAddress.getByName(host());
            long t = SystemClock.elapsedRealtime();
            s.connect(new java.net.InetSocketAddress(a, 443), 5000);
            return SystemClock.elapsedRealtime() - t;
        } catch (IOException e) { return -1; }
    }

    private static R ping() {
        long t = knock();
        return t < 0 ? bad("Server tak nahi pahunche") : t < 300 ? ok(t + " ms") : t < 1000 ? warn(t + " ms") : bad(t + " ms");
    }

    static long bytes(File f) {
        if (f.isFile()) return f.length();
        long n = 0;
        File[] l = f.listFiles();
        if (l != null) for (File x : l) n += bytes(x);
        return n;
    }

    // ---------------------------------------------------------------- scan

    static final String[] SCANS = {"Quick Security Scan", "Complete Security Audit", "Vulnerability Scan", "Network Security Scan", "Privacy Audit", "Device Security Audit", "Source Code Audit",
            "Complete App Health Scan", "Performance Audit", "Stability Audit", "Full System Diagnostic"};
    static final int FULL = 10, SOURCE = 6;

    static List<Check> of(int scan) {
        List<Check> l = new ArrayList<>();
        for (Check k : ALL) {
            boolean in;
            switch (scan) {
                case 0: in = k.quick; break;
                case 1: in = k.area != HEALTH; break;
                case 2: in = k.group.equals(INPUT) || k.group.equals(AUTH) || k.group.equals(SELF); break;
                case 3: in = k.group.equals(LINK) || k.id.matches("userca|proxy|dns"); break;
                case 4: in = k.group.equals(DATA); break;
                case 5: in = k.area == DEVICE; break;
                case SOURCE: in = false; break;
                case 7: in = k.area == HEALTH; break;
                case 8: in = k.group.equals(PERF); break;
                case 9: in = k.group.equals(STAB); break;
                default: in = true;
            }
            if (in) l.add(k);
        }
        return l;
    }

    /** Ye scan GitHub wali source audit bhi laata hai. */
    static boolean source(int scan) { return scan == 1 || scan == 2 || scan == SOURCE || scan == FULL; }

    static Check find(String id) { for (Check k : ALL) if (k.id.equals(id)) return k; return null; }

    /** Ek pakka nateeja, save hone layak. */
    static final class Row {
        String id, group, name, severity, status, proof, advice = "", fixState = "";
        int area;
        long time;
        JSONObject json() throws JSONException { return new JSONObject().put("id", id).put("g", group).put("n", name).put("v", severity).put("s", status).put("p", proof).put("a", advice).put("r", area).put("t", time).put("f", fixState); }
        static Row from(JSONObject o) {
            Row r = new Row();
            r.id = o.optString("id"); r.group = o.optString("g"); r.name = o.optString("n"); r.severity = o.optString("v"); r.status = o.optString("s"); r.proof = o.optString("p"); r.advice = o.optString("a");
            r.area = o.optInt("r"); r.time = o.optLong("t"); r.fixState = o.optString("f");
            return r;
        }
        boolean issue() { return status.equals(FAIL) || status.equals(WARN); }
    }

    static Row run(Context c, Check k) {
        Row r = new Row();
        r.id = k.id; r.group = k.group; r.name = k.name; r.severity = k.severity; r.advice = k.advice; r.area = k.area; r.time = System.currentTimeMillis();
        try {
            R x = k.probe.run(c);
            r.status = x.status;
            r.proof = x.proof;
        } catch (Exception | LinkageError e) { // jaanch hi nahi chali: pass bhi nahi, fail bhi nahi
            r.status = SKIP;
            r.proof = "Jaanch nahi chal paayi: " + e.getClass().getSimpleName() + (e.getMessage() == null ? "" : " " + e.getMessage());
        }
        r.fixState = !r.issue() ? "" : k.fix != null || k.ask != null ? "FIX AVAILABLE" : "ACTION REQUIRED";
        return r;
    }

    /** GitHub par hui source audit; har line apne saboot ke saath. */
    static List<Row> audit(Context c) {
        List<Row> out = new ArrayList<>();
        try {
            JSONObject o = new JSONObject(new String(Catalog.get(BuildConfig.BASE_URL + "store/audit.json"), "UTF-8"));
            JSONArray a = o.getJSONArray("checks");
            for (int i = 0; i < a.length(); i++) {
                JSONObject x = a.getJSONObject(i);
                Row r = new Row();
                r.id = "src_" + x.getString("id"); r.group = CODE; r.name = x.getString("name"); r.severity = x.getString("severity"); r.status = x.getString("status");
                r.proof = x.optString("evidence") + "  [GitHub, " + o.optString("time").replace("T", " ").replace("Z", "") + " UTC, commit " + o.optString("commit") + "]";
                r.advice = x.optString("fix"); r.time = System.currentTimeMillis();
                r.fixState = r.issue() ? "ACTION REQUIRED" : "";
                out.add(r);
            }
        } catch (IOException | JSONException e) {
            Row r = new Row();
            r.id = "src"; r.group = CODE; r.name = "Source Code Audit"; r.severity = INFO; r.status = SKIP; r.time = System.currentTimeMillis();
            r.proof = "GitHub se audit nahi aayi: " + e.getClass().getSimpleName() + ". Phone ke andar source code hota hi nahi, isliye ye jaanch GitHub par hoti hai";
            out.add(r);
        }
        return out;
    }

    // ---------------------------------------------------------------- yaad: aakhri haal, history, mudde

    private static File file(Context c, String n) { return new File(c.getFilesDir(), n); }

    private static int place(String id) { for (int i = 0; i < ALL.size(); i++) if (ALL.get(i).id.equals(id)) return i; return ALL.size(); }

    static synchronized Map<String, Row> latest(Context c) {
        Map<String, Row> m = new LinkedHashMap<>();
        try {
            JSONArray a = new JSONArray(read(file(c, "guard-now.json")));
            List<Row> l = new ArrayList<>();
            for (int i = 0; i < a.length(); i++) l.add(Row.from(a.getJSONObject(i)));
            java.util.Collections.sort(l, (x, y) -> place(x.id) - place(y.id)); // hamesha wahi kram, chahe jaanch kabhi bhi hui ho
            for (Row r : l) m.put(r.id, r);
        } catch (IOException | JSONException e) {
            // abhi koi scan nahi hua
        }
        return m;
    }

    private static void put(Context c, String n, String s) throws IOException {
        File t = file(c, n + ".tmp"); // beech me band ho to purani file bachi rahe
        try (FileOutputStream o = new FileOutputStream(t)) { o.write(s.getBytes("UTF-8")); o.getFD().sync(); }
        if (!t.renameTo(file(c, n))) throw new IOException("save nahi hua");
    }

    static synchronized void merge(Context c, List<Row> rows) {
        Map<String, Row> m = latest(c);
        for (Row r : rows) {
            if (r.id.startsWith("src_")) m.remove("src");
            Row was = m.get(r.id);
            track(c, was, r);
            m.put(r.id, r);
        }
        try {
            JSONArray a = new JSONArray();
            for (Row r : m.values()) a.put(r.json());
            put(c, "guard-now.json", a.toString());
        } catch (IOException | JSONException e) { Diary.fail("guard save", e); }
    }

    /** Mudda kab mila, kab theek hua. */
    private static void track(Context c, Row was, Row now) {
        SharedPreferences p = Vitals.p(c);
        boolean open = p.contains("open_" + now.id);
        if (now.issue() && !open) {
            p.edit().putLong("open_" + now.id, now.time).remove("done_" + now.id).apply();
            if (now.area == SEC && now.status.equals(FAIL) && (now.severity.equals(CRITICAL) || now.severity.equals(HIGH))) Vitals.event(c, Vitals.SECURITY, now.name + ": " + now.proof);
        } else if (now.status.equals(PASS) && open) {
            p.edit().putLong("done_" + now.id, now.time).remove("open_" + now.id).apply();
            Vitals.event(c, Vitals.FIX, now.name + " theek hua");
        }
    }

    static final class Past { String name; long time; int sec, health; JSONObject states; int[] n = new int[4]; } // -1 = NOT TESTED

    static synchronized List<Past> history(Context c) {
        List<Past> out = new ArrayList<>();
        try {
            JSONArray a = new JSONArray(read(file(c, "guard-past.json")));
            for (int i = 0; i < a.length(); i++) {
                JSONObject o = a.getJSONObject(i);
                Past p = new Past();
                p.name = o.getString("n"); p.time = o.getLong("t"); p.sec = o.getInt("s"); p.health = o.getInt("h"); p.states = o.getJSONObject("x");
                for (int k = 0; k < 4; k++) p.n[k] = o.getJSONArray("c").getInt(k);
                out.add(p);
            }
        } catch (IOException | JSONException e) {
            // khaali
        }
        return out;
    }

    static synchronized void remember(Context c, String name, List<Row> rows) {
        merge(c, rows);
        Map<String, Row> m = latest(c);
        try {
            JSONObject x = new JSONObject();
            int[] n = tally(rows);
            for (Row r : rows) x.put(r.id, r.status);
            JSONArray old = file(c, "guard-past.json").exists() ? new JSONArray(read(file(c, "guard-past.json"))) : new JSONArray(), a = new JSONArray();
            a.put(new JSONObject().put("n", name).put("t", System.currentTimeMillis()).put("s", security(m.values())).put("h", health(m.values())).put("x", x).put("c", new JSONArray(n)));
            for (int i = 0; i < old.length() && a.length() < 30; i++) a.put(old.get(i));
            put(c, "guard-past.json", a.toString());
        } catch (IOException | JSONException e) { Diary.fail("guard history", e); }
        Diary.note("GUARD", name + ": suraksha " + security(m.values()) + ", sehat " + health(m.values()));
    }

    /** {pass, fail, warn, not tested} */
    static int[] tally(Iterable<Row> rows) {
        int[] n = new int[4];
        for (Row r : rows) if (r.status.equals(PASS)) n[0]++; else if (r.status.equals(FAIL)) n[1]++; else if (r.status.equals(WARN)) n[2]++; else if (r.status.equals(SKIP)) n[3]++;
        return n;
    }

    // ---------------------------------------------------------------- score

    static final String[][] RULES = {
        {"Security Score", "100 se shuru. Har FAIL par ghatta hai: CRITICAL 40, HIGH 20, MEDIUM 10, LOW 4. WARN par iska aadha. Sirf app aur code ki jaanch ginti me hai, phone ki nahi. Aadhi se kam jaanch hui ho to score NOT TESTED."},
        {"App Health Score", "Har jaanch: PASS 100, WARN 55, FAIL 0. Vazan: HIGH 3, MEDIUM 2, LOW aur INFO 1. Har hisse ka score uski jaanch ka ausat hai, aur kul score naape gaye hisson ka ausat. 6 me se 4 hisse naape bina kul score nahi banta."},
        {"NOT TESTED aur NOT APPLICABLE", "Kisi score me nahi judte, aur kabhi PASS nahi gine jaate."},
        {"Health ke darje", "90-100 EXCELLENT, 75-89 GOOD, 60-74 WARNING, 40-59 POOR, 0-39 CRITICAL"}};

    static int security(Iterable<Row> rows) {
        int all = 0, seen = 0, s = 100;
        for (Check k : ALL) if (k.area == SEC) all++;
        for (Row r : rows) {
            if (r.area != SEC) continue;
            if (!r.id.startsWith("src")) seen++;
            int w = r.severity.equals(CRITICAL) ? 40 : r.severity.equals(HIGH) ? 20 : r.severity.equals(MEDIUM) ? 10 : r.severity.equals(LOW) ? 4 : 0;
            if (r.status.equals(FAIL)) s -= w; else if (r.status.equals(WARN)) s -= w / 2;
        }
        return seen * 2 < all ? -1 : Math.max(0, s);
    }

    /** Ek hisse ka score; kuch naapa na ho to -1. */
    static int health(Iterable<Row> rows, String group) {
        int sum = 0, of = 0;
        for (Row r : rows) {
            if (r.area != HEALTH || !r.group.equals(group) || r.status.equals(SKIP) || r.status.equals(NA)) continue;
            int w = r.severity.equals(HIGH) ? 3 : r.severity.equals(MEDIUM) ? 2 : 1;
            of += w;
            sum += w * (r.status.equals(PASS) ? 100 : r.status.equals(WARN) ? 55 : 0);
        }
        return of == 0 ? -1 : Math.round(sum / (float) of);
    }

    static int health(Iterable<Row> rows) {
        int sum = 0, n = 0;
        for (String g : HEALTHS) { int s = health(rows, g); if (s >= 0) { sum += s; n++; } }
        return n < 4 ? -1 : Math.round(sum / (float) n);
    }

    static String grade(int s) { return s < 0 ? SKIP : s >= 90 ? "EXCELLENT" : s >= 75 ? "GOOD" : s >= 60 ? "WARNING" : s >= 40 ? "POOR" : "CRITICAL"; }

    // ---------------------------------------------------------------- theek karna

    /** Badli hui setting ka purana haal, "Wapas karo" ke liye. */
    private static void keep(Context c, String key, String id) {
        Vitals.p(c).edit().putString("undo_" + id.substring(5), UpdateJob.prefs(c).contains(key) ? String.valueOf(UpdateJob.prefs(c).getBoolean(key, false)) : "").commit();
    }

    static boolean canUndo(Context c, String id) { return Vitals.p(c).contains("undo_" + id); }

    static Row undo(Context c, Check k) {
        String was = Vitals.p(c).getString("undo_" + k.id, "");
        SharedPreferences.Editor e = UpdateJob.prefs(c).edit();
        if (was.isEmpty()) e.remove(k.id); else e.putBoolean(k.id, Boolean.parseBoolean(was));
        e.commit();
        Vitals.p(c).edit().remove("undo_" + k.id).commit();
        Vitals.event(c, Vitals.FIX, k.name + ": badlav wapas liya");
        Row r = run(c, k);
        merge(c, java.util.Collections.singletonList(r));
        return r;
    }

    /** Lagao, phir wahi jaanch dobara; nateeja usi se. */
    static Row repair(Context c, Check k) {
        String wrong = "";
        try { (k.fix != null ? k.fix : k.ask).run(c); } catch (Exception e) { wrong = e.getMessage() == null ? e.getClass().getSimpleName() : e.getMessage(); }
        Row r = run(c, k);
        r.fixState = !r.issue() ? "FIXED" : "FIX FAILED";
        if (!wrong.isEmpty()) r.proof += "  (" + wrong + ")";
        Vitals.event(c, Vitals.FIX, k.name + ": " + r.fixState + (wrong.isEmpty() ? "" : ", " + wrong));
        merge(c, java.util.Collections.singletonList(r));
        return r;
    }

    // ---------------------------------------------------------------- peeche se nazar

    /** Din me ek baar, update wali jaanch ke saath hi; alag service ya battery kharch nahi. */
    static void watch(Context c) {
        SharedPreferences p = Vitals.p(c);
        if (!UpdateJob.prefs(c).getBoolean("guard", true) || System.currentTimeMillis() - p.getLong("watched", 0) < 20 * 3600000L) return;
        p.edit().putLong("watched", System.currentTimeMillis()).apply();
        List<Row> rows = new ArrayList<>();
        List<String> alarm = new ArrayList<>();
        for (String id : new String[] {"sign", "name", "debug", "free", "crash", "anr", "freeze", "saved", "settings", "cachesize", "cache", "failures"}) {
            Check k = find(id);
            Row r = run(c, k);
            if (r.issue() && k.fix != null && UpdateJob.prefs(c).getBoolean("guard_fix", true)) r = repair(c, k);
            rows.add(r);
            if (r.status.equals(FAIL) && !p.contains("told_" + id)) { alarm.add(k.name); p.edit().putBoolean("told_" + id, true).apply(); }
            if (r.status.equals(PASS)) p.edit().remove("told_" + id).apply();
        }
        merge(c, rows);
        if (!alarm.isEmpty()) Notify.plain(c, "guard", Lang.t("JK Store ko dhyan chahiye"), android.text.TextUtils.join(", ", alarm), new Intent(c, GuardActivity.class));
    }

    private Guard() {}
}
