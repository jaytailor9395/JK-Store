package com.jk.store;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;

/**
 * Bahar se aaya link (QR, website ya app): jkstore://app?id=package. Sirf us app ka page khulta hai. ?pack=a,b ho to dost ka pack.
 * Ya dost se aayi APK file: jaanch wala page khulta hai. Install dono me user ke dabane par hi.
 */
public final class LinkActivity extends Activity {
    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        Intent i = getIntent();
        Uri u = Intent.ACTION_SEND.equals(i.getAction()) ? (Uri) i.getParcelableExtra(Intent.EXTRA_STREAM) : i.getData();
        if (u != null && "content".equals(u.getScheme())) {
            try {
                ReceiveActivity.waiting = getContentResolver().openFileDescriptor(u, "r");
            } catch (java.io.IOException | RuntimeException e) {
                ReceiveActivity.waiting = null;
            }
            JumpActivity.go(this, "file");
        } else {
            String pack = u != null && "jkstore".equals(u.getScheme()) ? PackActivity.read(u) : null;
            if (pack != null) { JumpActivity.go(this, "pack:" + pack); finish(); return; }
            String id = u != null && u.isHierarchical() && "jkstore".equals(u.getScheme()) ? u.getQueryParameter("id") : null;
            JumpActivity.go(this, id != null && id.matches("[A-Za-z0-9_.]{1,200}") ? "app:" + id : "home");
        }
        finish();
    }
}
