package com.jk.player;

import java.net.MalformedURLException;
import java.net.URL;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Pattern;

public final class M3u {
    public static final class Channel {
        public final String name, group, url, tvgId;
        Channel(String name, String group, String url, String tvgId) { this.name = name; this.group = group; this.url = url; this.tvgId = tvgId; }
    }

    private static final Pattern ABSOLUTE = Pattern.compile("(?i)^[a-z][a-z0-9+.\\-]*://.*");

    /** Ghani real IPTV link ma password/characters hoy chhe je java.net.URI strict rite reject kare chhe.
        java.net.URL vadhare lenient chhe, etle URI ni jagya e aa vaparyu chhe. */
    private static String resolve(String source, String line) {
        if (ABSOLUTE.matcher(line).matches()) return line; // pehle thi j http(s)://, rtmp:// vagere
        try {
            return new URL(new URL(source), line).toString();
        } catch (MalformedURLException e) {
            return null;
        }
    }

    private static String attr(String line, String key) {
        int i = line.indexOf(key + "=\"");
        if (i < 0) return null;
        int start = i + key.length() + 2;
        int end = line.indexOf('"', start);
        return end > start ? line.substring(start, end) : (end == start ? "" : null);
    }

    public static List<Channel> parse(String text, String source) {
        List<Channel> out = new ArrayList<>();
        // Aa list nathi, sidho stream che: ek channel tarike chalavo
        if (text.contains("#EXT-X-TARGETDURATION") || text.contains("#EXT-X-STREAM-INF")) {
            out.add(new Channel("Live", "Other", source, null));
            return out;
        }
        String name = null, group = "Other", tvgId = null;
        for (String raw : text.split("\r\n|\r|\n")) {
            String line = raw.replace("\uFEFF", "").trim();
            if (line.startsWith("#EXTINF")) {
                String g = attr(line, "group-title");
                if (g != null) group = g;
                String id = attr(line, "tvg-id");
                if (id == null) id = attr(line, "tvg-name");
                tvgId = id;
                boolean quoted = false;
                for (int i = 0; i < line.length(); i++) {
                    char c = line.charAt(i);
                    if (c == '"') quoted = !quoted;
                    else if (c == ',' && !quoted) { name = line.substring(i + 1).trim(); break; }
                }
            } else if (!line.isEmpty() && !line.startsWith("#")) {
                String url = resolve(source, line);
                if (url != null && url.toLowerCase(java.util.Locale.ROOT).startsWith("http"))
                    out.add(new Channel(name == null || name.isEmpty() ? "Channel " + (out.size() + 1) : name, group, url, tvgId));
                name = null;
                group = "Other";
                tvgId = null;
            }
        }
        return out;
    }
}
