import AppKit
import SwiftUI
import Carbon.HIToolbox

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private var store = TimezoneStore()
    private var timer: Timer?
    private var eventMonitor: Any?
    private var hotKeyRef: EventHotKeyRef?

    func applicationDidFinishLaunching(_ notification: Notification) {
        popover = NSPopover()
        popover.contentSize = NSSize(width: 390, height: 600)
        popover.behavior = .transient
        popover.animates = true

        let contentView = NSHostingController(rootView: PopoverContentView(store: store))
        popover.contentViewController = contentView

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            setupMenuBarIcon(button: button)
            button.target = self
            button.action = #selector(togglePopover(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }

        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.store.tick()
            // Ensure icon stays visible
            if let button = self?.statusItem.button, button.image == nil {
                self?.setupMenuBarIcon(button: button)
            }
        }

        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            if let popover = self?.popover, popover.isShown {
                popover.performClose(nil)
            }
        }

        registerGlobalHotKey()
    }

    // MARK: - Global Hotkey (Cmd+Shift+T)

    private func registerGlobalHotKey() {
        var hotKeyID = EventHotKeyID()
        hotKeyID.signature = OSType(0x534B594C)
        hotKeyID.id = 1

        let modifiers: UInt32 = UInt32(cmdKey | shiftKey)
        let keyCode: UInt32 = UInt32(kVK_ANSI_T)

        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))

        let handler: EventHandlerUPP = { _, event, userData -> OSStatus in
            guard let userData = userData else { return OSStatus(eventNotHandledErr) }
            let delegate = Unmanaged<AppDelegate>.fromOpaque(userData).takeUnretainedValue()
            DispatchQueue.main.async {
                delegate.togglePopover(nil)
            }
            return noErr
        }

        let selfPtr = Unmanaged.passUnretained(self).toOpaque()
        InstallEventHandler(GetApplicationEventTarget(), handler, 1, &eventType, selfPtr, nil)
        RegisterEventHotKey(keyCode, modifiers, hotKeyID, GetApplicationEventTarget(), 0, &hotKeyRef)
    }

    // MARK: - Menu Bar Icon

    private func setupMenuBarIcon(button: NSStatusBarButton) {
        let config = NSImage.SymbolConfiguration(pointSize: 15, weight: .medium)
        if let image = NSImage(systemSymbolName: "globe.desk", accessibilityDescription: "Skyline")?
            .withSymbolConfiguration(config) {
            button.image = image
            button.image?.isTemplate = true
            button.imagePosition = .imageOnly
            button.title = ""
        }
    }

    // MARK: - Toggle / Right-click

    @objc func togglePopover(_ sender: Any?) {
        guard let button = statusItem.button else { return }

        // Right-click shows quick menu
        if NSApp.currentEvent?.type == .rightMouseUp {
            showQuickMenu()
            return
        }

        if popover.isShown {
            popover.performClose(sender)
        } else {
            store.onPopoverOpen()
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    // MARK: - Quick Right-Click Menu

    private func showQuickMenu() {
        let menu = NSMenu()
        menu.autoenablesItems = false

        // Local time header
        let localItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
        localItem.isEnabled = false
        let localAttr = NSMutableAttributedString(
            string: "\(CityTimezone.localCityName)",
            attributes: [.font: NSFont.systemFont(ofSize: 12, weight: .bold)]
        )
        localAttr.append(NSAttributedString(
            string: " \(CityTimezone.localAbbreviation)",
            attributes: [
                .font: NSFont.systemFont(ofSize: 10, weight: .regular),
                .foregroundColor: NSColor.secondaryLabelColor
            ]
        ))
        localAttr.append(NSAttributedString(
            string: "   \(CityTimezone.localFormattedTime())",
            attributes: [.font: NSFont.monospacedDigitSystemFont(ofSize: 13, weight: .medium)]
        ))
        localItem.attributedTitle = localAttr
        menu.addItem(localItem)
        menu.addItem(NSMenuItem.separator())

        // City items with availability dots
        for city in store.sortedCities {
            let avail = city.availability()
            let dot: String
            switch avail {
            case .available: dot = "\u{1F7E2}"
            case .fringe: dot = "\u{1F7E1}"
            case .sleeping: dot = "\u{1F534}"
            }

            let item = NSMenuItem(title: "", action: #selector(copyTimeFromMenu(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = city

            let attr = NSMutableAttributedString(
                string: "\(city.flagEmoji) \(city.name)",
                attributes: [.font: NSFont.systemFont(ofSize: 12, weight: .medium)]
            )
            attr.append(NSAttributedString(
                string: "  \(city.formattedTime())  ",
                attributes: [.font: NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .regular)]
            ))
            attr.append(NSAttributedString(
                string: "\(city.abbreviation) \(dot)",
                attributes: [
                    .font: NSFont.systemFont(ofSize: 10),
                    .foregroundColor: NSColor.secondaryLabelColor
                ]
            ))
            item.attributedTitle = attr
            menu.addItem(item)
        }

        if !store.cities.isEmpty {
            menu.addItem(NSMenuItem.separator())
            let shareItem = NSMenuItem(title: "Copy All Times", action: #selector(shareAll), keyEquivalent: "c")
            shareItem.target = self
            menu.addItem(shareItem)
        }

        menu.addItem(NSMenuItem.separator())
        let quitItem = NSMenuItem(title: "Quit Skyline", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
        // Re-apply icon in case menu display cleared it
        if let button = statusItem.button {
            setupMenuBarIcon(button: button)
        }
    }

    @objc func copyTimeFromMenu(_ sender: NSMenuItem) {
        guard let city = sender.representedObject as? CityTimezone else { return }
        let text = "\(city.flagEmoji) \(city.name) (\(city.abbreviation)): \(city.formattedTime())"
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }

    @objc func shareAll() {
        let text = store.shareAllTimes()
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }

    @objc func quitApp() {
        NSApplication.shared.terminate(nil)
    }

    func applicationWillTerminate(_ notification: Notification) {
        timer?.invalidate()
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
        }
        if let hotKey = hotKeyRef {
            UnregisterEventHotKey(hotKey)
        }
    }
}
