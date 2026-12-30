package com.ksyusha.buckme;

/** Unitless selection and density-independent gesture policy. */
final class DesignInteraction {
    private DesignInteraction() {}

    static int swipeDelta(float dx, float dy, long elapsed) {
        if (Math.abs(dx) <= Math.abs(dy)*1.25f) return 0;
        if (Math.abs(dx)>=85 || (Math.abs(dx)>=24 && elapsed>=0 && elapsed<=180))
            return dx<0 ? 1 : -1;
        return 0;
    }

    static int bounded(int index, int delta, int count) {
        return Math.min(Math.max(0,count-1),Math.max(0,index+delta));
    }

    static int wrapped(int index, int delta, int count) {
        return count>0 ? Math.floorMod(index+delta,count) : 0;
    }
}
