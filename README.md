# MarkdownView (custom)

基于 [keitaoouchi/MarkdownView](https://github.com/keitaoouchi/MarkdownView) 的自定义版本，供 Buyhoo / DLinkManager 使用。

## 相对上游的改动

- `webView` 改为 `open`，宿主可直接访问
- `index.html` body 背景透明
- 复用单个 `WKWebView`，支持通过 JS 刷新 Markdown 内容

## CocoaPods

```ruby
pod 'MarkdownView', :git => 'https://github.com/LiuQingying/MarkdownView.git', :branch => 'master'
```

或钉版本：

```ruby
pod 'MarkdownView', :git => 'https://github.com/LiuQingying/MarkdownView.git', :tag => '1.6.0'
```

## 用法

```swift
import MarkdownView

let md = MarkdownView()
md.load(markdown: "# Hello")
md.webView?.backgroundColor = .white
md.isScrollEnabled = false
```
