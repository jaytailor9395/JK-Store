package com.jk.volleyball;
import android.media.*;
import java.nio.ByteBuffer;
// Makes an MP4 out of pictures of the replay, with the phone's own encoder, and puts a piece of crowd sound under it.
public class Vid{
  static MediaCodec c; static MediaMuxer m; static MediaExtractor x; static MediaFormat af; static int vt,at,W,H,fps; static long n; static boolean on; static MediaCodec.BufferInfo bi;
  public static String open(String path,int w,int h,int f,String audio){
    try{
      drop(); W=w; H=h; fps=f; n=0; on=false; vt=at=-1; af=null; bi=new MediaCodec.BufferInfo();
      MediaFormat q=MediaFormat.createVideoFormat("video/avc",w,h); q.setInteger("color-format",0x7F420888); q.setInteger("bitrate",w*h*9); q.setInteger("frame-rate",f); q.setInteger("i-frame-interval",1);
      c=MediaCodec.createEncoderByType("video/avc"); c.configure(q,null,null,1); c.start(); m=new MediaMuxer(path,0);
      if(audio!=null&&audio.length()>0){ x=new MediaExtractor(); x.setDataSource(audio); for(int i=0;i<x.getTrackCount();i++){ MediaFormat t=x.getTrackFormat(i); String k=t.getString("mime"); if(k!=null&&k.startsWith("audio/")){ x.selectTrack(i); af=t; break; } } }
      return "ok";
    }catch(Throwable t){ drop(); return ""+t; }
  }
  public static String frame(byte[] d){ // RGB, three bytes a pixel
    try{
      if(c==null) return "closed"; int i=-1; for(int k=0;k<200&&i<0;k++){ drain(false); i=c.dequeueInputBuffer(10000); } if(i<0) return "busy";
      int cap=c.getInputBuffer(i).capacity(); Image im=c.getInputImage(i); if(im==null) return "no image"; Image.Plane[] p=im.getPlanes(); ByteBuffer y=p[0].getBuffer(),u=p[1].getBuffer(),v=p[2].getBuffer(); int ys=p[0].getRowStride(),yp=p[0].getPixelStride(),us=p[1].getRowStride(),up=p[1].getPixelStride(),vs=p[2].getRowStride(),vp=p[2].getPixelStride();
      for(int r=0;r<H;r++){ int o=r*W*3; int q=r*ys; for(int k=0;k<W;k++,o+=3,q+=yp) y.put(q,(byte)(((66*(d[o]&255)+129*(d[o+1]&255)+25*(d[o+2]&255)+128)>>8)+16)); }
      for(int r=0;r<H/2;r++){ int o=r*2*W*3; int a=r*us,b=r*vs; for(int k=0;k<W/2;k++,o+=6,a+=up,b+=vp){ int R=d[o]&255,G=d[o+1]&255,B=d[o+2]&255; u.put(a,(byte)(((-38*R-74*G+112*B+128)>>8)+128)); v.put(b,(byte)(((112*R-94*G-18*B+128)>>8)+128)); } }
      c.queueInputBuffer(i,0,cap,n*1000000L/fps,0); n++; return "ok";
    }catch(Throwable t){ return ""+t; }
  }
  static void drain(boolean end) throws Exception{
    while(true){
      int o=c.dequeueOutputBuffer(bi,end?20000:0);
      if(o==-1){ if(!end) return; }
      else if(o==-2){ vt=m.addTrack(c.getOutputFormat()); if(af!=null) at=m.addTrack(af); m.start(); on=true; }
      else if(o>=0){ ByteBuffer b=c.getOutputBuffer(o); if((bi.flags&2)==0&&bi.size>0&&on) m.writeSampleData(vt,b,bi); c.releaseOutputBuffer(o,false); if((bi.flags&4)!=0) return; }
    }
  }
  public static String close(){
    try{
      if(c==null) return "closed"; int i=-1; for(int k=0;k<200&&i<0;k++){ drain(false); i=c.dequeueInputBuffer(10000); } c.queueInputBuffer(i,0,0,n*1000000L/fps,4); drain(true);
      if(at>=0){ ByteBuffer b=ByteBuffer.allocate(1<<16); long len=n*1000000L/fps,base=0,last=0; int go=0;
        while(go<4){ int s=x.readSampleData(b,0); if(s<0){ go++; base=last+23220; x.seekTo(0,0); continue; } long t=base+x.getSampleTime(); if(t>len) break; MediaCodec.BufferInfo q=new MediaCodec.BufferInfo(); q.set(0,s,t,1); m.writeSampleData(at,b,q); last=t; x.advance(); } }
      m.stop(); m.release(); m=null; drop(); return "ok";
    }catch(Throwable t){ drop(); return ""+t; }
  }
  static void drop(){ try{ if(c!=null){ c.stop(); c.release(); } }catch(Throwable t){} try{ if(m!=null) m.release(); }catch(Throwable t){} try{ if(x!=null) x.release(); }catch(Throwable t){} c=null; m=null; x=null; }
}
