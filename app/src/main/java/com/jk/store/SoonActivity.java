package com.jk.store;

import android.view.Gravity;
import android.widget.LinearLayout;
import android.widget.TextView;

/** Jo cheezein server (Firebase) judne ke baad khulengi. */
public final class SoonActivity extends PageActivity {
    private static final String[][] LIST = {
        {"Rating aur review", "Apps ko star do aur apni baat likho"}, {"App se sawal-jawab", "App ke page par poocho, JK jawab dega"},
        {"App maango aur vote karo", "Jo app chahiye uska naam do, sabse zyada vote wali pehle"}, {"JK se seedhi chat", "App ke andar hi baat"},
        {"Developer ko follow karo", "Uski nayi app aate hi khabar"}, {"Leaderboard", "Dekho sabse aage kaun hai"},
        {"Dost ko laane ka inaam", "Dost JK Store lagaye to dono ko points"}, {"Turant notification", "Naya version aate hi, usi second"},
        {"Login aur sync", "Naye phone par list, points aur saved apps wapas"}};
    private static final int[] ICONS = {R.drawable.ic_heart, R.drawable.ic_help, R.drawable.ic_apps, R.drawable.ic_c_chat, R.drawable.ic_person, R.drawable.ic_chart, R.drawable.ic_gift, R.drawable.ic_bell, R.drawable.ic_shield};

    @Override String title() { return "Jaldi aayega"; }

    @Override void render() {
        body.removeAllViews();
        body.addView(text("Ye 9 cheezein server judte hi khulengi. Abhi inme se koi chalu nahi hai.", 15, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 8, 20, 14));
        for (int i = 0; i < LIST.length; i++) {
            LinearLayout r = row(), m = column();
            r.setBackground(box(R.color.surface, 20));
            r.setPadding(dp(14), dp(13), dp(16), dp(13));
            r.addView(bubble(ICONS[i], i, 44), dp(44), dp(44));
            m.addView(text(LIST[i][0], 16, R.color.ink, true));
            m.addView(text(LIST[i][1], 13, R.color.muted, false));
            r.addView(m, lp(0, WRAP, 1, 14, 0, 10, 0));
            TextView s = text("Coming soon", 12, R.color.accent, true);
            s.setGravity(Gravity.CENTER);
            r.addView(s);
            body.addView(r, lp(MATCH, WRAP, 0, 20, 0, 20, 10));
        }
    }
}
