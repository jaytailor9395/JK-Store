package com.jk.kit;
public class M extends android.app.Activity { @Override protected void onResume() { super.onResume(); android.util.Log.i("KIT", "run=" + JKCheck.run(this) + " left=" + JKCheck.left(this)); } }
