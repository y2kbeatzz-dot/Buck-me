package com.ksyusha.buckme;

/** Public HTTPS profile handoff only; opening the URL never confirms payment. */
final class PaymentHandoff {
    private PaymentHandoff() {}

    static String tag(String input) {
        if (input == null) return null;
        String value = input.trim();
        if (value.startsWith("$")) value = value.substring(1);
        return value.matches("(?=.*[A-Za-z])[A-Za-z0-9]{1,20}") ? value : null;
    }

    static String url(String input) {
        String value = tag(input);
        return value == null ? null : "https://cash.app/$" + value;
    }
}
