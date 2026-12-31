package com.jk.volleyball;
import android.content.*;
public class Remind extends BroadcastReceiver {
  public void onReceive(Context c, Intent i){
    String a=i.getAction(); if(a!=null&&(a.endsWith("BOOT_COMPLETED")||a.endsWith("MY_PACKAGE_REPLACED"))){ JK.rearm(c); return; }
    if(a==null||!a.startsWith("jk.remind.")) return; try{ JK.show(c,i.getIntExtra("id",1),i.getStringExtra("title"),i.getStringExtra("text")); }catch(Throwable t){}
  }
}
