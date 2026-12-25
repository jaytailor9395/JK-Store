package com.jk.store;

/** हिन्दी ya ગુજરાતી me bola naam angrezi akshar me: "क्रिकेट" -> "kriket". Phir search ki spelling samajh kaam karti hai. */
final class Translit {
    private static final String[] CONS = {"k", "kh", "g", "gh", "n", "ch", "chh", "j", "jh", "n", "t", "th", "d", "dh", "n", "t", "th", "d", "dh", "n", "n", "p", "f", "b", "bh", "m", "y", "r", "r", "l", "l", "l", "v", "sh", "sh", "s", "h"};
    private static final String[] VOW = {"a", "aa", "i", "ee", "u", "oo", "ri", "", "e", "e", "e", "ai", "o", "o", "o", "au"};
    private static final String[] SIGN = {"a", "i", "ee", "u", "oo", "ri", "ri", "e", "e", "e", "ai", "o", "o", "o", "au"};

    static boolean indian(String s) {
        for (int i = 0; i < s.length(); i++) if (s.charAt(i) >= 0x900 && s.charAt(i) < 0xB00) return true;
        return false;
    }

    static String latin(String s) {
        StringBuilder o = new StringBuilder();
        for (int i = 0; i < s.length(); i++) {
            int c = s.charAt(i);
            if (c >= 0xA80 && c < 0xB00) c -= 0x180; // Gujarati ka khaka Devanagari jaisa hi hai
            if (c < 0x900 || c >= 0x980) { o.append((char) c); continue; }
            if (c >= 0x958 && c <= 0x95F) { o.append(new String[] {"k", "kh", "g", "z", "d", "dh", "f", "y"}[c - 0x958]); continue; }
            if (c >= 0x905 && c <= 0x914) o.append(VOW[c - 0x905]);
            else if (c == 0x901 || c == 0x902) o.append("n");
            else if (c >= 0x966 && c <= 0x96F) o.append((char) ('0' + c - 0x966));
            else if (c >= 0x93E && c <= 0x94C) o.append(SIGN[c - 0x93E]);
            else if (c >= 0x915 && c <= 0x939) {
                o.append(CONS[c - 0x915]);
                int n = i + 1 < s.length() ? s.charAt(i + 1) : ' ';
                if (n >= 0xA80 && n < 0xB00) n -= 0x180;
                boolean word = n >= 0x900 && n < 0x980; // shabd ke ant me "a" nahi bolte
                if (word && !(n >= 0x93C && n <= 0x94D)) o.append("a");
            }
        }
        return o.toString();
    }

    /** Kaan ko ek jaisa lagne wale akshar ek: "cricket" aur "kriket" dono "kriket". */
    static String key(String s) {
        s = s.toLowerCase(java.util.Locale.ROOT).replaceAll("[^a-z0-9]", "").replace("ck", "k").replace("ch", "C").replace("c", "k").replace("C", "ch").replace("q", "k").replace("x", "ks")
                .replace("ph", "f").replace("oo", "u").replace("ee", "i").replace("ea", "i").replace("wh", "v").replace("w", "v").replace("z", "j").replace("y", "i").replace("aa", "a");
        return s.replaceAll("(.)\\1", "$1");
    }

    /** Bole hue ke sabse paas wali app ya category; bahut door ho to khaali. */
    static String best(String said) {
        String q = key(latin(said)), out = "";
        int low = q.length() < 4 ? 1 : q.length() < 7 ? 2 : 3;
        for (App a : Catalog.apps) {
            java.util.List<String> all = new java.util.ArrayList<>(java.util.Arrays.asList(a.name.split("\\s+")));
            all.add(a.name);
            all.add(a.category);
            for (String w : all) {
                int d = Shelf.distance(q, key(w));
                if (d < low) { low = d; out = w.equals(a.category) ? a.category : a.name; }
            }
        }
        return out;
    }

    private Translit() {}
}
