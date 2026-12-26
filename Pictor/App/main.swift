import AppKit

// System-provided panels (print, open/save, colour) follow the process's
// preferred language. Pin it to the in-app language before AppKit starts so a
// Chinese-default app gets Chinese system dialogs even on an English Mac.
UserDefaults.standard.set([L10n.language.rawValue], forKey: "AppleLanguages")

// No storyboard: the menu bar and every window are built in code, so the
// entry point stays this small.
let application = NSApplication.shared
let appDelegate = AppDelegate()
application.delegate = appDelegate
application.setActivationPolicy(.regular)
application.run()
