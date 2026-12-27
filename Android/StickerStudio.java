package com.ksyusha.buckme;

import android.app.AlertDialog;
import android.content.SharedPreferences;
import android.graphics.Color;
import android.text.Editable;
import android.text.TextWatcher;
import android.view.View;
import android.widget.*;
import java.util.HashSet;
import java.util.Set;

/** Local cosmetic preview and favorites, independent of the ledger. */
final class StickerStudio {
    private static final String[] IDS = {"cash", "coin", "flame", "diamond", "crown", "bolt"};

    static AlertDialog open(MainActivity activity) {
        LinearLayout content = activity.box(1);
        content.setPadding(activity.dp(16), activity.dp(8), activity.dp(16), activity.dp(14));
        ImageView preview = new ImageView(activity);
        preview.setScaleType(ImageView.ScaleType.FIT_CENTER);
        preview.setImageResource(activity.getResources().getIdentifier("sticker_cash","drawable",activity.getPackageName()));
        preview.setContentDescription("Cash sticker");
        content.addView(preview,-1,activity.dp(132));
        TextView replay = activity.button("Replay cosmetic effect",activity.accent,()->{
            if (!activity.motionAllowed()) return;
            preview.animate().cancel();
            preview.setScaleX(1); preview.setScaleY(1); preview.setRotation(0);
            float scale=activity.p.getInt("motionIntensity",1)==2?1.22f:1.1f;
            preview.animate().scaleX(scale).scaleY(scale).rotation(-8).setDuration(180).withEndAction(()->preview.animate().scaleX(1).scaleY(1).rotation(0).setDuration(300).start()).start();
        });
        replay.setEnabled(activity.motionAllowed());
        content.addView(replay,-1,activity.dp(48));
        content.addView(activity.label("Preview only. No money is moved.",13,activity.muted));
        EditText search=activity.input(content,"Search stickers","",false);
        CheckBox favoriteOnly=new CheckBox(activity);favoriteOnly.setText("Favorites only");content.addView(favoriteOnly);
        LinearLayout results=activity.box(1);content.addView(results);
        Set<String> favorites=new HashSet<>(activity.p.getStringSet("stickerFavorites", new HashSet<String>()));
        Runnable[] render=new Runnable[1];
        render[0]=()-> {
            results.removeAllViews();
            for(String id:IDS){
                if (!id.contains(search.getText().toString().trim().toLowerCase(java.util.Locale.ROOT)) || (favoriteOnly.isChecked()&&!favorites.contains(id))) continue;
                LinearLayout row=activity.box(0);
                int resource=activity.getResources().getIdentifier("sticker_"+id,"drawable",activity.getPackageName());
                ImageView image=new ImageView(activity);image.setImageResource(resource);image.setContentDescription(id+" sticker");row.addView(image,activity.dp(48),activity.dp(48));
                TextView select=activity.button(id,activity.panel,()->{preview.setImageResource(resource);preview.setContentDescription(id+" sticker");});
                activity.part(row,select,3);
                TextView star=activity.button(favorites.contains(id)?"★":"☆",activity.accent,()->{
                    if(!favorites.add(id)) favorites.remove(id);
                    activity.p.edit().putStringSet("stickerFavorites",new HashSet<>(favorites)).apply();render[0].run();
                });star.setContentDescription(favorites.contains(id)?"Remove "+id+" favorite":"Add "+id+" favorite");activity.part(row,star,1);results.addView(row,-1,activity.dp(52));
            }
            if(results.getChildCount()==0)results.addView(activity.label("No matching stickers",14,Color.WHITE));
        };
        search.addTextChangedListener(new TextWatcher(){public void beforeTextChanged(CharSequence s,int start,int count,int after){}public void onTextChanged(CharSequence s,int start,int before,int count){render[0].run();}public void afterTextChanged(Editable e){}});
        favoriteOnly.setOnCheckedChangeListener((button,checked)->render[0].run());render[0].run();
        ScrollView scroll=new ScrollView(activity);scroll.addView(content);
        AlertDialog dialog=new AlertDialog.Builder(activity).setTitle("Emoji Studio").setView(scroll).setPositiveButton("Close",null).create();
        dialog.setOnDismissListener(d->preview.animate().cancel());
        dialog.show();return dialog;
    }
}
