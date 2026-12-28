import Ignite

struct PrivacyPage: StaticPage {
    var title = "プライバシーポリシー"
    var path = "/privacy"

    var body: some HTML {
        Section {
            Text("プライバシーポリシー")
                .font(.title1)
            Text("PiP Awake は、個人情報や利用状況を集めません。アプリは通信をせず、広告や解析のしくみも入れていません。")
            Text("小窓の大きさの設定は、お使いの iPhone の中にだけ保存します。アプリを削除すると、設定も消えます。")
            Text("内容を変えるときは、このページでお知らせします。")
            Text("制定日: 2026年12月28日")
            Link("お問い合わせ（GitHub Issues）", target: "https://github.com/akidon0000/pip-awake/issues")
        }
        .padding(.vertical, 40)
    }
}
