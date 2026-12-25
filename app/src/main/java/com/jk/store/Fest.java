package com.jk.store;

import android.content.Context;
import android.content.SharedPreferences;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONObject;

/** Kaunsa tahevar chal raha hai: 5 din pehle se 5 din baad tak. Tareekhein 2031 tak app me, sudhaar store/festivals.json se. */
final class Fest {
    /** Settings > Festival ka testing hissa. Sabko dene se pehle false karo. */
    static final boolean TESTING = BuildConfig.DEBUG; // sabko dene wali APK me testing ke hisse nahi dikhte
    static final int AROUND = 5;

    static final String[] ID = {"newyear", "uttarayan", "republic", "eid", "shivratri", "holi", "independence", "rakhi", "janmashtami", "ganesh", "navratri", "dussehra", "diwali", "christmas"};
    static final String[] NAME = {"New Year", "Uttarayan", "Republic Day", "Eid", "Mahashivratri", "Holi", "Independence Day", "Raksha Bandhan", "Janmashtami", "Ganesh Chaturthi", "Navratri", "Dussehra", "Diwali", "Christmas"};
    static final String[] WISH = {"Happy New Year", "Happy Uttarayan", "Happy Republic Day", "Eid Mubarak", "Har Har Mahadev", "Happy Holi", "Happy Independence Day", "Happy Raksha Bandhan", "Jai Shri Krishna", "Ganpati Bappa Morya", "Happy Navratri", "Happy Dussehra", "Happy Diwali", "Merry Christmas"};

    private static final String[] DATES = {
        "christmas 2026-12-25",
        "newyear 2027-01-01", "uttarayan 2027-01-14", "republic 2027-01-26", "eid 2027-03-10", "shivratri 2027-03-06", "holi 2027-03-23", "independence 2027-08-15",
        "rakhi 2027-08-17", "janmashtami 2027-08-25", "ganesh 2027-09-04", "navratri 2027-09-30 2027-10-08", "dussehra 2027-10-09", "diwali 2027-10-29 2027-10-30", "christmas 2027-12-25",
        "newyear 2028-01-01", "uttarayan 2028-01-14", "republic 2028-01-26", "eid 2028-02-27", "shivratri 2028-02-23", "holi 2028-03-11", "independence 2028-08-15",
        "rakhi 2028-08-05", "janmashtami 2028-08-13", "ganesh 2028-08-23", "navratri 2028-09-19 2028-09-26", "dussehra 2028-09-27", "diwali 2028-10-17 2028-10-18", "christmas 2028-12-25",
        "newyear 2029-01-01", "uttarayan 2029-01-14", "republic 2029-01-26", "eid 2029-02-15", "shivratri 2029-02-11", "holi 2029-03-01", "independence 2029-08-15",
        "rakhi 2029-08-23", "janmashtami 2029-09-01", "ganesh 2029-09-11", "navratri 2029-10-08 2029-10-15", "dussehra 2029-10-16", "diwali 2029-11-05 2029-11-06", "christmas 2029-12-25",
        "newyear 2030-01-01", "uttarayan 2030-01-14", "republic 2030-01-26", "eid 2030-02-05", "shivratri 2030-03-02", "holi 2030-03-20", "independence 2030-08-15",
        "rakhi 2030-08-13", "janmashtami 2030-08-21", "ganesh 2030-09-01", "navratri 2030-09-28 2030-10-05", "dussehra 2030-10-06", "diwali 2030-10-26 2030-10-27", "christmas 2030-12-25",
        "newyear 2031-01-01", "uttarayan 2031-01-14", "republic 2031-01-26", "eid 2031-01-25", "shivratri 2031-02-20", "holi 2031-03-09", "independence 2031-08-15",
        "rakhi 2031-08-02", "janmashtami 2031-08-10", "ganesh 2031-09-20", "navratri 2031-10-17 2031-10-24", "dussehra 2031-10-25", "diwali 2031-11-14 2031-11-15", "christmas 2031-12-25",
        "newyear 2032-01-01"
    };

    static final class Day {
        final int id, from, to;
        Day(int id, int from, int to) { this.id = id; this.from = from; this.to = to; }
        /** Kitne din door; 0 = aaj hi hai. */
        int far(int day) { return day < from ? from - day : day > to ? day - to : 0; }
    }

    private static List<Day> built;
    private static volatile List<Day> days = new ArrayList<>();

    private static List<Day> builtIn() {
        if (built != null) return built;
        List<Day> l = new ArrayList<>();
        for (String s : DATES) {
            String[] x = s.split(" ");
            l.add(new Day(id(x[0]), Clock.day(x[1]), Clock.day(x[x.length - 1])));
        }
        return built = l;
    }

    static int id(String s) {
        for (int i = 0; i < ID.length; i++) if (ID[i].equals(s)) return i;
        return -1;
    }

    /** store/festivals.json: usi saal ke usi tahevar ki tareekh badalta hai, ya naye saal jodta hai. */
    static void fix(JSONArray a) {
        List<Day> l = new ArrayList<>(builtIn());
        for (int i = 0; a != null && i < a.length(); i++) {
            JSONObject o = a.optJSONObject(i);
            if (o == null) continue;
            try {
                int id = id(o.optString("id")), from = Clock.day(o.getString("date")), to = o.optString("end").isEmpty() ? from : Clock.day(o.getString("end"));
                if (id < 0 || to < from || to - from > 30) continue;
                String year = Clock.date(from, "yyyy");
                for (int k = l.size() - 1; k >= 0; k--) if (l.get(k).id == id && Clock.date(l.get(k).from, "yyyy").equals(year)) l.remove(k);
                l.add(new Day(id, from, to));
            } catch (Exception e) {
                Diary.fail("festival", e);
            }
        }
        Collections.sort(l, (x, y) -> x.from - y.from);
        days = l;
    }

    static List<Day> all() {
        if (days.isEmpty()) fix(null);
        return days;
    }

    static boolean on(Context c) { return UpdateJob.prefs(c).getBoolean("fest", true); }

    /** Testing me chuni hui tareekh, warna server ki. */
    static int today(Context c) {
        int d = TESTING ? UpdateJob.prefs(c).getInt("fest_date", 0) : 0;
        return d > 0 ? d : Clock.today();
    }

    static boolean testing(Context c) {
        SharedPreferences p = UpdateJob.prefs(c);
        return TESTING && (p.getInt("fest_test", -1) >= 0 || p.getInt("fest_date", 0) > 0);
    }

    /** Us din ka tahevar: do paas-paas hon to jo zyada nazdeek hai, barabar ho to aane wala. */
    static Day at(int day) {
        Day best = null;
        if (day > 0) for (Day d : all()) if (d.far(day) <= AROUND && (best == null || d.far(day) <= best.far(day))) best = d;
        return best;
    }

    /** Abhi kaunsi design, -1 = aam. */
    static int now(Context c) {
        if (!on(c)) return -1;
        int t = TESTING ? UpdateJob.prefs(c).getInt("fest_test", -1) : -1;
        if (t >= 0 && t < ID.length) return t;
        Day d = at(today(c));
        return d == null ? -1 : d.id;
    }

    /** Banner ki doosri line. */
    static String line(Context c, int id) {
        int day = today(c), t = TESTING ? UpdateJob.prefs(c).getInt("fest_test", -1) : -1;
        Day d = t >= 0 ? null : at(day);
        if (d == null || d.id != id) return Lang.t("JK Store ki taraf se shubhkamnayein");
        if (day < d.from) return d.from - day == 1 ? Lang.t("Bas kal hai!") : Lang.f("%d din baaki", d.from - day);
        return Lang.t(day <= d.to ? "Aaj hai! Sabko shubhkamnayein" : "JK Store ki taraf se shubhkamnayein");
    }

    private Fest() {}
}
