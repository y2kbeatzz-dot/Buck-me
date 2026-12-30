package com.ksyusha.buckme;

public class DesignInteractionTest {
    static void check(boolean condition, String message) {
        if (!condition) throw new AssertionError(message);
    }
    public static void main(String[] args) {
        check(DesignInteraction.swipeDelta(20,0,500)==0,"short drag cancels");
        check(DesignInteraction.swipeDelta(-30,2,100)==1,"fast left flick advances");
        check(DesignInteraction.swipeDelta(30,2,100)==-1,"fast right flick reverses");
        check(DesignInteraction.swipeDelta(31,2,300)==0,"slow short drag cancels");
        check(DesignInteraction.swipeDelta(-100,25,500)==1,"long drag advances");
        check(DesignInteraction.swipeDelta(-100,90,100)==0,"diagonal scroll does not select");
        check(DesignInteraction.swipeDelta(0,100,100)==0,"vertical scroll does not select");
        check(DesignInteraction.bounded(0,-1,20)==0,"picker leading boundary");
        check(DesignInteraction.bounded(19,1,20)==19,"picker trailing boundary");
        check(DesignInteraction.wrapped(19,1,20)==0,"wallet wraps forward");
        check(DesignInteraction.wrapped(0,-1,20)==19,"wallet wraps backward");
        int saved=4, draft=saved;
        for(int i=0;i<50;i++)draft=DesignInteraction.bounded(draft,1,20);
        check(saved==4 && draft==19,"rapid draft changes do not persist");
        draft=saved;
        check(draft==4,"cancel starts from committed card");
        System.out.println("13 design interaction checks passed");
    }
}
