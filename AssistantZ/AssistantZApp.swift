import SwiftUI

@main
struct AssistantZApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings { EmptyView() } // No default window
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var panel: FloatingWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let hostingView = NSHostingView(rootView: ContentView())
        hostingView.frame.size = NSSize(width: 300, height: 150)

        panel = FloatingWindow(contentView: hostingView)
        panel?.makeKeyAndOrderFront(nil)
    }
}
