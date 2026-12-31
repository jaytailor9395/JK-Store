package com.jk.volleyball;
import android.app.*; import android.content.*; import android.os.*; import java.util.ArrayList;
/** Android sometimes throws a screen away and builds it again (a new theme colour, right after the phone starts). The engine cannot live through that and closes.
 *  Then the game is opened again at once, by the engine's own small helper process, instead of leaving the player on his home screen. */
public class Life implements Application.ActivityLifecycleCallbacks {
  static int n=0;
  static void watch(Context c){ try{ Context a=c.getApplicationContext(); if(a instanceof Application) ((Application)a).registerActivityLifecycleCallbacks(new Life()); }catch(Throwable t){} }
  public void onActivityCreated(Activity a,Bundle b){
    try{
      if(!a.getClass().getName().endsWith(".GodotApp")||++n<2) return;
      SharedPreferences s=a.getSharedPreferences("jk_life",0); long now=System.currentTimeMillis(),was=0; try{ was=Long.parseLong(s.getString("at","0")); }catch(Exception e){} if(now-was<15000&&now>=was) return; s.edit().putString("at",""+now).commit();
      Intent go=new Intent(a.getIntent()); go.setClassName(a.getPackageName(),"com.godot.game.GodotAppLauncher"); go.addFlags(0x10008000); ArrayList<Intent> l=new ArrayList<Intent>(); l.add(go);
      Intent p=new Intent("jk.again"); p.setClassName(a.getPackageName(),"org.godotengine.godot.utils.ProcessPhoenix"); p.addFlags(0x10000000); p.putParcelableArrayListExtra("phoenix_restart_intents",l); p.putExtra("phoenix_main_process_pid",android.os.Process.myPid()); android.util.Log.i("godot","JKLIFE opened again"); a.startActivity(p);
    }catch(Throwable t){ android.util.Log.i("godot","JKLIFE "+t); }
  }
  public void onActivityStarted(Activity a){} public void onActivityResumed(Activity a){} public void onActivityPaused(Activity a){} public void onActivityStopped(Activity a){} public void onActivitySaveInstanceState(Activity a,Bundle b){} public void onActivityDestroyed(Activity a){}
}
