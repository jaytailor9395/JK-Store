package com.jk.volleyball;
import android.media.*;
import android.opengl.*;
import android.os.*;
import android.view.Surface;
import java.nio.*;
import java.util.*;
// Records the game's own picture and sound. The picture goes straight from the graphics chip to the phone's encoder, nothing is copied through the game.
// Every call comes from the thread that draws the game, where its graphics context is current.
public class Rec{
  static MediaCodec v,a; static MediaMuxer m; static Surface sf; static EGLDisplay d; static EGLContext cx; static EGLSurface es; static int W,H,prog,vt,at,rate; static boolean run,live; static long t0,as,last; static String path=""; static ArrayList<Object[]> pend=new ArrayList<>(); static MediaCodec.BufferInfo bi; static FloatBuffer quad; static MediaExtractor x; static MediaFormat af; static long vn; static boolean peek; static String px="",en="",gl="",seen=""; static void ge(String w){ int e=GLES20.glGetError(); if(e!=0&&gl.length()<120) gl+=" "+Integer.toHexString(e)+"@"+w+vn; }
  static MediaCodecInfo find(String mime,int w,int h){
    for(MediaCodecInfo i:new MediaCodecList(MediaCodecList.REGULAR_CODECS).getCodecInfos()) if(i.isEncoder()) for(String t:i.getSupportedTypes()) if(t.equalsIgnoreCase(mime)){ try{ MediaCodecInfo.VideoCapabilities c=i.getCapabilitiesForType(t).getVideoCapabilities(); if(c!=null&&c.isSizeSupported(w,h)) return i; }catch(Throwable e){} }
    return null;
  }
  public static boolean can(int w,int h){ return find("video/avc",w,h)!=null||find("video/hevc",w,h)!=null; }
  public static long room(String dir){ try{ return new StatFs(dir).getAvailableBytes()/1048576L; }catch(Throwable t){ return -1; } }
  public static String open(String p,int w,int h,int fps,int kbit,int hz,String bed){ // hz>0: live sound; bed: a sound file laid under the film
    try{
      drop(); d=EGL14.eglGetCurrentDisplay(); EGLContext cur=EGL14.eglGetCurrentContext(); if(cur==null||cur.equals(EGL14.EGL_NO_CONTEXT)) return "no context"; EGLSurface dr=EGL14.eglGetCurrentSurface(EGL14.EGL_DRAW),rd=EGL14.eglGetCurrentSurface(EGL14.EGL_READ);
      W=w; H=h; path=p; rate=hz; bi=new MediaCodec.BufferInfo(); vt=at=-1; run=false; as=0; vn=0; last=-1; t0=0; pend.clear(); af=null; boolean big=w*(long)h>2100000L; String mime=big&&find("video/hevc",w,h)!=null?"video/hevc":"video/avc"; MediaCodecInfo ci=find(mime,w,h); if(ci==null) return "size";
      MediaFormat q=MediaFormat.createVideoFormat(mime,w,h); q.setInteger("color-format",0x7F000789); q.setInteger("bitrate",kbit*1000); q.setInteger("frame-rate",fps); q.setInteger("i-frame-interval",2); en=ci.getName(); v=MediaCodec.createByCodecName(en); v.configure(q,null,null,1); sf=v.createInputSurface(); v.start();
      if(hz>0){ MediaFormat z=MediaFormat.createAudioFormat("audio/mp4a-latm",hz,2); z.setInteger("aac-profile",2); z.setInteger("bitrate",128000); z.setInteger("max-input-size",65536); a=MediaCodec.createEncoderByType("audio/mp4a-latm"); a.configure(z,null,null,1); a.start(); }
      else if(bed!=null&&bed.length()>0){ x=new MediaExtractor(); x.setDataSource(bed); for(int i=0;i<x.getTrackCount();i++){ MediaFormat t=x.getTrackFormat(i); String k=t.getString("mime"); if(k!=null&&k.startsWith("audio/")){ x.selectTrack(i); af=t; break; } } }
      m=new MediaMuxer(p,0); int[] n=new int[1]; EGLConfig[] c=new EGLConfig[1]; String er="";
      for(int ver=3;ver>=2&&cx==null;ver--){ int[] s={EGL14.EGL_RED_SIZE,8,EGL14.EGL_GREEN_SIZE,8,EGL14.EGL_BLUE_SIZE,8,EGL14.EGL_RENDERABLE_TYPE,ver==3?0x40:4,0x3142,1,EGL14.EGL_NONE}; if(!EGL14.eglChooseConfig(d,s,0,c,0,1,n,0)||n[0]<1){ er="config"; continue; } EGLContext k=EGL14.eglCreateContext(d,c[0],cur,new int[]{0x3098,ver,EGL14.EGL_NONE},0); if(k!=null&&!k.equals(EGL14.EGL_NO_CONTEXT)) cx=k; else er="share "+Integer.toHexString(EGL14.eglGetError()); }
      if(cx==null){ drop(); return er; }
      es=EGL14.eglCreateWindowSurface(d,c[0],sf,new int[]{EGL14.EGL_NONE},0); if(es==null||es.equals(EGL14.EGL_NO_SURFACE)){ es=null; drop(); return "surface"; }
      if(!EGL14.eglMakeCurrent(d,es,es,cx)){ EGL14.eglMakeCurrent(d,dr,rd,cur); drop(); return "current"; }
      prog=GLES20.glCreateProgram(); int[] ok=new int[1];
      for(int i=0;i<2;i++){ int s=GLES20.glCreateShader(i==0?GLES20.GL_VERTEX_SHADER:GLES20.GL_FRAGMENT_SHADER); GLES20.glShaderSource(s,i==0?"attribute vec2 p; varying vec2 u; uniform float f; void main(){ u=vec2(p.x*.5+.5,p.y*f*.5+.5); gl_Position=vec4(p,0.,1.); }":"precision mediump float; varying vec2 u; uniform sampler2D t; void main(){ gl_FragColor=vec4(texture2D(t,u).rgb,1.); }"); GLES20.glCompileShader(s); GLES20.glAttachShader(prog,s); }
      GLES20.glBindAttribLocation(prog,0,"p"); GLES20.glLinkProgram(prog); GLES20.glGetProgramiv(prog,GLES20.GL_LINK_STATUS,ok,0); quad=ByteBuffer.allocateDirect(32).order(ByteOrder.nativeOrder()).asFloatBuffer(); quad.put(new float[]{-1,-1,1,-1,-1,1,1,1}).position(0); EGL14.eglMakeCurrent(d,dr,rd,cur); if(ok[0]==0){ drop(); return "program"; }
      live=true; return "ok";
    }catch(Throwable t){ drop(); return why(t); }
  }
  public static String frame(int tex,float flip,long us){ // us: when this picture belongs, in microseconds from the start
    try{
      if(!live) return "closed"; if(tex==0) return "no picture"; if(us<=last) us=last+1000; last=us; EGLContext cur=EGL14.eglGetCurrentContext(); EGLSurface dr=EGL14.eglGetCurrentSurface(EGL14.EGL_DRAW),rd=EGL14.eglGetCurrentSurface(EGL14.EGL_READ); if(rate==0) GLES20.glFinish(); else GLES20.glFlush(); /* a replay film has time: the encoder never gets a picture that is still being drawn */ if(!EGL14.eglMakeCurrent(d,es,es,cx)) return "current";
      ge("before"); GLES20.glViewport(0,0,W,H); GLES20.glDisable(GLES20.GL_BLEND); GLES20.glDisable(GLES20.GL_DEPTH_TEST); ge("view"); GLES20.glUseProgram(prog); ge("program"); GLES20.glActiveTexture(GLES20.GL_TEXTURE0); GLES20.glBindTexture(GLES20.GL_TEXTURE_2D,tex); ge("bind"); int[] o=new int[1]; GLES20.glGetTexParameteriv(GLES20.GL_TEXTURE_2D,GLES20.GL_TEXTURE_MIN_FILTER,o,0); int[] o2=new int[1]; GLES20.glGetTexParameteriv(GLES20.GL_TEXTURE_2D,GLES20.GL_TEXTURE_MAG_FILTER,o2,0); GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D,GLES20.GL_TEXTURE_MIN_FILTER,GLES20.GL_LINEAR); GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D,GLES20.GL_TEXTURE_MAG_FILTER,GLES20.GL_LINEAR);
      ge("filter"); GLES20.glUniform1i(GLES20.glGetUniformLocation(prog,"t"),0); GLES20.glUniform1f(GLES20.glGetUniformLocation(prog,"f"),flip); ge("uniform"); GLES20.glBindBuffer(GLES20.GL_ARRAY_BUFFER,0); GLES20.glEnableVertexAttribArray(0); GLES20.glVertexAttribPointer(0,2,GLES20.GL_FLOAT,false,0,quad); ge("quad"); GLES20.glDrawArrays(GLES20.GL_TRIANGLE_STRIP,0,4); ge("draw"); if(vn%45==20) seen=hex(W/4,H/4)+","+hex(W/2,H/2)+","+hex(W*3/4,H*3/4); if(peek){ px=hex(W/4,H/4)+","+hex(W*3/4,H/4)+","+hex(W/4,H*3/4)+","+hex(W*3/4,H*3/4); } GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D,GLES20.GL_TEXTURE_MIN_FILTER,o[0]); GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D,GLES20.GL_TEXTURE_MAG_FILTER,o2[0]);
      EGLExt.eglPresentationTimeANDROID(d,es,us*1000L); boolean s=EGL14.eglSwapBuffers(d,es); GLES20.glBindTexture(GLES20.GL_TEXTURE_2D,0); EGL14.eglMakeCurrent(d,dr,rd,cur); vn++; drain(v,true,false); return s?"ok":"swap";
    }catch(Throwable t){ live=false; return why(t); } // the encoder has given up: another swap could wait for ever
  }
  public static String sound(byte[] f,long us){ // stereo floats
    try{
      if(!live||a==null) return "closed"; FloatBuffer b=ByteBuffer.wrap(f).order(ByteOrder.LITTLE_ENDIAN).asFloatBuffer(); int n=b.remaining()/2; long gap=us-as*1000000L/rate; if(gap>300000L){ int z=(int)Math.min(rate*4L,gap*rate/1000000L); feed(new byte[z*4]); } byte[] o=new byte[n*4]; for(int i=0;i<n*2;i++){ int s=(int)(Math.max(-1f,Math.min(1f,b.get()))*32767f); o[i*2]=(byte)s; o[i*2+1]=(byte)(s>>8); } feed(o); drain(a,false,false); return "ok";
    }catch(Throwable t){ return ""+t; }
  }
  static void feed(byte[] o){ int p=0,tr=0; while(p<o.length&&tr<60){ int i=a.dequeueInputBuffer(5000); if(i<0){ drain(a,false,false); tr++; continue; } ByteBuffer q=a.getInputBuffer(i); q.clear(); int k=Math.min(q.remaining()&~3,o.length-p); q.put(o,p,k); a.queueInputBuffer(i,0,k,as*1000000L/rate,0); as+=k/4; p+=k; } }
  static void drain(MediaCodec c,boolean vid,boolean end){
    int tr=0; while(true){ int o=c.dequeueOutputBuffer(bi,end?20000:0);
      if(o==-1){ if(!end||++tr>150) return; }
      else if(o==-2){ if(vid) vt=m.addTrack(c.getOutputFormat()); else at=m.addTrack(c.getOutputFormat()); go(); }
      else if(o>=0){ ByteBuffer b=c.getOutputBuffer(o); if((bi.flags&2)==0&&bi.size>0){ if(run) m.writeSampleData(vid?vt:at,b,bi); else if(pend.size()<900){ b.position(bi.offset); b.limit(bi.offset+bi.size); ByteBuffer k=ByteBuffer.allocate(bi.size); k.put(b); k.flip(); MediaCodec.BufferInfo z=new MediaCodec.BufferInfo(); z.set(0,bi.size,bi.presentationTimeUs,bi.flags); pend.add(new Object[]{vid,k,z}); } } c.releaseOutputBuffer(o,false); if((bi.flags&4)!=0) return; } }
  }
  static void go(){ if(run||vt<0||a!=null&&at<0) return; if(af!=null) at=m.addTrack(af); m.start(); run=true; for(Object[] q:pend) m.writeSampleData((Boolean)q[0]?vt:at,(ByteBuffer)q[1],(MediaCodec.BufferInfo)q[2]); pend.clear(); }
  public static String close(){
    try{
      if(!live){ drop(); return "closed"; } live=false; v.signalEndOfInputStream(); drain(v,true,true);
      if(a!=null){ int i=-1; for(int k=0;k<100&&i<0;k++){ drain(a,false,false); i=a.dequeueInputBuffer(10000); } if(i>=0){ a.queueInputBuffer(i,0,0,as*1000000L/rate,4); drain(a,false,true); } if(!run&&vt>=0){ m.start(); run=true; for(Object[] q:pend) if((Boolean)q[0]) m.writeSampleData(vt,(ByteBuffer)q[1],(MediaCodec.BufferInfo)q[2]); } }
      else if(af!=null&&run){ ByteBuffer b=ByteBuffer.allocate(1<<16); long base=0,l=0; int g=0; while(g<30){ int s=x.readSampleData(b,0); if(s<0){ g++; base=l+23220; x.seekTo(0,0); continue; } long t=base+x.getSampleTime(); if(t>last) break; MediaCodec.BufferInfo q=new MediaCodec.BufferInfo(); q.set(0,s,t,1); m.writeSampleData(at,b,q); l=t; x.advance(); } }
      if(!run){ drop(); return "empty"; } m.stop(); m.release(); m=null; long n=vn; drop(); String z=gl; gl=""; return "ok "+n+" seen "+seen+(z.length()>0?" gl"+z:"");
    }catch(Throwable t){ drop(); return why(t); }
  }
  static String why(Throwable t){ String r=""+t; StackTraceElement[] e=t.getStackTrace(); for(int i=0;i<e.length&&i<5;i++) r+=" < "+e[i].getClassName().replaceAll("^.*\\.","")+"."+e[i].getMethodName()+":"+e[i].getLineNumber(); return r; }
  static String hex(int x,int y){ ByteBuffer b=ByteBuffer.allocateDirect(4); GLES20.glReadPixels(x,y,1,1,GLES20.GL_RGBA,GLES20.GL_UNSIGNED_BYTE,b); return String.format("%02x%02x%02x",b.get(0)&255,b.get(1)&255,b.get(2)&255); }
  // Films four coloured squares, opens the file again and looks whether they are there: only then is this phone allowed to film. "ok" or what went wrong.
  public static String self(String p){
    int[] old=new int[1],t=new int[1]; try{
      GLES20.glGetIntegerv(GLES20.GL_TEXTURE_BINDING_2D,old,0); int N=64; ByteBuffer b=ByteBuffer.allocateDirect(N*N*4); int[] col={0xE02020,0x2040E0,0x20C040,0xE0E0E0}; for(int y=0;y<N;y++) for(int x=0;x<N;x++){ int c=col[(y<N/2?0:2)+(x<N/2?0:1)]; b.put((byte)(c>>16)); b.put((byte)(c>>8)); b.put((byte)c); b.put((byte)255); } b.position(0);
      GLES20.glGenTextures(1,t,0); GLES20.glBindTexture(GLES20.GL_TEXTURE_2D,t[0]); GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D,GLES20.GL_TEXTURE_MIN_FILTER,GLES20.GL_LINEAR); GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D,GLES20.GL_TEXTURE_MAG_FILTER,GLES20.GL_LINEAR); GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D,GLES20.GL_TEXTURE_WRAP_S,0x812F); GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D,GLES20.GL_TEXTURE_WRAP_T,0x812F); GLES20.glTexImage2D(GLES20.GL_TEXTURE_2D,0,GLES20.GL_RGBA,N,N,0,GLES20.GL_RGBA,GLES20.GL_UNSIGNED_BYTE,b);
      String r=open(p,1280,720,30,4000,0,""); if(!r.equals("ok")) return "open "+r; peek=true; for(int i=0;i<16&&r.equals("ok");i++) r=frame(t[0],1f,i*33333L); peek=false; if(!r.equals("ok")){ drop(); return "frame "+r; } String e=en; r=close(); if(!r.startsWith("ok")) return "close "+r;
      MediaMetadataRetriever q=new MediaMetadataRetriever(); q.setDataSource(p); android.graphics.Bitmap g=q.getFrameAtTime(300000L,3); if(g==null){ q.release(); return "unread drawn "+px+" by "+e; } int w=g.getWidth(),h=g.getHeight(); int[] want={0x20C040,0xE0E0E0,0xE02020,0x2040E0}; String f=""; boolean good=true; for(int i=0;i<4;i++){ int c=g.getPixel(w*(i%2==0?1:3)/4,h*(i<2?1:3)/4); f+=(i>0?",":"")+String.format("%06x",c&0xFFFFFF); for(int k=0;k<24;k+=8) if(Math.abs((c>>k&255)-(want[i]>>k&255))>60) good=false; } q.release(); return (good?"ok":"wrong")+" drawn "+px+" file "+f+" "+w+"x"+h+" by "+e;
    }catch(Throwable x){ drop(); return "error "+x; }
    finally{ peek=false; GLES20.glBindTexture(GLES20.GL_TEXTURE_2D,old[0]); if(t[0]!=0) GLES20.glDeleteTextures(1,t,0); }
  }
  static String look(int tex,int w,int h){ // what is really in that texture, read directly
    int[] f=new int[1],o=new int[1]; GLES20.glGetIntegerv(0x8CA6,o,0); GLES20.glGenFramebuffers(1,f,0); GLES20.glBindFramebuffer(0x8D40,f[0]); GLES20.glFramebufferTexture2D(0x8D40,0x8CE0,GLES20.GL_TEXTURE_2D,tex,0); int st=GLES20.glCheckFramebufferStatus(0x8D40); String r=Integer.toHexString(st)+" "+hex(w/4,h/4)+","+hex(w/2,h/2)+","+hex(w*3/4,h*3/4)+","+hex(w/8,h*7/8); GLES20.glBindFramebuffer(0x8D40,o[0]); GLES20.glDeleteFramebuffers(1,f,0); return r+" e"+Integer.toHexString(GLES20.glGetError());
  }
  public static String diag(int tex,int w,int h,String p){
    try{ GLES20.glGetError(); String r="main "+look(tex,w,h); String q=open(p,1280,720,30,4000,0,""); if(!q.equals("ok")) return r+" open "+q; EGLContext cur=EGL14.eglGetCurrentContext(); EGLSurface dr=EGL14.eglGetCurrentSurface(EGL14.EGL_DRAW),rd=EGL14.eglGetCurrentSurface(EGL14.EGL_READ); GLES20.glFinish(); EGL14.eglMakeCurrent(d,es,es,cx); r+=" | shared "+look(tex,w,h)+" tex? "+GLES20.glIsTexture(tex); EGL14.eglMakeCurrent(d,dr,rd,cur); peek=true; for(int i=0;i<4;i++) q=frame(tex,-1f,i*33333L); r+=" | drawn "+px+" "+q; peek=false; drop(); return r; }catch(Throwable t){ peek=false; drop(); return "error "+t; }
  }
  static void drop(){
    live=false; try{ if(v!=null){ v.stop(); v.release(); } }catch(Throwable t){} try{ if(a!=null){ a.stop(); a.release(); } }catch(Throwable t){} try{ if(m!=null) m.release(); }catch(Throwable t){} try{ if(x!=null) x.release(); }catch(Throwable t){} try{ if(es!=null) EGL14.eglDestroySurface(d,es); if(cx!=null) EGL14.eglDestroyContext(d,cx); }catch(Throwable t){} try{ if(sf!=null) sf.release(); }catch(Throwable t){} v=a=null; m=null; x=null; es=null; cx=null; sf=null; pend.clear();
  }
}
