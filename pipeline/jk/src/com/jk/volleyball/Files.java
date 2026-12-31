package com.jk.volleyball;
import android.content.*; import android.database.*; import android.net.*; import android.os.*; import java.io.*;
/** Hands one shared picture to the app the player picked. Only the share folder, only for reading. */
public class Files extends ContentProvider {
  File f(Uri u) throws FileNotFoundException { String n=new File(u.getLastPathSegment()).getName(); File x=new File(new File(getContext().getFilesDir(),"share"),n); if(!x.isFile()) throw new FileNotFoundException(n); return x; }
  public boolean onCreate(){ Life.watch(getContext()); return true; }
  public String getType(Uri u){ String s=""+u; return s.endsWith(".mp4")?"video/mp4":s.endsWith(".gif")?"image/gif":s.endsWith(".png")?"image/png":"application/octet-stream"; }
  public ParcelFileDescriptor openFile(Uri u,String m) throws FileNotFoundException { return ParcelFileDescriptor.open(f(u),0x10000000); }
  public Cursor query(Uri u,String[] p,String s,String[] a,String o){
    try{ File x=f(u); if(p==null) p=new String[]{"_display_name","_size"}; MatrixCursor c=new MatrixCursor(p,1); Object[] r=new Object[p.length]; for(int i=0;i<p.length;i++) r[i]=p[i].equals("_size")?(Object)Long.valueOf(x.length()):p[i].equals("_display_name")?x.getName():null; c.addRow(r); return c; }catch(Exception e){ return null; }
  }
  public Uri insert(Uri u,ContentValues v){ return null; }
  public int delete(Uri u,String s,String[] a){ return 0; }
  public int update(Uri u,ContentValues v,String s,String[] a){ return 0; }
}
