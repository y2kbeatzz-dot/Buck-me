package com.ksyusha.buckme;
import android.app.*;
import android.content.*;
import android.os.Build;
public class Reminder extends BroadcastReceiver {
 static final String[] names={"Savings","Bills","Payday","Subscription","Budget"};
 static PendingIntent alarm(Context c,int i){
  return PendingIntent.getBroadcast(c,i,new Intent(c,Reminder.class).putExtra("kind",i),PendingIntent.FLAG_UPDATE_CURRENT|PendingIntent.FLAG_IMMUTABLE);
 }
 static void schedule(Context c,int i,int hour,int minute){
  java.util.Calendar time=java.util.Calendar.getInstance();
  time.set(java.util.Calendar.HOUR_OF_DAY,hour);time.set(java.util.Calendar.MINUTE,minute);time.set(java.util.Calendar.SECOND,0);
  if(time.getTimeInMillis()<=System.currentTimeMillis())time.add(java.util.Calendar.DATE,1);
  ((AlarmManager)c.getSystemService(Context.ALARM_SERVICE)).setInexactRepeating(AlarmManager.RTC_WAKEUP,time.getTimeInMillis(),AlarmManager.INTERVAL_DAY,alarm(c,i));
 }
 public void onReceive(Context c,Intent it){
  SharedPreferences p=c.getSharedPreferences("deck",0);
  if(Intent.ACTION_BOOT_COMPLETED.equals(it.getAction())||Intent.ACTION_TIMEZONE_CHANGED.equals(it.getAction())||Intent.ACTION_MY_PACKAGE_REPLACED.equals(it.getAction())){
   for(int i=0;i<names.length;i++){int n=p.getInt("alarm"+i,-1);if(n>=0)schedule(c,i,n/60,n%60);}return;
  }
  int i=it.getIntExtra("kind",-1);if(i<0||i>=names.length||p.getInt("alarm"+i,-1)<0)return;
  if(Build.VERSION.SDK_INT>=33&&c.checkSelfPermission("android.permission.POST_NOTIFICATIONS")!=0)return;
  NotificationManager nm=c.getSystemService(NotificationManager.class);
  nm.createNotificationChannel(new NotificationChannel("reminders","Reminders",NotificationManager.IMPORTANCE_DEFAULT));
  nm.notify(i,new Notification.Builder(c,"reminders").setSmallIcon(android.R.drawable.ic_popup_reminder).setContentTitle("Buck Me").setContentText("Time to review your "+names[i].toLowerCase(java.util.Locale.US)+".").setVisibility(Notification.VISIBILITY_PRIVATE).setAutoCancel(true).setContentIntent(PendingIntent.getActivity(c,10,new Intent(c,MainActivity.class),PendingIntent.FLAG_IMMUTABLE)).build());
 }
}
