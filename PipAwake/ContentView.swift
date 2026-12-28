import AVFoundation
import SwiftUI

struct ContentView: View {
    let session: AwakeSession
    let displayLayer: AVSampleBufferDisplayLayer

    var body: some View {
        VStack(spacing: 24) {
            SampleBufferLayerView(displayLayer: displayLayer)
                .aspectRatio(session.shownStyle.aspectRatio, contentMode: .fit)
                .clipShape(.rect(cornerRadius: 12))
            Button(session.isActive ? "停止" : "開始") {
                if session.isActive {
                    session.stop()
                } else {
                    session.start()
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!session.isSupported)
            if let notice {
                Text(notice)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
    }

    /// 点けたままにできていないときだけ、理由を出す
    private var notice: String? {
        guard session.isSupported else {
            return "この端末では PiP を使えません"
        }
        switch session.state {
        case .idle, .starting, .running:
            return nil
        case .paused:
            return "一時停止中。この間は画面が消えます"
        case .failed(let reason):
            return "開始できませんでした: \(reason)"
        }
    }
}
