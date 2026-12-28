import AVFoundation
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
            pip: Self.makePiP(displayLayer: feeder.displayLayer),
            audio: AudioSessionController()
        )
    }

    private static func makePiP(displayLayer: AVSampleBufferDisplayLayer) -> any PiPControlling {
        #if DEBUG
            if ScreenshotMode.current != nil {
                return ScreenshotPiP()
            }
        #endif
        return PiPController(displayLayer: displayLayer)
    }

    var body: some Scene {
        WindowGroup {
            RootView(settings: settings, session: session, displayLayer: feeder.displayLayer)
        }
    }
}
