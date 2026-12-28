import Foundation
import Testing

@testable import PipAwake

@MainActor
struct AwakeSessionTests {
    private let settings: AppSettings
    private let feeder = FakeFeeder()
    private let pip = FakePiP()
    private let audio = FakeAudio()
    private let session: AwakeSession

    init() throws {
        let name = "AwakeSessionTests-\(UUID().uuidString)"
        settings = AppSettings(defaults: try #require(UserDefaults(suiteName: name)))
        session = AwakeSession(settings: settings, feeder: feeder, pip: pip, audio: audio)
    }

    private func startRunning() {
        session.start()
        pip.onEvent?(.didStart)
    }

    private func expectAllStopped() {
        #expect(feeder.calls.last == .stop)
        #expect(pip.calls.last == .stop)
        #expect(!audio.isActive)
    }

    @Test
    func startActivatesEveryPartWithCurrentStyle() {
        settings.frameHeight = 100
        settings.frameRatio = 2
        session.start()

        #expect(session.state == .starting)
        #expect(feeder.calls == [.start(ClockFrameStyle(width: 200, height: 100))])
        #expect(pip.calls == [.start])
        #expect(audio.isActive)

        pip.onEvent?(.didStart)
        #expect(session.state == .running)
    }

    @Test
    func startIsIgnoredWhileActive() {
        startRunning()
        session.start()
        #expect(pip.calls == [.start])
    }

    @Test
    func startIsIgnoredWhenPiPIsUnsupported() {
        pip.isSupported = false
        session.start()
        #expect(session.state == .idle)
        #expect(pip.calls.isEmpty)
        #expect(!audio.isActive)
    }

    @Test
    func audioFailureIsReported() {
        audio.failsToActivate = true
        session.start()
        #expect(session.state == .failed("音声を使えません"))
        #expect(feeder.calls.isEmpty)
        #expect(pip.calls.isEmpty)
    }

    @Test
    func stopButtonReturnsToIdle() {
        startRunning()
        session.stop()
        #expect(session.state == .idle)
        expectAllStopped()
    }

    @Test
    func pipFailureStopsEverythingAndCanBeRetried() {
        session.start()
        pip.onEvent?(.failedToStart("理由"))
        #expect(session.state == .failed("理由"))
        expectAllStopped()

        startRunning()
        #expect(session.state == .running)
    }

    @Test
    func pauseAndResumeFollowPiPControls() {
        startRunning()
        pip.onEvent?(.playingChanged(false))
        #expect(session.state == .paused)
        #expect(feeder.calls.last == .pause)

        pip.onEvent?(.playingChanged(true))
        #expect(session.state == .running)
        #expect(feeder.calls.last == .resume)
    }

    @Test(arguments: [false, true])
    func closingPiPReturnsToIdle(whilePaused: Bool) {
        startRunning()
        if whilePaused {
            pip.onEvent?(.playingChanged(false))
        }
        pip.onEvent?(.didStop(restored: false))
        #expect(session.state == .idle)
        expectAllStopped()
    }

    @Test
    func returningToAppKeepsRunning() {
        startRunning()
        pip.onEvent?(.didStop(restored: true))
        #expect(session.state == .running)
        #expect(audio.isActive)
    }

    /// 停止直後に再開したとき、前回の PiP の終了通知で止まらない
    @Test
    func lateStopEventDoesNotCancelRestart() {
        startRunning()
        session.stop()
        session.start()
        pip.onEvent?(.didStop(restored: false))
        #expect(session.state == .starting)
    }

    /// 開始の途中で停止したあとに PiP が出てきたら閉じる
    @Test
    func pipStartedAfterStopIsClosed() {
        session.start()
        session.stop()
        let stopCount = pip.calls.filter { $0 == .stop }.count
        pip.onEvent?(.didStart)
        #expect(session.state == .idle)
        #expect(pip.calls.filter { $0 == .stop }.count == stopCount + 1)
    }

    @Test
    func activeStyleIsFixedUntilNextStart() {
        startRunning()
        settings.frameHeight = 100
        #expect(session.shownStyle == .standard)
        session.stop()
        #expect(session.shownStyle == settings.frameStyle)
    }
}

@MainActor
private final class FakeFeeder: FrameFeeding {
    enum Call: Equatable {
        case start(ClockFrameStyle)
        case pause
        case resume
        case stop
    }

    private(set) var calls: [Call] = []

    func start(style: ClockFrameStyle, startedAt: Date) { calls.append(.start(style)) }
    func pause() { calls.append(.pause) }
    func resume() { calls.append(.resume) }
    func stop() { calls.append(.stop) }
}

@MainActor
private final class FakePiP: PiPControlling {
    enum Call: Equatable {
        case start
        case stop
    }

    var isSupported = true
    var onEvent: ((PiPEvent) -> Void)?
    private(set) var calls: [Call] = []

    func start() { calls.append(.start) }
    func stop() { calls.append(.stop) }
}

@MainActor
private final class FakeAudio: AudioSessionControlling {
    private struct ActivationError: LocalizedError {
        var errorDescription: String? { "音声を使えません" }
    }

    var failsToActivate = false
    private(set) var isActive = false

    func activate() throws {
        if failsToActivate {
            throw ActivationError()
        }
        isActive = true
    }

    func deactivate() { isActive = false }
}
