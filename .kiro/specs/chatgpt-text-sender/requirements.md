# 要件定義書

## はじめに

GPT Text Senderは、macOS上で任意のアプリケーションから選択したテキストを、プロンプトテンプレートと組み合わせてChatGPTデスクトップアプリに送信する軽量ユーティリティです。ユーザーはキーボードショートカットまたはメニューバーから素早くアクションを実行でき、選択したテキストを効率的にChatGPTの新規チャットセッションに転送できます。

## 用語集

- **System（システム）**: GPT Text Senderアプリケーション
- **ChatGPT Desktop App（ChatGPTデスクトップアプリ）**: OpenAIが提供するmacOS用のネイティブChatGPTアプリケーション
- **Selected Text（選択テキスト）**: ユーザーが任意のアプリケーションで選択したテキストコンテンツ
- **Prompt Template（プロンプトテンプレート）**: 選択テキストと組み合わせて送信される、ユーザー定義可能なテキストテンプレート
- **macOS Service（macOSサービス）**: macOSのシステムサービス機能を通じて提供されるアクション
- **Menu Bar（メニューバー）**: macOSの画面上部に表示されるシステムメニューバー
- **Pasteboard（ペーストボード）**: macOSのシステムクリップボード
- **Chat Mode（チャットモード）**: 新規チャットまたは現在のチャットのいずれかを指定する設定
- **Popup Menu（ポップアップメニュー）**: テキスト選択時にマウスカーソル付近に表示される小さなメニューウィンドウ
- **Text Selection Monitor（テキスト選択監視）**: システム全体のテキスト選択イベントを監視する機能

## 要件

### 要件1

**ユーザーストーリー:** ユーザーとして、任意のアプリケーションでテキストを選択し、macOSサービスを通じてChatGPTに送信したいので、素早くAIアシスタントに質問できるようにしたい

#### 受入基準

1. WHEN ユーザーが任意のアプリケーションでテキストを選択しmacOSサービスを呼び出す THEN THE System SHALL サービスコンテキストから選択テキストを取得する
2. WHEN 選択テキストが取得される THEN THE System SHALL デフォルトのプロンプトテンプレートと組み合わせる
3. WHEN 組み合わせたテキストが準備される THEN THE System SHALL ChatGPT Desktop Appをアクティブ化する
4. WHEN ChatGPT Desktop Appがアクティブ化される THEN THE System SHALL 組み合わせたテキストを送信して新規チャットセッションを作成する
5. WHEN テキストが正常に送信される THEN THE System SHALL ChatGPT Desktop Appを前面に表示する

### 要件2

**ユーザーストーリー:** ユーザーとして、メニューバーアイコンからアクションを実行したいので、キーボードショートカットを覚えなくても機能を使えるようにしたい

#### 受入基準

1. WHEN Systemが起動する THEN THE System SHALL macOSメニューバーにアイコンを表示する
2. WHEN ユーザーがメニューバーアイコンをクリックする THEN THE System SHALL 利用可能なアクションを含むメニューを表示する
3. WHEN ユーザーがメニューから送信アクションを選択する THEN THE System SHALL システムクリップボードからテキストを取得する
4. WHEN クリップボードのテキストが取得される THEN THE System SHALL プロンプトテンプレートと組み合わせてChatGPT Desktop Appに送信する
5. WHEN メニューバーアイコンがクリックされる THEN THE System SHALL 現在のアプリケーションステータスを表示する

### 要件3

**ユーザーストーリー:** ユーザーとして、テキストが選択されていない状態でサービスを実行した場合に適切な通知を受け取りたいので、何が問題なのかを理解できるようにしたい

#### 受入基準

1. WHEN ユーザーがテキストを選択せずにサービスを呼び出す THEN THE System SHALL 選択テキストの不在を検出する
2. WHEN テキストが選択されていない THEN THE System SHALL テキスト選択が必要であることを説明するユーザー通知を表示する
3. WHEN 通知が表示される THEN THE System SHALL ChatGPT Desktop Appのアクティブ化を試みない
4. WHEN エラー通知が表示される THEN THE System SHALL デバッグ目的でイベントをログに記録する

### 要件4

**ユーザーストーリー:** ユーザーとして、ChatGPTデスクトップアプリがインストールされていない場合に明確なガイダンスを受け取りたいので、問題を解決できるようにしたい

#### 受入基準

1. WHEN SystemがChatGPT Desktop Appにテキストを送信しようとする THEN THE System SHALL アプリケーションがインストールされているか検証する
2. WHEN ChatGPT Desktop Appが見つからない THEN THE System SHALL インストール手順を含むアラートダイアログを表示する
3. WHEN アラートが表示される THEN THE System SHALL ChatGPT Desktop Appをダウンロードするための直接リンクまたはガイダンスを提供する
4. WHEN ChatGPT Desktop Appが利用できない THEN THE System SHALL テキストの送信を試みない
5. WHEN 検証が失敗する THEN THE System SHALL 関連する詳細とともにエラーをログに記録する

### 要件5

**ユーザーストーリー:** ユーザーとして、プロンプトテンプレートを使用してテキストを整形したいので、ChatGPTに送信する際に一貫したフォーマットを適用できるようにしたい

#### 受入基準

1. WHEN Systemが選択テキストをテンプレートと組み合わせる THEN THE System SHALL 指定されたプレースホルダー位置に選択テキストを挿入する
2. WHEN カスタムテンプレートが設定されていない THEN THE System SHALL テキストを変更せずに渡すデフォルトテンプレートを使用する
3. WHEN テンプレートにプレースホルダーマーカーが含まれる THEN THE System SHALL それを選択テキストで置き換える
4. WHEN テンプレートが適用される THEN THE System SHALL 選択テキストの元のフォーマットを保持する
5. WHEN 組み合わせたテキストが生成される THEN THE System SHALL 結果が空でないことを検証する

### 要件6

**ユーザーストーリー:** ユーザーとして、ChatGPTアプリにテキストを確実に送信したいので、macOSのネイティブ機能を活用して動作させたい

#### 受入基準

1. WHEN SystemがChatGPT Desktop Appにテキストを送信する THEN THE System SHALL 組み合わせたテキストをシステムペーストボードにコピーする
2. WHEN テキストがペーストボードにコピーされる THEN THE System SHALL chatgpt URLスキームを使用してChatGPT Desktop Appをアクティブ化する
3. WHEN ChatGPT Desktop Appがアクティブ化される THEN THE System SHALL アプリケーションが準備完了するまで待機する
4. WHEN アプリケーションが準備完了する THEN THE System SHALL Command+Nキーボードショートカットをシミュレートして新規チャットを作成する
5. WHEN 新規チャットが作成される THEN THE System SHALL チャットインターフェースが準備完了するまで待機する
6. WHEN チャットインターフェースが準備完了する THEN THE System SHALL Command+Vをシミュレートしてテキストを貼り付ける
7. WHEN テキストが貼り付けられる THEN THE System SHALL Returnキーを押すことをシミュレートしてメッセージを送信する
8. WHEN いずれかの自動化ステップが失敗する THEN THE System SHALL エラーをログに記録しユーザー通知を表示する

### 要件7

**ユーザーストーリー:** システム管理者として、アプリケーションが適切な権限を持っていることを確認したいので、セキュリティとプライバシーの要件を満たせるようにしたい

#### 受入基準

1. WHEN Systemが初めてキーボード入力をシミュレートしようとする THEN THE System SHALL ユーザーにアクセシビリティ権限を要求する
2. WHEN アクセシビリティ権限が付与されていない THEN THE System SHALL システム設定で権限を有効にする手順を表示する
3. WHEN Systemがペーストボードにアクセスする THEN THE System SHALL ユーザーアクションによって明示的にトリガーされた場合のみペーストボードに書き込む
4. WHEN SystemがmacOSサービスを使用する THEN THE System SHALL サービスコンテキストを通じて提供されたテキストのみにアクセスする
5. WHEN 権限が不十分である THEN THE System SHALL どの権限が必要か、なぜ必要かについて明確なガイダンスを提供する

### 要件8

**ユーザーストーリー:** ユーザーとして、新規チャットまたは現在のチャットのどちらに送信するかを選択したいので、作業の文脈に応じて柔軟に使い分けられるようにしたい

#### 受入基準

1. WHEN Systemがテキストを送信する準備をする THEN THE System SHALL ユーザー設定からターゲットチャットモードを決定する
2. WHEN チャットモードが新規チャットに設定されている THEN THE System SHALL ChatGPT Desktop Appをアクティブ化した後にCommand+Nをシミュレートする
3. WHEN チャットモードが現在のチャットに設定されている THEN THE System SHALL 新規チャット作成ステップをスキップする
4. WHEN チャットモードが現在のチャットである THEN THE System SHALL アクティブなチャットウィンドウに直接テキストを貼り付ける
5. WHERE ユーザーがデフォルトのチャットモードを設定している THEN THE System SHALL すべての送信操作でそのモードを使用する

### 要件9

**ユーザーストーリー:** ユーザーとして、任意のアプリケーションでテキストを選択した際にPopClip風の小さなメニューを表示したいので、素早くアクションを実行できるようにしたい

#### 受入基準

1. WHEN ユーザーが任意のアプリケーションでテキストを選択する THEN THE System SHALL テキスト選択イベントを検出する
2. WHEN テキスト選択が検出される THEN THE System SHALL 選択範囲の座標を取得する
3. WHEN 選択範囲の座標が取得される THEN THE System SHALL マウスカーソル付近にポップアップメニューを表示する
4. WHEN ポップアップメニューが表示される THEN THE System SHALL 送信アクションボタンを含む
5. WHEN ユーザーがポップアップメニューの送信ボタンをクリックする THEN THE System SHALL 選択されたテキストをChatGPT Desktop Appに送信する
6. WHEN ユーザーがポップアップメニュー外をクリックする THEN THE System SHALL ポップアップメニューを非表示にする
7. WHEN テキスト選択が解除される THEN THE System SHALL ポップアップメニューを非表示にする

### 要件10

**ユーザーストーリー:** ユーザーとして、ポップアップメニューの表示/非表示を設定で切り替えたいので、必要に応じて機能を有効化または無効化できるようにしたい

#### 受入基準

1. WHEN Systemが起動する THEN THE System SHALL ユーザー設定からポップアップメニューの有効/無効状態を読み込む
2. WHEN ポップアップメニューが無効に設定されている THEN THE System SHALL テキスト選択イベントを監視しない
3. WHEN ポップアップメニューが有効に設定されている THEN THE System SHALL テキスト選択イベントの監視を開始する
4. WHEN ユーザーがメニューバーからポップアップメニューの有効/無効を切り替える THEN THE System SHALL 設定を永続化する
5. WHERE ポップアップメニューが無効である THEN THE System SHALL macOSサービスとメニューバーからの送信機能は引き続き利用可能である

### 要件11

**ユーザーストーリー:** システム管理者として、テキスト選択監視に必要な権限を適切に管理したいので、セキュリティとプライバシーの要件を満たせるようにしたい

#### 受入基準

1. WHEN Systemが初めてテキスト選択を監視しようとする THEN THE System SHALL ユーザーにアクセシビリティ権限を要求する
2. WHEN アクセシビリティ権限が付与されていない THEN THE System SHALL ポップアップメニュー機能を無効化する
3. WHEN アクセシビリティ権限が付与される THEN THE System SHALL テキスト選択イベントの監視を開始する
4. WHEN 権限が不十分である THEN THE System SHALL ユーザーに権限付与の手順を説明する通知を表示する
5. WHEN Systemがテキスト選択を監視する THEN THE System SHALL 選択されたテキストの内容を権限なしに読み取らない
