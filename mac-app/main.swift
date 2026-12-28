// AH Image Studio for Mac: a small native window around the Image Studio web page.
// Build with ./build.sh (needs the Xcode command line tools).
import AppKit
import WebKit

let startURL = URL(string: "https://alexmaxham.github.io/ah-tools/image-studio/")!
let appHost = "alexmaxham.github.io"

final class AppDelegate: NSObject, NSApplicationDelegate, WKNavigationDelegate, WKUIDelegate, WKDownloadDelegate {
    var window: NSWindow!
    var web: WKWebView!
    var triedCache = false
    var pageVersion: String?      // ETag of the page on screen
    var offeredVersion: String?   // last new version the user was asked about
    var lastCheck = Date()
    var destinations: [ObjectIdentifier: URL] = [:]

    func applicationDidFinishLaunching(_ note: Notification) {
        buildMenu()
        let cfg = WKWebViewConfiguration()
        cfg.websiteDataStore = .default()   // keeps saved setups, frames and settings between launches
        cfg.preferences.setValue(true, forKey: "developerExtrasEnabled")
        web = WKWebView(frame: .zero, configuration: cfg)
        web.navigationDelegate = self
        web.uiDelegate = self
        web.allowsMagnification = true
        web.customUserAgent = nil

        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1440, height: 900),
                          styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                          backing: .buffered, defer: false)
        window.title = "AH Image Studio"
        window.titlebarAppearsTransparent = true
        window.backgroundColor = NSColor(red: 0.043, green: 0.043, blue: 0.051, alpha: 1)
        window.minSize = NSSize(width: 760, height: 560)
        window.contentView = web
        window.center()
        window.setFrameAutosaveName("AHImageStudioMain")
        window.makeKeyAndOrderFront(nil)
        load()
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ app: NSApplication) -> Bool { false }
    func applicationShouldHandleReopen(_ app: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag { window.makeKeyAndOrderFront(nil) }
        return true
    }

    func load(cacheOnly: Bool = false) {
        var req = URLRequest(url: startURL)
        req.cachePolicy = cacheOnly ? .returnCacheDataDontLoad : .reloadRevalidatingCacheData   // always open the current version
        web.load(req)
    }

    @objc func reloadPage(_ sender: Any?) { triedCache = false; web.reloadFromOrigin() }

    // MARK: updates. The app can stay open for days, so look for a newer page when it comes to the front.
    func applicationDidBecomeActive(_ note: Notification) {
        if Date().timeIntervalSince(lastCheck) > 300 { checkForUpdate() }
    }
    func version(of response: URLResponse?) -> String? {
        guard let h = response as? HTTPURLResponse, h.statusCode == 200 else { return nil }
        return (h.value(forHTTPHeaderField: "ETag") ?? h.value(forHTTPHeaderField: "Last-Modified"))?.replacingOccurrences(of: "W/", with: "")
    }
    func checkForUpdate() {
        lastCheck = Date()
        var req = URLRequest(url: startURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        req.httpMethod = "HEAD"
        URLSession.shared.dataTask(with: req) { _, response, _ in
            DispatchQueue.main.async {
                guard let new = self.version(of: response), let old = self.pageVersion, new != old, new != self.offeredVersion,
                      self.window.isVisible, self.window.attachedSheet == nil else { return }
                self.offeredVersion = new
                self.offerUpdate()
            }
        }.resume()
    }
    func offerUpdate() {
        let a = NSAlert()
        a.messageText = "A new version of Image Studio is ready"
        a.informativeText = "Reloading keeps your settings but clears any photos you've added. You can also press ⌘R later."
        a.addButton(withTitle: "Reload")
        a.addButton(withTitle: "Later")
        a.beginSheetModal(for: window) { if $0 == .alertFirstButtonReturn { self.reloadPage(nil) } }
    }

    @objc func showDownloads(_ sender: Any?) {
        NSWorkspace.shared.open(FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0])
    }

    // MARK: navigation
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if action.shouldPerformDownload { decisionHandler(.download); return }
        if let url = action.request.url, let scheme = url.scheme {
            let inApp = scheme == "blob" || scheme == "data" || scheme == "about" || url.host == appHost
            if !inApp && (scheme == "http" || scheme == "https") && action.navigationType == .linkActivated {
                NSWorkspace.shared.open(url); decisionHandler(.cancel); return
            }
        }
        decisionHandler(.allow)
    }
    func webView(_ webView: WKWebView, decidePolicyFor response: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
        if response.isForMainFrame, response.response.url?.path == startURL.path, let v = version(of: response.response) { pageVersion = v }
        decisionHandler(response.canShowMIMEType ? .allow : .download)
    }
    func webView(_ webView: WKWebView, navigationAction: WKNavigationAction, didBecome download: WKDownload) { download.delegate = self }
    func webView(_ webView: WKWebView, navigationResponse: WKNavigationResponse, didBecome download: WKDownload) { download.delegate = self }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        if !triedCache { triedCache = true; load(cacheOnly: true); return }   // offline: use the last copy
        let html = """
        <body style="margin:0;height:100vh;display:grid;place-items:center;background:#0E0E10;color:#F4F4F5;font:16px -apple-system,sans-serif;text-align:center">
        <div><h2 style="margin:0 0 8px">Can't reach Image Studio</h2><p style="color:#A1A1A8">Check your internet connection, then press ⌘R.</p></div></body>
        """
        webView.loadHTMLString(html, baseURL: nil)
    }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { triedCache = false }

    // the page's "Choose images" and "Upload frame" buttons
    func webView(_ webView: WKWebView, runOpenPanelWith parameters: WKOpenPanelParameters, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping ([URL]?) -> Void) {
        let p = NSOpenPanel()
        p.allowsMultipleSelection = parameters.allowsMultipleSelection
        p.canChooseDirectories = false
        p.canChooseFiles = true
        p.beginSheetModal(for: window) { r in completionHandler(r == .OK ? p.urls : nil) }
    }
    // window.open from the page: open in the browser instead
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = action.request.url { NSWorkspace.shared.open(url) }
        return nil
    }

    // MARK: downloads go to ~/Downloads, never overwriting
    func download(_ download: WKDownload, decideDestinationUsing response: URLResponse, suggestedFilename: String, completionHandler: @escaping (URL?) -> Void) {
        let dir = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0]
        let name = suggestedFilename.isEmpty ? "image" : suggestedFilename
        let base = (name as NSString).deletingPathExtension, ext = (name as NSString).pathExtension
        var url = dir.appendingPathComponent(name), n = 2
        while FileManager.default.fileExists(atPath: url.path) {
            url = dir.appendingPathComponent(ext.isEmpty ? "\(base) \(n)" : "\(base) \(n).\(ext)"); n += 1
        }
        destinations[ObjectIdentifier(download)] = url
        completionHandler(url)
    }
    func downloadDidFinish(_ download: WKDownload) {
        guard let url = destinations.removeValue(forKey: ObjectIdentifier(download)) else { return }
        // bounces the Downloads stack in the Dock, like Safari does
        DistributedNotificationCenter.default().post(name: .init("com.apple.DownloadFileFinished"), object: url.path)
    }
    func download(_ download: WKDownload, didFailWithError error: Error, resumeData: Data?) {
        destinations.removeValue(forKey: ObjectIdentifier(download))
        let a = NSAlert(); a.messageText = "Couldn't save the file"; a.informativeText = error.localizedDescription
        a.beginSheetModal(for: window)
    }

    // MARK: menus (Edit is needed for copy/paste in text fields)
    func buildMenu() {
        let main = NSMenu()
        func item(_ m: NSMenu, _ t: String, _ a: Selector?, _ k: String, _ mods: NSEvent.ModifierFlags = .command) {
            let i = NSMenuItem(title: t, action: a, keyEquivalent: k); i.keyEquivalentModifierMask = mods; m.addItem(i)
        }
        let appM = NSMenu()
        item(appM, "About AH Image Studio", #selector(NSApplication.orderFrontStandardAboutPanel(_:)), "")
        appM.addItem(.separator())
        item(appM, "Hide AH Image Studio", #selector(NSApplication.hide(_:)), "h")
        item(appM, "Hide Others", #selector(NSApplication.hideOtherApplications(_:)), "h", [.command, .option])
        appM.addItem(.separator())
        item(appM, "Quit AH Image Studio", #selector(NSApplication.terminate(_:)), "q")
        let fileM = NSMenu(title: "File")
        item(fileM, "Show Downloads", #selector(showDownloads(_:)), "l", [.command, .option])
        item(fileM, "Close Window", #selector(NSWindow.performClose(_:)), "w")
        let editM = NSMenu(title: "Edit")
        item(editM, "Cut", #selector(NSText.cut(_:)), "x")
        item(editM, "Copy", #selector(NSText.copy(_:)), "c")
        item(editM, "Paste", #selector(NSText.paste(_:)), "v")
        item(editM, "Select All", #selector(NSText.selectAll(_:)), "a")
        let viewM = NSMenu(title: "View")
        item(viewM, "Reload", #selector(reloadPage(_:)), "r")
        item(viewM, "Enter Full Screen", #selector(NSWindow.toggleFullScreen(_:)), "f", [.command, .control])
        let winM = NSMenu(title: "Window")
        item(winM, "Minimize", #selector(NSWindow.performMiniaturize(_:)), "m")
        item(winM, "Zoom", #selector(NSWindow.performZoom(_:)), "")
        for (title, m) in [("AH Image Studio", appM), ("File", fileM), ("Edit", editM), ("View", viewM), ("Window", winM)] {
            let top = NSMenuItem(title: title, action: nil, keyEquivalent: ""); top.submenu = m; main.addItem(top)
        }
        NSApp.mainMenu = main
        NSApp.windowsMenu = winM
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
