package com.ksyusha.buckme;
import android.app.*;
import android.hardware.*;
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

public class MainActivity extends Activity implements SensorEventListener {
 SharedPreferences p;
 LinearLayout root;
 FrameLayout card;
 int slot;
 boolean back;
 String[] names={"Neon Nights", "Ocean Drive", "Heatwave", "Midnight Chrome", "Millionaire", "Lavender Dreams", "Vice Sunset", "Blackout", "Blood Money", "Cotton Candy", "Florida Fever", "Diamond District", "Phantom", "Cyber Circuit", "Gothic Rose", "999", "Paradise Lost", "Hologram", "Retro Wave", "Ksyusha Edition"};
 String[] themes={"Buck Me Classic", "Vice Purple", "Miami Sunset", "Neon Paradise", "Tropical Nights", "Cyberpunk", "Midnight Black", "Gothic Romance", "Lavender Blush", "Angelic", "Retro Arcade", "Ocean Breeze", "Bubblegum Pink", "Christmas", "Halloween", "Ksyusha Special Edition"};
 int bg=0xff100b20, panel=0xff261c40, lime=0xffeaff76, muted=0xffc1b2de;
 int dp(float n){return Math.round(n*getResources().getDisplayMetrics().density);}
 String[] buckets={"Family savings","Vacation","Emergency fund","Gaming setup","Christmas","Car"};
 int bucket(){return p.getInt("bucket",0);}
 String actual(String k){return bucket()>0&&(k.equals("pot")||k.equals("saved")||k.equals("goal"))?k+bucket():k;}
 String get(String k){return p.getString(actual(k),"");}
 String tag(){return get("tag");}
 String url(){return "https://cash.app/$"+tag();}
 GradientDrawable shape(int color,int radius){GradientDrawable d=new GradientDrawable();d.setColor(color);d.setCornerRadius(dp(radius));return d;}
 TextView label(String s,int size,int color){
  TextView t=new TextView(this);t.setText(s);t.setTextColor(color);t.setTextSize(size);t.setTypeface(Typeface.DEFAULT_BOLD);t.setGravity(Gravity.CENTER_VERTICAL);return t;
 }
 LinearLayout box(int dir){LinearLayout l=new LinearLayout(this);l.setOrientation(dir);l.setGravity(Gravity.CENTER_VERTICAL);return l;}
 void add(View v,int h,int gap){LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,h<0?-2:dp(h));lp.topMargin=dp(gap);root.addView(v,lp);}
 void part(LinearLayout l,View v,float w){LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(0,-1,w);lp.setMargins(dp(3),0,dp(3),0);l.addView(v,lp);}
 boolean reduceMotion(){return flag("still")||!android.animation.ValueAnimator.areAnimatorsEnabled();}
 void settle(View v){v.animate().cancel();if(reduceMotion()){v.setRotationX(0);v.setRotationY(0);v.setTranslationX(0);return;}v.animate().rotationX(0).rotationY(0).translationX(0).setDuration(170).start();}
 TextView button(String s,int color,Runnable act){TextView b=label(s,15,Color.luminance(color)>.179?Color.BLACK:Color.WHITE);b.setGravity(17);b.setFocusable(true);b.setBackground(new RippleDrawable(android.content.res.ColorStateList.valueOf(0x22ffffff),shape(color,18),shape(Color.WHITE,18)));b.setAccessibilityDelegate(new View.AccessibilityDelegate(){@Override public void onInitializeAccessibilityNodeInfo(View host,android.view.accessibility.AccessibilityNodeInfo info){super.onInitializeAccessibilityNodeInfo(host,info);info.setClassName(Button.class.getName());}});b.setOnClickListener(v->{if(!flag("quiet"))v.performHapticFeedback(HapticFeedbackConstants.KEYBOARD_TAP);act.run();});return b;}
 void toast(String s){Toast.makeText(this,s,Toast.LENGTH_LONG).show();}
 public void onCreate(Bundle b){
  super.onCreate(b);p=getSharedPreferences("deck",0);slot=p.getInt("slot",0);page=Math.max(0,Math.min(2,getIntent().getIntExtra("tab",0)));readLedger();show();
 }
 String money(double d){return String.format(Locale.US,"$%,.2f",d);}
 double num(String s){return s.isEmpty()?0:Double.parseDouble(s);}
 void show(){
  touching=false;if(card!=null)card.animate().cancel();card=null;flipping=false;track();back=false;ScrollView scroll=new ScrollView(this);scroll.setBackgroundColor(bg);root=box(1);root.setPadding(dp(18),dp(18),dp(18),dp(40));scroll.addView(root);setContentView(scroll);
  scroll.setOnApplyWindowInsetsListener((v,i)->{v.setPadding(0,i.getSystemWindowInsetTop(),0,i.getSystemWindowInsetBottom());return i;});
  if(flag("secure")||flag("lock"))getWindow().addFlags(WindowManager.LayoutParams.FLAG_SECURE);else getWindow().clearFlags(WindowManager.LayoutParams.FLAG_SECURE);
  if(flag("lock")&&!unlocked){add(button("Unlock Buck Me",lime,()->unlock()),58,60);return;}
  accent=new int[]{0xff7536e9,0xff9945ff,0xffda4162,0xff008565,0xff14768c,0xff4157ed,0xff24242c,0xff882039,0xff9462c3,0xff477daa,0xffbe38aa,0xff007f96,0xffd53d92,0xff19734a,0xffbd510d,0xffa137ce}[p.getInt("theme",0)];
  if(blocked){add(button("Ledger unavailable · retry",lime,()->{readLedger();show();}),58,50);return;}
  if(page==0)scroll.setBackgroundColor(Color.rgb(255-(255-Color.red(accent))/16,255-(255-Color.green(accent))/16,255-(255-Color.blue(accent))/16));
  LinearLayout head=box(0);TextView logo=label(page==0?"ƀ":"Buck Me",34,page==0?accent:Color.WHITE);logo.setTypeface(Typeface.create("sans-serif-black",3));logo.setLetterSpacing(-.06f);logo.setOnClickListener(v->{if(++taps==7){taps=0;page=0;choose(19);toast("Ксюша ✦");}});part(head,logo,2);if(page==0)part(head,button(flag("hide")?"Reveal":"Hide",panel,()->toggle("hide")),1.3f);part(head,button(tag().isEmpty()?"Set up":"Edit card",accent,()->form(0)),1.5f);add(head,50,0);
  if(page!=0)nav();if(page==1){activity();return;}if(page==2){people();return;}if(page==3){studio();return;}
  card=new FrameLayout(this);card.setCameraDistance(dp(1350));card.setBackground(shape(panel,24));card.setClipToOutline(true);card.setElevation(dp(9));add(card,205,18);
  FrameLayout sized=card;sized.post(()->{sized.getLayoutParams().height=Math.round(Math.max(dp(152),sized.getWidth()/2.05f));sized.requestLayout();});
  face();card.setContentDescription("Flip card for payment QR");card.setOnClickListener(v->flip());
  card.setOnLongClickListener(v->{inspectCard();return true;});
  card.setOnTouchListener(new View.OnTouchListener(){float x,y;long started;boolean drag,held;View pressed;Runnable hold=()->{if(pressed!=null&&pressed==card){held=true;pressed.performLongClick();}};
   public boolean onTouch(View v,MotionEvent e){switch(e.getActionMasked()){
    case MotionEvent.ACTION_DOWN:if(flipping)return true;v.animate().cancel();held=false;touching=true;pressed=v;v.postDelayed(hold,550);x=e.getRawX();y=e.getRawY();started=e.getEventTime();drag=false;break;
    case MotionEvent.ACTION_MOVE:if(!touching||held)break;float dx=e.getRawX()-x,dy=e.getRawY()-y;if(Math.abs(dx)+Math.abs(dy)>dp(7)){drag=true;v.removeCallbacks(hold);}
     if(Math.abs(dx)>dp(9)&&Math.abs(dx)>Math.abs(dy)*1.25f)v.getParent().requestDisallowInterceptTouchEvent(true);if(reduceMotion())break;v.setRotationY(Math.max(-19,Math.min(19,dx/dp(5))));v.setRotationX(Math.max(-15,Math.min(15,-dy/dp(5))));break;
    case MotionEvent.ACTION_UP:case MotionEvent.ACTION_CANCEL:
     if(!touching)break;touching=false;v.removeCallbacks(hold);pressed=null;v.getParent().requestDisallowInterceptTouchEvent(false);
     float tx=e.getRawX()-x,ty=e.getRawY()-y;
     int delta=swipeDelta(tx,ty,e.getEventTime()-started);
     if(!held&&e.getActionMasked()==MotionEvent.ACTION_UP&&delta!=0){choose(DesignInteraction.wrapped(slot,delta,names.length));return true;}
     settle(v);if(!held&&!drag&&e.getActionMasked()==MotionEvent.ACTION_UP)v.performClick();break;
    }return true;}});
  LinearLayout designControls=box(0);
  TextView prev=button("‹",panel,()->choose(DesignInteraction.wrapped(slot,-1,names.length)));prev.setContentDescription("Previous card design");part(designControls,prev,1);
  TextView picker=button(names[slot]+"  ·  "+(slot+1)+"/"+names.length,accent,()->chooseDesign());picker.setContentDescription("Choose card design, "+names[slot]);part(designControls,picker,4);
  TextView next=button("›",panel,()->choose(DesignInteraction.wrapped(slot,1,names.length)));next.setContentDescription("Next card design");part(designControls,next,1);add(designControls,50,10);
  savingsTile();
  TextView perks=button("✦    Perks                                  ›",Color.WHITE,()->{
   dialog=new AlertDialog.Builder(this).setTitle("Perks").setMessage("Personalize your card in Studio. Earn optional XP for setting goals, tracking your budget and saving.").setPositiveButton("Studio",(d,w)->{page=3;show();}).setNegativeButton("Close",null).show();
  });perks.setTextColor(panel);add(perks,47,10);
  LinearLayout actions=box(0);part(actions,button("↗  Pay",panel,()->form(1)),1);part(actions,button("↙  Request",accent,()->form(2)),1);add(actions,60,22);
  add(button("Show my QR   /   Flip card",panel,()->{if(tag().isEmpty())form(0);else flip();}),50,10);
  add(button("Tap to pay   ·   Wallet & Cash App",panel,()->wallet()),48,10);
  nav();
  LinearLayout details=box(1);details.setBackground(shape(bg,20));details.setPadding(dp(14),dp(12),dp(14),dp(20));add(details,-1,15);root=details;
  if(!get("alias").isEmpty())add(label(get("alias")+"   "+get("pronouns"),20,Color.WHITE),-1,12);if(!get("bio").isEmpty())add(label(get("bio"),14,muted),-1,4);
  add(label(tag().isEmpty()?"Set up your $Cashtag in Edit card":"$"+tag(),16,muted),-1,10);
  add(button((get("name"+slot).isEmpty()?names[slot]:get("name"+slot))+(get("last"+slot).isEmpty()?"":" •••• "+get("last"+slot))+"   /   Choose design",accent,()->{
   chooseDesign();
  }),48,14);
  summary();
  add(button("Savings   /   "+buckets[bucket()],panel,()->{dialog=new AlertDialog.Builder(this).setTitle("Savings pots").setItems(buckets,(d,i)->{p.edit().putInt("bucket",i).apply();show();}).show();}),48,16);
  double all=0;for(int i=0;i<buckets.length;i++)all+=num(p.getString(i==0?"saved":"saved"+i,""));
  add(label("All pots  "+masked(all),14,muted),-1,8);
  add(label(get("pot").isEmpty()?buckets[bucket()]:get("pot"),23,Color.WHITE),-1,24);
  double a=num(get("saved")),g=num(get("goal"));add(label(masked(a)+"   /   "+(g>0?masked(g):"Set a goal"),18,lime),-1,9);
  ProgressBar bar=new ProgressBar(this,null,android.R.attr.progressBarStyleHorizontal);bar.setProgressTintList(android.content.res.ColorStateList.valueOf(lime));bar.setProgress(g>0?(int)Math.min(100,a/g*100):0);add(bar,14,9);
  if(!flag("noXP")){int xp=(tag().isEmpty()?0:10)+(entries().length()>0?10:0)+(num(get("budget"))>0?10:0)+(g>0?10:0)+(g>0&&a>=g?60:0);
   add(label("★  "+xp+" XP   ·   "+(xp>=100?"Goal champion":"Saver"),16,lime),-1,10);}
  if(g>0&&a>=g)add(label("★ Goal reached",17,lime),-1,10);   add(button("Update savings",panel,()->form(3)),48,9);
  add(label("Local tracker only. Review payments in Cash App.\nIndependent project by Ksyusha (Ксюша)",13,muted),-1,20);
 }
 void savingsTile(){
  LinearLayout tile=box(1);GradientDrawable frame=shape(Color.WHITE,20);frame.setStroke(dp(2),panel);tile.setBackground(frame);tile.setPadding(dp(10),dp(10),dp(10),dp(10));
  ImageView pig=new ImageView(this);pig.setImageResource(R.drawable.piggy);pig.setBackground(shape(0xfff4edff,14));tile.addView(pig,-1,dp(120));
  double saved=num(get("saved")),goal=num(get("goal"));
  TextView value=label(masked(saved),25,accent);value.setGravity(17);tile.addView(value,-1,-2);
  ProgressBar meter=new ProgressBar(this,null,android.R.attr.progressBarStyleHorizontal);meter.setProgressTintList(android.content.res.ColorStateList.valueOf(accent));meter.setProgress(goal>0?(int)Math.min(100,saved/goal*100):0);meter.setPadding(dp(45),0,dp(45),0);tile.addView(meter,-1,dp(14));
  TextView hint=label(goal==0?"Set your first goal":saved>=goal?"Goal reached!":masked(goal-saved)+" to next goal",14,panel);hint.setGravity(17);tile.addView(hint,-1,dp(34));
  TextView title=button((get("pot").isEmpty()?buckets[bucket()]:get("pot"))+"   ⌄",0xfff3eefb,()->{dialog=new AlertDialog.Builder(this).setTitle("Savings pots").setItems(buckets,(d,i)->{p.edit().putInt("bucket",i).apply();show();}).show();});title.setTextColor(panel);tile.addView(title,-1,dp(44));
  tile.setOnClickListener(v->form(3));add(tile,-1,13);
 }
 int swipeDelta(float dx,float dy,long elapsed){float density=getResources().getDisplayMetrics().density;return DesignInteraction.swipeDelta(dx/density,dy/density,elapsed);}
 void choose(int n){if(n<0||n>=names.length)return;slot=n;p.edit().putInt("slot",n).apply();show();}
 boolean flipping=false;
 void flip(){if(tag().isEmpty()){form(0);return;}if(card==null||flipping)return;FrameLayout c=card;c.animate().cancel();if(reduceMotion()){back=!back;c.setRotationX(0);c.setRotationY(0);face();return;}flipping=true;c.animate().rotationX(0).rotationY(90).setDuration(145).withEndAction(()->{if(c!=card)return;back=!back;face();c.setRotationY(-90);c.animate().rotationY(0).setDuration(175).withEndAction(()->{if(c==card)flipping=false;}).start();}).start();}
 void placeSheet(AlertDialog sheet){
  Window w=sheet.getWindow();if(w==null)return;
  w.setGravity(Gravity.BOTTOM);w.setLayout(Math.min(getResources().getDisplayMetrics().widthPixels,dp(560)),-2);
  w.setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE);
  if(reduceMotion())w.setWindowAnimations(0);
 }
 void chooseDesign(){
  final int[] draft={slot};final boolean[] moving={false};
  LinearLayout content=box(1);content.setBackgroundColor(0xfffaf7ff);content.setPadding(dp(18),dp(14),dp(18),dp(20));
  ImageView preview=new ImageView(this);preview.setScaleType(ImageView.ScaleType.CENTER_CROP);preview.setBackground(shape(panel,20));preview.setClipToOutline(true);content.addView(preview,-1,dp(168));
  preview.post(()->{int width=preview.getWidth();if(width>0){preview.getLayoutParams().height=Math.min(dp(220),Math.round(width/1.636f));preview.requestLayout();}});
  LinearLayout controls=box(0);TextView title=label("",19,Color.WHITE);title.setGravity(Gravity.CENTER);title.setTextColor(panel);title.setAccessibilityLiveRegion(View.ACCESSIBILITY_LIVE_REGION_POLITE);
  TextView count=label("",13,panel);count.setGravity(Gravity.CENTER);
  TextView prev=button("‹",panel,()->{}),next=button("›",panel,()->{});prev.setContentDescription("Previous design");next.setContentDescription("Next design");
  LinearLayout titleStack=box(1);titleStack.addView(title,-1,-2);titleStack.addView(count,-1,-2);part(controls,prev,1);part(controls,titleStack,4);part(controls,next,1);content.addView(controls,-1,dp(70));
  ProgressBar progress=new ProgressBar(this,null,android.R.attr.progressBarStyleHorizontal);progress.setMax(names.length);progress.setProgressTintList(android.content.res.ColorStateList.valueOf(accent));progress.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO);content.addView(progress,-1,dp(8));
  Runnable refresh=()->{
   int i=draft[0];java.io.File custom=new java.io.File(getFilesDir(),"skin"+i+".jpg");
   Bitmap art=custom.exists()?BitmapFactory.decodeFile(custom.getPath()):null;
   if(art!=null)preview.setImageBitmap(art);else preview.setImageResource(getResources().getIdentifier("coast"+i,"drawable",getPackageName()));
   title.setText(names[i]);count.setText((i+1)+" of "+names.length+(i==slot?" · current":" · preview"));
   progress.setProgress(i+1);prev.setEnabled(i>0);next.setEnabled(i<names.length-1);prev.setAlpha(i>0?1f:.4f);next.setAlpha(i<names.length-1?1f:.4f);
  };
  java.util.function.IntConsumer step=delta->{int target=DesignInteraction.bounded(draft[0],delta,names.length);if(target==draft[0]){settle(preview);return;}
   preview.animate().cancel();draft[0]=target;refresh.run();preview.setTranslationX(0);if(!reduceMotion()){preview.setAlpha(.60f);preview.animate().alpha(1).setDuration(170).start();}else preview.setAlpha(1);
  };
  prev.setOnClickListener(v->step.accept(-1));next.setOnClickListener(v->step.accept(1));
  preview.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO);
  preview.setOnTouchListener(new View.OnTouchListener(){float x,y;long start;
   public boolean onTouch(View v,MotionEvent e){switch(e.getActionMasked()){
    case MotionEvent.ACTION_DOWN:preview.animate().cancel();preview.setAlpha(1);x=e.getRawX();y=e.getRawY();start=e.getEventTime();moving[0]=true;return true;
    case MotionEvent.ACTION_MOVE:if(!moving[0])return true;float dx=e.getRawX()-x,dy=e.getRawY()-y;if(Math.abs(dx)>dp(9)&&Math.abs(dx)>Math.abs(dy)*1.25f){v.getParent().requestDisallowInterceptTouchEvent(true);if(!reduceMotion())v.setTranslationX(Math.max(-dp(30),Math.min(dp(30),dx*.24f)));}return true;
    case MotionEvent.ACTION_UP:case MotionEvent.ACTION_CANCEL:
     moving[0]=false;v.getParent().requestDisallowInterceptTouchEvent(false);
     float tx=e.getRawX()-x,ty=e.getRawY()-y;int delta=swipeDelta(tx,ty,e.getEventTime()-start);if(e.getActionMasked()==MotionEvent.ACTION_UP&&delta!=0)step.accept(delta);else settle(v);return true;
    default:return true;
   }}
  });
  refresh.run();
  ScrollView scroll=new ScrollView(this);scroll.addView(content);
  AlertDialog picker=new AlertDialog.Builder(this).setTitle("Card designs").setView(scroll).setNegativeButton("Cancel",null).setPositiveButton("Use this design",(d,w)->choose(draft[0])).create();
  dialog=picker;picker.show();placeSheet(picker);
 }

 void face(){
  card.removeAllViews();ImageView art=new ImageView(this);art.setImageResource(new int[]{R.drawable.coast0,R.drawable.coast1,R.drawable.coast2,R.drawable.coast3,R.drawable.coast4,R.drawable.coast5,R.drawable.coast6,R.drawable.coast7,R.drawable.coast8,R.drawable.coast9,R.drawable.coast10,R.drawable.coast11,R.drawable.coast12,R.drawable.coast13,R.drawable.coast14,R.drawable.coast15,R.drawable.coast16,R.drawable.coast17,R.drawable.coast18,R.drawable.coast19}[slot]);if(photo().exists()){art.setImageBitmap(BitmapFactory.decodeFile(photo().getPath()));art.setColorFilter(0x55000000,PorterDuff.Mode.SRC_OVER);}art.setScaleType(ImageView.ScaleType.CENTER_CROP);card.addView(art,-1,-1);
  if(back){try{BitMatrix m=new QRCodeWriter().encode(url(),BarcodeFormat.QR_CODE,512,512);Bitmap b=Bitmap.createBitmap(512,512,Bitmap.Config.ARGB_8888);int[] pixels=new int[512*512];for(int y=0;y<512;y++)for(int x=0;x<512;x++)pixels[y*512+x]=m.get(x,y)?Color.BLACK:Color.WHITE;b.setPixels(pixels,0,512,0,0,512,512);ImageView q=new ImageView(this);q.setImageBitmap(b);q.setPadding(0,dp(10),0,dp(10));card.addView(q,-1,-1);}catch(Exception e){toast("Unable to generate QR");}return;}
  LinearLayout l=box(1);l.setPadding(dp(20),dp(12),dp(16),dp(16));l.setBackgroundColor(0x62000000);TextView t=label("buckme",19,Color.WHITE);t.setTypeface(Typeface.create("sans-serif-black",3));l.addView(t);
  long cents=0;org.json.JSONArray records=entries();for(int i=0;i<records.length();i++)cents+=records.optJSONObject(i).optLong("cents");
  TextView amount=label(masked(cents/100.0),39,Color.WHITE);amount.setGravity(Gravity.END|Gravity.CENTER_VERTICAL);amount.setSingleLine();amount.setAutoSizeTextTypeUniformWithConfiguration(14,40,1,2);l.addView(amount,new LinearLayout.LayoutParams(-1,0,1));
  TextView account=label("   ▣   Checking Account · Manual",14,Color.WHITE);GradientDrawable outline=shape(0x44000000,18);outline.setStroke(dp(1),Color.WHITE);account.setBackground(outline);l.addView(account,-1,dp(34));card.addView(l,-1,-1);
 }
 void form(int mode){
  if(mode==2&&tag().isEmpty()){form(0);return;}   String[][] keys={{"tag","name"+slot,"last"+slot},{"recipient"},{"amount"},{"saved","goal"}};
  String[][] labels={{"Your $Cashtag","Card nickname","Last four digits only (optional)"},{"Recipient $Cashtag"},{"Request amount in USD"},{"Saved in USD","Goal in USD"}};
  LinearLayout fields=box(1);fields.setPadding(dp(22),dp(15),dp(22),dp(8));EditText[] in=new EditText[keys[mode].length];
  for(int i=0;i<in.length;i++){EditText e=in[i]=new EditText(this);fields.addView(label(labels[mode][i],14,muted));e.setSingleLine();e.setText(mode==1?recipient:get(keys[mode][i]));recipient="";if(mode>=2||i==2)e.setInputType(i==2?2:8194);e.setFilters(new InputFilter[]{new InputFilter.LengthFilter(i==2?4:21)});fields.addView(e,-1,dp(55));}
  EditText pay=mode==1?input(fields,"Amount in USD","",true):null;
  if(mode==1)fields.addView(label("Check the recipient and enter the amount in Cash App.",14,muted));
  EditText memo=mode==2?input(fields,"Note or emoji","",false):null;
  ScrollView scrollFields=new ScrollView(this);scrollFields.addView(fields);
  AlertDialog d=new AlertDialog.Builder(this).setTitle(new String[]{"Edit card","Pay","Request","Manual savings"}[mode]).setView(scrollFields).setNegativeButton("Cancel",null).setPositiveButton(new String[]{"Save","Review","Share","Save"}[mode],null).show();
  dialog=d;placeSheet(d);d.getButton(-1).setOnClickListener(v->{String[] s=new String[in.length];for(int i=0;i<s.length;i++){s[i]=in[i].getText().toString().trim();if(mode>=2&&!s[i].matches("[0-9]{1,8}([.][0-9]{1,2})?")){in[i].setError("Enter dollars and cents");return;}}
   if(mode<2){s[0]=s[0].replaceFirst("^[$]","");if(!s[0].matches("(?=.*[A-Za-z])[A-Za-z0-9]{1,20}")){in[0].setError("Check Cashtag");return;}}
   if(mode==0&&!s[2].matches("([0-9]{4})?")){in[2].setError("Enter four digits or leave blank");return;}
   if(mode==2&&num(s[0])<1){in[0].setError("Minimum $1");return;}
   if(mode==1&&(!valid(pay)||num(pay.getText().toString())<1)){pay.setError("Enter at least $1");return;}
   d.dismiss();try{
   if(mode==1){
    LinearLayout review=box(1);review.setBackgroundColor(0xfffaf7ff);review.setPadding(dp(24),dp(10),dp(24),dp(18));
    TextView amount=label(money(num(pay.getText().toString())),32,accent);amount.setGravity(Gravity.CENTER);review.addView(amount,-1,dp(58));
    TextView to=label("To $"+s[0],19,panel);to.setGravity(Gravity.CENTER);review.addView(to,-1,dp(42));
    TextView safety=label("Nothing has been sent. Enter this amount and confirm the recipient in Cash App.",15,panel);safety.setGravity(Gravity.CENTER);review.addView(safety,-1,-2);
    AlertDialog confirm=new AlertDialog.Builder(this).setTitle("Review payment").setView(review).setNegativeButton("Edit",(x,y)->{dialog=d;d.show();placeSheet(d);}).setPositiveButton("Open Cash App",(x,y)->{try{startActivity(new Intent(Intent.ACTION_VIEW,Uri.parse("https://cash.app/$"+s[0])));}catch(ActivityNotFoundException e){toast("Cannot open Cash App");}}).create();
    dialog=confirm;confirm.show();placeSheet(confirm);
   }
   else if(mode==2){if(tag().isEmpty()){form(0);return;}startActivity(Intent.createChooser(new Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT,"Please send "+money(num(s[0]))+" to $"+tag()+" via "+url()+"  "+memo.getText()),"Share request"));}
   else{SharedPreferences.Editor ed=p.edit();for(int i=0;i<s.length;i++)ed.putString(actual(keys[mode][i]),s[i]);ed.apply();show();}
   }catch(ActivityNotFoundException ex){toast("No compatible app installed");}
  });
 }
 int taps=0; int page=0;
 boolean unlocked=false,authenticating=false;
 AlertDialog dialog;
 String[] cats={"Food","Rent","Travel","Games","Bills","Work","Other"};
 boolean flag(String k){return p.getBoolean(k,false);}
 String masked(double d){return flag("hide")?"••••":money(d);}
 void toggle(String k){p.edit().putBoolean(k,!flag(k)).apply();show();}
 void set(String k,String v){p.edit().putString(actual(k),v).apply();}
 String month(){return new java.text.SimpleDateFormat("yyyy-MM",Locale.US).format(new java.util.Date());}
 org.json.JSONArray entries(){
  try{return new org.json.JSONArray(plaintext);}catch(Exception e){return new org.json.JSONArray();}
 }
 void nav(){
  LinearLayout tabs=box(0);int i=0;
  for(String s:new String[]{"Wallet","Activity","People","Studio"}){
   final int n=i++;TextView b=button(s,n==page?accent:panel,()->{page=n;show();});b.setTextSize(13);part(tabs,b,1);
  }add(tabs,46,14);
 }
 int accent=0xff7936ea;
 void meter(double value){
  ProgressBar bar=new ProgressBar(this,null,android.R.attr.progressBarStyleHorizontal);
  bar.setProgressTintList(android.content.res.ColorStateList.valueOf(lime));bar.setProgress((int)(Math.min(1,value)*100));add(bar,12,4);
 }
 void summary(){
  double plus=0,minus=0;double[] totals=new double[cats.length];org.json.JSONArray a=entries();String m=month();
  for(int i=0;i<a.length();i++){org.json.JSONObject r=a.optJSONObject(i);if(!r.optString("day").startsWith(m))continue;
   double n=r.optLong("cents")/100.0;if(n>=0)plus+=n;else{minus-=n;totals[r.optInt("group")]-=n;}
  }
  add(label("THIS MONTH   /   MANUAL",13,muted),-1,22);add(label(masked(plus-minus),32,lime),-1,5);
  add(label("In  "+masked(plus)+"      Out  "+masked(minus),16,Color.WHITE),-1,6);
  double budget=num(get("budget"));if(budget>0){add(label("Budget left   "+masked(budget-minus),15,muted),-1,10);meter(minus/budget);}
  if(page==1)for(int j=0;j<cats.length;j++)if(totals[j]>0){add(label(cats[j]+"  "+masked(totals[j]),14,Color.WHITE),-1,12);meter(totals[j]/minus);}
  if(budget>0&&minus>=budget)add(label("Monthly budget reached",15,lime),-1,8);
  if(page==0&&a.length()>0){
   add(label("Recent activity",17,Color.WHITE),-1,12);
   for(int i=a.length()-1;i>=Math.max(0,a.length()-3);i--){org.json.JSONObject r=a.optJSONObject(i);add(label(cats[r.optInt("group")]+"   "+masked(r.optLong("cents")/100.0)+"   "+r.optString("note"),14,muted),-1,6);}
  }
  add(button("＋   Record activity",panel,()->record()),48,10);
 }
 EditText input(LinearLayout l,String hint,String value,boolean numeric){
  l.addView(label(hint,14,muted));EditText e=new EditText(this);e.setSingleLine();if(numeric)e.setInputType(8194);e.setFilters(new InputFilter[]{new InputFilter.LengthFilter(numeric?11:80)});e.setText(value);l.addView(e,-1,dp(52));return e;
 }
 void sheet(String title,LinearLayout l,Runnable ok){
  l.setPadding(dp(20),dp(10),dp(20),dp(10));ScrollView sc=new ScrollView(this);sc.addView(l);
  dialog=new AlertDialog.Builder(this).setTitle(title).setView(sc).setNegativeButton("Cancel",null).setPositiveButton("Continue",null).show();
  dialog.getButton(-1).setOnClickListener(v->ok.run());
 }
 boolean valid(EditText e){if(!e.getText().toString().matches("[0-9]{1,8}([.][0-9]{1,2})?")){e.setError("Enter dollars and cents");return false;}return true;}
 void record(){record(-1);}
 void record(int index){
  LinearLayout l=box(1);EditText amount=input(l,"Amount in USD","",true),note=input(l,"Note","",false);
  Spinner category=new Spinner(this);category.setAdapter(new ArrayAdapter<String>(this,android.R.layout.simple_spinner_dropdown_item,cats));l.addView(category,-1,dp(50));
  CheckBox income=new CheckBox(this);income.setText("Income (unchecked = expense)");l.addView(income);
  if(index<0&&!scanNote.isEmpty()){note.setText(scanNote);amount.setText(scanSum);scanNote="";scanSum="";}
  if(index>=0){org.json.JSONObject old=entries().optJSONObject(index);amount.setText(String.format(Locale.US,"%.2f",Math.abs(old.optLong("cents"))/100.0));income.setChecked(old.optLong("cents")>0);category.setSelection(old.optInt("group"));note.setText(old.optString("note"));}
  sheet("Manual entry",l,()->{
   if(!valid(amount))return;long cents=Math.round(num(amount.getText().toString())*100);if(cents<=0){amount.setError("Must be positive");return;}
   try{org.json.JSONObject r=new org.json.JSONObject();r.put("cents",income.isChecked()?cents:-cents);r.put("note",note.getText().toString());r.put("group",category.getSelectedItemPosition());r.put("day",new java.text.SimpleDateFormat("yyyy-MM-dd",Locale.US).format(new java.util.Date()));org.json.JSONArray rows=entries();if(index>=0){r.put("day",rows.getJSONObject(index).getString("day"));rows.put(index,r);}else rows.put(r);saveLedger(rows.toString());dialog.dismiss();show();}catch(Exception ex){toast("Could not save entry");}
  });
 }
 void activity(){
  add(button(scanNote.isEmpty()?"Scan receipt from photos":"Review receipt",accent,()->{
   if(!scanNote.isEmpty()){reviewScan();return;}
   try{startActivityForResult(new Intent(Intent.ACTION_OPEN_DOCUMENT).setType("image/*").addCategory(Intent.CATEGORY_OPENABLE),93);}catch(Exception e){toast("Image picker unavailable");}
  }),50,12);
  summary();EditText find=new EditText(this);find.setHint("Search category, note or YYYY-MM");add(find,56,12);LinearLayout list=box(1);
  StringBuilder report=new StringBuilder();Runnable filter=()->{
   report.setLength(0);list.removeAllViews();org.json.JSONArray a=entries();
   for(int i=a.length()-1;i>=0;i--){final int id=i;org.json.JSONObject r=a.optJSONObject(i);
    String title=r.optString("day")+"   "+cats[r.optInt("group")]+"   "+r.optString("note");
    if(!title.toLowerCase(Locale.ROOT).contains(find.getText().toString().toLowerCase(Locale.ROOT)))continue;
    String line=title+"\n"+masked(r.optLong("cents")/100.0);report.append(line).append("\n\n");
    TextView row=label(line,16,Color.WHITE);row.setPadding(0,dp(14),0,dp(14));row.setOnClickListener(v->record(id));row.setOnLongClickListener(v->{dialog=new AlertDialog.Builder(this).setTitle("Delete this entry?").setNegativeButton("Cancel",null).setPositiveButton("Delete",(d,w)->{a.remove(id);try{saveLedger(a.toString());show();}catch(Exception err){toast("Entry preserved");}}).show();return true;});list.addView(row,-1,-2);
   }if(list.getChildCount()==0)list.addView(label("No matching entries",15,muted));
  };find.addTextChangedListener(new TextWatcher(){public void beforeTextChanged(CharSequence s,int a,int b,int c){}public void onTextChanged(CharSequence s,int a,int b,int c){}public void afterTextChanged(Editable s){filter.run();}});filter.run();
  if(!flag("hide"))add(button("Share filtered report",panel,()->{if(report.length()>0&&report.length()<90000)share(report.toString());else toast("Select a smaller set of entries");}),48,10);
  add(label("Tap to edit · Hold to delete",13,muted),-1,12);add(list,-1,12);
 }
 void share(String text){try{startActivity(Intent.createChooser(new Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT,text),"Share"));}catch(Exception e){toast("No sharing app available");}}
 void people(){
  add(button("Cash App & Google Wallet",panel,()->wallet()),50,12);
  add(button("Split a bill",accent,()->{LinearLayout l=box(1);EditText sum=input(l,"Bill in USD","",true),count=input(l,"People","2",true);
   sheet("Split a bill",l,()->{if(!valid(sum))return;String c=count.getText().toString();if(!c.matches("[0-9]{1,2}")||num(c)<2||num(c)>30){count.setError("2 to 30 people");return;}
    long n=(long)num(c),a=Math.round(num(sum.getText().toString())*100);dialog.dismiss();String s=money((a/n)/100.0)+" each"+(a%n==0?"":" · "+(a%n)+" people add one cent each");
    dialog=new AlertDialog.Builder(this).setTitle("Split between "+n).setMessage(s).setPositiveButton("Share",(d,w)->share(s+(tag().isEmpty()?"":"\n"+url()))).setNegativeButton("Close",null).show();
   });}),54,18);
  if(!tag().isEmpty()){add(button("Share my payment link",panel,()->share(url())),50,10);
  add(button("Copy link",panel,()->{((android.content.ClipboardManager)getSystemService(CLIPBOARD_SERVICE)).setPrimaryClip(ClipData.newPlainText("Cash App",url()));toast("Copied");}),48,8);}
  add(button("＋  Save contact",panel,()->{LinearLayout l=box(1);EditText e=input(l,"Cashtag","",false);sheet("Save contact",l,()->{String s=e.getText().toString().trim().replaceFirst("^[$]","");
   if(!s.matches("(?=.*[A-Za-z])[A-Za-z0-9]{1,20}")||(","+get("people")+",").toLowerCase(Locale.ROOT).contains(","+s.toLowerCase(Locale.ROOT)+",")){e.setError("Check tag or existing contacts");return;}
   set("people",get("people").isEmpty()?s:get("people")+","+s);dialog.dismiss();show();});}),50,10);
  EditText search=new EditText(this);search.setHint("Find saved contacts");add(search,52,10);
  java.util.ArrayList<View> contactViews=new java.util.ArrayList<>();
  search.addTextChangedListener(new TextWatcher(){public void beforeTextChanged(CharSequence s,int a,int b,int c){}public void afterTextChanged(Editable s){}public void onTextChanged(CharSequence s,int a,int b,int c){for(View v:contactViews)v.setVisibility(v.getTag().toString().toLowerCase(Locale.ROOT).contains(s.toString().toLowerCase(Locale.ROOT).replace("$",""))?View.VISIBLE:View.GONE);}});
  for(String t:get("people").split(","))if(!t.isEmpty()){
   LinearLayout l=box(0);l.setTag(t);contactViews.add(l);part(l,button("Pay $"+t,panel,()->{recipient=t;form(1);}),3);part(l,button("Remove",panel,()->{java.util.List<String> all=new java.util.ArrayList<>(java.util.Arrays.asList(get("people").split(",")));all.remove(t);set("people",String.join(",",all));show();}),1.5f);add(l,54,12);}
 }
 String recipient="";
 java.io.File photo(){return new java.io.File(getFilesDir(),"skin"+slot+".jpg");}
 void studio(){
  ImageView sample=new ImageView(this);sample.setScaleType(ImageView.ScaleType.CENTER_CROP);sample.setBackground(shape(accent,14));sample.setClipToOutline(true);
  if(photo().exists())sample.setImageBitmap(BitmapFactory.decodeFile(photo().getPath()));else sample.setImageResource(getResources().getIdentifier("coast"+slot,"drawable",getPackageName()));
  add(sample,155,14);
  add(button("Select design  ·  "+names[slot],panel,()->chooseDesign()),50,8);
  add(button("3D foil viewer",accent,()->{
   Bitmap image=photo().exists()?BitmapFactory.decodeFile(photo().getPath()):null;
   if(image==null)image=BitmapFactory.decodeResource(getResources(),getResources().getIdentifier("coast"+slot,"drawable",getPackageName()));
   Prism mesh=new Prism(this,image,p.getInt("foil",65)/100f);
   dialog=new AlertDialog.Builder(this,android.R.style.Theme_Material_NoActionBar_Fullscreen).setView(mesh).setPositiveButton("Close",null).show();
   dialog.setOnDismissListener(d->mesh.onPause());
  }),48,12);
  add(button("Foil intensity · "+p.getInt("foil",65)+"%",panel,()->{
   SeekBar bar=new SeekBar(this);bar.setMax(100);bar.setProgress(p.getInt("foil",65));
   dialog=new AlertDialog.Builder(this).setTitle("Foil intensity").setView(bar).setPositiveButton("Save",(d,w)->{p.edit().putInt("foil",bar.getProgress()).apply();show();}).show();
  }),48,10);
  add(button("Schedule reminders",panel,()->reminders()),50,12);
  add(button("Surprise me",panel,()->{page=0;choose(new java.util.Random().nextInt(20));}),48,12);
  add(label("Card studio   /   "+names[slot],22,Color.WHITE),-1,20);
  add(button("Profile and budget",panel,()->{LinearLayout l=box(1);EditText name=input(l,"Display name",get("alias"),false),bio=input(l,"Bio",get("bio"),false),pronouns=input(l,"Pronouns",get("pronouns"),false),pot=input(l,"Savings goal name",get("pot"),false),budget=input(l,"Monthly budget in USD",get("budget"),true);sheet("Preferences",l,()->{if(budget.length()>0&&!valid(budget))return;set("alias",name.getText().toString());set("bio",bio.getText().toString());set("pronouns",pronouns.getText().toString());set("pot",pot.getText().toString());set("budget",budget.getText().toString());dialog.dismiss();show();});}),50,12);
  add(button("Choose card artwork",accent,()->{try{startActivityForResult(new Intent(Intent.ACTION_OPEN_DOCUMENT).setType("image/*").addCategory(Intent.CATEGORY_OPENABLE),41);}catch(Exception e){toast("Image picker unavailable");}}),50,12);
  add(button("Restore original artwork",panel,()->{photo().delete();show();}),48,10);
  add(button("Theme · "+themes[p.getInt("theme",0)],accent,()->{dialog=new AlertDialog.Builder(this).setTitle("Themes").setItems(themes,(d,n)->{p.edit().putInt("theme",n).apply();show();}).show();}),48,10);
  for(String[] pair:new String[][]{{"noXP","Disable achievements"},{"gyro","Tilt with device"},{"hide","Hide totals"},{"still","Reduce motion"},{"quiet","Mute haptics"},{"secure","Block screenshots"}}){String k=pair[0];add(button(pair[1]+(flag(k)?"  ✓":""),panel,()->toggle(k)),48,10);}
  add(button("Device lock"+(flag("lock")?"  ✓":""),panel,()->{if(flag("lock"))toggle("lock");else unlock();}),50,10);
  add(button("Releases and updates",panel,()->startActivity(new Intent(Intent.ACTION_VIEW,Uri.parse("https://github.com/y2kbeatzz-dot/Buck-me/releases")))),48,14);
  add(button("Share design code",panel,()->share("BM1-"+slot+"-"+p.getInt("theme",0)+"-"+p.getInt("foil",65))),48,10);
  add(button("Import design code",panel,()->{
   LinearLayout l=box(1);EditText e=input(l,"Code without personal artwork","",false);
   sheet("Import preset",l,()->{
    String code=e.getText().toString().trim();
    if(!code.matches("BM1-([0-9]|1[0-9])-([0-9]|1[0-5])-([0-9]{1,2}|100)")){e.setError("Invalid design code");return;}
    String[] fields=code.split("-");dialog.dismiss();p.edit().putInt("theme",Integer.parseInt(fields[2])).putInt("foil",Integer.parseInt(fields[3])).apply();page=0;choose(Integer.parseInt(fields[1]));
   });
  }),48,10);
  add(button("Creator and projects",panel,()->{
   String[] links={"https://github.com/y2kbeatzz-dot","https://y2kbeatzz-dot.github.io/Ksyusha-Portfolio/","https://github.com/y2kbeatzz-dot/VelaVoice","https://github.com/y2kbeatzz-dot/Nevermore","https://github.com/y2kbeatzz-dot/Buck-me/issues"};
   dialog=new AlertDialog.Builder(this).setTitle("Ksyusha (Ксюша)").setItems(new String[]{"GitHub","Portfolio","VelaVoice","Nevermore","Report an issue"},(d,i)->startActivity(new Intent(Intent.ACTION_VIEW,Uri.parse(links[i])))).show();
  }),48,10);
  add(label("Buck Me 2.2.0   ·   Ksyusha (Ксюша)",14,muted),-1,20);
 }
 void unlock(){
  KeyguardManager k=(KeyguardManager)getSystemService(KEYGUARD_SERVICE);
  Intent prompt=k.createConfirmDeviceCredentialIntent("Buck Me","Unlock local records");
  if(prompt==null){toast("Set up a device screen lock first");return;}
  authenticating=true;startActivityForResult(prompt,42);
 }
 protected void onStop(){super.onStop();if(flag("lock")&&!authenticating){if(dialog!=null)dialog.dismiss();unlocked=false;show();}}
 protected void onActivityResult(int req,int result,Intent data){
  super.onActivityResult(req,result,data);
  if(req==93&&result==RESULT_OK&&data!=null&&data.getData()!=null){scan(data.getData());return;}
  if(req==42){authenticating=false;if(result==RESULT_OK){unlocked=true;p.edit().putBoolean("lock",true).apply();}show();return;}
  if(req!=41||result!=RESULT_OK||data==null||data.getData()==null)return;
  try{
   BitmapFactory.Options o=new BitmapFactory.Options();o.inJustDecodeBounds=true;
   try(java.io.InputStream in=getContentResolver().openInputStream(data.getData())){BitmapFactory.decodeStream(in,null,o);}
   if(o.outWidth<=0||o.outHeight<=0)throw new java.io.IOException();
   o.inJustDecodeBounds=false;o.inSampleSize=1;while(Math.max(o.outWidth,o.outHeight)/o.inSampleSize>1600)o.inSampleSize*=2;
   try(java.io.InputStream in=getContentResolver().openInputStream(data.getData())){Bitmap b=BitmapFactory.decodeStream(in,null,o);if(b==null)throw new java.io.IOException();try(java.io.FileOutputStream stream=new java.io.FileOutputStream(photo())){b.compress(Bitmap.CompressFormat.JPEG,88,stream);}}
   page=0;show();
  }catch(Exception e){toast("Unable to load artwork");}
 }

 boolean touching;
 SensorManager sensors;
 protected void onResume(){super.onResume();track();}
 protected void onPause(){if(sensors!=null)sensors.unregisterListener(this);super.onPause();}
 void track(){
  if(sensors==null)sensors=(SensorManager)getSystemService(SENSOR_SERVICE);
  sensors.unregisterListener(this);
  if(page==0&&flag("gyro")&&!reduceMotion()&&(!flag("lock")||unlocked)){
   Sensor sensor=sensors.getDefaultSensor(Sensor.TYPE_GAME_ROTATION_VECTOR);
   if(sensor!=null)sensors.registerListener(this,sensor,SensorManager.SENSOR_DELAY_UI);
  }
 }
 public void onAccuracyChanged(Sensor s,int n){}
 public void onSensorChanged(SensorEvent e){
  if(card==null||touching||flipping||back||page!=0||Math.abs(card.getRotationY())>25)return;
  float[] m=new float[9];SensorManager.getRotationMatrixFromVector(m,e.values);
  card.setRotationY(m[6]*13);card.setRotationX(m[8]*9);
 }
 void inspectCard(){
  if(card==null||card.getWidth()==0)return;
  Bitmap b=Bitmap.createBitmap(card.getWidth(),card.getHeight(),Bitmap.Config.ARGB_8888);
  card.draw(new Canvas(b));ImageView image=new ImageView(this);image.setImageBitmap(b);image.setScaleType(ImageView.ScaleType.FIT_CENTER);
  dialog=new AlertDialog.Builder(this,android.R.style.Theme_Material_NoActionBar_Fullscreen).setView(image).setPositiveButton("Close",null).show();
 }
 String plaintext="[]";
 boolean blocked;
 void readLedger(){
  try{
   String v=p.getString("sealedLedger",null);
   if(v!=null)plaintext=Vault.open(v);
   else if(p.contains("ledger"))saveLedger(p.getString("ledger","[]"));
   new org.json.JSONArray(plaintext);
   blocked=false;
  }catch(Exception e){blocked=true;}
 }
 void saveLedger(String s){
  try{
   new org.json.JSONArray(s);
   String v=Vault.seal(s);
   if(!s.equals(Vault.open(v))||!p.edit().putString("sealedLedger",v).remove("ledger").commit())throw new java.io.IOException();
   plaintext=s;
  }catch(Exception e){toast("Could not save securely");throw new IllegalStateException(e);}
 }
 void app(String pkg){
  Intent it=getPackageManager().getLaunchIntentForPackage(pkg);
  if(it==null)it=new Intent(Intent.ACTION_VIEW,Uri.parse("https://play.google.com/store/apps/details?id="+pkg));
  try{startActivity(it);}catch(Exception ex){toast("No app or store available");}
 }
 void wallet(){
  dialog=new AlertDialog.Builder(this).setTitle("Tap to pay").setMessage("Add your eligible Cash App Card to Google Wallet and verify it there. Turn on NFC, choose the card, unlock your phone and hold it near the reader. Buck Me artwork cannot pay at terminals. If an app is missing, its store page opens.").setPositiveButton("Google Wallet",(d,w)->app("com.google.android.apps.walletnfcrel")).setNeutralButton("Cash App",(d,w)->app("com.squareup.cash")).setNegativeButton("Close",null).show();
 }
 void reminders(){
  if(Build.VERSION.SDK_INT>=33&&checkSelfPermission("android.permission.POST_NOTIFICATIONS")!=0){requestPermissions(new String[]{"android.permission.POST_NOTIFICATIONS"},101);return;}
  String[] lines=Reminder.names.clone();
  for(int i=0;i<lines.length;i++){int n=p.getInt("alarm"+i,-1);if(n>=0)lines[i]+=String.format(Locale.US,"   %d:%02d %s",((n/60+11)%12)+1,n%60,n>=720?"PM":"AM");}
  dialog=new AlertDialog.Builder(this).setTitle("Daily reminders · approximate").setItems(lines,(d,i)->{
   TimePickerDialog t=new TimePickerDialog(this,(picker,h,m)->{Reminder.schedule(this,i,h,m);p.edit().putInt("alarm"+i,h*60+m).apply();toast("Daily reminder scheduled");},9,0,false);
   t.setButton(-3,"Turn off",(w,n)->{getSystemService(AlarmManager.class).cancel(Reminder.alarm(this,i));p.edit().remove("alarm"+i).apply();toast("Reminder off");});
   dialog=t;t.show();
  }).show();
 }
 public void onRequestPermissionsResult(int req,String[] names,int[] grants){super.onRequestPermissionsResult(req,names,grants);if(req==101&&grants.length>0&&grants[0]==0)reminders();}
 String scanNote="",scanSum="";
 boolean reading=false;
 void scan(Uri uri){
  if(reading)return;
  reading=true;toast("Reading receipt on this device…");
  new Thread(()->{
   String text="";
   try{
    java.io.File folder=new java.io.File(getFilesDir(),"tessdata");folder.mkdirs();
    java.io.File model=new java.io.File(folder,"eng.traineddata");
    if(!model.exists()){
     java.io.File tmp=new java.io.File(folder,"eng.tmp");
     try(java.io.InputStream s=getAssets().open("eng.traineddata");java.io.FileOutputStream out=new java.io.FileOutputStream(tmp)){
      byte[] buf=new byte[65536];int got;while((got=s.read(buf))>0)out.write(buf,0,got);
     }if(!tmp.renameTo(model))throw new java.io.IOException();
    }
    BitmapFactory.Options o=new BitmapFactory.Options();o.inJustDecodeBounds=true;
    try(java.io.InputStream in=getContentResolver().openInputStream(uri)){BitmapFactory.decodeStream(in,null,o);}
    o.inJustDecodeBounds=false;o.inSampleSize=1;while(Math.max(o.outWidth,o.outHeight)/o.inSampleSize>2100)o.inSampleSize*=2;
    try(java.io.InputStream in=getContentResolver().openInputStream(uri)){
     Bitmap bitmap=BitmapFactory.decodeStream(in,null,o);if(bitmap==null)throw new java.io.IOException();
     com.googlecode.tesseract.android.TessBaseAPI api=new com.googlecode.tesseract.android.TessBaseAPI();
     try{if(api.init(getFilesDir().getAbsolutePath()+"/","eng")){api.setImage(bitmap);text=api.getUTF8Text();}}finally{api.end();}
    }
   }catch(Exception|LinkageError e){text="";}
   String result=text==null?"":text.trim();
   runOnUiThread(()->{reading=false;if(isFinishing()||isDestroyed())return;
    if(result.isEmpty()){toast("Could not read receipt. Try a clearer photo.");return;}
    java.util.regex.Matcher matcher=java.util.regex.Pattern.compile("(?i)\\b(?:total|amount due|balance due)\\b\\D{0,16}([0-9,]+[.][0-9]{2})").matcher(result);
    scanSum=matcher.find()?matcher.group(1).replace(",",""):"";scanNote=result.split("\n")[0];if(hasWindowFocus()&&(!flag("lock")||unlocked))reviewScan();else {show();toast("Return to Activity to review the scan");}
   });
  }).start();
 }
 void reviewScan(){if(flag("lock")&&!unlocked)return;toast("Verify the receipt before saving");record();}
}
