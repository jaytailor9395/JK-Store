package com.jk.store;

import android.app.Activity;
import android.net.Uri;
import android.os.Bundle;

/** Bahar se aaya link (QR ya website): jkstore://app?id=package. Sirf us app ka page khulta hai, install khud nahi hoti. */
public final class LinkActivity extends Activity {
    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        Uri u = getIntent().getData();
        String id = u != null && u.isHierarchical() ? u.getQueryParameter("id") : null;
        JumpActivity.go(this, id != null && id.matches("[A-Za-z0-9_.]{1,200}") ? "app:" + id : "home");
        finish();
    }
}
