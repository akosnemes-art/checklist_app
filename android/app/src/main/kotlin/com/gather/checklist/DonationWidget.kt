package com.gather.checklist

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.net.Uri
import android.net.http.SslError
import android.view.View
import android.webkit.CookieManager
import android.webkit.SslErrorHandler
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebSettings
import android.webkit.WebView
import android.webkit.WebViewClient
import io.flutter.FlutterInjector
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

internal class DonationWidgetFactory(private val activity: Activity) :
    PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView =
        DonationWidget(activity, context)
}

private class DonationWidget(activity: Activity, context: Context) : PlatformView {
    private val browser = WebView(context).apply {
        setBackgroundColor(Color.TRANSPARENT)
        settings.apply {
            javaScriptEnabled = true
            domStorageEnabled = true
            allowFileAccess = false
            allowContentAccess = false
            javaScriptCanOpenWindowsAutomatically = false
            mixedContentMode = WebSettings.MIXED_CONTENT_NEVER_ALLOW
            cacheMode = WebSettings.LOAD_NO_CACHE
        }
        // Ko-fi's checkout is inside a cross-origin frame.
        CookieManager.getInstance().setAcceptThirdPartyCookies(this, true)
        webViewClient = object : WebViewClient() {
            override fun shouldOverrideUrlLoading(view: WebView, request: WebResourceRequest): Boolean {
                val url = request.url
                if (!url.isSecureWebUrl) return !url.isLocalWebContent
                if (!request.isForMainFrame) return false
                if (request.hasGesture()) {
                    try {
                        activity.startActivity(Intent(Intent.ACTION_VIEW, url))
                    } catch (_: ActivityNotFoundException) {
                        // The donation window also offers a browser link.
                    }
                }
                return true
            }

            override fun shouldInterceptRequest(view: WebView, request: WebResourceRequest): WebResourceResponse? =
                if (request.url.isSecureWebUrl || request.url.isLocalWebContent) null
                else WebResourceResponse("text/plain", "UTF-8", 403, "Forbidden", emptyMap(), null)

            override fun onReceivedSslError(view: WebView, handler: SslErrorHandler, error: SslError) {
                handler.cancel()
            }
        }
        val asset = FlutterInjector.instance().flutterLoader()
            .getLookupKeyForAsset("assets/donations/ko_fi.html")
        val html = context.assets.open(asset).bufferedReader().use { it.readText() }
        loadDataWithBaseURL("https://checklist.invalid/", html, "text/html", "UTF-8", null)
    }

    override fun getView(): View = browser

    override fun dispose() {
        browser.stopLoading()
        browser.destroy()
    }
}

private val Uri.isSecureWebUrl: Boolean
    get() = scheme == "https" && !host.isNullOrEmpty() && userInfo == null

private val Uri.isLocalWebContent: Boolean
    get() = toString() == "about:blank" || toString() == "about:srcdoc" || scheme == "data" || scheme == "blob"
