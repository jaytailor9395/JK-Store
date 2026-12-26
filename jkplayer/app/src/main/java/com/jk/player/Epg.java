package com.jk.player;

import android.util.Xml;
import org.xmlpull.v1.XmlPullParser;

import java.io.BufferedInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.PushbackInputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.zip.GZIPInputStream;

/** XMLTV (EPG / TV guide) download ane parse. */
public final class Epg {
    public static final class Prog {
        public final long start, stop;
        public final String title;
        Prog(long start, long stop, String title) { this.start = start; this.stop = stop; this.title = title; }
    }

    /** tvg-id -> samay pramane goTHvel programme list. */
    public static Map<String, List<Prog>> fetch(String url, String ua) throws IOException, org.xmlpull.v1.XmlPullParserException {
        HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection();
        c.setConnectTimeout(15000);
        c.setReadTimeout(30000);
        c.setRequestProperty("User-Agent", ua);
        c.setInstanceFollowRedirects(true);
        try {
            if (c.getResponseCode() != 200) throw new IOException("server error " + c.getResponseCode());
            PushbackInputStream pin = new PushbackInputStream(new BufferedInputStream(c.getInputStream()), 2);
            byte[] magic = new byte[2];
            int n = pin.read(magic);
            if (n > 0) pin.unread(magic, 0, n);
            boolean gz = n == 2 && (magic[0] & 0xff) == 0x1f && (magic[1] & 0xff) == 0x8b;
            InputStream in = gz ? new GZIPInputStream(pin) : pin;
            return parse(in);
        } finally {
            c.disconnect();
        }
    }

    private static Map<String, List<Prog>> parse(InputStream in) throws IOException, org.xmlpull.v1.XmlPullParserException {
        Map<String, List<Prog>> out = new HashMap<>();
        XmlPullParser p = Xml.newPullParser();
        p.setInput(in, "UTF-8");
        int ev = p.getEventType();
        String channel = null, title = null;
        long start = 0, stop = 0;
        boolean inProgramme = false, inTitle = false;
        while (ev != XmlPullParser.END_DOCUMENT) {
            if (ev == XmlPullParser.START_TAG) {
                String tag = p.getName();
                if ("programme".equals(tag)) {
                    inProgramme = true;
                    channel = p.getAttributeValue(null, "channel");
                    start = parseTime(p.getAttributeValue(null, "start"));
                    stop = parseTime(p.getAttributeValue(null, "stop"));
                    title = null;
                } else if (inProgramme && "title".equals(tag)) {
                    inTitle = true;
                }
            } else if (ev == XmlPullParser.TEXT && inTitle) {
                title = (title == null ? "" : title) + p.getText();
            } else if (ev == XmlPullParser.END_TAG) {
                String tag = p.getName();
                if ("title".equals(tag)) inTitle = false;
                else if ("programme".equals(tag)) {
                    inProgramme = false;
                    if (channel != null && start > 0 && stop > start) {
                        List<Prog> l = out.get(channel);
                        if (l == null) { l = new ArrayList<>(); out.put(channel, l); }
                        l.add(new Prog(start, stop, title == null ? "" : title.trim()));
                    }
                }
            }
            ev = p.next();
        }
        for (List<Prog> l : out.values()) Collections.sort(l, (a, b) -> Long.compare(a.start, b.start));
        return out;
    }

    private static final String[] PATTERNS = {"yyyyMMddHHmmss Z", "yyyyMMddHHmmss"};

    private static long parseTime(String s) {
        if (s == null) return 0;
        s = s.trim();
        for (String pat : PATTERNS) {
            try { return new SimpleDateFormat(pat, Locale.US).parse(s).getTime(); } catch (ParseException ignored) { }
        }
        return 0;
    }

    /** [have chale chhe, have pachi] - te channel ni list na malse to banne null. */
    public static Prog[] nowNext(List<Prog> list, long now) {
        if (list == null) return new Prog[]{null, null};
        Prog cur = null, next = null;
        for (int i = 0; i < list.size(); i++) {
            Prog pr = list.get(i);
            if (pr.start <= now && now < pr.stop) { cur = pr; next = i + 1 < list.size() ? list.get(i + 1) : null; break; }
            if (pr.start > now) { next = pr; break; }
        }
        return new Prog[]{cur, next};
    }

    private Epg() { }
}
