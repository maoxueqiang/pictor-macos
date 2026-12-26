import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuItemValidation {

    func applicationWillFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = MainMenu.build()
        NotificationCenter.default.addObserver(self, selector: #selector(languageDidChange),
                                               name: L10n.languageDidChange, object: nil)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.activate(ignoringOtherApps: true)
        // Silent unless there is something newer, and no more than once a day.
        UpdateChecker.shared.checkInBackgroundIfDue()
    }

    // MARK: Language

    @objc private func languageDidChange() {
        NSApp.mainMenu = MainMenu.build()
    }

    @objc func selectLanguage(_ sender: NSMenuItem) {
        let languages = AppLanguage.allCases
        guard languages.indices.contains(sender.tag) else { return }
        L10n.language = languages[sender.tag]
    }

    // MARK: Updates

    @objc func toggleAutomaticUpdateChecks(_ sender: Any?) {
        UpdateChecker.shared.checksAutomatically.toggle()
    }

    func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
        if menuItem.action == #selector(toggleAutomaticUpdateChecks(_:)) {
            menuItem.state = UpdateChecker.shared.checksAutomatically ? .on : .off
        }
        if menuItem.action == #selector(selectLanguage(_:)) {
            let languages = AppLanguage.allCases
            let selected = languages.indices.contains(menuItem.tag) ? languages[menuItem.tag] : nil
            menuItem.state = selected == L10n.language ? .on : .off
        }
        return true
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    // MARK: Help

    @objc func showShortcuts(_ sender: Any?) {
        let alert = NSAlert()
        alert.messageText = L10n.t("Keyboard Shortcuts", "键盘快捷键")
        alert.informativeText = AppDelegate.shortcutsText
        alert.addButton(withTitle: L10n.t("Done", "完成"))
        alert.runModal()
    }

    private static var shortcutsText: String {
        L10n.t("""
        TOOLS
          P pencil · B brush · E eraser · F fill · A airbrush
          I pick colour · Z magnifier · T text
          L line · C curve · R rectangle · G polygon
          O ellipse · U rounded rectangle
          M rectangular select · S free-form select
          [ / ]  shrink or grow the nib

        COLOURS
          Left click paints with the foreground colour, right click with the background.
          Click a swatch to set the foreground, right-click for the background,
          double-click to redefine it.
          X swaps the two colours · D restores black and white.

        CANVAS
          Space-drag pans · pinch or ⌘+ / ⌘− zooms · ⌘0 actual size · ⌘9 fit
          Drag the white grips on the right and bottom edges to resize the canvas.

        WHILE DRAWING
          Shift constrains lines to 45° and shapes to squares and circles.
          Esc abandons the shape in progress; Return closes a polygon or curve.

        SELECTIONS
          Drag inside to move · Option-drag to leave a copy behind
          Drag a handle to stretch · arrows nudge · Delete clears
        """, """
        工具
          P 铅笔 · B 画笔 · E 橡皮擦 · F 填充 · A 喷枪
          I 取色 · Z 放大镜 · T 文字
          L 直线 · C 曲线 · R 矩形 · G 多边形
          O 椭圆 · U 圆角矩形
          M 矩形选择 · S 自由形状选择
          [ / ]  缩小或增大笔尖

        颜色
          左键使用前景色绘制，右键使用背景色绘制。
          单击色块设置前景色，右键单击设置背景色，
          双击色块可重新定义颜色。
          X 交换两种颜色 · D 恢复黑白两色。

        画布
          空格拖动平移 · 双指捏合或 ⌘+ / ⌘− 缩放 · ⌘0 实际大小 · ⌘9 适应窗口
          拖动右侧和底部边缘的白色手柄可调整画布大小。

        绘制时
          Shift 可将直线限制为 45°，将形状限制为正方形和圆形。
          Esc 放弃正在绘制的形状；Return 闭合多边形或曲线。

        选区
          在选区内拖动可移动 · 按住 Option 拖动可留下副本
          拖动控制点可拉伸 · 方向键微调 · Delete 清除
        """)
    }
}
