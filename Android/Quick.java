package com.ksyusha.buckme;
import android.app.*;
import android.appwidget.*;
import android.content.*;
import android.widget.RemoteViews;
public class Quick extends AppWidgetProvider {
 public void onUpdate(Context c,AppWidgetManager m,int[] ids){
  for(int id:ids){
   RemoteViews r=new RemoteViews(c.getPackageName(),R.layout.quick);
   int[] fields={R.id.wallet,R.id.activity,R.id.people};
   for(int i=0;i<3;i++)r.setOnClickPendingIntent(fields[i],PendingIntent.getActivity(c,i,new Intent(c,MainActivity.class).putExtra("tab",i).addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP),PendingIntent.FLAG_IMMUTABLE|PendingIntent.FLAG_UPDATE_CURRENT));
   m.updateAppWidget(id,r);
  }
 }
}
