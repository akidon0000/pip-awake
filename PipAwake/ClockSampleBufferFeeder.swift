import AVFoundation

@MainActor
protocol FrameFeeding: AnyObject {
    func start(style: ClockFrameStyle, startedAt: Date)
    func pause()
    func resume()
    func stop()
}

@MainActor
final class ClockSampleBufferFeeder: FrameFeeding {
    let displayLayer = AVSampleBufferDisplayLayer()

    private let renderer = ClockFrameRenderer()
    private let timebase: CMTimebase
    /// 供給中だけ持つ
    private var timer: Timer?
    private var style = ClockFrameStyle.standard
    private var startedAt = Date()

    init() {
        do {
            timebase = try CMTimebase(sourceClock: .hostTimeClock)
        } catch {
            fatalError("CMTimebase を作れませんでした: \(error)")
        }
        displayLayer.controlTimebase = timebase
        displayLayer.videoGravity = .resizeAspect
        displayLayer.preventsDisplaySleepDuringVideoPlayback = false
    }

    func start(style: ClockFrameStyle, startedAt: Date) {
        self.style = style
        self.startedAt = startedAt
        try? timebase.setTime(.zero)
        play()
    }

    func pause() {
        invalidateTimer()
        try? timebase.setRate(0)
        displayLayer.preventsDisplaySleepDuringVideoPlayback = false
    }

    func resume() {
        play()
    }

    func stop() {
        pause()
        let output = displayLayer.sampleBufferRenderer
        output.flush(removingDisplayedImage: true, completionHandler: nil)
    }

    private func play() {
        try? timebase.setRate(1)
        displayLayer.preventsDisplaySleepDuringVideoPlayback = true
        enqueueFrame()
        invalidateTimer()
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.enqueueFrame()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func invalidateTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func enqueueFrame() {
        let output = displayLayer.sampleBufferRenderer
        if output.status == .failed || output.requiresFlushToResumeDecoding {
            output.flush()
        }
        let frame = ClockFrame(elapsed: Date().timeIntervalSince(startedAt))
        let time = timebase.time
        guard
            let pixelBuffer = renderer.render(frame, style: style),
            let sample = SampleBufferFactory.make(from: pixelBuffer, presentationTime: time)
        else {
            return
        }
        output.enqueue(sample)
    }
}
