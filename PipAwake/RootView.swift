import AVFoundation
import SwiftUI

struct RootView: View {
    let settings: AppSettings
    let session: AwakeSession
    let displayLayer: AVSampleBufferDisplayLayer

    var body: some View {
        TabView {
            ContentView(session: session, displayLayer: displayLayer)
                .tabItem {
                    Label("表示", systemImage: "timer")
                }
            SettingsView(settings: settings)
                .tabItem {
                    Label("設定", systemImage: "gearshape")
                }
        }
    }
}
