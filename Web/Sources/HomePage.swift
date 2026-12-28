import Ignite

struct HomePage: StaticPage {
    var title = "PiP Awake"

    var body: some HTML {
        Section {
            Text("PiP Awake")
                .font(.title1)
            Text("iPhone の画面を点けたままにするためのアプリです。小さな時計の映像を PiP で流し続けます。")

            Text("使い方")
                .font(.title2)
            Text("「開始」を押すと小窓が出ます。小窓は指で動かせます。× で閉じるか「停止」を押すと終わります。小窓の形は「設定」で選べます。")

            Text("画面が消えてしまうとき")
                .font(.title2)
            Text("小窓が閉じていないか、一時停止になっていないかを確かめてください。ほかのアプリで動画を再生すると、小窓が閉じることがあります。")

            Text("お問い合わせ")
                .font(.title2)
            Link("GitHub Issues に書く", target: "https://github.com/akidon0000/pip-awake/issues")
                .linkStyle(.button)
            Text {
                Link("プライバシーポリシー", target: "https://akidon0000.github.io/pip-awake/privacy/")
            }
            Text {
                Link("ソースコード", target: "https://github.com/akidon0000/pip-awake")
            }
        }
        .padding(.vertical, 40)
    }
}
