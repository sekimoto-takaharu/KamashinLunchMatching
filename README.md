# KamashinLunchMatching

`Kamakura Connect` の Flutter 版プロトタイプです。`iOS / Android / Web` を 1 つのコードベースで確認できます。

## 実装内容

- ホーム画面
- プロフィール編集
- 京橋オフィス周辺を模したマップ表示と社内レビュー
- Slack 投票投稿の雛形
- 幹事への徳ポイント付与

## 起動方法

依存取得:

```bash
flutter pub get
```

Web ブラウザで確認:

```bash
flutter run -d chrome
```

iOS シミュレータで確認:

```bash
flutter run -d ios
```

Android エミュレータで確認:

```bash
flutter run -d android
```

## Slack Webhook

Webhook を実際に使う場合は `--dart-define` で渡してください。

```bash
flutter run -d chrome --dart-define=SLACK_WEBHOOK_URL=https://hooks.slack.com/services/...
```

未設定時は投稿雛形としてメッセージだけ返します。

## 補足

- 以前の SwiftUI 試作は [KamakuraConnect](/Users/user/KamashinLunchMatching/KamakuraConnect) に残しています
- 現在の本体コードは [lib/main.dart](/Users/user/KamashinLunchMatching/lib/main.dart) 以下です
