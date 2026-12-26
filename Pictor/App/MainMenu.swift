import AppKit

/// Builds the menu bar in code — no nib, so every command and its shortcut is
/// visible in one place.
enum MainMenu {

    static func build() -> NSMenu {
        let main = NSMenu()
        main.addItem(appMenu())
        main.addItem(fileMenu())
        main.addItem(editMenu())
        main.addItem(imageMenu())
        main.addItem(colorsMenu())
        main.addItem(toolsMenu())
        main.addItem(viewMenu())
        main.addItem(windowMenu())
        main.addItem(helpMenu())
        return main
    }

    // MARK: Helpers

    private static func submenu(_ title: String) -> (NSMenuItem, NSMenu) {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        let menu = NSMenu(title: title)
        item.submenu = menu
        return (item, menu)
    }

    @discardableResult
    private static func add(_ menu: NSMenu, _ title: String, _ action: Selector?,
                            _ key: String = "",
                            modifiers: NSEvent.ModifierFlags = .command,
                            tag: Int = 0,
                            target: AnyObject? = nil) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
        item.keyEquivalentModifierMask = key.isEmpty ? [] : modifiers
        item.tag = tag
        item.target = target
        menu.addItem(item)
        return item
    }

    // MARK: Menus

    private static func appMenu() -> NSMenuItem {
        let (item, menu) = submenu("Pictor")

        add(menu, L10n.t("About Pictor", "关于 Pictor"),
            #selector(NSApplication.orderFrontStandardAboutPanel(_:)))
        menu.addItem(.separator())

        add(menu, L10n.t("Check for Updates…", "检查更新…"),
            #selector(UpdateChecker.checkForUpdates(_:)), target: UpdateChecker.shared)
        add(menu, L10n.t("Check Automatically", "自动检查更新"),
            #selector(AppDelegate.toggleAutomaticUpdateChecks(_:)))
        menu.addItem(.separator())

        let languageItem = NSMenuItem(title: L10n.t("Language", "语言"), action: nil, keyEquivalent: "")
        let languageMenu = NSMenu(title: L10n.t("Language", "语言"))
        for (index, language) in AppLanguage.allCases.enumerated() {
            add(languageMenu, language.nativeName, #selector(AppDelegate.selectLanguage(_:)),
                tag: index)
        }
        languageItem.submenu = languageMenu
        menu.addItem(languageItem)
        menu.addItem(.separator())

        let servicesTitle = L10n.t("Services", "服务")
        let services = NSMenu(title: servicesTitle)
        let servicesItem = NSMenuItem(title: servicesTitle, action: nil, keyEquivalent: "")
        servicesItem.submenu = services
        menu.addItem(servicesItem)
        NSApp.servicesMenu = services
        menu.addItem(.separator())

        add(menu, L10n.t("Hide Pictor", "隐藏 Pictor"), #selector(NSApplication.hide(_:)), "h")
        add(menu, L10n.t("Hide Others", "隐藏其他"),
            #selector(NSApplication.hideOtherApplications(_:)), "h",
            modifiers: [.command, .option])
        add(menu, L10n.t("Show All", "全部显示"), #selector(NSApplication.unhideAllApplications(_:)))
        menu.addItem(.separator())
        add(menu, L10n.t("Quit Pictor", "退出 Pictor"), #selector(NSApplication.terminate(_:)), "q")

        return item
    }

    private static func fileMenu() -> NSMenuItem {
        let (item, menu) = submenu(L10n.t("File", "文件"))

        add(menu, L10n.t("New", "新建"), #selector(NSDocumentController.newDocument(_:)), "n")
        add(menu, L10n.t("Open…", "打开…"), #selector(NSDocumentController.openDocument(_:)), "o")

        let recentTitle = L10n.t("Open Recent", "最近打开")
        let recentItem = NSMenuItem(title: recentTitle, action: nil, keyEquivalent: "")
        let recentMenu = NSMenu(title: recentTitle)
        // AppKit populates any menu carrying this identifier.
        recentMenu.identifier = NSUserInterfaceItemIdentifier("NSRecentDocumentsMenu")
        recentMenu.addItem(withTitle: L10n.t("Clear Menu", "清除菜单"),
                           action: #selector(NSDocumentController.clearRecentDocuments(_:)),
                           keyEquivalent: "")
        recentItem.submenu = recentMenu
        menu.addItem(recentItem)

        menu.addItem(.separator())
        add(menu, L10n.t("Close", "关闭"), #selector(NSWindow.performClose(_:)), "w")
        add(menu, L10n.t("Save", "保存"), #selector(NSDocument.save(_:)), "s")
        add(menu, L10n.t("Save As…", "另存为…"), #selector(NSDocument.saveAs(_:)), "s",
            modifiers: [.command, .shift])
        add(menu, L10n.t("Revert to Saved", "复原到已保存版本"),
            #selector(NSDocument.revertToSaved(_:)))
        menu.addItem(.separator())
        add(menu, L10n.t("Page Setup…", "页面设置…"), #selector(NSDocument.runPageLayout(_:)), "p",
            modifiers: [.command, .shift])
        add(menu, L10n.t("Print…", "打印…"), #selector(NSDocument.printDocument(_:)), "p")

        menu.delegate = MenuLocalizer.shared
        return item
    }

    private static func editMenu() -> NSMenuItem {
        let (item, menu) = submenu(L10n.t("Edit", "编辑"))

        add(menu, L10n.t("Undo", "撤销"), #selector(PaintWindowController.paintUndo(_:)), "z")
        add(menu, L10n.t("Redo", "重做"), #selector(PaintWindowController.paintRedo(_:)), "z",
            modifiers: [.command, .shift])
        menu.addItem(.separator())
        add(menu, L10n.t("Cut", "剪切"), #selector(PaintWindowController.cut(_:)), "x")
        add(menu, L10n.t("Copy", "拷贝"), #selector(PaintWindowController.copy(_:)), "c")
        add(menu, L10n.t("Paste", "粘贴"), #selector(PaintWindowController.paste(_:)), "v")
        add(menu, L10n.t("Delete", "删除"), #selector(PaintWindowController.delete(_:)), "\u{8}",
            modifiers: [])
        menu.addItem(.separator())
        add(menu, L10n.t("Select All", "全选"), #selector(PaintWindowController.selectAll(_:)), "a")
        add(menu, L10n.t("Deselect", "取消选择"),
            #selector(PaintWindowController.clearSelection(_:)), "d",
            modifiers: [.command, .shift])
        add(menu, L10n.t("Crop to Selection", "裁剪到选区"),
            #selector(PaintWindowController.cropToSelection(_:)), "x",
            modifiers: [.command, .shift])
        menu.addItem(.separator())
        add(menu, L10n.t("Copy To…", "拷贝到…"), #selector(PaintWindowController.copyTo(_:)))
        add(menu, L10n.t("Paste From…", "从…粘贴"), #selector(PaintWindowController.pasteFrom(_:)))

        menu.delegate = MenuLocalizer.shared
        return item
    }

    private static func imageMenu() -> NSMenuItem {
        let (item, menu) = submenu(L10n.t("Image", "图像"))

        add(menu, L10n.t("Flip Horizontal", "水平翻转"),
            #selector(PaintWindowController.flipHorizontal(_:)), "h",
            modifiers: [.command, .shift])
        add(menu, L10n.t("Flip Vertical", "垂直翻转"),
            #selector(PaintWindowController.flipVertical(_:)), "v",
            modifiers: [.command, .shift])
        menu.addItem(.separator())
        add(menu, L10n.t("Rotate 90° Right", "向右旋转 90°"),
            #selector(PaintWindowController.rotate90(_:)), "r")
        add(menu, L10n.t("Rotate 90° Left", "向左旋转 90°"),
            #selector(PaintWindowController.rotate270(_:)), "r",
            modifiers: [.command, .shift])
        add(menu, L10n.t("Rotate 180°", "旋转 180°"),
            #selector(PaintWindowController.rotate180(_:)))
        menu.addItem(.separator())
        add(menu, L10n.t("Stretch and Skew…", "拉伸和扭曲…"),
            #selector(PaintWindowController.stretchSkew(_:)))
        add(menu, L10n.t("Invert Colors", "反色"),
            #selector(PaintWindowController.invertColors(_:)), "i",
            modifiers: [.command, .shift])
        add(menu, L10n.t("Attributes…", "属性…"),
            #selector(PaintWindowController.imageAttributes(_:)), "e")
        add(menu, L10n.t("Clear Image", "清除图像"),
            #selector(PaintWindowController.clearImage(_:)), "n",
            modifiers: [.command, .shift])
        menu.addItem(.separator())
        add(menu, L10n.t("Draw Opaque", "不透明绘制"),
            #selector(PaintWindowController.toggleDrawOpaque(_:)))

        return item
    }

    private static func colorsMenu() -> NSMenuItem {
        let (item, menu) = submenu(L10n.t("Colors", "颜色"))

        add(menu, L10n.t("Edit Foreground Color…", "编辑前景色…"),
            #selector(PaintWindowController.editForegroundColor(_:)))
        add(menu, L10n.t("Edit Background Color…", "编辑背景色…"),
            #selector(PaintWindowController.editBackgroundColor(_:)))
        menu.addItem(.separator())
        add(menu, L10n.t("Swap Colors", "交换颜色"),
            #selector(PaintWindowController.swapColors(_:)), "x", modifiers: [])
        add(menu, L10n.t("Default Colors", "默认颜色"),
            #selector(PaintWindowController.resetColors(_:)), "d", modifiers: [])
        menu.addItem(.separator())
        add(menu, L10n.t("Reset Palette", "重置调色板"),
            #selector(PaintWindowController.resetPalette(_:)))

        return item
    }

    private static func toolsMenu() -> NSMenuItem {
        let (item, menu) = submenu(L10n.t("Tools", "工具"))

        for kind in ToolKind.allCases {
            add(menu, kind.title, #selector(PaintWindowController.selectToolFromMenu(_:)),
                kind.shortcut, modifiers: [], tag: kind.rawValue)
        }
        menu.addItem(.separator())
        add(menu, L10n.t("Increase Size", "增大尺寸"),
            #selector(PaintWindowController.increaseToolSize(_:)), "]", modifiers: [])
        add(menu, L10n.t("Decrease Size", "减小尺寸"),
            #selector(PaintWindowController.decreaseToolSize(_:)), "[", modifiers: [])

        return item
    }

    private static func viewMenu() -> NSMenuItem {
        let (item, menu) = submenu(L10n.t("View", "视图"))

        add(menu, L10n.t("Zoom In", "放大"), #selector(PaintWindowController.zoomIn(_:)), "+")
        add(menu, L10n.t("Zoom Out", "缩小"), #selector(PaintWindowController.zoomOut(_:)), "-")
        add(menu, L10n.t("Actual Size", "实际大小"),
            #selector(PaintWindowController.zoomActualSize(_:)), "0")
        add(menu, L10n.t("Fit to Window", "适应窗口"),
            #selector(PaintWindowController.zoomToFit(_:)), "9")
        menu.addItem(.separator())
        add(menu, L10n.t("Show Grid", "显示网格"),
            #selector(PaintWindowController.toggleGrid(_:)), "g",
            modifiers: [.command, .shift])
        menu.addItem(.separator())
        add(menu, L10n.t("Enter Full Screen", "进入全屏幕"),
            #selector(NSWindow.toggleFullScreen(_:)), "f",
            modifiers: [.command, .control])

        return item
    }

    private static func windowMenu() -> NSMenuItem {
        let (item, menu) = submenu(L10n.t("Window", "窗口"))
        add(menu, L10n.t("Minimize", "最小化"),
            #selector(NSWindow.performMiniaturize(_:)), "m")
        add(menu, L10n.t("Zoom", "缩放"), #selector(NSWindow.performZoom(_:)))
        menu.addItem(.separator())
        add(menu, L10n.t("Bring All to Front", "全部置于顶层"),
            #selector(NSApplication.arrangeInFront(_:)))
        menu.delegate = MenuLocalizer.shared
        NSApp.windowsMenu = menu
        return item
    }

    private static func helpMenu() -> NSMenuItem {
        let (item, menu) = submenu(L10n.t("Help", "帮助"))
        add(menu, L10n.t("Pictor Shortcuts", "Pictor 快捷键"),
            #selector(AppDelegate.showShortcuts(_:)), "/",
            modifiers: [.command, .shift])
        NSApp.helpMenu = menu
        return item
    }
}

/// AppKit injects a handful of standard items — recent documents, dictation,
/// emoji, AutoFill, window tiling — in the system language, and sometimes
/// inserts duplicates next to our own entries. Rename (and de-duplicate) them
/// in the in-app language whenever a menu opens.
final class MenuLocalizer: NSObject, NSMenuDelegate {
    static let shared = MenuLocalizer()

    private static let systemTitles: [(english: String, chinese: String)] = [
        ("Open Recent", "最近打开"),
        ("Clear Menu", "清除菜单"),
        ("Close All", "全部关闭"),
        ("AutoFill", "自动填充"),
        ("Contact…", "联系人…"),
        ("Passwords…", "密码…"),
        ("Credit Card…", "信用卡…"),
        ("Start Dictation…", "开始听写…"),
        ("Emoji & Symbols", "表情符号与符号"),
        ("Fill", "填充"),
        ("Center", "居中"),
        ("Move & Resize", "移动与调整大小"),
        ("Full Screen Tile", "全屏平铺"),
        ("Remove Window from Set", "从集合中移除窗口"),
        ("Move Window to Left Side of Screen", "将窗口移到屏幕左侧"),
        ("Move Window to Right Side of Screen", "将窗口移到屏幕右侧"),
        ("Tile Window to Left of Screen", "将窗口平铺到屏幕左侧"),
        ("Tile Window to Right of Screen", "将窗口平铺到屏幕右侧"),
        ("Left", "左侧"),
        ("Right", "右侧"),
        ("Top", "顶部"),
        ("Bottom", "底部"),
        ("Top Left", "左上角"),
        ("Top Right", "右上角"),
        ("Bottom Left", "左下角"),
        ("Bottom Right", "右下角"),
        ("Full Screen", "全屏幕"),
    ]

    private static let systemSubmenus: Set<String> = [
        "AutoFill", "自动填充",
        "Move & Resize", "移动与调整大小",
        "Full Screen Tile", "全屏平铺",
        "Remove Window from Set", "从集合中移除窗口",
    ]

    func menuNeedsUpdate(_ menu: NSMenu) {
        localize(menu)
    }

    func menuWillOpen(_ menu: NSMenu) {
        localize(menu)
    }

    private func localize(_ menu: NSMenu) {
        // AppKit adds its own "Open Recent" next to the one we build; keep the
        // one AppKit populates through NSRecentDocumentsMenu.
        for item in menu.items
        where item.title == "Open Recent"
            && item.submenu?.identifier?.rawValue != "NSRecentDocumentsMenu" {
            menu.removeItem(item)
        }

        // AppKit can inject the dictation and emoji items more than once.
        var seen = Set<String>()
        let dedupedActions: Set<String> = ["startDictation:", "orderFrontCharacterPalette:"]
        for item in menu.items {
            guard let action = item.action else { continue }
            let name = NSStringFromSelector(action)
            guard dedupedActions.contains(name) else { continue }
            if !seen.insert(name).inserted { menu.removeItem(item) }
        }

        for item in menu.items {
            item.title = localizedTitle(item.title)
            if let submenu = item.submenu, Self.systemSubmenus.contains(item.title) {
                for child in submenu.items {
                    child.title = localizedTitle(child.title)
                }
            }
        }
    }

    private func localizedTitle(_ title: String) -> String {
        for pair in Self.systemTitles where title == pair.english || title == pair.chinese {
            return L10n.t(pair.english, pair.chinese)
        }
        return title
    }
}
