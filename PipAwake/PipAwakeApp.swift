import SwiftUI

@main
struct PipAwakeApp: App {
    private let settings: AppSettings
    private let feeder: ClockSampleBufferFeeder
    private let session: AwakeSession

    init() {
        settings = AppSettings()
        feeder = ClockSampleBufferFeeder()
        session = AwakeSession(
            settings: settings,
            feeder: feeder,
            pip: PiPController(displayLayer: feeder.displayLayer),
            audio: AudioSessionController()
        )
    }

    var body: some Scene {
        WindowGroup {
            RootView(settings: settings, session: session, displayLayer: feeder.displayLayer)
        }
    }
}
