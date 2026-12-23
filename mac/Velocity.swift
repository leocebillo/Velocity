import Cocoa
import WebKit

final class Browser: NSViewController, WKScriptMessageHandler, WKNavigationDelegate, WKUIDelegate {
    override func loadView() {
        view = NSView(frame:NSRect(x:0,y:0,width:1200,height:780))
    }
    private var shell: WKWebView!
    private var pages: [Int: WKWebView] = [:]
    private var layout: [String: Any] = [:]
    private let tint = NSColor(red: 0.043, green: 0.071, blue: 0.118, alpha: 1)
    private let key = "Velocity.Mobile.preferences.v1"

    override func viewDidLoad() {
        super.viewDidLoad()
        view.wantsLayer = true; view.layer?.backgroundColor = tint.cgColor
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        config.userContentController.add(self, name: "velocity")
        shell = WKWebView(frame: .zero, configuration: config)
        shell.underPageBackgroundColor = tint
        shell.frame = view.bounds
        shell.navigationDelegate = self
        shell.uiDelegate = self
        view.addSubview(shell)
        if let file = Bundle.main.url(forResource: "index", withExtension: "html"),
           let html = try? String(contentsOf: file, encoding: .utf8) {
            shell.loadHTMLString(html, baseURL: nil)
        } else {
            shell.loadHTMLString("<body style='color:white;background:black'>Interface file missing</body>", baseURL: nil)
        }
    }
    func shutdown() {
        shell?.configuration.userContentController.removeScriptMessageHandler(forName: "velocity")
        pages.values.forEach { $0.stopLoading() }
        pages.removeAll()
    }
    override func viewDidLayout() {
        super.viewDidLayout()
        shell?.frame = view.bounds
        positionPages()
    }
    private func positionPages() {
        guard let shell = shell else { return }
        let bounds = shell.frame
        for (id, page) in pages {
            let name = (layout["main"] as? Int) == id ? "a" : ((layout["side"] as? Int) == id ? "b" : "")
            guard !name.isEmpty, let r = layout[name] as? [Double], r.count == 4 else {
                page.isHidden = true
                continue
            }
            page.frame = CGRect(x: bounds.minX + CGFloat(r[0])*bounds.width,
                                y: bounds.maxY - CGFloat(r[1]+r[3])*bounds.height,
                                width: CGFloat(r[2])*bounds.width, height: CGFloat(r[3])*bounds.height).intersection(bounds)
            page.isHidden = false
        }
    }
    private func safe(_ u: URL?) -> Bool {
        guard let u = u, let scheme = u.scheme?.lowercased(), let host = u.host else { return false }
        return ["http", "https"].contains(scheme) && !host.isEmpty && u.user == nil && u.password == nil
    }
    private func emit(_ args: [String:Any]) {
        guard let bytes = try? JSONSerialization.data(withJSONObject: args),
              let json = String(data:bytes, encoding:.utf8) else { return }
        shell.evaluateJavaScript("window.receive(\(json))",completionHandler:nil)
    }
    private func update(_ web: WKWebView) {
        guard let id = pages.first(where: { $0.value === web })?.key, let url = web.url, safe(url) else {return}
        emit(["op":"state","id":id,"url":url.absoluteString,"title":web.title ?? "",
              "back":web.canGoBack,"forward":web.canGoForward])
    }
    private func create(_ id: Int) -> WKWebView {
        let config = WKWebViewConfiguration()
        let page = WKWebView(frame:.zero,configuration:config)
        page.allowsBackForwardNavigationGestures = true
        page.navigationDelegate = self
        page.uiDelegate = self
        page.isHidden = true
        pages[id] = page
        view.addSubview(page)
        return page
    }
    private func wallpaper(_ op: String, _ obj: [String:Any]) {
        let i = obj["other"] as? Int ?? 0
        guard (0...2).contains(i) else { return }
        let files = FileManager.default
        do {
            let base = try files.url(for:.applicationSupportDirectory, in:.userDomainMask, appropriateFor:nil, create:true)
            let folder = base.appendingPathComponent("VelocityAlpha",isDirectory:true)
            try files.createDirectory(at:folder,withIntermediateDirectories:true)
            let file = folder.appendingPathComponent("wall\(i).jpg")
            switch op {
            case "storeWall":
                guard let text = obj["data"] as? String, let bytes = Data(base64Encoded:text),
                      (8...1100000).contains(bytes.count), bytes.starts(with:[0xff,0xd8]) else {
                    emit(["op":"wallError","other":i])
                    return
                }
                try bytes.write(to:file, options:.atomic)
                emit(["op":"wallSaved","other":i])
            case "eraseWall":
                if files.fileExists(atPath:file.path) {try files.removeItem(at:file)}
                emit(["op":"wallErased","other":i])
            default:
                if let data = try? Data(contentsOf:file) {
                    emit(["op":"wallData","data":data.base64EncodedString(),"other":i])
                } else {emit(["op":"wallMissing","other":i])}
            }
        } catch {emit(["op":"wallError","other":i])}
    }
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.webView === shell, message.frameInfo.isMainFrame,
              let string = message.body as? String, string.utf8.count <= 1500000,
              let obj = try? JSONSerialization.jsonObject(with:Data(string.utf8)) as? [String:Any],
              let op = obj["op"] as? String else {return}
        let id = obj["id"] as? Int ?? 0
        switch op {
        case "loadWall","storeWall","eraseWall": wallpaper(op,obj)
        case "storeKeys":
            guard let pack = obj["data"] as? String, pack.utf8.count <= 1250000 else {emit(["op":"keysError"]);return}
            UserDefaults.standard.set(pack,forKey:"Velocity.Keyboard.v1")
            emit(["op":"keysSaved"])
        case "loadKeys":
            if let pack = UserDefaults.standard.string(forKey:"Velocity.Keyboard.v1") {emit(["op":"keysData","data":pack])}
        case "eraseKeys":
            UserDefaults.standard.removeObject(forKey:"Velocity.Keyboard.v1")
            emit(["op":"keysRemoved"])
        case "ready":
            emit(["op":"init","data":UserDefaults.standard.string(forKey:key) ?? "{}"])
        case "save":
            if let data = obj["data"] as? String {UserDefaults.standard.set(data,forKey:key)}
        case "layout":
            layout = obj
            positionPages()
        case "open":
            guard id > 0, let value = obj["url"] as? String, let url = URL(string:value), safe(url) else {return}
            let page = pages[id] ?? create(id)
            page.load(URLRequest(url:url))
        case "back": if pages[id]?.canGoBack == true {pages[id]?.goBack()}
        case "forward": if pages[id]?.canGoForward == true {pages[id]?.goForward()}
        case "reload": pages[id]?.reload()
        case "drop":
            if let page = pages.removeValue(forKey:id) {page.stopLoading();page.removeFromSuperview()}
        default: break
        }
    }
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        let url = navigationAction.request.url
        if webView === shell {
            decisionHandler(url?.absoluteString == "about:blank" ? .allow : .cancel)
        } else {
            decisionHandler(safe(url) || (navigationAction.targetFrame?.isMainFrame == false && url?.scheme == "about") ? .allow : .cancel)
        }
    }
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if navigationAction.targetFrame == nil && navigationAction.navigationType == .linkActivated && safe(navigationAction.request.url) {
            webView.load(navigationAction.request)
        }
        return nil
    }
    func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) { update(webView) }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { update(webView) }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        if webView === shell || (error as NSError).code == NSURLErrorCancelled {return}
        emit(["op":"notice","text":"Page could not load. Check your connection or use HTTPS."])
    }

    func webView(_ webView: WKWebView, runOpenPanelWith parameters: WKOpenPanelParameters,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping ([URL]?) -> Void) {
        guard let window = view.window else {completionHandler(nil); return}
        let picker = NSOpenPanel()
        picker.allowsMultipleSelection = parameters.allowsMultipleSelection
        picker.canChooseDirectories = false
        picker.beginSheetModal(for:window) { result in
            completionHandler(result == .OK ? picker.urls : nil)
        }
    }
}
@main
final class Velocity: NSObject, NSApplicationDelegate {
    static func main() {
        let app = NSApplication.shared
        let delegate = Velocity()
        app.setActivationPolicy(.regular)
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }
    let browser = Browser()
    var window: NSWindow!
    func applicationDidFinishLaunching(_ notification: Notification) {
        let bar = NSMenu()
        func menu(_ title:String) -> NSMenu {
            let item = NSMenuItem()
            bar.addItem(item)
            let sub = NSMenu(title:title)
            item.submenu = sub
            return sub
        }
        let appMenu = menu("Velocity")
        appMenu.addItem(withTitle:"About Velocity",action:#selector(NSApplication.orderFrontStandardAboutPanel(_:)),keyEquivalent:"")
        appMenu.addItem(withTitle:"Hide Velocity",action:#selector(NSApplication.hide(_:)),keyEquivalent:"h")
        appMenu.addItem(withTitle:"Quit Velocity",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q")
        let edit = menu("Edit")
        for (label,key) in [("Undo","z"),("Cut","x"),("Copy","c"),("Paste","v"),("Select All","a")] {
            edit.addItem(withTitle:label,action:NSSelectorFromString(String(key == "a" ? "selectAll" : label.lowercased()) + ":"),keyEquivalent:key)
        }
        let win = menu("Window")
        win.addItem(withTitle:"Minimize",action:#selector(NSWindow.performMiniaturize(_:)),keyEquivalent:"m")
        win.addItem(withTitle:"Close",action:#selector(NSWindow.performClose(_:)),keyEquivalent:"w")
        NSApp.mainMenu = bar
        NSApp.windowsMenu = win
        window = NSWindow(contentViewController:browser)
        window.styleMask = [.titled,.closable,.miniaturizable,.resizable]
        window.isReleasedWhenClosed = false
        window.title = "Velocity"
        window.minSize = NSSize(width:500,height:400)
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps:true)
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication) -> Bool { true }
    func applicationWillTerminate(_ notification:Notification) { browser.shutdown() }
}
