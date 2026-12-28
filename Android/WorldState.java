package com.ksyusha.buckme;

/** Offline cosmetic game state. Never references financial records or provider APIs. */
final class WorldState {
    static final int MAX = 999999;
    static final int[] REQUIRED_XP = {0, 40, 100, 180};
    static final int[] REWARD = {35, 60, 85, 110};
    static final int[] PRICE = {0, 80, 160, 260};
    int credits = 0, xp = 0, day = -1, daily = 0, jobs = 0, owned = 1, equipped = 0;
    static WorldState decode(String text) {
        WorldState result = new WorldState();
        try {
            String[] p = text.split(",", -1);
            if (p.length != 8 || !p[0].equals("BW1")) return result;
            int c = Integer.parseInt(p[1]), x = Integer.parseInt(p[2]), d = Integer.parseInt(p[3]);
            int a = Integer.parseInt(p[4]), j = Integer.parseInt(p[5]), o = Integer.parseInt(p[6]), e = Integer.parseInt(p[7]);
            if(c < 0 || c > MAX || x < 0 || x > MAX || d < -1 || a < 0 || a > 1 || j < 0 || j > 15 ||
               o < 1 || o > 15 || (o & 1) == 0 || e < 0 || e > 3 || (o & (1 << e)) == 0 ||
               (d == -1 && (a != 0 || j != 0))) return result;
            result.credits = c; result.xp = x; result.day = d; result.daily = a;
            result.jobs = j; result.owned = o; result.equipped = e;
        } catch (RuntimeException ignored) { }
        return result;
    }
    String encode() { return "BW1,"+credits+","+xp+","+day+","+daily+","+jobs+","+owned+","+equipped; }
    static int today() { return (int)(System.currentTimeMillis() / 86400000L); }
    void rollover(int utcDay) {
        // Do not reset claimed rewards on local clock rollback.
        if (utcDay >= 0 && utcDay > day) { day = utcDay; daily = 0; jobs = 0; }
    }
    int level() { return 1 + xp / 40; }
    boolean unlocked(int index) { return index >= 0 && index < 4 && xp >= REQUIRED_XP[index]; }
    boolean completed(int index) { return index >= 0 && index < 4 && (jobs & (1 << index)) != 0; }
    boolean owns(int index) { return index >= 0 && index < 4 && (owned & (1 << index)) != 0; }
    private void earn(int value, int points) { credits = Math.min(MAX, credits + value); xp = Math.min(MAX, xp + points); }
    boolean claim(int utcDay) {
        rollover(utcDay);
        if (utcDay < 0 || utcDay != day || daily == 1) return false;
        daily = 1; earn(50, 10); return true;
    }
    boolean job(int index, int utcDay) {
        rollover(utcDay);
        if (utcDay < 0 || utcDay != day || !unlocked(index) || completed(index)) return false;
        jobs |= 1 << index; earn(REWARD[index], 20); return true;
    }
    boolean equipOrBuy(int index) {
        if (index < 0 || index >= 4) return false;
        if (!owns(index)) {
            if (credits < PRICE[index]) return false;
            credits -= PRICE[index]; owned |= 1 << index;
        }
        equipped = index; return true;
    }
}
