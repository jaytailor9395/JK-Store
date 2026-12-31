import os,re
S='''
android.app.Activity abstract class extends android.content.Context | public android.content.Intent getIntent(); public void runOnUiThread(Runnable a); public void addContentView(android.view.View a,android.view.ViewGroup.LayoutParams b)
android.app.AlarmManager class | public void set(int a,long b,PendingIntent c); public void setInexactRepeating(int a,long b,long c,PendingIntent d); public void cancel(PendingIntent a)
android.app.PendingIntent class | public static PendingIntent getBroadcast(android.content.Context a,int b,android.content.Intent c,int d); public static PendingIntent getActivity(android.content.Context a,int b,android.content.Intent c,int d)
android.app.NotificationManager class | public void createNotificationChannel(NotificationChannel a); public void notify(int a,Notification b)
android.app.NotificationChannel class | public NotificationChannel(String a,CharSequence b,int c)
android.app.Notification class | @public static class Builder{ public Builder(android.content.Context a,String b){} public Builder(android.content.Context a){} public Builder setSmallIcon(int a){return null;} public Builder setContentTitle(CharSequence a){return null;} public Builder setContentText(CharSequence a){return null;} public Builder setAutoCancel(boolean a){return null;} public Builder setContentIntent(PendingIntent a){return null;} public Notification build(){return null;} }
android.content.Context abstract class | public abstract SharedPreferences getSharedPreferences(String a,int b); public abstract String getPackageName(); public abstract Object getSystemService(String a); public abstract ContentResolver getContentResolver(); public abstract android.content.pm.PackageManager getPackageManager(); public abstract android.content.res.Resources getResources(); public abstract void startActivity(Intent a); public abstract java.io.File getFilesDir(); public abstract Context getApplicationContext()
android.content.ContextWrapper class extends android.content.Context | public SharedPreferences getSharedPreferences(String a,int b); public String getPackageName(); public Object getSystemService(String a); public ContentResolver getContentResolver(); public android.content.pm.PackageManager getPackageManager(); public android.content.res.Resources getResources(); public void startActivity(Intent a); public java.io.File getFilesDir(); public Context getApplicationContext()
android.content.Intent class | public Intent(String a); public Intent(String a,android.net.Uri b); public Intent(Context a,Class b); public Intent setType(String a); public Intent putExtra(String a,android.os.Parcelable b); public Intent putExtra(String a,String b); public Intent putExtra(String a,int b); public Intent putExtra(String a,long b); public void setClipData(ClipData a); public Intent addFlags(int a); public static Intent createChooser(Intent a,CharSequence b); public String getDataString(); public Intent setData(android.net.Uri a); public Intent setAction(String a); public Intent setPackage(String a); public String getAction(); public int getIntExtra(String a,int b); public String getStringExtra(String a)
android.content.SharedPreferences interface | @String getString(String a,String b); Editor edit(); interface Editor{ Editor putString(String a,String b); Editor remove(String a); boolean commit(); }
android.content.ClipData class | public static ClipData newRawUri(CharSequence a,android.net.Uri b)
android.content.ContentValues class | public ContentValues(); public void put(String a,String b)
android.content.ContentResolver abstract class | public final android.net.Uri insert(android.net.Uri a,ContentValues b); public final java.io.OutputStream openOutputStream(android.net.Uri a) throws java.io.FileNotFoundException; public final android.database.Cursor query(android.net.Uri a,String[] b,String c,String[] d,String e)
android.content.BroadcastReceiver abstract class | public abstract void onReceive(Context a,Intent b)
android.content.ComponentName class | public ComponentName(Context a,Class b)
android.content.ContentProvider abstract class | public final Context getContext(); public abstract boolean onCreate(); public abstract String getType(android.net.Uri a); public android.os.ParcelFileDescriptor openFile(android.net.Uri a,String b) throws java.io.FileNotFoundException; public final String getCallingPackage(); public abstract android.database.Cursor query(android.net.Uri a,String[] b,String c,String[] d,String e); public abstract android.net.Uri insert(android.net.Uri a,ContentValues b); public abstract int delete(android.net.Uri a,String b,String[] c); public abstract int update(android.net.Uri a,ContentValues b,String c,String[] d)
android.content.pm.PackageManager abstract class | public abstract android.content.Intent getLaunchIntentForPackage(String a); public abstract PackageInfo getPackageInfo(String a,int b) throws Exception; public abstract String getInstallerPackageName(String a)
android.content.pm.PackageInfo class | @public SigningInfo signingInfo; public Signature[] signatures;
android.content.pm.SigningInfo class | public Signature[] getApkContentsSigners()
android.content.pm.Signature class | public byte[] toByteArray()
android.util.Log class | public static int i(String a,String b)
android.util.Base64 class | public static byte[] decode(String a,int b)
android.app.job.JobParameters class | @
android.app.job.JobService abstract class extends android.content.ContextWrapper | public abstract boolean onStartJob(JobParameters a); public abstract boolean onStopJob(JobParameters a); public final void jobFinished(JobParameters a,boolean b)
android.app.job.JobScheduler abstract class | public abstract int schedule(JobInfo a); public abstract void cancel(int a); public abstract java.util.List getAllPendingJobs()
android.app.job.JobInfo class | @public int getId(){return 0;} public static class Builder{ public Builder(int a,android.content.ComponentName b){} public Builder setPeriodic(long a){return null;} public Builder setRequiredNetworkType(int a){return null;} public Builder setPersisted(boolean a){return null;} public JobInfo build(){return null;} }
android.content.res.Resources class | public int getIdentifier(String a,String b,String c)
android.net.Uri abstract class implements android.os.Parcelable | public static Uri parse(String a); public static String encode(String a); public abstract String getLastPathSegment()
android.net.wifi.WifiManager class | @public MulticastLock createMulticastLock(String a){return null;} public class MulticastLock{ public void acquire(){} public void setReferenceCounted(boolean a){} public void release(){} }
android.os.Parcelable interface | @
android.os.Build class | @public static class VERSION{ public static final int SDK_INT=Integer.parseInt("1"); }
android.os.ParcelFileDescriptor class implements Parcelable | public static ParcelFileDescriptor open(java.io.File a,int b) throws java.io.FileNotFoundException
android.appwidget.AppWidgetManager class | public static AppWidgetManager getInstance(android.content.Context a); public int[] getAppWidgetIds(android.content.ComponentName a); public void updateAppWidget(int[] a,android.widget.RemoteViews b)
android.appwidget.AppWidgetProvider class extends android.content.BroadcastReceiver | public void onReceive(android.content.Context a,android.content.Intent b); public void onUpdate(android.content.Context a,AppWidgetManager b,int[] c)
android.widget.RemoteViews class implements android.os.Parcelable | public RemoteViews(String a,int b); public void setTextViewText(int a,CharSequence b); public void setOnClickPendingIntent(int a,android.app.PendingIntent b); public android.view.View apply(android.content.Context a,android.view.ViewGroup b)
android.media.MediaFormat class | public static MediaFormat createVideoFormat(String a,int b,int c); public void setInteger(String a,int b); public String getString(String a)
android.media.MediaCodec class | @public static class BufferInfo{ public int flags,offset,size; public long presentationTimeUs; public void set(int a,int b,long c,int d){} } public static MediaCodec createEncoderByType(String a) throws java.io.IOException{return null;} public void configure(MediaFormat a,android.view.Surface b,MediaCrypto c,int d){} public void start(){} public void stop(){} public void release(){} public int dequeueInputBuffer(long a){return 0;} public java.nio.ByteBuffer getInputBuffer(int a){return null;} public Image getInputImage(int a){return null;} public void queueInputBuffer(int a,int b,int c,long d,int e){} public int dequeueOutputBuffer(BufferInfo a,long b){return 0;} public MediaFormat getOutputFormat(){return null;} public java.nio.ByteBuffer getOutputBuffer(int a){return null;} public void releaseOutputBuffer(int a,boolean b){}
android.media.MediaCrypto class | @
android.media.Image abstract class | @public static abstract class Plane{ public abstract int getRowStride(); public abstract int getPixelStride(); public abstract java.nio.ByteBuffer getBuffer(); } public abstract Plane[] getPlanes();
android.media.MediaMuxer class | public MediaMuxer(String a,int b) throws java.io.IOException; public int addTrack(MediaFormat a); public void start(); public void writeSampleData(int a,java.nio.ByteBuffer b,MediaCodec.BufferInfo c); public void stop(); public void release()
android.media.MediaExtractor class | public MediaExtractor(); public void setDataSource(String a) throws java.io.IOException; public int getTrackCount(); public MediaFormat getTrackFormat(int a); public void selectTrack(int a); public int readSampleData(java.nio.ByteBuffer a,int b); public long getSampleTime(); public void seekTo(long a,int b); public boolean advance(); public void release()
android.view.Surface class | @
android.view.View class | @
android.view.ViewGroup abstract class extends android.view.View | @public static class LayoutParams{}
android.widget.FrameLayout class extends android.view.ViewGroup | @public static class LayoutParams extends android.view.ViewGroup.LayoutParams{ public LayoutParams(int a,int b){} }
android.database.Cursor interface | @boolean moveToFirst(); String getString(int a); void close();
android.database.MatrixCursor class implements Cursor | public MatrixCursor(String[] a,int b); public void addRow(Object[] a); public boolean moveToFirst(); public String getString(int a); public void close()
android.provider.Settings class | @
org.json.JSONObject class | public JSONObject(); public JSONObject(String a) throws JSONException; public String optString(String a,String b); public boolean optBoolean(String a,boolean b); public long optLong(String a,long b); public JSONObject optJSONObject(String a); public JSONArray optJSONArray(String a); public boolean has(String a); public JSONObject put(String a,Object b) throws JSONException; public JSONObject put(String a,boolean b) throws JSONException
org.json.JSONArray class | public JSONArray(); public int length(); public JSONObject getJSONObject(int a) throws JSONException; public JSONArray put(Object a)
org.json.JSONException class extends Exception | @
'''
for l in S.strip().split('\n'):
    h,b=l.split(' | '); q,k=h.split(' ',1); pk,n=q.rsplit('.',1); m=re.match(r'(abstract class|class|interface)(.*)',k); os.makedirs('stub/'+pk.replace('.','/'),exist_ok=True)
    if b.strip().startswith('@'): body=b.strip()[1:]
    else:
        body=''
        for f in b.split('; '):
            f=f.strip()
            if ' abstract ' in f: body+=f+';\n'; continue
            t=f.replace('public ','').replace('static ','').replace('final ',''); r=t.split(' ')[0]; ctor=t.startswith(n+'(')
            v='' if ctor or r=='void' else 'return 0;' if r in('int','long') else 'return false;' if r=='boolean' else 'return null;'
            body+=f+'{'+v+'}\n'
    open('stub/'+pk.replace('.','/')+'/'+n+'.java','w').write('package %s;\npublic %s %s%s{\n%s}\n'%(pk,m.group(1),n,m.group(2),body))
