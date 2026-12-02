import Flutter
import UIKit
import WebKit

final class DonationWidgetFactory: NSObject, FlutterPlatformViewFactory {
  private let asset: String

  init(asset: String) {
    self.asset = asset
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?)
    -> FlutterPlatformView
  {
    DonationWidget(frame: frame, asset: asset)
  }
}

private final class DonationWidget: NSObject, FlutterPlatformView, WKNavigationDelegate {
  private let browser: WKWebView

  init(frame: CGRect, asset: String) {
    let configuration = WKWebViewConfiguration()
    configuration.websiteDataStore = .nonPersistent()
    configuration.preferences.javaScriptCanOpenWindowsAutomatically = false
    browser = WKWebView(frame: frame, configuration: configuration)
    super.init()
    browser.isOpaque = false
    browser.backgroundColor = .clear
    browser.scrollView.contentInsetAdjustmentBehavior = .never
    browser.navigationDelegate = self
    if let path = Bundle.main.path(forResource: asset, ofType: nil),
      let html = try? String(contentsOfFile: path, encoding: .utf8)
    {
      browser.loadHTMLString(html, baseURL: URL(string: "https://checklist.invalid/"))
    }
  }

  func view() -> UIView { browser }

  func webView(
    _ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
    decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
  ) {
    guard let url = action.request.url else {
      decisionHandler(.cancel)
      return
    }
    if url.absoluteString == "https://checklist.invalid/" || url.absoluteString == "about:blank"
      || url.absoluteString == "about:srcdoc" || url.scheme == "data" || url.scheme == "blob"
    {
      decisionHandler(.allow)
      return
    }
    guard url.scheme == "https", let host = url.host, !host.isEmpty, url.user == nil else {
      decisionHandler(.cancel)
      return
    }
    if action.targetFrame?.isMainFrame == false {
      decisionHandler(.allow)
    } else {
      decisionHandler(.cancel)
      if action.navigationType == .linkActivated {
        UIApplication.shared.open(url)
      }
    }
  }
}
