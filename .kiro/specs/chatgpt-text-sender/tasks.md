# 実装計画

- [x] 1. プロジェクトのセットアップとドメイン層の実装
  - Xcodeプロジェクトの作成とSwiftPackageの設定
  - ドメインモデル（SendRequest、PromptTemplate、ChatMode）の実装
  - エラー型（ChatGPTSenderError）の定義
  - _要件: 5.1, 5.3, 8.1_

- [x] 1.1 TextCombinerドメインサービスの実装
  - TextCombinerプロトコルとTextCombinerImplの実装
  - テキストとテンプレートの組み合わせロジック
  - _要件: 1.2, 5.1, 5.3_

- [x] 1.2 TextCombinerのプロパティテストを実装
  - **Property 1: テキストとテンプレートの組み合わせ**
  - **検証: 要件 1.2, 5.1, 5.3**

- [ ] 1.3 TextCombinerのプロパティテストを実装
  - **Property 2: テキストフォーマットの保持**
  - **検証: 要件 5.4**

- [x] 2. インフラストラクチャ層の実装
  - PasteboardRepositoryの実装
  - SettingsRepositoryの実装
  - KeyboardSimulatorの実装
  - _要件: 6.1, 6.4, 6.6, 6.7, 8.1_

- [x] 2.1 PasteboardRepositoryの実装
  - PasteboardRepositoryプロトコルとPasteboardRepositoryImplの実装
  - NSPasteboardを使用したテキストのコピーと取得
  - _要件: 6.1, 2.3_

- [x] 2.2 PasteboardRepositoryのプロパティテストを実装
  - **Property 3: ペーストボードへのコピー**
  - **検証: 要件 6.1**

- [x] 2.3 SettingsRepositoryの実装
  - SettingsRepositoryプロトコルとSettingsRepositoryImplの実装
  - UserDefaultsを使用した設定の永続化
  - _要件: 8.1, 8.5_

- [ ] 2.4 SettingsRepositoryのプロパティテストを実装
  - **Property 9: 設定の読み込みと使用**
  - **検証: 要件 8.1, 8.5**

- [x] 2.5 KeyboardSimulatorの実装
  - KeyboardSimulatorプロトコルとKeyboardSimulatorImplの実装
  - CGEventを使用したキーボードイベントのシミュレーション
  - KeyCode、KeyModifierの列挙型定義
  - アクセシビリティ権限の確認
  - _要件: 6.4, 6.6, 6.7, 7.1, 7.2_

- [ ] 2.6 KeyboardSimulatorのプロパティテストを実装
  - **Property 5: キーボードシミュレーション - Command+N**
  - **検証: 要件 6.4**

- [ ] 2.7 KeyboardSimulatorのプロパティテストを実装
  - **Property 6: キーボードシミュレーション - Command+V**
  - **検証: 要件 6.6**

- [ ] 2.8 KeyboardSimulatorのプロパティテストを実装
  - **Property 7: キーボードシミュレーション - Return**
  - **検証: 要件 6.7**

- [ ] 2.9 KeyboardSimulatorのプロパティテストを実装
  - **Property 11: アクセシビリティ権限エラー**
  - **検証: 要件 7.2, 7.5**

- [x] 2.10 ChatGPTSenderの実装
  - ChatGPTSenderプロトコルとChatGPTSenderImplの実装
  - URLスキームを使用したChatGPTアプリの起動
  - キーボードシミュレーションによるテキスト送信フロー
  - _要件: 1.3, 1.4, 6.1, 6.2, 6.3, 6.4, 6.5, 6.6, 6.7_

- [ ] 2.11 ChatGPTSenderのプロパティテストを実装
  - **Property 8: チャットモードによる条件分岐**
  - **検証: 要件 8.2, 8.3, 8.4**

- [ ] 2.12 ChatGPTSenderのユニットテストを実装
  - ChatGPTアプリ未インストールのエラーハンドリング
  - URLスキームの検証
  - _要件: 4.1, 4.2, 4.4_

- [x] 3. アプリケーション層の実装
  - SendTextToChatGPTUseCaseの実装
  - ドメインサービスとインフラストラクチャの統合
  - _要件: 1.1, 1.2, 1.3, 1.4, 3.1, 3.2, 3.3_

- [x] 3.1 SendTextToChatGPTUseCaseの実装
  - SendTextToChatGPTUseCaseプロトコルとSendTextToChatGPTUseCaseImplの実装
  - テキストの検証ロジック
  - TextCombinerとChatGPTSenderの統合
  - _要件: 1.1, 1.2, 1.3, 1.4, 3.1, 3.2, 3.3_

- [ ] 3.2 SendTextToChatGPTUseCaseのプロパティテストを実装
  - **Property 4: 空テキストの検出と通知**
  - **検証: 要件 3.1, 3.2, 3.3**

- [ ] 3.3 SendTextToChatGPTUseCaseのプロパティテストを実装
  - **Property 10: エラーハンドリング - 自動化失敗**
  - **検証: 要件 6.8**

- [x] 4. プレゼンテーション層の実装
  - MenuBarViewModelの実装
  - MenuBarViewの実装
  - 依存性注入コンテナの実装
  - _要件: 2.1, 2.2, 2.3, 2.4, 2.5_

- [x] 4.1 MenuBarViewModelの実装
  - MenuBarViewModelクラスの実装
  - ビューの状態管理（@Published プロパティ）
  - ユーザーアクションの処理（sendFromClipboard、sendText）
  - エラーハンドリングとアラート表示
  - _要件: 2.3, 2.4, 3.2, 4.2, 7.2_

- [ ] 4.2 MenuBarViewModelのユニットテストを実装
  - 空テキストのエラーハンドリング
  - クリップボードからのテキスト取得
  - エラーアラートの表示
  - _要件: 3.1, 3.2, 4.2_

- [x] 4.3 MenuBarViewの実装
  - MenuBarViewの実装（SwiftUI）
  - メニューバーアイコンとメニュー項目
  - エラーアラートの表示
  - _要件: 2.1, 2.2, 2.5_

- [ ] 4.4 MenuBarViewのユニットテストを実装
  - メニューバーアイコンの表示確認
  - メニュー項目の存在確認
  - _要件: 2.1, 2.2_

- [x] 4.5 DependencyContainerの実装
  - DependencyContainerクラスの実装
  - すべての依存関係の構築と注入
  - _要件: すべて_

- [x] 5. アプリケーションエントリーポイントの実装
  - Appクラスの実装
  - Info.plistの設定（アクセシビリティ権限、メニューバーアプリ設定）
  - _要件: 2.1, 7.1, 7.2_

- [x] 5.1 Appクラスの実装
  - @mainアプリケーションクラスの実装
  - DependencyContainerの初期化
  - MenuBarViewの表示
  - _要件: 2.1_

- [x] 5.2 Info.plistの設定
  - NSAppleEventsUsageDescriptionの追加
  - LSUIElement = YESの設定（Dockアイコンを非表示）
  - _要件: 7.1, 7.2_

- [x] 6. macOSサービスの統合
  - サービスプロバイダーの実装
  - Info.plistのNSServicesMenu設定
  - サービスからのテキスト受信処理
  - _要件: 1.1, 1.2, 1.3, 1.4, 1.5_

- [x] 6.1 ServiceProviderの実装
  - ServiceProviderクラスの実装
  - サービスコンテキストからのテキスト取得
  - MenuBarViewModelへのテキスト送信
  - _要件: 1.1, 1.2_

- [x] 6.2 Info.plistのNSServicesMenu設定
  - サービスメニュー項目の定義
  - サービスメッセージとポート名の設定
  - _要件: 1.1_

- [ ]* 6.3 ServiceProviderのユニットテストを実装
  - サービスコンテキストからのテキスト取得
  - 空テキストのハンドリング
  - _要件: 1.1, 3.1_

- [x] 7. チェックポイント - すべてのテストが通ることを確認
  - すべてのテストが通ることを確認し、質問があればユーザーに尋ねる

- [x] 8. エラーハンドリングとロギングの強化
  - エラーログの実装
  - 通知サービスの実装（UNUserNotification）
  - _要件: 3.2, 3.4, 4.2, 4.5, 6.8_

- [x] 8.1 ロギングサービスの実装
  - LoggerServiceプロトコルとLoggerServiceImplの実装
  - エラーログの記録（タイムスタンプ、エラー種類、メッセージ）
  - _要件: 3.4, 4.5_

- [x] 8.2 通知サービスの実装
  - NotificationServiceプロトコルとNotificationServiceImplの実装
  - UNUserNotificationを使用した通知表示
  - _要件: 3.2, 4.2_

- [ ]* 8.3 通知サービスのユニットテストを実装
  - 通知の表示確認
  - 通知内容の検証
  - _要件: 3.2, 4.2_

- [ ] 9. ポップアップメニュー機能の実装 - インフラストラクチャ層
  - TextSelectionMonitorの実装
  - SettingsRepositoryへのポップアップメニュー設定の追加
  - _要件: 9.1, 9.2, 10.1, 10.4, 11.1, 11.2, 11.3_

- [ ] 9.1 TextSelectionMonitorの実装
  - TextSelectionMonitorプロトコルとTextSelectionMonitorImplの実装
  - CGEventTapを使用したマウスイベントの監視
  - アクセシビリティAPIを使用したテキスト選択の検出
  - 選択範囲の座標取得
  - _要件: 9.1, 9.2, 11.1, 11.2, 11.3_

- [ ] 9.2 TextSelectionMonitorのプロパティテストを実装
  - **Property 12: テキスト選択イベントの検出**
  - **検証: 要件 9.1**

- [ ] 9.3 TextSelectionMonitorのプロパティテストを実装
  - **Property 13: 選択範囲座標の取得**
  - **検証: 要件 9.2**

- [ ] 9.4 TextSelectionMonitorのプロパティテストを実装
  - **Property 23: 権限不足時の機能無効化**
  - **検証: 要件 11.2**

- [ ] 9.5 TextSelectionMonitorのプロパティテストを実装
  - **Property 24: 権限付与時の監視開始**
  - **検証: 要件 11.3**

- [ ] 9.6 SettingsRepositoryへのポップアップメニュー設定の追加
  - getPopupMenuEnabled()メソッドの実装
  - setPopupMenuEnabled()メソッドの実装
  - _要件: 10.1, 10.4_

- [ ] 9.7 ポップアップメニュー設定のプロパティテストを実装
  - **Property 18: ポップアップメニュー設定の読み込み**
  - **検証: 要件 10.1**

- [ ] 9.8 ポップアップメニュー設定のプロパティテストを実装
  - **Property 21: ポップアップメニュー設定の永続化**
  - **検証: 要件 10.4**

- [ ] 10. ポップアップメニュー機能の実装 - プレゼンテーション層
  - PopupMenuViewModelの実装
  - PopupMenuViewの実装
  - MenuBarViewModelの更新
  - MenuBarViewの更新
  - _要件: 9.3, 9.4, 9.5, 9.6, 9.7, 10.2, 10.3, 10.5_

- [ ] 10.1 PopupMenuViewModelの実装
  - PopupMenuViewModelクラスの実装
  - テキスト選択監視の開始/停止
  - ポップアップメニューの表示/非表示
  - 選択テキストの送信処理
  - _要件: 9.3, 9.5, 9.6, 9.7, 10.2, 10.3, 11.5_

- [ ] 10.2 PopupMenuViewModelのプロパティテストを実装
  - **Property 14: ポップアップメニューの表示**
  - **検証: 要件 9.3**

- [ ] 10.3 PopupMenuViewModelのプロパティテストを実装
  - **Property 15: ポップアップメニューからのテキスト送信**
  - **検証: 要件 9.5**

- [ ] 10.4 PopupMenuViewModelのプロパティテストを実装
  - **Property 16: メニュー外クリックでの非表示**
  - **検証: 要件 9.6**

- [ ] 10.5 PopupMenuViewModelのプロパティテストを実装
  - **Property 17: テキスト選択解除での非表示**
  - **検証: 要件 9.7**

- [ ] 10.6 PopupMenuViewModelのプロパティテストを実装
  - **Property 19: 無効時の監視停止**
  - **検証: 要件 10.2**

- [ ] 10.7 PopupMenuViewModelのプロパティテストを実装
  - **Property 20: 有効時の監視開始**
  - **検証: 要件 10.3**

- [ ] 10.8 PopupMenuViewModelのプロパティテストを実装
  - **Property 25: プライバシー保護**
  - **検証: 要件 11.5**

- [ ] 10.9 PopupMenuViewの実装
  - PopupMenuViewの実装（SwiftUI）
  - ポップアップメニューのUI（送信ボタン）
  - 位置の計算とアニメーション
  - _要件: 9.3, 9.4_

- [ ]* 10.10 PopupMenuViewのユニットテストを実装
  - 送信ボタンの存在確認
  - メニューの表示/非表示の確認
  - _要件: 9.4_

- [ ] 10.11 MenuBarViewModelの更新
  - popupMenuEnabledプロパティの追加
  - PopupMenuViewModelへの参照の追加
  - 設定変更時の監視開始/停止処理
  - _要件: 10.2, 10.3, 10.4_

- [ ] 10.12 MenuBarViewModelのプロパティテストを実装
  - **Property 22: 他機能への影響なし**
  - **検証: 要件 10.5**

- [ ] 10.13 MenuBarViewの更新
  - ポップアップメニュー有効/無効のトグルを追加
  - _要件: 10.4_

- [ ]* 10.14 MenuBarViewのユニットテストを実装
  - ポップアップメニュートグルの存在確認
  - _要件: 10.4_

- [ ] 11. ポップアップメニュー機能の統合
  - DependencyContainerの更新
  - アプリケーション起動時の初期化
  - _要件: すべて_

- [ ] 11.1 DependencyContainerの更新
  - TextSelectionMonitorの追加
  - PopupMenuViewModelの追加
  - MenuBarViewModelへのPopupMenuViewModelの注入
  - _要件: すべて_

- [ ] 11.2 アプリケーション起動時の初期化
  - PopupMenuViewの表示設定
  - 設定に応じた監視の開始
  - _要件: 10.1, 10.2, 10.3_

- [ ]* 11.3 統合テストの実装
  - ポップアップメニュー機能の統合テスト
  - エンドツーエンドのフロー確認
  - _要件: すべて_

- [ ] 12. チェックポイント - すべてのテストが通ることを確認
  - すべてのテストが通ることを確認し、質問があればユーザーに尋ねる

- [ ] 13. 最終チェックポイント - すべてのテストが通ることを確認
  - すべてのテストが通ることを確認し、質問があればユーザーに尋ねる
