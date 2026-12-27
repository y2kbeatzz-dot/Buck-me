package com.ksyusha.buckme;
public final class PaymentHandoffTest {
    public static void main(String[] args) {
        if (!"https://cash.app/$Buck42".equals(PaymentHandoff.url(" $Buck42 "))) throw new AssertionError("valid tag");
        for (String input : new String[]{null,"","123","$$foo","foo/bar","foo?x=1","https://evil.test","éfoo","foo%2fbar","abcdefghijklmnopqrstu","foo\nbar"}) {
            if (PaymentHandoff.url(input) != null) throw new AssertionError("invalid tag accepted");
        }
        System.out.println("Payment handoff tests passed");
    }
}
