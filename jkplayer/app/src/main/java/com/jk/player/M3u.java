package com.jk.player;

import java.net.URI;
import java.util.ArrayList;
import java.util.List;

public final class M3u {
    public static final class Channel {
        public final String name, group, url;
        Channel(String name, String group, String url) { this.name = name; this.group = group; this.url = url; }
    }

    public static List<Channel> parse(String text, String source) {
        List<Channel> out = new ArrayList<>();
        // Aa list nathi, sidho stream che: ek channel tarike chalavo
        if (text.contains("#EXT-X-TARGETDURATION") || text.contains("#EXT-X-STREAM-INF")) {
            out.add(new Channel("Live", "Other", source));
            return out;
        }
        String name = null, group = "Other";
        for (String raw : text.split("\n")) {
            String line = raw.replace("\uFEFF", "").trim();
            if (line.startsWith("#EXTINF")) {
                int g = line.indexOf("group-title=\"");
                if (g >= 0) {
                    int end = line.indexOf('"', g + 13);
                    if (end > g + 13) group = line.substring(g + 13, end);
                }
                boolean quoted = false;
                for (int i = 0; i < line.length(); i++) {
                    char c = line.charAt(i);
                    if (c == '"') quoted = !quoted;
                    else if (c == ',' && !quoted) { name = line.substring(i + 1).trim(); break; }
                }
            } else if (!line.isEmpty() && !line.startsWith("#")) {
                try {
                    String url = URI.create(source).resolve(line.replace(" ", "%20")).toString();
                    if (url.startsWith("http"))
                        out.add(new Channel(name == null || name.isEmpty() ? "Channel " + (out.size() + 1) : name, group, url));
                } catch (IllegalArgumentException ignored) { }
                name = null;
                group = "Other";
            }
        }
        return out;
    }
}
