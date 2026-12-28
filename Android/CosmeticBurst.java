package com.ksyusha.buckme;

import android.animation.ValueAnimator;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.view.View;
import android.view.animation.DecelerateInterpolator;

/** Finite cosmetic particle animation; does not process or confirm payments. */
final class CosmeticBurst extends View {
    private final MainActivity activity;
    private final Paint ink = new Paint(Paint.ANTI_ALIAS_FLAG);
    private ValueAnimator animator;
    private float progress = 1f;
    private String symbol = "💸";
    CosmeticBurst(MainActivity context) {
        super(context);
        activity = context;
        setClickable(false);
        setFocusable(false);
        setImportantForAccessibility(IMPORTANT_FOR_ACCESSIBILITY_NO);
    }
    void play(String icon) {
        stop();
        if (!activity.motionAllowed()) return;
        symbol = icon;
        progress = 0;
        animator = ValueAnimator.ofFloat(0,1);
        animator.setDuration(800);
        animator.setInterpolator(new DecelerateInterpolator());
        animator.addUpdateListener(a -> {
            progress = (float)a.getAnimatedValue();
            if (!activity.motionAllowed()) stop();
            invalidate();
        });
        animator.start();
    }
    void stop() {
        if (animator != null) { animator.removeAllUpdateListeners(); animator.cancel(); animator = null; }
        progress = 1;
        invalidate();
    }
    @Override protected void onDetachedFromWindow() { stop(); super.onDetachedFromWindow(); }
    @Override protected void onDraw(Canvas canvas) {
        super.onDraw(canvas);
        if (progress >= 1 || !activity.motionAllowed()) return;
        int count = activity.p.getInt("motionIntensity",1)==2 ? 18 : 10;
        float centerX = getWidth()/2f, centerY = getHeight()/2f;
        ink.setTextAlign(Paint.Align.CENTER);
        for(int i=0; i<count; i++) {
            double angle=i*2.399963;
            float radius=activity.dp(42+(i%5)*17);
            float x=centerX+(float)Math.cos(angle)*radius*progress;
            float y=centerY+(float)Math.sin(angle)*radius*progress-activity.dp(20)*progress;
            ink.setColor(i%2==0 ? 0xffeaff76 : 0xff85f7de);
            ink.setAlpha((int)(255*(1-progress)));
            ink.setTextSize(activity.dp(16+i%4*4));
            canvas.save(); canvas.rotate(progress*(i%2==0?1:-1)*(45+i*6),x,y);
            canvas.drawText(i%3==0 ? symbol : i%2==0 ? "✦" : "●",x,y,ink); canvas.restore();
        }
    }
}
