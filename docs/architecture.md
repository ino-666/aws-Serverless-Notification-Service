# Architecture

## 📌 Overview

本システムは、外部クライアント（Google Formなど）からのリクエストをトリガーに、    
複数の通知サービスへ配信を行うサーバレスなイベント駆動アーキテクチャです。

スケーラビリティ・耐障害性・拡張性を考慮し、SQSとSNSを組み合わせた非同期処理構成を採用しています。

---

## 🧩 System Architecture

```bash
Client（GAS）
↓
API Gateway
↓
Auth Lambda（受付・バリデーション）
↓
SQS（入口キュー）
↓
SNS Lambda
↓
SNS（ファンアウト）
├ SQS（Slack） → Slack Lambda
└ SQS（Discord） → Discord Lambda
```

---

## 📁 ファイル構成

```bash
├── README.md
├── .gitignore
├── app
│   └── notification
│       ├── googleform.gs
│       ├── auth
│       │   ├── main.go
│       │   └── bootstrap.zip
│       ├── sns
│       │   ├── main.go
│       │   └── bootstrap.zip
│       ├── slack
│       │   ├── main.go
│       │   └── bootstrap.zip
│       └── discord
│           ├── main.go
│           └── bootstrap.zip
├── docs
│   ├── architecture.md
│   └── drawio.xml
└── infra
    └── terraform
        ├── modules
        │   ├── apigateway
        │   │   ├── main.tf
        │   │   ├── variables.tf
        │   │   └── outputs.tf
        │   ├── iam
        │   │   ├── main.tf
        │   │   ├── variables.tf
        │   │   └── outputs.tf
        │   ├── lambda
        │   │   ├── main.tf
        │   │   ├── variables.tf
        │   │   └── outputs.tf
        │   ├── sns
        │   │   ├── main.tf
        │   │   ├── variables.tf
        │   │   └── outputs.tf
        │   ├── sqs
        │   │   ├── main.tf
        │   │   ├── variables.tf
        │   │   └── outputs.tf
        └── environments
            └── dev
                ├── main.tf
                ├── provider.tf
                ├── variables.tf
                └── outputs.tf
```

---

## 🔧 Components

### 1. Client（GAS）

- Google Formの回答をトリガーに実行
- データをJSON形式に変換
- API GatewayへHTTPリクエストを送信

---

### 2. API Gateway

- 外部からのエントリポイント
- HTTP APIとしてリクエストを受け付け
- Lambdaへルーティング
- 将来的に認証やスロットリング設定が可能

---

### 3. Auth Lambda

- リクエストのバリデーション
- データの軽い整形
- SQSへメッセージを送信

👉 ビジネスロジックは持たず、責務を最小限にする

---

### 4. SQS（入口キュー）

- リクエストのバッファリング
- バーストトラフィックの吸収
- 非同期処理の起点

---

### 5. SNS Lambda

- SQSからメッセージを取得
- メインの処理を実行
- SNSへ通知イベントをPublish

---

### 6. SNS

- メッセージのファンアウト（配信分配）
- 複数の通知先へ同時配信

---

### 7. SQS（通知ごと）

- 通知先ごとのキュー
- 各サービスの独立性を確保
- 失敗時の再試行を可能にする

---

### 8. Notification Lambda

#### Slack Lambda
- Slack APIへ通知送信

#### Discord Lambda
- Discordへ通知送信

---

## 🎯 Design Principles

### 非同期処理

- SQSを利用し、処理を非同期化
- APIのレスポンスを高速化
- システム全体の安定性を向上

---

### 疎結合

- SNSによるファンアウト
- 各通知処理を独立
- サービス間の依存を最小化

---

### 耐障害性

- SQSによるリトライ制御
- 通知ごとのキュー分離
- 障害の局所化

---

### スケーラビリティ

- Lambdaの自動スケーリング
- キューによる負荷分散
- 大量リクエストにも対応可能

---



## 💡 Why this Architecture?

- 小規模構成から段階的に拡張可能
- 実務で使われるパターンを再現
- サーバレスのメリットを最大限活用

---

## 🔮 Future Improvements

- DLQ（デッドレターキュー）の導入
- CloudWatchによる監視・アラート設定
- API認証（JWT / IAM）
- データ保存（DynamoDB）
- OpenAPIによるAPI仕様管理

---

## 🧠 Summary

本構成は以下を実現するための設計です。

- イベント駆動アーキテクチャ
- サーバレス設計
- 高い耐障害性
- 拡張可能な構成

実務でも利用される設計パターンを、小規模構成で再現しています。