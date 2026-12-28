package com.ksyusha.buckme;

import android.app.AlertDialog;
import android.content.SharedPreferences;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.view.Gravity;
import android.widget.*;

/** Offline Seabright City; no real-money amounts or data are read or modified. */
final class BuckWorld {
    private static final String[] NAMES = {"Sunset Docks","Signal Arcade","Chrome Market","Moonrise Tower"};
    private static final String[] JOBS = {"Deliver arcade tokens","Repair a neon sign","Design a showcase","Host a rooftop show"};
    private static final String[] ICONS = {"🛟","🕹️","💎","🌙"};
    private static final String[] SKINS = {"Sunset","Street Chrome","Diamond","Night Crown"};
    private static final String[] BADGES = {"🌴","⚡","💎","👑"};
    private static final int[] ACCENTS = {0xffed4ca6,0xff32cfea,0xff67ddb6,0xffa578f7};
    private static final int DARK = 0xff120f25, PANEL = 0xff2a2140, NEON = 0xffd4ff6b, MUTED = 0xffd1cce2;
    private final MainActivity a;
    private final SharedPreferences prefs;
    private final LinearLayout content;
    private final CosmeticBurst burst;
    private final WorldState s;
    private int selected = 0;
    private String message = "";
    private boolean confirmReset;
    private BuckWorld(MainActivity activity, LinearLayout body, CosmeticBurst overlay) {
        a=activity; content=body; burst=overlay;
        prefs = a.getSharedPreferences("buck_world_v1",0);
        s = WorldState.decode(prefs.getString("state",""));
        refresh();
    }

    static AlertDialog open(MainActivity a) {
        FrameLayout frame = new FrameLayout(a);
        ScrollView scroll = new ScrollView(a);
        scroll.setFillViewport(true);
        LinearLayout body = a.box(1);
        body.setGravity(Gravity.TOP);
        body.setPadding(a.dp(16),a.dp(14),a.dp(16),a.dp(20));
        body.setBackgroundColor(DARK);
        scroll.addView(body);
        frame.addView(scroll,new FrameLayout.LayoutParams(-1,-1));
        CosmeticBurst overlay = new CosmeticBurst(a);
        frame.addView(overlay,new FrameLayout.LayoutParams(-1,-1));
        BuckWorld world = new BuckWorld(a,body,overlay);
        AlertDialog dialog = new AlertDialog.Builder(a).setTitle("Buck World · fictional game").setView(frame).setPositiveButton("Close",null).create();
        dialog.setOnDismissListener(d->overlay.stop());
        dialog.show();
        if(dialog.getWindow()!=null) dialog.getWindow().setLayout(-1,-1);
        return dialog;
    }

    private void save() { prefs.edit().putString("state",s.encode()).apply(); }
    private void refresh() { s.rollover(WorldState.today()); save(); render(); }
    private void add(LinearLayout parent, android.view.View v, int height, int margin) {
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1,height<0?-2:a.dp(height));
        lp.topMargin=a.dp(margin);
        parent.addView(v,lp);
    }
    private TextView text(String value, int size, int color) {
        TextView t=a.label(value,size,color);t.setGravity(Gravity.CENTER_VERTICAL);return t;
    }
    private TextView action(String title, boolean enabled, Runnable run) {
        TextView b=text(title,15,Color.WHITE);
        b.setGravity(Gravity.CENTER);b.setBackground(a.shape(enabled?0xff583c94:PANEL,14));
        b.setOnClickListener(v->{if(!a.flag("quiet")&&!prefs.getString("personality","Classic").equals("Silent"))v.performHapticFeedback(android.view.HapticFeedbackConstants.KEYBOARD_TAP);run.run();});
        b.setEnabled(enabled); b.setAlpha(enabled?1f:.65f); return b;
    }

    private void render() {
        content.removeAllViews();
        LinearLayout header=a.box(1);
        header.setGravity(Gravity.TOP);header.setPadding(a.dp(16),a.dp(14),a.dp(16),a.dp(16));
        GradientDrawable gradient=new GradientDrawable(GradientDrawable.Orientation.TL_BR,new int[]{ACCENTS[s.equipped],DARK,0xff443588});
        gradient.setCornerRadius(a.dp(22));header.setBackground(gradient);
        TextView logo=text("BUCK WORLD  "+BADGES[s.equipped],30,Color.WHITE);
        logo.setTypeface(Typeface.create("sans-serif-black",Typeface.BOLD_ITALIC));add(header,logo,-1,0);
        add(header,text("FICTIONAL GAME • NOT REAL MONEY",11,NEON),-1,6);
        add(header,text(String.format(java.util.Locale.US,"%,d VB",s.credits),38,NEON),-1,7);
        add(header,text("LEVEL "+s.level()+"  /  "+s.xp+" XP",14,Color.WHITE),-1,4);
        ProgressBar xp=new ProgressBar(a,null,android.R.attr.progressBarStyleHorizontal);xp.setMax(40);xp.setProgress(s.xp%40);xp.setProgressTintList(android.content.res.ColorStateList.valueOf(NEON));add(header,xp,10,6);
        add(content,header,-1,0);
        if(!message.isEmpty()) add(content,text(message,14,NEON),-1,12);
        boolean validDay=WorldState.today()>=s.day;
        TextView daily=action(s.daily==1?"Daily drop claimed · resets 00:00 UTC":"🎁  Claim daily drop  ·  +50 VB",s.daily==0&&validDay,()->{
            boolean ok=s.claim(WorldState.today()); finish(ok,"Daily drop claimed · +50 VB","💸");
        });
        add(content,daily,56,14);
        add(content,text("SEABRIGHT CITY",23,Color.WHITE),-1,18);
        add(content,text("Choose a district to see its fictional job.",13,MUTED),-1,4);
        for(int row=0;row<2;row++) {
            LinearLayout line=a.box(0);
            for(int i=row*2;i<row*2+2;i++) {
                final int index=i;
                LinearLayout tile=a.box(1);tile.setPadding(a.dp(10),a.dp(9),a.dp(10),a.dp(9));
                GradientDrawable surface=a.shape(i==selected?0xff40305f:PANEL,14);
                surface.setStroke(a.dp(i==selected?2:1),ACCENTS[i]);tile.setBackground(surface);
                add(tile,text(ICONS[i]+"   "+(s.unlocked(i)?(s.completed(i)?"✓":"OPEN"):"🔒"),19,ACCENTS[i]),-1,0);
                add(tile,text(NAMES[i],16,Color.WHITE),-1,6);
                add(tile,text(s.unlocked(i)?(s.completed(i)?"Complete":"Available"):WorldState.REQUIRED_XP[i]+" XP",12,MUTED),-1,4);
                tile.setClickable(true);tile.setFocusable(true);tile.setContentDescription(NAMES[i]+", "+(s.unlocked(i)?"open":"locked"));tile.setOnClickListener(v->{selected=index;confirmReset=false;render();});
                a.part(line,tile,1);
            }
            add(content,line,112,10);
        }
        LinearLayout job=a.box(1);job.setPadding(a.dp(12),a.dp(12),a.dp(12),a.dp(12));job.setBackground(a.shape(PANEL,14));
        add(job,text(NAMES[selected],21,ACCENTS[selected]),-1,0);
        add(job,text(JOBS[selected],15,Color.WHITE),-1,5);
        add(job,text(s.unlocked(selected)?("+"+WorldState.REWARD[selected]+" VB · +20 XP · once per UTC day"):("Unlock at "+WorldState.REQUIRED_XP[selected]+" XP"),12,MUTED),-1,6);
        add(job,action(s.completed(selected)?"Job completed":"Complete fictional job",s.unlocked(selected)&&!s.completed(selected)&&validDay,()->{
            boolean ok=s.job(selected,WorldState.today());finish(ok,"Job complete · +"+WorldState.REWARD[selected]+" VB","🤑");
        }),48,9);add(content,job,-1,12);
        add(content,text("COSMETIC SHOP",23,Color.WHITE),-1,18);
        for(int i=0;i<SKINS.length;i++) {
            final int index=i;
            LinearLayout row=a.box(0);row.setPadding(a.dp(9),0,a.dp(9),0);row.setBackground(a.shape(PANEL,12));
            TextView name=text(BADGES[i]+" "+SKINS[i]+"\n"+(s.owns(i)?(s.equipped==i?"Equipped":"Owned"):WorldState.PRICE[i]+" VB"),14,Color.WHITE);
            a.part(row,name,2);
            a.part(row,action(s.equipped==i?"ON":s.owns(i)?"Equip":"Unlock",s.equipped!=i&&(s.owns(i)||s.credits>=WorldState.PRICE[i]),()->{
                boolean owned=s.owns(index);boolean ok=s.equipOrBuy(index);finish(ok,owned?"Cosmetic equipped":"Cosmetic unlocked",BADGES[index]);
            }),1); add(content,row,60,7);
        }
        String personality=prefs.getString("personality","Classic");
        add(content,text("PERSONALITY",18,Color.WHITE),-1,16);
        LinearLayout modes=a.box(0);
        for(String mode:new String[]{"Classic","Chaotic","Silent"}) {
            a.part(modes,action(mode,!mode.equals(personality),()->{prefs.edit().putString("personality",mode).apply();if(mode.equals("Silent"))burst.stop();render();}),1);
        }
        add(content,modes,48,8);
        add(content,action("Refresh daily jobs",true,this::refresh),48,12);
        add(content,action(confirmReset?"Confirm reset fictional game":"Reset fictional progress",true,()->{
            if(!confirmReset) { confirmReset=true;message="Reset only Buck World? Your financial records are unaffected."; render();return; }
            WorldState fresh=new WorldState();s.credits=fresh.credits;s.xp=fresh.xp;s.day=fresh.day;s.daily=fresh.daily;s.jobs=fresh.jobs;s.owned=fresh.owned;s.equipped=fresh.equipped;
            confirmReset=false;selected=0;message="Game reset";burst.stop();refresh();
        }),48,8);
        if(confirmReset)add(content,action("Cancel reset",true,()->{confirmReset=false;message="";render();}),48,8);
        add(content,text("Virtual Bucks are fictional, non-transferable and cannot be purchased, withdrawn or redeemed. Progress lives only on this device.",12,MUTED),-1,12);
    }
    private void finish(boolean ok,String label,String icon) {
        confirmReset=false;
        save();
        String personality=prefs.getString("personality","Classic");
        message=ok?(personality.equals("Chaotic")?label+" · Certified neon menace!":label):"Unavailable. Check the job, day or cosmetic cost.";
        render();
        if(ok&&!personality.equals("Silent")) burst.play(icon);
    }
}
