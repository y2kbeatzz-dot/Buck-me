package com.ksyusha.buckwatch;
import android.app.Activity;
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
  if(!t.isEmpty()){Button remove=new Button(this);remove.setText("Remove");remove.setOnClickListener(v->{getPreferences(0).edit().clear().apply();render();});box.addView(remove);}
 }
}
