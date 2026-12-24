package com.jk.store;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;

/** Widget aur icon ke shortcut se seedha sahi jagah. Doosri apps ise nahi khol sakti. */
public final class JumpActivity extends Activity {
    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        String to = getIntent().getStringExtra("to");
        go(this, to == null ? "home" : to);
        finish();
    }

    static void go(Activity a, String to) {
        MainActivity.jump = to;
        a.startActivity(new Intent(a, MainActivity.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP | Intent.FLAG_ACTIVITY_SINGLE_TOP));
    }
}
