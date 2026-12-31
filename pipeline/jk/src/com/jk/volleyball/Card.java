package com.jk.volleyball;
import android.content.*; import android.database.*; import android.net.*; import android.os.*;
/** Read-only card of this game (level, rank, last matches) for JK Store and the other JK games. Nobody else gets an answer, and nothing can be changed through it. */
public class Card extends ContentProvider {
  static final String[] OK={"com.jk.store","com.jk.store.test","com.jk.cricket","com.jk.ludo","com.jk.cargame"};
  public boolean onCreate(){ return true; }
  public String getType(Uri u){ return "vnd.android.cursor.item/jk-card"; }
  public Cursor query(Uri u,String[] p,String s,String[] a,String o){
    String who=getCallingPackage(); boolean ok=false; for(int i=0;i<OK.length;i++) if(OK[i].equals(who)) ok=true;
    if(!ok||!"profile".equals(u.getLastPathSegment())) return null;
    String j=getContext().getSharedPreferences("jk",0).getString("card",null); MatrixCursor c=new MatrixCursor(new String[]{"json"},1); if(j!=null) c.addRow(new Object[]{j}); return c;
  }
  public Uri insert(Uri u,ContentValues v){ return null; }
  public int delete(Uri u,String s,String[] a){ return 0; }
  public int update(Uri u,ContentValues v,String s,String[] a){ return 0; }
}
