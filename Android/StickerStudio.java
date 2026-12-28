package com.ksyusha.buckme;

import android.app.AlertDialog;
import android.graphics.Color;
import android.text.Editable;
import android.text.TextWatcher;
import android.view.Gravity;
import android.view.View;
import android.widget.*;
import java.util.Arrays;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.Locale;

/** Local original artwork and system emoji, independent of the ledger. */
final class StickerStudio {
    private static final String[][] ITEMS = {
        {"cash","Flying cash","💸"},{"coin","Gold coin","🪙"},{"flame","On fire","🔥"},{"diamond","Diamond","💎"},
        {"crown","Crown","👑"},{"bolt","Lightning","⚡"},{"rich","Feeling rich","🤑"},{"skull","Broke","💀"},
        {"heart","Love","❤️"},{"cry","Financial pain","😭"},{"car","Fast lane","🏎️"},{"palm","Paradise","🌴"},
        {"party","Celebration","🎉"},{"ice","Cold","🥶"},{"bag","Big money","💰"},{"goat","Legendary","🐐"},
        {"clown","Questionable purchase","🤡"},{"cool","Cool","😎"},{"kiss","Kiss","💋"},{"devil","Mischief","😈"},
        {"finger","Mature gesture","🖕"}
    };
    private static boolean visible(MainActivity a,String[] item) {
        return !item[0].equals("finger") || a.flag("reactionMature");
    }
    private static void remember(MainActivity a,String id) {
        List<String> recent=new ArrayList<>(Arrays.asList(a.get("stickerRecents").split(",")));
        recent.remove(id);recent.remove(""); recent.add(0,id);
        a.set("stickerRecents",android.text.TextUtils.join(",",recent.subList(0,Math.min(12,recent.size()))));
    }
    private static View artwork(MainActivity a,String[] item,int size) {
        int resource=a.getResources().getIdentifier("sticker_"+item[0],"drawable",a.getPackageName());
        if(resource!=0) {
            ImageView image=new ImageView(a);image.setImageResource(resource);image.setScaleType(ImageView.ScaleType.FIT_CENTER);
            image.setContentDescription(item[1]);return image;
        }
        TextView text=a.label(item[2],size,Color.WHITE);text.setGravity(Gravity.CENTER);text.setContentDescription(item[1]);return text;
    }
    static void addToNote(MainActivity a,LinearLayout fields,EditText memo) {
        HorizontalScrollView scroll=new HorizontalScrollView(a);
        LinearLayout list=a.box(0);
        for(String[] item:ITEMS) {
            if(!visible(a,item))continue;
            TextView button=a.button(item[2],a.panel,()->{
                if(memo.length()+item[2].length()>120){memo.setError("Use 120 characters or fewer");return;}
                memo.append(item[2]);remember(a,item[0]);
            });
            button.setTextSize(22);button.setContentDescription("Add "+item[1]);
            LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(a.dp(48),a.dp(48));lp.setMargins(a.dp(3),0,a.dp(3),0);list.addView(button,lp);
        }
        scroll.addView(list);fields.addView(scroll,-1,a.dp(54));
    }
    static AlertDialog open(MainActivity activity) {
        LinearLayout content = activity.box(1);
        content.setPadding(activity.dp(16), activity.dp(8), activity.dp(16), activity.dp(14));
        FrameLayout preview=new FrameLayout(activity);
        FrameLayout image=new FrameLayout(activity);preview.addView(image,new FrameLayout.LayoutParams(-1,-1));
        CosmeticBurst burst=new CosmeticBurst(activity);preview.addView(burst,new FrameLayout.LayoutParams(-1,-1));
        String[][] selected={ITEMS[0]};
        Runnable draw=()->{image.removeAllViews();image.addView(artwork(activity,selected[0],84),new FrameLayout.LayoutParams(-1,-1));preview.setContentDescription(selected[0][1]);};
        draw.run(); content.addView(preview,-1,activity.dp(160));
        TextView replay = activity.button("Replay cosmetic burst",activity.accent,()->{
            if (!activity.motionAllowed()) return;
            remember(activity,selected[0][0]);burst.play(selected[0][2]);
        });
        replay.setEnabled(activity.motionAllowed());
        content.addView(replay,-1,activity.dp(48));
        content.addView(activity.button("Share emoji",activity.panel,()->activity.share(selected[0][2])),-1,activity.dp(48));
        content.addView(activity.label("Cosmetic preview only. No money is moved.",13,activity.muted));
        EditText search=activity.input(content,"Search reactions","",false);
        Spinner filter=new Spinner(activity);
        filter.setAdapter(new ArrayAdapter<>(activity,android.R.layout.simple_spinner_dropdown_item,new String[]{"All","Favorites","Recent"}));
        content.addView(filter,-1,activity.dp(48));
        CheckBox mature=new CheckBox(activity);mature.setText("Mature reactions");mature.setChecked(activity.flag("reactionMature"));content.addView(mature);
        LinearLayout results=activity.box(1);content.addView(results);
        Set<String> favorites=new HashSet<>(activity.p.getStringSet("stickerFavorites", new HashSet<String>()));
        Runnable[] render=new Runnable[1];
        render[0]=()-> {
            results.removeAllViews();
            List<String> recent=Arrays.asList(activity.get("stickerRecents").split(","));
            for(String[] item:ITEMS){
                String id=item[0], phrase=(id+" "+item[1]+" "+item[2]).toLowerCase(Locale.ROOT);
                if (!visible(activity,item)||!phrase.contains(search.getText().toString().trim().toLowerCase(Locale.ROOT))||
                    (filter.getSelectedItemPosition()==1&&!favorites.contains(id))||(filter.getSelectedItemPosition()==2&&!recent.contains(id))) continue;
                LinearLayout row=activity.box(0);
                row.addView(artwork(activity,item,28),activity.dp(48),activity.dp(48));
                TextView select=activity.button(item[1],activity.panel,()->{selected[0]=item;burst.stop();draw.run();remember(activity,id);});
                activity.part(row,select,3);
                TextView star=activity.button(favorites.contains(id)?"★":"☆",activity.accent,()->{
                    if(!favorites.add(id)) favorites.remove(id);
                    activity.p.edit().putStringSet("stickerFavorites",new HashSet<>(favorites)).apply();render[0].run();
                });star.setContentDescription(favorites.contains(id)?"Remove "+item[1]+" favorite":"Add "+item[1]+" favorite");
                activity.part(row,star,1);results.addView(row,-1,activity.dp(52));
            }
            if(results.getChildCount()==0)results.addView(activity.label("No matching reactions",14,Color.WHITE));
        };
        search.addTextChangedListener(new TextWatcher(){public void beforeTextChanged(CharSequence s,int start,int count,int after){}public void onTextChanged(CharSequence s,int start,int before,int count){render[0].run();}public void afterTextChanged(Editable e){}});
        filter.setOnItemSelectedListener(new android.widget.AdapterView.OnItemSelectedListener(){public void onItemSelected(AdapterView<?> parent,View view,int position,long id){render[0].run();}public void onNothingSelected(AdapterView<?> parent){}});
        mature.setOnCheckedChangeListener((button,checked)->{
            activity.p.edit().putBoolean("reactionMature",checked).apply();
            if(!checked&&!visible(activity,selected[0])){selected[0]=ITEMS[0];burst.stop();draw.run();}
            render[0].run();
        });
        render[0].run();
        ScrollView scroll=new ScrollView(activity);scroll.addView(content);
        AlertDialog dialog=new AlertDialog.Builder(activity).setTitle("Emoji Studio").setView(scroll).setPositiveButton("Close",null).create();
        dialog.setOnDismissListener(d->burst.stop());
        dialog.show();return dialog;
    }
}
