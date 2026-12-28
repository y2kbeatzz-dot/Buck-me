package com.ksyusha.buckwatch;
import android.app.Activity;
import android.app.AlertDialog;
import android.content.SharedPreferences;
import android.view.View;
import android.os.SystemClock;
import java.util.Locale;
import android.os.Bundle;
import android.widget.*;
import android.graphics.*;
import com.google.zxing.qrcode.QRCodeWriter;
import com.google.zxing.BarcodeFormat;
import com.google.zxing.common.BitMatrix;
public class Watch extends Activity {
 protected void onCreate(Bundle b){super.onCreate(b);render();}
 void render(){
  ScrollView sc=new ScrollView(this);LinearLayout box=new LinearLayout(this);box.setOrientation(1);box.setGravity(1);
  int w=getResources().getDisplayMetrics().widthPixels;box.setPadding(w/7,w/6,w/7,w/5);sc.addView(box);setContentView(sc);
  String t=getPreferences(0).getString("tag","");
  TextView title=new TextView(this);title.setText(t.isEmpty()?"Buck Me":"$"+t);title.setTextSize(16);title.setTextColor(0xffeaff77);box.addView(title);
  savings(box,w);
  if(!t.isEmpty())try{
   int edge=w*2/3;
   BitMatrix m=new QRCodeWriter().encode("https://cash.app/$"+t,BarcodeFormat.QR_CODE,edge,edge);
   int[] p=new int[edge*edge];for(int i=0;i<p.length;i++)p[i]=m.get(i%edge,i/edge)?Color.BLACK:Color.WHITE;
   ImageView qr=new ImageView(this);qr.setImageBitmap(Bitmap.createBitmap(p,edge,edge,Bitmap.Config.ARGB_8888));box.addView(qr,edge,edge);
  }catch(Exception e){title.setText("QR unavailable");}
  EditText name=new EditText(this);name.setHint("Cashtag");name.setSingleLine();box.addView(name,-1,-2);
  Button save=new Button(this);save.setText("Set my QR");save.setOnClickListener(v->{
   String s=name.getText().toString().trim();if(s.startsWith("$"))s=s.substring(1);
   if(!s.matches("(?=.*[A-Za-z])[A-Za-z0-9]{1,20}")){name.setError("Check tag");return;}
   getPreferences(0).edit().putString("tag",s).apply();render();
  });box.addView(save);
  if(!t.isEmpty()){Button remove=new Button(this);remove.setText("Remove");remove.setOnClickListener(v->{getPreferences(0).edit().remove("tag").apply();render();});box.addView(remove);}
 }

 String event="";long eventAt=0;
 SharedPreferences prefs(){return getPreferences(0);}
 long saved(){return prefs().getLong("savingsCents",0);}
 long peak(){return Math.max(saved(),prefs().getLong("peakCents",0));}
 long base(){return Math.max(1,prefs().getLong("goalCents",500000));}
 int level(){int n=0;for(int m:new int[]{1,20,100,200,400})if(peak()>=base()*m)n++;return n;}
 long target(){return base()*new int[]{1,20,100,200,400}[Math.min(4,level())];}
 String money(long c){return String.format(Locale.US,"$%,.2f",c/100.0);}
 String tier(){return new String[]{"First steps","Sprout","Orbit","Starlight","Supernova","Galaxy"}[level()];}
 void text(LinearLayout l,String s,int size){TextView v=new TextView(this);v.setText(s);v.setTextSize(size);v.setGravity(17);l.addView(v,-1,-2);}
 void action(LinearLayout l,String name,Runnable r){Button b=new Button(this);b.setText(name);b.setOnClickListener(v->r.run());l.addView(b,-1,-2);}
 void react(String s){event=s;eventAt=SystemClock.uptimeMillis();}
 void savings(LinearLayout l,int w){
  text(l,"Family savings",14);l.addView(new Nova(),-1,w/2);
  text(l,money(saved()),20);ProgressBar progress=new ProgressBar(this,null,android.R.attr.progressBarStyleHorizontal);progress.setProgress((int)Math.min(100,saved()*100.0/target()));progress.setProgressTintList(android.content.res.ColorStateList.valueOf(0xffa98af9));l.addView(progress,-1,-2);
  text(l,tier()+" · "+level()+"/5",12);text(l,"Next "+money(target()),12);
  action(l,"Deposit",()->amount(0));action(l,"Withdraw",()->amount(1));action(l,"Set first goal",()->amount(2));
  action(l,"Preview income",()->{react("Income!");render();});action(l,"Preview expense",()->{react("Expense");render();});
  text(l,"Local tracker · no money moves",10);
 }
 void amount(int mode){
  EditText e=new EditText(this);e.setSingleLine();e.setInputType(8194);e.setHint("USD");
  AlertDialog d=new AlertDialog.Builder(this).setTitle(new String[]{"Record deposit","Record withdrawal","First milestone"}[mode]).setView(e).setNegativeButton("Cancel",null).setPositiveButton("Save",null).show();
  d.getButton(-1).setOnClickListener(v->{String input=e.getText().toString().trim();if(!input.matches("[0-9]{1,8}([.][0-9]{1,2})?")){e.setError("Dollars and cents");return;}long n=new java.math.BigDecimal(input).movePointRight(2).longValueExact();if(n<=0){e.setError("Enter positive amount");return;}
   if(mode==2)prefs().edit().putLong("goalCents",n).apply();
   else{long old=saved(),p=peak(),next=old+(mode==0?n:-n);int before=level();if(next<0||next>9999999999L){e.setError("Outside savings limits");return;}prefs().edit().putLong("savingsCents",next).putLong("peakCents",Math.max(p,next)).apply();react(mode==1?"Savings updated":level()>before?"Milestone!":"Savings grew!");}
   d.dismiss();render();
  });
 }
 class Nova extends View{
  Paint p=new Paint(3);Nova(){super(Watch.this);setContentDescription("Savings companion "+tier());}
  void rect(Canvas c,float l,float t,float r,float b,float rad,int color){p.setColor(color);c.drawRoundRect(l,t,r,b,rad,rad,p);}
  protected void onDraw(Canvas c){super.onDraw(c);float w=getWidth(),h=getHeight(),scale=Math.min(w/150,h/116);double t=SystemClock.uptimeMillis()/1000.,e=(SystemClock.uptimeMillis()-eventAt)/1000.;boolean active=e<2.8&&!event.isEmpty(),positive=active&&(event.contains("Income")||event.contains("grew")||event.contains("Milestone"));boolean moving=android.animation.ValueAnimator.areAnimatorsEnabled();c.drawColor(level()>=3?0xffe1f4e9:0xffe9e0fa);c.save();c.translate(w/2,h*.47f);c.scale(scale,scale);
   p.setColor(0xffa584e7);for(int i=0;i<level();i++)c.drawCircle((i%2==0?-1:1)*(48+i*2),-30+i*10,3+i/2f,p);
   if(moving)c.translate(0,(float)(Math.sin(t*2.4)*2-(positive?Math.abs(Math.sin(e*7))*Math.max(0,1-e/2.8)*12:0)));
   rect(c,-28,21,-14,38,6,0xff443586);rect(c,14,21,28,38,6,0xff443586);rect(c,-35,-29,37,31,14,0xff443586);rect(c,-37,-31,35,28,14,0xff9374ef);rect(c,-28,-20,26,17,11,0xfffaf6ff);boolean blink=moving&&t%4.7<.14;rect(c,-16,-10,-10,blink?-8:1,3,0xff443586);rect(c,10,-10,16,blink?-8:1,3,0xff443586);p.setColor(0xffed83b5);c.drawCircle(-20,8,3,p);c.drawCircle(20,8,3,p);p.setColor(positive?0xffe55b98:0xff443586);p.setTextSize(12);p.setTextAlign(Paint.Align.CENTER);c.drawText(positive?"♥":active?"−":"✦",0,12,p);rect(c,10,-42,13,-30,2,0xff443586);p.setColor(0xffffc34d);c.drawText("★",12,-42,p);c.restore();
   if(active){p.setColor(0xff443586);p.setTextSize(11*getResources().getDisplayMetrics().scaledDensity);p.setTextAlign(Paint.Align.CENTER);c.drawText(event,w/2,h-3,p);}if(moving)postInvalidateDelayed(50);else if(active)postInvalidateDelayed(250);
  }
 }
}
