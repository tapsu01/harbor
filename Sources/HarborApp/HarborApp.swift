import SwiftUI

@main
struct HarborApp: App {
    var body: some Scene {
        WindowGroup {
            BrowserView()
                .frame(minWidth: 960, minHeight: 600)
        }
        .windowStyle(.titleBar)
        .commands {
            SidebarCommands()
        }
    }
}

