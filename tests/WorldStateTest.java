package com.ksyusha.buckme;
public final class WorldStateTest {
    static void check(boolean b) { if (!b) throw new AssertionError(); }
    public static void main(String[] args) {
        WorldState s = new WorldState();
        check(s.credits == 0 && !s.job(1, 100) && !s.job(-1,100));
        check(s.claim(100) && !s.claim(100) && !s.claim(99));
        check(s.job(0,100) && !s.job(0,100));
        check(s.credits == 85 && s.xp == 30);
        check(s.equipOrBuy(1) && s.credits == 5 && s.equipOrBuy(1) && s.credits == 5);
        check(!s.equipOrBuy(2) && !s.equipOrBuy(999));
        check(s.claim(101) && s.unlocked(1) && s.job(1,101));
        check(s.credits == 115 && s.xp == 60);
        check(s.encode().equals(WorldState.decode(s.encode()).encode()));
        check(WorldState.decode("BW1,-1,0,1,0,0,1,0").credits == 0);
        check(!WorldState.decode("BW1,0,0,1,0,0,1,3").owns(3));
        WorldState cap = WorldState.decode("BW1,999998,999998,1,0,0,1,0");
        check(cap.claim(1) && cap.credits == WorldState.MAX && cap.xp == WorldState.MAX);
        System.out.println("Buck World tests passed");
    }
}
