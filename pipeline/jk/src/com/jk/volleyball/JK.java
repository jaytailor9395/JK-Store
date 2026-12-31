package com.jk.volleyball;
import android.app.*; import android.content.*; import android.net.*; import android.os.*; import android.appwidget.*; import android.widget.*; import android.provider.*; import java.io.*; import java.net.*; import java.util.*; import org.json.*;
/** Small helper called from the game: share, gallery, reminders, home-screen widget, invite links. */
public class JK {
  static SharedPreferences sp(Context c){ return c.getSharedPreferences("jk",0); }
  static void copy(InputStream i, OutputStream o) throws IOException { byte[] b=new byte[65536]; int n; while((n=i.read(b))>0) o.write(b,0,n); i.close(); o.close(); }
  static int rid(Context c,String n,String t){ int i=c.getResources().getIdentifier(n,t,c.getPackageName()); return i!=0?i:c.getResources().getIdentifier(n,t,"com.godot.game"); } // the resource table keeps the engine's own package name
  static Uri uri(Context c,String path){ return Uri.parse("content://"+c.getPackageName()+".files/"+Uri.encode(new File(path).getName())); }
  static String top="60";
  /** The fastest picture rate of this screen at its present size, and asks the phone to use it (or the plain one, to save battery). */
  public static String rate(final Activity a,final boolean fast){
    try{
      android.view.Display d=a.getWindowManager().getDefaultDisplay(); android.view.Display.Mode m=d.getMode(),best=m,calm=m;
      for(android.view.Display.Mode x:d.getSupportedModes()) if(x.getPhysicalWidth()==m.getPhysicalWidth()&&x.getPhysicalHeight()==m.getPhysicalHeight()){ float r=x.getRefreshRate(); if(r>best.getRefreshRate()&&r<=121f||best.getRefreshRate()>121f&&r<=121f) best=x; if(Math.abs(r-60f)<Math.abs(calm.getRefreshRate()-60f)) calm=x; }
      top=""+Math.round(best.getRefreshRate()); final android.view.Display.Mode w=fast?best:calm;
      a.runOnUiThread(new Runnable(){ public void run(){ try{ android.view.WindowManager.LayoutParams p=a.getWindow().getAttributes(); if(p.preferredDisplayModeId!=w.getModeId()){ p.preferredDisplayModeId=w.getModeId(); p.preferredRefreshRate=w.getRefreshRate(); a.getWindow().setAttributes(p); } }catch(Throwable t){} } });
      return top;
    }catch(Throwable t){ return "0"; }
  }
  public static String share(Activity a,String path,String mime,String text){
    try{
      Uri u=uri(a,path); Intent i=new Intent("android.intent.action.SEND"); i.setType(mime); i.putExtra("android.intent.extra.STREAM",u); i.putExtra("android.intent.extra.TEXT",text); i.setClipData(ClipData.newRawUri("",u)); i.addFlags(1);
      Intent ch=Intent.createChooser(i,null); ch.addFlags(1); a.startActivity(ch); return "ok";
    }catch(Throwable t){ return ""+t; }
  }
  public static String save(Activity a,String path,String name,String mime){
    try{
      if(Build.VERSION.SDK_INT<29) return "old";
      ContentValues v=new ContentValues(); v.put("_display_name",name); v.put("mime_type",mime); boolean vid=mime.startsWith("video/"); v.put("relative_path",vid?"Movies/JK Volleyball":"Pictures/JK Volleyball"); ContentResolver r=a.getContentResolver(); Uri u=r.insert(Uri.parse(vid?"content://media/external/video/media":"content://media/external/images/media"),v); copy(new FileInputStream(path),r.openOutputStream(u)); return "ok";
    }catch(Throwable t){ return ""+t; }
  }
  public static String link(Activity a){
    try{ Intent i=a.getIntent(); String s=i.getDataString(); if(s==null) return ""; i.setData(null); return s; }catch(Throwable t){ return ""; }
  }
  public static String ip(Activity a){
    try{
      String best=""; Enumeration e=NetworkInterface.getNetworkInterfaces();
      while(e.hasMoreElements()){ NetworkInterface n=(NetworkInterface)e.nextElement(); if(!n.isUp()||n.isLoopback()) continue; Enumeration q=n.getInetAddresses();
        while(q.hasMoreElements()){ InetAddress d=(InetAddress)q.nextElement(); if(d instanceof Inet4Address){ String s=d.getHostAddress(); String m=n.getName(); if(m.startsWith("wlan")||m.startsWith("ap")||m.startsWith("swlan")) return s; best=s; } } }
      return best;
    }catch(Throwable t){ return ""; }
  }
  static android.net.wifi.WifiManager.MulticastLock ml;
  public static void lan(Activity a,boolean on){ // lets the phone hear "is there a room?" calls on the same WiFi
    try{ if(ml==null){ ml=((android.net.wifi.WifiManager)a.getApplicationContext().getSystemService("wifi")).createMulticastLock("jkvb"); ml.setReferenceCounted(false); } if(on) ml.acquire(); else ml.release(); }catch(Throwable t){}
  }
  // ---------- patches: only a file signed with this very app's own key is accepted
  public static String check(Activity a,String data,String sig){
    try{
      android.content.pm.PackageManager m=a.getPackageManager(); android.content.pm.Signature[] s=Build.VERSION.SDK_INT>=28?m.getPackageInfo(a.getPackageName(),0x08000000).signingInfo.getApkContentsSigners():m.getPackageInfo(a.getPackageName(),64).signatures;
      byte[] b=android.util.Base64.decode(sig,0);
      for(int i=0;i<s.length;i++){
        java.security.PublicKey k=java.security.cert.CertificateFactory.getInstance("X.509").generateCertificate(new ByteArrayInputStream(s[i].toByteArray())).getPublicKey();
        java.security.Signature v=java.security.Signature.getInstance(k.getAlgorithm().startsWith("EC")?"SHA256withECDSA":"SHA256withRSA"); v.initVerify(k); v.update(data.getBytes("UTF-8")); if(v.verify(b)) return "ok";
      }
      return "no";
    }catch(Throwable t){ return ""+t; }
  }
  public static String from(Activity a){ try{ String s=a.getPackageManager().getInstallerPackageName(a.getPackageName()); return s==null?"":s; }catch(Throwable t){ return ""; } }
  public static String pkg(Activity a){ return a.getPackageName(); }
  // ---------- the other JK games on this phone, and our own card for them and for JK Store
  static final String[] GAMES={"com.jk.cricket","com.jk.ludo","com.jk.cargame"};
  public static String others(Activity a){
    try{
      JSONArray o=new JSONArray(); android.content.pm.PackageManager m=a.getPackageManager();
      for(int i=0;i<GAMES.length;i++){
        JSONObject x=new JSONObject(); x.put("pkg",GAMES[i]); boolean on=false;
        try{ m.getPackageInfo(GAMES[i],0); on=true; }catch(Throwable t){}
        x.put("on",on);
        if(on) try{ android.database.Cursor c=a.getContentResolver().query(Uri.parse("content://"+GAMES[i]+".jk/profile"),null,null,null,null); if(c!=null){ if(c.moveToFirst()){ String j=c.getString(0); if(j!=null&&j.length()<60000) x.put("card",new JSONObject(j)); } c.close(); } }catch(Throwable t){}
        o.put(x);
      }
      return o.toString();
    }catch(Throwable t){ return "[]"; }
  }
  public static void card(Activity a,String json){ try{ sp(a).edit().putString("card",json).commit(); }catch(Throwable t){} }
  // ---------- messages from friends while the game is closed
  static volatile boolean front=false;
  public static void front(boolean on){ front=on; }
  public static void mail(Activity a,String json){
    try{
      sp(a).edit().putString("mail",json).commit(); android.app.job.JobScheduler j=(android.app.job.JobScheduler)a.getSystemService("jobscheduler"); boolean on=new JSONObject(json).optBoolean("on",false);
      if(!on){ j.cancel(71); return; }
      boolean have=false; Iterator q=j.getAllPendingJobs().iterator(); while(q.hasNext()) if(((android.app.job.JobInfo)q.next()).getId()==71) have=true;
      if(!have) j.schedule(new android.app.job.JobInfo.Builder(71,new ComponentName(a,Mail.class)).setPeriodic(900000L).setRequiredNetworkType(1).setPersisted(true).build());
    }catch(Throwable t){}
  }
  public static String mailed(Activity a){ try{ String s=sp(a).getString("told",""); return s==null?"":s; }catch(Throwable t){ return ""; } }
  // ---------- reminders made on the phone
  static PendingIntent pi(Context c,int id,String title,String text,long every){
    Intent i=new Intent(c,Remind.class); i.setAction("jk.remind."+id); i.putExtra("id",id); i.putExtra("title",title); i.putExtra("text",text); i.putExtra("every",every); return PendingIntent.getBroadcast(c,id,i,0x08000000|0x04000000);
  }
  public static void remind(Activity a,int id,String title,String text,int inSec,boolean daily){
    try{ long at=System.currentTimeMillis()+inSec*1000L; sp(a).edit().putString("r"+id,at+"|"+(daily?86400000L:0L)+"|"+title+"|"+text).commit(); arm(a,id,at,daily?86400000L:0L,title,text); }catch(Throwable t){}
  }
  static void arm(Context c,int id,long at,long every,String title,String text){
    AlarmManager m=(AlarmManager)c.getSystemService("alarm"); if(every>0) m.setInexactRepeating(0,at,every,pi(c,id,title,text,every)); else m.set(0,at,pi(c,id,title,text,0));
  }
  public static void unremind(Activity a,int id){ try{ sp(a).edit().remove("r"+id).commit(); ((AlarmManager)a.getSystemService("alarm")).cancel(pi(a,id,"","",0)); }catch(Throwable t){} }
  static void rearm(Context c){ // after the phone restarts
    for(int id=1;id<10;id++) try{ String s=sp(c).getString("r"+id,null); if(s==null) continue; String[] p=s.split("\\|",4); long at=Long.parseLong(p[0]); long ev=Long.parseLong(p[1]); long now=System.currentTimeMillis(); if(at<now){ if(ev==0) continue; while(at<now) at+=ev; } arm(c,id,at,ev,p[2],p[3]); }catch(Throwable t){}
  }
  static void show(Context c,int id,String title,String text){ show(c,id,title,text,null); }
  static void show(Context c,int id,String title,String text,String link){
    NotificationManager m=(NotificationManager)c.getSystemService("notification"); Notification.Builder b;
    if(Build.VERSION.SDK_INT>=26){ m.createNotificationChannel(new NotificationChannel("jk","JK Volleyball",3)); b=new Notification.Builder(c,"jk"); } else b=new Notification.Builder(c);
    Intent o=c.getPackageManager().getLaunchIntentForPackage(c.getPackageName()); if(link!=null){ o=new Intent("android.intent.action.VIEW",Uri.parse(link)); o.setPackage(c.getPackageName()); o.addFlags(0x10000000); }
    b.setSmallIcon(rid(c,"jk_ball","drawable")).setContentTitle(title).setContentText(text).setAutoCancel(true).setContentIntent(PendingIntent.getActivity(c,id,o,0x08000000|0x04000000)); m.notify(id,b.build());
  }
  // ---------- home-screen widget
  public static void widget(Activity a,String json){
    try{ sp(a).edit().putString("w",json).commit(); draw(a); }catch(Throwable t){}
  }
  static RemoteViews view(Context c){
    RemoteViews v=new RemoteViews(c.getPackageName(),rid(c,"jk_widget","layout"));
    String[] k={"a","b","s","l","h"}; String[] d={"JK Volleyball","","-","",""};
    try{ JSONObject j=new JSONObject(sp(c).getString("w","{}")); for(int i=0;i<k.length;i++) d[i]=j.optString(k[i],d[i]); }catch(Throwable t){}
    for(int i=0;i<k.length;i++) v.setTextViewText(rid(c,"jk_"+k[i],"id"),d[i]);
    Intent o=c.getPackageManager().getLaunchIntentForPackage(c.getPackageName()); v.setOnClickPendingIntent(rid(c,"jk_root","id"),PendingIntent.getActivity(c,77,o,0x08000000|0x04000000)); return v;
  }
  static void draw(Context c){
    AppWidgetManager m=AppWidgetManager.getInstance(c); int[] ids=m.getAppWidgetIds(new ComponentName(c,Score.class)); if(ids==null||ids.length==0) return;
    m.updateAppWidget(ids,view(c));
  }
  static String pr="";
  /** test build only: puts the widget on top of the game so a screenshot shows it, and reports any error */
  public static void probe(final Activity a){
    a.runOnUiThread(new Runnable(){ public void run(){ try{ android.view.View w=view(a).apply(a,null); a.addContentView(w,new android.widget.FrameLayout.LayoutParams(600,190)); pr="widget ok"; }catch(Throwable t){ pr="widget "+t; } try{ show(a,9,"JK Volleyball","probe"); pr+=" note ok"; }catch(Throwable t){ pr+=" note "+t; } } });
  }
  public static String probed(){ return pr; }
}
