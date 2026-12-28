# App Store の素材

ストアの説明文とスクリーンショットの正本です。App Store Connect の画面では直さず、ここを直して反映します。

| パス | 内容 |
|---|---|
| `metadata/app-info/ja.json` | 名前、サブタイトル、プライバシーポリシーの URL |
| `metadata/version/<バージョン>/ja.json` | 説明文、キーワード、プロモーション用テキスト |
| `metadata/categories.json`、`age-rating.json` | カテゴリ、年齢制限の回答 |
| `screenshots/raw/` | シミュレータで撮ったままの画面 |
| `screenshots/ja/` | 見出しを付けた、ストアに載せる画像（1284×2778） |
| `make_screenshots.swift` | 見出しの文言と、画像の組み立て |
| `privacy.json` | プライバシーの回答（データを集めない）。`asc web privacy apply` と `publish` で反映する |
| `review-notes.txt` | 審査担当者へのメモ |

```bash
scripts/screenshots.sh               # 画面を撮り直して、画像を作り直す
scripts/store.sh <APP_ID> --dry-run  # 変わるところを見る
scripts/store.sh <APP_ID>            # 反映する（審査には出さない）
```

- 新しいバージョンを出すときは、`metadata/version/` に同じ名前のフォルダを作り、`whatsNew`（変更点）も書きます。
- 審査の連絡先（名前、電話番号、メール）は公開リポジトリに置けないので、App Store Connect にだけ入れます。
- 開始画面は、PiP だけを偽物にして撮っています（`PipAwake/ScreenshotMode.swift`）。iPhone のシミュレータが PiP に対応していないためです。
