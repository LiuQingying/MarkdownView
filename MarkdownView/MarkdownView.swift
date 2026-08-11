
/**
 Markdown View for iOS.
 
 - Note: [How to get height of entire document with javascript](https://stackoverflow.com/questions/1145850/how-to-get-height-of-entire-document-with-javascript)
 */

import UIKit
import WebKit
// MarkdownViewCustom 类型名改成 MarkdownView
open class MarkdownView: UIView, WKNavigationDelegate {

    open var webView: WKWebView?
    private var userScript: WKUserScript?

    fileprivate var intrinsicContentHeight: CGFloat? {
        didSet {
            self.invalidateIntrinsicContentSize()
        }
    }

    @objc public var isScrollEnabled: Bool = false { // 设置为 false 以避免内部滚动
        didSet {
            webView?.scrollView.isScrollEnabled = isScrollEnabled
        }
    }

    @objc public var onTouchLink: ((URLRequest) -> Bool)?

    @objc public var onRendered: ((CGFloat) -> Void)?

    public convenience init() {
        self.init(frame: .zero)
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupWebView()
    }

    public required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupWebView()
    }

    open override var intrinsicContentSize: CGSize {
        if let height = self.intrinsicContentHeight {
            return CGSize(width: UIView.noIntrinsicMetric, height: height)
        } else {
            return .zero
        }
    }

    private func setupWebView() {
        let controller = WKUserContentController()
        let configuration = WKWebViewConfiguration()
        configuration.userContentController = controller

        let wv = WKWebView(frame: self.bounds, configuration: configuration)
        wv.scrollView.isScrollEnabled = self.isScrollEnabled
        wv.translatesAutoresizingMaskIntoConstraints = false
        wv.navigationDelegate = self
        addSubview(wv)
        NSLayoutConstraint.activate([
            wv.topAnchor.constraint(equalTo: self.topAnchor),
            wv.bottomAnchor.constraint(equalTo: self.bottomAnchor),
            wv.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            wv.trailingAnchor.constraint(equalTo: self.trailingAnchor)
        ])
        wv.backgroundColor = UIColor.clear
        wv.isOpaque = false
        self.webView = wv
    }

    @objc public func load(markdown: String?, enableImage: Bool = true) {
        guard let markdown = markdown else { return }

        let bundle = Bundle(for: MarkdownView.self)
        let htmlURL: URL? =
            bundle.url(forResource: "index",
                       withExtension: "html") ??
            bundle.url(forResource: "index",
                       withExtension: "html",
                       subdirectory: "MarkdownView.bundle")

        if let url = htmlURL {
            let templateRequest = URLRequest(url: url)

            let escapedMarkdown = escapeForJavaScript(markdown)
            let imageOption = enableImage ? "true" : "false"
            let script = "window.showMarkdown('\(escapedMarkdown)', \(imageOption));"

            // 移除所有用户脚本并添加新的用户脚本
            webView?.configuration.userContentController.removeAllUserScripts()
            userScript = WKUserScript(source: script, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
            webView?.configuration.userContentController.addUserScript(userScript!)

            // 如果 WebView 已经加载过内容，则直接执行 JavaScript 更新内容
            if webView?.url != nil {
                webView?.evaluateJavaScript(script) { [weak self] _, error in
                    if let error = error {
                        print("Error evaluating JavaScript: \(error)")
                        return
                    }
                    self?.updateContentHeight()
                }
            } else {
                // 第一次加载时加载 HTML 模板
                webView?.load(templateRequest)
            }
        } else {
            // TODO: raise error
        }
    }
    @objc public func clearContent() {
        webView?.loadHTMLString("", baseURL: nil)
        intrinsicContentHeight = nil
    }
    // 替换你原来的 escape 函数
    private func escapeForJavaScript(_ string: String) -> String {
        return string
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "'", with: "\\'")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: "\\n")
            .replacingOccurrences(of: "\r", with: "\\r")
            .replacingOccurrences(of: "\t", with: "\\t")
    }

    // MARK: - WKNavigationDelegate

    public func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        updateContentHeight()
    }

    public func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
//        print("Web content failed to load with error: \(error)")
    }

    public func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        switch navigationAction.navigationType {
        case .linkActivated:
            if let onTouchLink = onTouchLink, onTouchLink(navigationAction.request) {
                decisionHandler(.allow)
            } else {
                decisionHandler(.cancel)
            }
        default:
            decisionHandler(.allow)
        }
    }

    private func updateContentHeight() {
        let script = "document.body.scrollHeight;"
        webView?.evaluateJavaScript(script) { [weak self] result, error in
            if let error = error {
                print("Error evaluating JavaScript for height: \(error)")
                return
            }

            if let height = result as? CGFloat {
                self?.onRendered?(height)
                self?.intrinsicContentHeight = height
            }
        }
    }
}
