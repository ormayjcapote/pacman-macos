import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var window: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let size = GameView.preferredSize
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = L10n.windowTitle
        window.backgroundColor = NSColor(calibratedRed: 0.03, green: 0.03, blue: 0.08, alpha: 1.0)
        window.center()

        let gameView = GameView(frame: NSRect(origin: .zero, size: size))
        window.contentView = gameView
        window.makeFirstResponder(gameView)
        window.makeKeyAndOrderFront(nil)

        self.window = window
        setupMenu()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(languageDidChange),
            name: .pacmanLanguageChanged,
            object: nil
        )
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    private func setupMenu() {
        let mainMenu = NSMenu()
        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)

        let appMenu = NSMenu()
        let langItem = NSMenuItem(
            title: L10n.menuLanguage,
            action: #selector(toggleLanguage),
            keyEquivalent: "l"
        )
        langItem.target = self
        appMenu.addItem(langItem)

        let donateItem = NSMenuItem(
            title: L10n.menuDonate,
            action: #selector(openPayPalDonation),
            keyEquivalent: "d"
        )
        donateItem.target = self
        appMenu.addItem(donateItem)
        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(withTitle: L10n.menuQuit, action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appMenuItem.submenu = appMenu

        NSApp.mainMenu = mainMenu
    }

    @objc func toggleLanguage() {
        L10n.toggle()
    }

    @objc func languageDidChange() {
        window?.title = L10n.windowTitle
        setupMenu()
        window?.contentView?.needsDisplay = true
    }

    @objc func openPayPalDonation() {
        if let url = URL(string: "https://www.paypal.com/donate/?business=ormayjcapote%40gmail.com&currency_code=USD") {
            NSWorkspace.shared.open(url)
        }
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
