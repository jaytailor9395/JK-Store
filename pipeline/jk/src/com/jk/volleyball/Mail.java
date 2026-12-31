package com.jk.volleyball;
import android.app.job.*; import android.content.*; import org.json.*; import java.util.*;
/** About every 15 minutes (Android decides exactly when) looks whether a friend or the clan has written, and shows a notification. */
public class Mail extends JobService {
  volatile boolean stop=false;
  public boolean onStartJob(final JobParameters p){
    final JobService me=this; stop=false;
    new Thread(new Runnable(){ public void run(){ String r; try{ r=look(me); }catch(Throwable t){ r="failed "+t; } android.util.Log.i("godot","JKMAIL "+r); if(!stop) me.jobFinished(p,false); } }).start();
    return true;
  }
  public boolean onStopJob(JobParameters p){ stop=true; return false; }
  static String look(Context c) throws Exception {
    if(JK.front) return "open";
    SharedPreferences sp=JK.sp(c); JSONObject o=new JSONObject(sp.getString("mail","{}")); if(!o.optBoolean("on",false)) return "off";
    String told=sp.getString("told",""); HashSet seen=new HashSet(Arrays.asList((told+","+o.optString("seen","")).split(","))); List L=null; String why="";
    for(int i=0;i<Post.HOSTS.length;i++) try{ List q=Post.fetch(Post.HOSTS[i],o); if(L==null) L=new ArrayList(); L.addAll(q); }catch(Exception e){ why+=" "+e; } // every server may know something the others missed
    if(L==null) return "no net "+why;
    long now=System.currentTimeMillis()/1000; List N=Post.sort(L,o,seen,now); StringBuilder t=new StringBuilder(told); int shown=0;
    for(int i=0;i<N.size();i++){ String[] n=(String[])N.get(i); t.append(t.length()>0?",":"").append(n[3]); if(n[0].length()>0&&shown++<5) JK.show(c,1000+(n[3].hashCode()&0xffff),n[0],n[1],n[2].length()>0?n[2]:null); /* its own number: a new one never replaces an unread one */ }
    String s=t.toString(); if(s.length()>4000) s=s.substring(s.indexOf(',',s.length()-3000)+1); sp.edit().putString("told",s).commit(); return "letters "+L.size()+", new "+N.size()+why;
  }
}
