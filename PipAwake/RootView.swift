import AVFoundation
import SwiftUI

struct RootView: View {
    let settings: AppSettings
    let session: AwakeSession
    let displayLayer: AVSampleBufferDisplayLayer

    @State private var selection = Tab.display

    private enum Tab {
        case display
        case settings
    }

    var body: some View {
        TabView(selection: $selection) {
            ContentView(session: session, displayLayer: displayLayer)
                .tabItem {
                    Label("表示", systemImage: "timer")
                }
                .tag(Tab.display)
            SettingsView(settings: settings)
                .tabItem {
                    Label("設定", systemImage: "gearshape")
                }
                .tag(Tab.settings)
        }
        #if DEBUG
            .task {
                switch ScreenshotMode.current {
                case .display: session.start()
                case .settings: selection = .settings
                case nil: break
                }
            }
        #endif
    }
}
