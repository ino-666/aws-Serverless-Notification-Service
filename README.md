# aws-serverless-notification-service

AWS を活用した、マルチプラットフォーム対応のサーバーレス通知サービスです。

## 特徴

- **完全サーバーレス**: 管理不要でスケーラブルな構成。
- **非同期メッセージング**: SQS と SNS を活用し、クライアントへの高速なレスポンスと確実な配信を両立。
- **マルチチャネル配信**: Slack, Gmail, Discord への同時配信に対応。
- **高い耐障害性**: 宛先ごとにキューを分離しているため、1つのサービス停止がシステム全体に波及しません。

## システム構成

1. **GAS (Client)** -> API 疎通
2. **API Gateway & Lambda** -> 入力チェック
3. **SQS (Queue)** -> 負荷分散
4. **Worker Lambda** -> ロジック処理
5. **SNS** -> 各種 SNS/Mail へのファンアウト
6. **Individual SQS & Lambdas** -> 最終的な通知実行

## セットアップ

（既存のデプロイ手順や環境変数の設定など、必要に応じて修正してください）

### 必要な環境変数（仮）
- `SNS_TOPIC_ARN`
- `SLACK_WEBHOOK_URL`
- `DISCORD_WEBHOOK_URL`
- `GMAIL_USER / PASS`

詳細設計はこちら

[docs/architecture.md](docs/architecture.md)