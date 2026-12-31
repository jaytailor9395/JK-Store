package com.jk.volleyball;
import java.io.*; import java.net.*; import java.util.*; import javax.crypto.*; import javax.crypto.spec.*; import java.security.*; import org.json.*;
/** Reads the locked letters kept on a public broker (MQTT). Plain Java, no Android, so it can be tried on a computer too. */
public class Post {
  static String[] HOSTS={"broker.hivemq.com:8883","test.mosquitto.org:8886"}; // only the ones that really keep a letter for later (emqx does not)
  static byte[] sha(String s) throws Exception { return MessageDigest.getInstance("SHA-256").digest(s.getBytes("UTF-8")); }
  static String topic(String code) throws Exception { byte[] b=sha("jkvb-t1"+code); StringBuilder o=new StringBuilder(); for(int i=0;i<10;i++) o.append(String.format("%02x",new Object[]{Integer.valueOf(b[i]&255)})); return o.toString(); }
  /** iv + AES-CBC + the first 16 bytes of an HMAC over both; null when it was not locked with this code */
  static String open(String code,byte[] d) throws Exception {
    if(d.length<48||d.length>20000) return null; byte[] body=Arrays.copyOfRange(d,0,d.length-16); Mac m=Mac.getInstance("HmacSHA256"); m.init(new SecretKeySpec(sha("jkvb-m1"+code),"HmacSHA256")); byte[] h=Arrays.copyOf(m.doFinal(body),16);
    if(!MessageDigest.isEqual(h,Arrays.copyOfRange(d,d.length-16,d.length))) return null;
    Cipher c=Cipher.getInstance("AES/CBC/PKCS5Padding"); c.init(2,new SecretKeySpec(sha("jkvb-k1"+code),"AES"),new IvParameterSpec(Arrays.copyOf(body,16))); return new String(c.doFinal(body,16,body.length-16),"UTF-8");
  }
  static void put(ByteArrayOutputStream o,String s) throws IOException { byte[] b=s.getBytes("UTF-8"); o.write(b.length>>8); o.write(b.length&255); o.write(b); }
  static void send(OutputStream o,int kind,byte[] b) throws IOException { ByteArrayOutputStream q=new ByteArrayOutputStream(); q.write(kind); int n=b.length; do{ int d=n&127; n>>=7; q.write(n>0?d|128:d); }while(n>0); q.write(b); o.write(q.toByteArray()); o.flush(); }
  static byte[] read(DataInputStream i,int[] kind) throws IOException {
    kind[0]=i.readUnsignedByte(); int n=0,s=0,d; do{ d=i.readUnsignedByte(); n|=(d&127)<<s; s+=7; }while(d>127&&s<28); if(n>300000) throw new IOException("big"); byte[] b=new byte[n]; i.readFully(b); return b;
  }
  /** every kept letter for this player: {topic, bytes} */
  static List fetch(String host,JSONObject o) throws Exception {
    String[] h=host.split(":"); boolean plain=h.length>2; Socket s=new Socket(); s.connect(new InetSocketAddress(h[0],Integer.parseInt(h[1])),12000); s.setSoTimeout(12000);
    try{
      if(!plain){ javax.net.ssl.SSLSocket t=(javax.net.ssl.SSLSocket)((javax.net.ssl.SSLSocketFactory)javax.net.ssl.SSLSocketFactory.getDefault()).createSocket(s,h[0],Integer.parseInt(h[1]),true); javax.net.ssl.SSLParameters q=t.getSSLParameters(); q.setEndpointIdentificationAlgorithm("HTTPS"); t.setSSLParameters(q); t.startHandshake(); s=t; }
      DataInputStream in=new DataInputStream(new BufferedInputStream(s.getInputStream())); OutputStream out=s.getOutputStream(); ByteArrayOutputStream b=new ByteArrayOutputStream(); put(b,"MQTT"); b.write(new byte[]{4,2,0,60}); put(b,"jkvbm"+Long.toHexString(new SecureRandom().nextLong())); send(out,0x10,b.toByteArray());
      int[] k=new int[1]; byte[] r=read(in,k); if(k[0]>>4!=2||r[1]!=0) throw new IOException("refused");
      b=new ByteArrayOutputStream(); b.write(0); b.write(1); put(b,"jkvb1/in/"+topic(o.optString("fc",""))+"/+"); b.write(0); if(o.optString("cc","").length()>0){ put(b,"jkvb1/c/"+topic(o.optString("cc",""))+"/t/+"); b.write(0); } send(out,0x82,b.toByteArray());
      List L=new ArrayList(); s.setSoTimeout(4000); long end=System.currentTimeMillis()+15000;
      try{ while(System.currentTimeMillis()<end&&L.size()<200){ r=read(in,k); if(k[0]>>4!=3) continue; int n=(r[0]&255)<<8|r[1]&255; L.add(new Object[]{new String(r,2,n,"UTF-8"),Arrays.copyOfRange(r,2+n,r.length)}); } }catch(SocketTimeoutException e){}
      try{ send(out,0xE0,new byte[0]); }catch(IOException e){} return L;
    }finally{ s.close(); }
  }
  /** what to show: {title, text, link, message id}; title "" = remember it, but say nothing */
  static List sort(List L,JSONObject o,HashSet seen,long now) throws Exception {
    List N=new ArrayList(); String fc=o.optString("fc",""),cc=o.optString("cc",""),me=o.optString("u","-"); JSONObject w=o.optJSONObject("w"),no=o.optJSONObject("no"); if(w==null) w=new JSONObject(); if(no==null) no=new JSONObject();
    for(int i=0;i<L.size();i++) try{
      Object[] x=(Object[])L.get(i); String t=(String)x[0]; boolean clan=t.startsWith("jkvb1/c/"); String j=open(clan?cc:fc,(byte[])x[1]); if(j==null) continue; JSONObject d=new JSONObject(j); String u=d.optString("u",""); if(u.equals(me)||no.has(u)) continue;
      JSONArray m=d.optJSONArray("m"); if(m==null) continue; String name=d.optString("n",""); if(name.length()>16) name=name.substring(0,16); if(name.length()==0) name="JK Volleyball";
      for(int q=0;q<m.length()&&q<20;q++){
        JSONObject y=m.getJSONObject(q); String id=y.optString("i",""); if(id.length()==0||id.length()>24||id.indexOf(',')>=0||seen.contains(id)) continue; seen.add(id); long age=now-y.optLong("a",0); String k=y.optString("k","msg"),tx=y.optString("t",""); if(tx.length()>90) tx=tx.substring(0,90); String title=clan?o.optString("cn","")+": "+name:name,text=tx,link="";
        if(k.equals("room")){ if(!tx.matches("[A-HJ-NP-Z2-9]{5}")||age>2700){ N.add(new String[]{"","","",id}); continue; } text=w.optString("room","")+" "+tx; link="jkvb://room/"+tx; }
        else if(k.equals("add")) text=w.optString("add",""); else if(k.equals("ok")) text=w.optString("ok","");
        if(age>172800||age<-7200||text.length()==0) title=""; N.add(new String[]{title,text,link,id});
      }
    }catch(Exception e){}
    return N;
  }
}
