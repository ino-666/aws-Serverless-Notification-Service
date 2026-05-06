# サーバレス通知システムAWSインフラ構成

AWSマネージドサービスを組み合わせた、高可用・高拡張なイベント駆動型メッセージング・パイプライン

## 概要

「送信元のシステムを修正することなく、通知先を柔軟に拡張したい」
「外部サービスのダウンに影響されない確実な通知配送を実現したい」という課題に対し、AWSのサーバーレスアーキテクチャを用いた解決策を構築しました。

## システム構成図

![System Architecture](docs/drawio.png)


## ディレクトリ構成

実務でのメンテナンス性を意識し、関心の分離（SoC）を徹底した構成をとっています。

```bash
├── app/notification         
│   ├── googleform.gs        # 【Adapter】外部サービスとの接点
│   ├── auth/                # 【Entrance】リクエストの妥当性検証
│   ├── sns/                 # 【Distributor】配信イベントの生成
│   └── (slack|discord)/     # 【Consumer】各プラットフォームへのアダプター
├── infra/terraform          
│   ├── modules/
│   │   ├── resource/        # 【Base Layer】AWSリソース単位の汎用モジュール（部品）
│   │   │   ├── lambda
│   │   │   ├── sqs
│   │   │   ├── iam
│   │   │   └── apigateway
│   │   └── service/         # 【Service Layer】部品を組み合わせた機能単位のモジュール（組み立て）
│   │       └── notification-pipeline/  # 通知基盤の全配線・ロジックをカプセル化
│   └── environments/        # 【Configuration Layer】環境ごとのパラメータ管理
│       └── dev/             # 開発環境（本番環境への拡張性を考慮し設定値のみを保持）
└── docs/                    # 設計書・構成図の管理
```

---

## 使用技術

  - **クラウド**: AWS
      - API Gateway
      - Lambda (Go v1.x)
      - SNS (Simple Notification Service)
      - SQS (Simple Queue Service)
  - **IaC**: Terraform (v1.x)
  - **言語**: Go (v1.x)
  - **通知元**: Google Forms
  - **通知先**: Slack/Discord


## ローカル環境での立ち上げ方

本プロジェクトは、AWSリソースをTerraformでプロビジョニングし、送信元としてGoogle Formを利用します。

### 1. インフラの構築 (AWS)
1. **リポジトリをクローン**
   ```bash
   git clone https://github.com/ino-666/aws-Serverless-Notification-Service.git
   ```
2. **Terraformの実行**
   ```bash
   cd infra/terraform/environments/dev
   terraform init
   terraform apply
   ```
   ※完了後に表示される `{apigateway_api_url}` をメモしておきます。
---

### 2. 通知元の設定 (Google Form / GAS)
1. 任意の **Google Form** を作成します。
2. フォーム編集画面の「その他」アイコンから **「スクリプト エディタ」** を開きます。
3. リポジトリ内の `app/notification/googleform.gs` のコードをコピー＆ペーストして保存します。
4. **スクリプト プロパティの設定**:
   - プロジェクトの設定（歯車アイコン）を開きます。
   - 「スクリプト プロパティ」に以下の値を追加します。
     - プロパティ名: `API_URL`
     - 値: `{apigateway_api_url}/notifications`
5. **トリガーの設定**:
   - トリガー（時計アイコン）から「フォーム送信時」に実行されるよう設定を保存します。
---

### 3. 通知先の設定 (Webhook)
本システムでは、SlackおよびDiscordのWebhookを利用して通知を行います。

1.  **Webhook URLの取得**:
    - **Slack**: 通知を送信したいチャンネルの「アプリを追加」または「受信用 Webhook」設定から Webhook URL を発行します。
    - **Discord**: チャンネル設定の「連携サービス」→「ウェブフック」から Webhook URL を作成・コピーします。
2.  **Terraformへの設定**:
    - `infra/terraform/environments/dev/` ディレクトリに `terraform.tfvars` ファイルを作成（または編集）し、取得したURLを以下の形式で記述します。
      ```hcl
      slack_webhook_url   = "https://hooks.slack.com/services..."
      discord_webhook_url = "https://discord.com/api/webhooks..."
      ```
3.  **反映**:
    - 再度 `terraform apply` を実行することで、Lambdaの環境変数にWebhook URLが設定されます。

## 詳細設計

[docs/architecture.md](docs/architecture.md)
