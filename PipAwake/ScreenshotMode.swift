#if DEBUG
    import Foundation

    /// ストア用のスクリーンショットを撮るための起動モード。`-screenshot display` のように渡す。
    /// iPhone のシミュレータは PiP に対応していないので、PiP だけを偽物にして画面を出す
    enum ScreenshotMode: String {
        case display
        case settings

        static var current: Self? {
            UserDefaults.standard.string(forKey: "screenshot").flatMap(Self.init)
        }
    }

    @MainActor
    final class ScreenshotPiP: PiPControlling {
        let isSupported = true
        var onEvent: ((PiPEvent) -> Void)?

        func start() { onEvent?(.didStart) }
        func stop() {}
    }
#endif
