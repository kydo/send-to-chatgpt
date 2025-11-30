# Gemini プロジェクト設定

このファイルはGemini AIアシスタントへの指示を記述します。

## プロジェクトコンテキスト

このプロジェクトは、macOS上で任意のアプリケーションから選択したテキストをChatGPTデスクトップアプリに送信するユーティリティです。

### 重要なドキュメント

以下のドキュメントを必ず参照してください：

- **要件定義**: #[[file:.kiro/specs/chatgpt-text-sender/requirements.md]]
- **設計書**: #[[file:.kiro/specs/chatgpt-text-sender/design.md]]
- **実装タスク**: #[[file:.kiro/specs/chatgpt-text-sender/tasks.md]]

### アーキテクチャ

このプロジェクトは以下のレイヤー構造を採用しています：

1. **Domain Layer** - ドメインモデル、値オブジェクト、ドメインサービス
2. **Infrastructure Layer** - 外部システムとの統合（ペーストボード、キーボードシミュレーション等）
3. **Application Layer** - ユースケース
4. **Presentation Layer** - SwiftUI ビューとビューモデル

### 開発時の注意事項

- 設計書に記載されたアーキテクチャパターンに従ってください
- 各レイヤーの責務を明確に分離してください
- エラーハンドリングは設計書の仕様に従ってください
- テストは要件定義の受入基準に基づいて実装してください

