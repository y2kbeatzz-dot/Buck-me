package com.ksyusha.buckme;

import android.app.AlertDialog;
import android.net.Uri;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.LinearLayout;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

/** Only an app-bundled fictional wallet, served at an isolated virtual origin. */
final class WorldWallet {
    private static final String HOST = "appassets.androidplatform.net";
    private static final String PATH = "/buck-world-wallet/index.html";
    private static boolean allowed(Uri uri) {
        return "https".equals(uri.getScheme()) && HOST.equals(uri.getHost())
            && PATH.equals(uri.getPath()) && uri.getPort() == -1 && uri.getUserInfo() == null;
    }
    static AlertDialog open(MainActivity a) {
        WebView web = new WebView(a);
        WebSettings settings = web.getSettings();
        settings.setJavaScriptEnabled(true);
        settings.setDomStorageEnabled(true);
        settings.setAllowFileAccess(false);
        settings.setAllowContentAccess(false);
        settings.setAllowFileAccessFromFileURLs(false);
        settings.setAllowUniversalAccessFromFileURLs(false);
        settings.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW);
        settings.setJavaScriptCanOpenWindowsAutomatically(false);
        settings.setSupportMultipleWindows(false);
        web.setWebViewClient(new WebViewClient() {
            @Override public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest r) {
                return !r.isForMainFrame() || !allowed(r.getUrl());
            }
            @Override public WebResourceResponse shouldInterceptRequest(WebView view, WebResourceRequest r) {
                if (allowed(r.getUrl()) && "GET".equals(r.getMethod())) {
                    try {
                        Map<String,String> headers = new HashMap<>();
                        headers.put("Cache-Control", "no-store");
                        return new WebResourceResponse("text/html","UTF-8",200,"OK",headers,
                            a.getAssets().open("world-wallet/index.html"));
                    } catch (IOException e) { }
                }
                return new WebResourceResponse("text/plain","UTF-8",403,"Forbidden",
                    new HashMap<>(),new ByteArrayInputStream(new byte[0]));
            }
        });
        LinearLayout body = a.box(1);
        body.addView(web,new LinearLayout.LayoutParams(-1,0,1));
        AlertDialog dialog = new AlertDialog.Builder(a)
            .setTitle("Seabright Wallet • fictional game").setView(body).setPositiveButton("Close",null).create();
        dialog.setOnDismissListener(d -> { web.stopLoading(); body.removeView(web); web.destroy(); });
        dialog.show();
        if(dialog.getWindow()!=null)dialog.getWindow().setLayout(-1,-1);
        web.loadUrl("https://"+HOST+PATH+"?native=1&motion="+(a.motionAllowed()?"1":"0"));
        return dialog;
    }
}
