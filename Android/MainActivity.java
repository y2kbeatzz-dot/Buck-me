package com.ksyusha.buckme;
import android.app.*;
import android.os.*;
import android.content.*;
import android.graphics.*;
import android.graphics.drawable.*;
import android.net.Uri;
import android.view.*;
import android.widget.*;
import android.text.*;
import com.google.zxing.qrcode.QRCodeWriter;
import com.google.zxing.BarcodeFormat;
import com.google.zxing.common.BitMatrix;
import java.util.Locale;

public class MainActivity extends Activity {
 SharedPreferences p;
 LinearLayout root;
 FrameLayout card;
 int slot;
 boolean back;
 String[] names={"Afterglow","Lagoon","Heatwave"};
 int bg=0xff100b20, panel=0xff261c40, lime=0xffeaff76, muted=0xffc1b2de;
 int dp(float n){return Math.round(n*getResources().getDisplayMetrics().density);}
 String get(String k){return p.getString(k,"");}
 String tag(){return get("tag");}
 String url(){return "https://cash.app/$"+tag();}
 GradientDrawable shape(int color,int radius){GradientDrawable d=new GradientDrawable();d.setColor(color);d.setCornerRadius(dp(radius));return d;}
 TextView label(String s,int size,int color){
  TextView t=new TextView(this);t.setText(s);t.setTextColor(color);t.setTextSize(size);t.setTypeface(Typeface.DEFAULT_BOLD);t.setGravity(Gravity.CENTER_VERTICAL);return t;
 }
 LinearLayout box(int dir){LinearLayout l=new LinearLayout(this);l.setOrientation(dir);l.setGravity(Gravity.CENTER_VERTICAL);return l;}
 void add(View v,int h,int gap){LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,h<0?-2:dp(h));lp.topMargin=dp(gap);root.addView(v,lp);}
 void part(LinearLayout l,View v,float w){LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(0,-1,w);lp.setMargins(dp(3),0,dp(3),0);l.addView(v,lp);}
 TextView button(String s,int color,Runnable act){TextView b=label(s,15,color==lime?bg:Color.WHITE);b.setGravity(17);b.setBackground(shape(color,18));b.setOnClickListener(v->act.run());return b;}
 void toast(String s){Toast.makeText(this,s,Toast.LENGTH_LONG).show();}
 public void onCreate(Bundle b){
  super.onCreate(b);p=getSharedPreferences("deck",0);slot=p.getInt("slot",0);show();
 }
 String money(double d){return String.format(Locale.US,"$%,.2f",d);}
 double num(String s){return s.isEmpty()?0:Double.parseDouble(s);}
 void show(){
  back=false;ScrollView scroll=new ScrollView(this);scroll.setBackgroundColor(bg);root=box(1);root.setPadding(dp(18),dp(18),dp(18),dp(40));scroll.addView(root);setContentView(scroll);
  scroll.setOnApplyWindowInsetsListener((v,i)->{v.setPadding(0,i.getSystemWindowInsetTop(),0,i.getSystemWindowInsetBottom());return i;});
  LinearLayout head=box(0);TextView logo=label("Buck Me",34,Color.WHITE);logo.setTypeface(Typeface.create("sans-serif-black",3));logo.setLetterSpacing(-.06f);part(head,logo,2);part(head,button("Edit card",panel,()->form(0)),1);add(head,50,0);
  add(label(tag().isEmpty()?"Set up your $Cashtag in Edit card":"$"+tag(),16,muted),-1,10);
  card=new FrameLayout(this);card.setCameraDistance(dp(1350));card.setBackground(shape(panel,24));card.setClipToOutline(true);card.setElevation(dp(9));add(card,205,18);
  card.post(()->{card.getLayoutParams().height=Math.round(card.getWidth()*660f/1080);card.requestLayout();});
  face();card.setContentDescription("Flip card for payment QR");card.setOnClickListener(v->flip());
  card.setOnTouchListener(new View.OnTouchListener(){float x,y;boolean drag;
   public boolean onTouch(View v,MotionEvent e){switch(e.getActionMasked()){
    case 0:x=e.getX();y=e.getY();drag=false;break;
    case 2:float dx=e.getX()-x,dy=e.getY()-y;if(Math.abs(dx)+Math.abs(dy)>dp(7))drag=true;
     v.setRotationY(Math.max(-19,Math.min(19,dx/dp(5))));v.setRotationX(Math.max(-15,Math.min(15,-dy/dp(5))));break;
    case 1:case 3:v.animate().rotationX(0).rotationY(0).setDuration(170).start();if(!drag&&e.getActionMasked()==1)v.performClick();break;}return true;}});
  LinearLayout choices=box(0);for(int i=0;i<3;i++){final int n=i;part(choices,button(names[i],i==slot?0xff7839e8:panel,()->{slot=n;p.edit().putInt("slot",n).apply();show();}),1);}add(choices,46,15);
  LinearLayout actions=box(0);part(actions,button("↗  Pay",lime,()->form(1)),1);part(actions,button("↙  Request",0xff7936ea,()->form(2)),1);add(actions,60,22);
  add(button("Show my QR   /   Flip card",panel,()->{if(tag().isEmpty())form(0);else flip();}),50,10);
  add(label("Family savings",23,Color.WHITE),-1,24);
  double a=num(get("saved")),g=num(get("goal"));add(label(money(a)+"   /   "+(g>0?money(g):"Set a goal"),18,lime),-1,9);
  ProgressBar bar=new ProgressBar(this,null,android.R.attr.progressBarStyleHorizontal);bar.setProgressTintList(android.content.res.ColorStateList.valueOf(lime));bar.setProgress(g>0?(int)Math.min(100,a/g*100):0);add(bar,14,9);
  add(button("Update savings",panel,()->form(3)),48,9);
  add(label("Local tracker only. Review payments in Cash App.\nIndependent project by Ksyusha (Ксюша)",13,muted),-1,20);
 }
 void flip(){if(tag().isEmpty()){form(0);return;}FrameLayout c=card;c.animate().rotationY(90).setDuration(160).withEndAction(()->{if(c!=card)return;back=!back;face();c.setRotationY(-90);c.animate().rotationY(0).setDuration(180).start();}).start();}
 void face(){
  card.removeAllViews();ImageView art=new ImageView(this);art.setImageResource(new int[]{R.drawable.coast0,R.drawable.coast1,R.drawable.coast2}[slot]);art.setScaleType(ImageView.ScaleType.CENTER_CROP);card.addView(art,-1,-1);
  if(back){try{BitMatrix m=new QRCodeWriter().encode(url(),BarcodeFormat.QR_CODE,512,512);Bitmap b=Bitmap.createBitmap(512,512,Bitmap.Config.ARGB_8888);for(int y=0;y<512;y++)for(int x=0;x<512;x++)b.setPixel(x,y,m.get(x,y)?Color.BLACK:Color.WHITE);ImageView q=new ImageView(this);q.setImageBitmap(b);q.setPadding(0,dp(10),0,dp(10));card.addView(q,-1,-1);}catch(Exception e){toast("Unable to generate QR");}return;}
  LinearLayout l=box(1);l.setPadding(dp(20),dp(12),dp(16),dp(16));TextView t=label("Buck Me",26,Color.WHITE);t.setTypeface(Typeface.create("sans-serif-black",3));l.addView(t);l.addView(new View(this),new LinearLayout.LayoutParams(-1,0,1));String last=get("last"+slot);l.addView(label(last.isEmpty()?"LINK CARD":"••••   "+last,21,Color.WHITE));String name=get("name"+slot);l.addView(label(name.isEmpty()?names[slot]:name,16,lime));card.addView(l,-1,-1);
 }
 void form(int mode){
  String[][] keys={{"tag","name"+slot,"last"+slot},{"recipient"},{"amount"},{"saved","goal"}};
  String[][] labels={{"Your $Cashtag","Card nickname","Last four digits only (optional)"},{"Recipient $Cashtag"},{"Request amount in USD"},{"Saved in USD","Goal in USD"}};
  LinearLayout fields=box(1);fields.setPadding(dp(22),dp(15),dp(22),dp(8));EditText[] in=new EditText[keys[mode].length];
  for(int i=0;i<in.length;i++){EditText e=in[i]=new EditText(this);fields.addView(label(labels[mode][i],14,muted));e.setSingleLine();e.setText(get(keys[mode][i]));if(mode>=2||i==2)e.setInputType(i==2?2:8194);e.setFilters(new InputFilter[]{new InputFilter.LengthFilter(i==2?4:21)});fields.addView(e,-1,dp(55));}
  if(mode==1)fields.addView(label("Check the recipient and enter the amount in Cash App.",14,muted));
  AlertDialog d=new AlertDialog.Builder(this).setTitle(new String[]{"Edit card","Pay","Request","Manual savings"}[mode]).setView(fields).setNegativeButton("Cancel",null).setPositiveButton(new String[]{"Save","Open Cash App","Share","Save"}[mode],null).show();
  d.getButton(-1).setOnClickListener(v->{String[] s=new String[in.length];for(int i=0;i<s.length;i++){s[i]=in[i].getText().toString().trim();if(mode>=2&&!s[i].matches("[0-9]{1,8}([.][0-9]{1,2})?")){in[i].setError("Enter dollars and cents");return;}}
   if(mode<2){s[0]=s[0].replaceFirst("^[$]","");if(!s[0].matches("(?=.*[A-Za-z])[A-Za-z0-9]{1,20}")){in[0].setError("Check Cashtag");return;}}
   if(mode==0&&!s[2].matches("([0-9]{4})?")){in[2].setError("Enter four digits or leave blank");return;}
   if(mode==2&&num(s[0])<1){in[0].setError("Minimum $1");return;}
   d.dismiss();try{
   if(mode==1)startActivity(new Intent(Intent.ACTION_VIEW,Uri.parse("https://cash.app/$"+s[0])));
   else if(mode==2){if(tag().isEmpty()){form(0);return;}startActivity(Intent.createChooser(new Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT,"Please send "+money(num(s[0]))+" to $"+tag()+" via "+url()),"Share request"));}
   else{SharedPreferences.Editor ed=p.edit();for(int i=0;i<s.length;i++)ed.putString(keys[mode][i],s[i]);ed.apply();show();}
   }catch(ActivityNotFoundException ex){toast("No compatible app installed");}
  });
 }
}
