# PiP Awake

iPhone の画面を点けたままにするための iOS アプリです。PiP（ピクチャ・イン・ピクチャ）で、経過時間を映した映像を再生し続けます。

公開サイト: https://akidon0000.github.io/pip-awake/

## 背景

業務用の iPhone は、端末管理（MDM）で自動ロックが 1 分に固定されていることがあります。Xcode で開発しながら画面を見ていると、そのたびに画面が消えてしまいます。

iOS は動画を再生している間、画面を消しません。このアプリは PiP で時計の映像を流し続けて、画面を点けたままにしようとします。自動ロックの設定を変えられない端末でも使えるように作りました。

## スクリーンショット

<p align="center">
  <img src="docs/images/display.png" width="240" alt="表示タブ（再生中）">
  <img src="docs/images/settings.png" width="240" alt="設定タブ（プレビューと大きさの設定）">
</p>

左は表示タブで再生しているところ、右は設定タブです。設定タブの上にある「プレビュー」は、いまの設定で流れる映像です。

## 使い方

- 「表示」タブの「開始」で PiP を開始し、「停止」で止めます。
- 「設定」タブで、小窓の形をテンプレート（上のバー・小さめ・標準・大きめ・正方形）から選びます。初期値は、いちばん小さい「上のバー」です。「自分で調整する」を開くと、映像の高さ（px）と横幅の比率（横幅 ÷ 高さ）をスライダーで変えられます。値は保存され、次に起動したときも同じ値になります。
- 小窓の寸法と最初の位置は iOS が決めます。位置は、開始したあとに指で動かします。
- 設定の変更は、次に「開始」したときから反映されます。
- PiP を × で閉じると止まります。PiP で一時停止している間は、画面が消えます。

## 状態

- 実機での長時間の動作と、画面を点けたままにする効果は未確認です。
- 下の手順で他の人が自分の iPhone に入れる作業は、まだ試していません。

## インストール

作者は TestFlight で配信しています（招待した人のみ）。ほかの人は、Xcode でソースからビルドして、自分の iPhone に直接入れます。

必要なもの

- Mac（Xcode がインストールされていること）
- iPhone（iOS 17 以上）
- Apple ID（無料のもので可）

手順

1. リポジトリを取得して、プロジェクトを開きます。

   ```bash
   git clone https://github.com/akidon0000/pip-awake.git
   cd pip-awake
   open PipAwake.xcodeproj
   ```

2. Xcode で Apple ID を追加します（Xcode > Settings > Accounts）。
3. 左のナビゲータで PipAwake プロジェクトを選び、PipAwake ターゲットの Signing & Capabilities を開きます。Team で自分のチームを選びます。「Bundle Identifier が使えない」と出たら、`dev.akidon.pipawake` 以外の自分専用の値に変えます。
4. iPhone を Mac につなぎ、実行先に iPhone を選んで ▶ を押します。
5. 初回だけ、iPhone の 設定 > プライバシーとセキュリティ > デベロッパモード をオンにします（iOS 16 以上）。
6. 初回だけ、iPhone の 設定 > 一般 > VPN とデバイス管理 で、自分の Apple ID の開発元を信頼します。
7. 無料の Apple ID で署名した場合、約 7 日で期限が切れます。切れたら、手順 4 からやり直します。

メモ

- `project.yml` の `DEVELOPMENT_TEAM` は、このリポジトリ作者のチームが入っています。`xcodegen generate` を実行すると、その値に戻ります。戻ったあとは、手順 3 で Team を選び直してください。

## 開発

- ファイルを追加・削除したときは、`xcodegen generate` を実行します。XcodeGen は `brew install xcodegen` で入ります。
- テストは iOS Simulator で実行します。

```bash
xcodebuild test -project PipAwake.xcodeproj -scheme PipAwake \
  -destination 'platform=iOS Simulator,name=<シミュレータ名>'
```

### TestFlight へ上げる

[asc](https://asccli.sh/) と XcodeGen を使います。アーカイブからアップロードまで行い、ビルド番号は自動で決まります。

```bash
scripts/testflight.sh <APP_ID>   # APP_ID は asc apps list で確認する
```

バージョンを上げるときは、`project.yml` の `MARKETING_VERSION` を変えます。

## リポジトリ構成（モノレポ）

| パス | 内容 |
|---|---|
| `PipAwake/` | iOS アプリのソース |
| `PipAwakeTests/` | 単体テスト |
| `scripts/` | TestFlight への配信、ストア素材の撮影と反映 |
| `AppStore/` | ストアの説明文とスクリーンショット（[手順](AppStore/README.md)） |
| `Web/` | 公開サイト（[Swift Ignite](https://github.com/twostraws/Ignite)） |
| `docs/` | 設計 spec と実装計画 |
| `project.yml` | XcodeGen の定義。`PipAwake.xcodeproj` はここから生成する |

## 公開サイト（Web/）

`main` に push すると `.github/workflows/pages.yml` が動き、サイトを GitHub Pages へ公開します。サイトには ipa を置いていません。

ローカルでサイトを作る場合:

```bash
cd Web
xcrun swift run PipAwakeWeb   # 生成物は Web/Build
```

- Swift 6.0 以上と macOS 14 以上が必要です。
- Xcode に付属の Swift（`xcrun swift`）を使ってください。別にインストールした Swift 6.2 では依存パッケージのビルドがクラッシュしました。
- Pages の公開には、リポジトリの Settings > Pages で Source を GitHub Actions にします。
