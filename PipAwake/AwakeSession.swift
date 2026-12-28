import Foundation
import Observation

/// 開始・停止と PiP からの通知を受けて、映像・PiP・音声をそろえて切り替える
@MainActor
@Observable
final class AwakeSession {
    enum State: Equatable {
        case idle
        case starting
        case running
        case paused
        case failed(String)
    }

    private(set) var state = State.idle
    /// 開始したときの映像の大きさ。設定の変更は次に開始したときから使う
    private var activeStyle: ClockFrameStyle?

    private let settings: AppSettings
    private let feeder: any FrameFeeding
    private let pip: any PiPControlling
    private let audio: any AudioSessionControlling

    init(
        settings: AppSettings,
        feeder: any FrameFeeding,
        pip: any PiPControlling,
        audio: any AudioSessionControlling
    ) {
        self.settings = settings
        self.feeder = feeder
        self.pip = pip
        self.audio = audio
        pip.onEvent = { [weak self] event in
            self?.handle(event)
        }
    }

    var isSupported: Bool { pip.isSupported }

    var isActive: Bool {
        switch state {
        case .starting, .running, .paused: true
        case .idle, .failed: false
        }
    }

    var shownStyle: ClockFrameStyle { activeStyle ?? settings.frameStyle }

    func start() {
        guard !isActive, isSupported else {
            return
        }
        do {
            try audio.activate()
        } catch {
            state = .failed(error.localizedDescription)
            return
        }
        let style = settings.frameStyle
        activeStyle = style
        state = .starting
        feeder.start(style: style, startedAt: Date())
        pip.start()
    }

    func stop() {
        finish(with: .idle)
    }

    private func handle(_ event: PiPEvent) {
        switch event {
        case .didStart:
            if state == .starting {
                state = .running
            } else if !isActive {
                // 開始の途中で停止すると、停止のあとに PiP が出てくることがある
                pip.stop()
            }
        case .failedToStart(let reason):
            if isActive {
                finish(with: .failed(reason))
            }
        case .didStop(let restored):
            // アプリに戻ったときは、画面内の映像で続ける。
            // starting で届くのは前回の PiP の終了通知なので無視する
            if !restored, state == .running || state == .paused {
                finish(with: .idle)
            }
        case .playingChanged(let isPlaying):
            if isPlaying, state == .paused {
                state = .running
                feeder.resume()
            } else if !isPlaying, state == .running {
                state = .paused
                feeder.pause()
            }
        }
    }

    private func finish(with newState: State) {
        state = newState
        activeStyle = nil
        pip.stop()
        feeder.stop()
        audio.deactivate()
    }
}
