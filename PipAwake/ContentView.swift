import AVFoundation
import SwiftUI

struct ContentView: View {
    let session: AwakeSession
    let displayLayer: AVSampleBufferDisplayLayer

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                introduction
                SampleBufferLayerView(displayLayer: displayLayer)
                    .aspectRatio(session.shownStyle.aspectRatio, contentMode: .fit)
                    .clipShape(.rect(cornerRadius: 12))
                    .frame(maxHeight: 160)
                toggleButton
                if let notice {
                    Text(notice)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                instructions
            }
            .padding()
        }
    }

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("画面を点けたままにする")
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            Text("小さな時計の映像を流し続けて、iPhone の画面が自動で消えないようにします。ほかのアプリを使っている間も続きます。")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var toggleButton: some View {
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
    }

    private var instructions: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("使い方")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            Label("「開始」を押すと、時計の小窓が出ます。", systemImage: "play.circle")
            Label("小窓は指で動かせます。じゃまにならない場所に置いてください。", systemImage: "hand.draw")
            Label("小窓を × で閉じるか「停止」を押すと、いつもどおり画面が消えます。", systemImage: "stop.circle")
            Label("小窓の形は「設定」で選べます。", systemImage: "gearshape")
        }
        .font(.subheadline)
        .frame(maxWidth: .infinity, alignment: .leading)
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
