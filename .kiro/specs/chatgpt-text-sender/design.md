# 設計書

## 概要

GPT Text Senderは、macOS 13以降を対象としたSwiftUI製のメニューバーアプリケーションです。ユーザーが任意のアプリケーションで選択したテキストを、プロンプトテンプレートと組み合わせてChatGPTデスクトップアプリに送信します。

このアプリケーションは、PopClipの「ChatGPT App拡張」と同様のアプローチを採用し、URLスキームとキーボードシミュレーションを使用してChatGPTアプリと統合します。さらに、PopClip風のポップアップメニュー機能を提供し、テキスト選択時に素早くアクションを実行できます。

### 主要な設計目標

1. **シンプルさ**: 最小限のUIで最大の価値を提供
2. **信頼性**: PopClipで実証済みのアプローチを採用
3. **柔軟性**: 新規チャット/現在のチャットの選択、プロンプトテンプレートのカスタマイズ
4. **ネイティブ体験**: macOSサービスとメニューバーの統合
5. **即座のアクセス**: テキスト選択時のポップアップメニューで素早い操作

## アーキテクチャ

### アーキテクチャパターン

このアプリケーションは、**MVVM（Model-View-ViewModel）パターン**をベースに、**軽量DDD（Domain-Driven Design）**の要素を取り入れた設計を採用します。

- **MVVM**: UIとビジネスロジックの明確な分離、テスタビリティの向上
- **軽量DDD**: ドメインロジックの集約、依存関係の明確化（過度な複雑さは避ける）

### システム構成

```
┌─────────────────────────────────────────────────────────────────┐
│                    macOS System                                  │
│  ┌──────────────┐  ┌──────────────────┐  ┌─────────────────┐  │
│  │   Services   │  │   Menu Bar       │  │ Accessibility   │  │
│  └──────┬───────┘  └────────┬─────────┘  └────────┬────────┘  │
│         │                   │                      │            │
└─────────┼───────────────────┼──────────────────────┼────────────┘
          │                   │                      │
          │                   │                      │ (Text Selection Events)
          ▼                   ▼                      ▼
┌─────────────────────────────────────────────────────────────────┐
│              GPT Text Sender App                                 │
│                                                                  │
│  ┌──────────────────────────────────────────────────────┐      │
│  │         Presentation Layer (View)                     │      │
│  │  ┌──────────────┐  ┌──────────────┐  ┌───────────┐  │      │
│  │  │ MenuBarView  │  │ SettingsView │  │ PopupMenu │  │      │
│  │  └──────────────┘  └──────────────┘  └───────────┘  │      │
│  └──────────────────────────────────────────────────────┘      │
│                      │                                           │
│                      ▼                                           │
│  ┌──────────────────────────────────────────────────────┐      │
│  │      Presentation Layer (ViewModel)                   │      │
│  │  ┌──────────────────┐  ┌──────────────────────┐     │      │
│  │  │ MenuBarViewModel │  │ PopupMenuViewModel   │     │      │
│  │  └──────────────────┘  └──────────────────────┘     │      │
│  └──────────────────────────────────────────────────────┘      │
│                      │                                           │
│                      ▼                                           │
│  ┌──────────────────────────────────────────────────────┐      │
│  │         Application Layer (Use Cases)                 │      │
│  │  ┌──────────────────────────────────────┐           │      │
│  │  │   SendTextToChatGPTUseCase           │           │      │
│  │  └──────────────────────────────────────┘           │      │
│  └──────────────────────────────────────────────────────┘      │
│                      │                                           │
│                      ▼                                           │
│  ┌──────────────────────────────────────────────────────┐      │
│  │           Domain Layer                                │      │
│  │  ┌──────────────┐  ┌──────────────────────┐         │      │
│  │  │ SendRequest  │  │  TextCombiner        │         │      │
│  │  │ (Entity)     │  │  (Domain Service)    │         │      │
│  │  └──────────────┘  └──────────────────────┘         │      │
│  │  ┌──────────────┐  ┌──────────────────────┐         │      │
│  │  │PromptTemplate│  │  ChatMode            │         │      │
│  │  │(Value Object)│  │  (Value Object)      │         │      │
│  │  └──────────────┘  └──────────────────────┘         │      │
│  └──────────────────────────────────────────────────────┘      │
│                      │                                           │
│                      ▼                                           │
│  ┌──────────────────────────────────────────────────────┐      │
│  │         Infrastructure Layer                          │      │
│  │  ┌──────────────┐  ┌──────────────────────┐         │      │
│  │  │ChatGPTSender │  │  KeyboardSimulator   │         │      │
│  │  └──────────────┘  └──────────────────────┘         │      │
│  │  ┌──────────────┐  ┌──────────────────────┐         │      │
│  │  │PasteboardRepo│  │  SettingsRepository  │         │      │
│  │  └──────────────┘  └──────────────────────┘         │      │
│  │  ┌──────────────────────────────────────┐           │      │
│  │  │  TextSelectionMonitor                │           │      │
│  │  └──────────────────────────────────────┘           │      │
│  └──────────────────────────────────────────────────────┘      │
└─────────────────────────────────────────────────────────────────┘
          │
          ▼
┌─────────────────────────────────────────────────────────────────┐
│              ChatGPT Desktop App                                 │
│         (via chatgpt:// URL scheme)                              │
└─────────────────────────────────────────────────────────────────┘
```

### レイヤー構成

#### 1. Presentation Layer（プレゼンテーション層）

**View（SwiftUI）**:
- **MenuBarView**: メニューバーアイコンとメニュー項目の表示
- **SettingsView**: アプリケーション設定UI（将来の拡張）
- **PopupMenuView**: テキスト選択時に表示されるポップアップメニュー

**ViewModel**:
- **MenuBarViewModel**: ビューの状態管理、ユーザーアクションの処理
- **PopupMenuViewModel**: ポップアップメニューの状態管理、テキスト選択の監視
- ViewとUseCaseの橋渡し
- `@Published`プロパティでビューの状態を公開

#### 2. Application Layer（アプリケーション層）

**Use Cases**:
- **SendTextToChatGPTUseCase**: テキスト送信のユースケース
- ドメインサービスとインフラストラクチャを組み合わせてビジネスフローを実現
- トランザクション境界の管理

#### 3. Domain Layer（ドメイン層）

**Entities（エンティティ）**:
- **SendRequest**: 送信リクエストを表現（テキスト、テンプレート、モード）

**Value Objects（値オブジェクト）**:
- **PromptTemplate**: プロンプトテンプレートの値オブジェクト
- **ChatMode**: チャットモード（新規/現在）の値オブジェクト

**Domain Services（ドメインサービス）**:
- **TextCombiner**: テキストとテンプレートを組み合わせるドメインロジック

#### 4. Infrastructure Layer（インフラストラクチャ層）

**External System Integration**:
- **ChatGPTSender**: ChatGPTアプリとの統合
- **KeyboardSimulator**: キーボードイベントのシミュレーション

**Repositories**:
- **PasteboardRepository**: ペーストボードへのアクセス
- **SettingsRepository**: ユーザー設定の永続化（UserDefaults）

**System Integration**:
- **TextSelectionMonitor**: システム全体のテキスト選択イベントを監視

## コンポーネントとインターフェース

### Presentation Layer

#### 1. MenuBarView（View）

メニューバーアイコンとメニュー項目を管理するSwiftUIビュー。

```swift
struct MenuBarView: View {
    @StateObject private var viewModel: MenuBarViewModel
    
    var body: some View {
        MenuBarExtra("GPT Send", systemImage: "paperplane.fill") {
            Button("Send from Clipboard") {
                Task {
                    await viewModel.sendFromClipboard()
                }
            }
            .keyboardShortcut("s", modifiers: [.command, .shift])
            
            Divider()
            
            Toggle("New Chat Mode", isOn: $viewModel.useNewChatMode)
            
            Toggle("Enable Popup Menu", isOn: $viewModel.popupMenuEnabled)
            
            Divider()
            
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q", modifiers: .command)
        }
        .alert(
            viewModel.errorTitle,
            isPresented: $viewModel.showError,
            actions: {
                Button("OK") { }
            },
            message: {
                Text(viewModel.errorMessage)
            }
        )
    }
}
```

#### 2. MenuBarViewModel（ViewModel）

ビューの状態管理とユーザーアクションの処理。

```swift
@MainActor
class MenuBarViewModel: ObservableObject {
    @Published var useNewChatMode: Bool {
        didSet {
            let mode: ChatMode = useNewChatMode ? .newChat : .currentChat
            settingsRepository.setChatMode(mode)
        }
    }
    
    @Published var popupMenuEnabled: Bool {
        didSet {
            settingsRepository.setPopupMenuEnabled(popupMenuEnabled)
            if popupMenuEnabled {
                popupMenuViewModel?.startMonitoring()
            } else {
                popupMenuViewModel?.stopMonitoring()
            }
        }
    }
    
    @Published var showError: Bool = false
    @Published var errorTitle: String = ""
    @Published var errorMessage: String = ""
    
    private let sendTextUseCase: SendTextToChatGPTUseCase
    private let pasteboardRepository: PasteboardRepository
    private let settingsRepository: SettingsRepository
    private weak var popupMenuViewModel: PopupMenuViewModel?
    
    init(
        sendTextUseCase: SendTextToChatGPTUseCase,
        pasteboardRepository: PasteboardRepository,
        settingsRepository: SettingsRepository,
        popupMenuViewModel: PopupMenuViewModel
    ) {
        self.sendTextUseCase = sendTextUseCase
        self.pasteboardRepository = pasteboardRepository
        self.settingsRepository = settingsRepository
        self.popupMenuViewModel = popupMenuViewModel
        self.useNewChatMode = settingsRepository.getChatMode() == .newChat
        self.popupMenuEnabled = settingsRepository.getPopupMenuEnabled()
    }
    
    func sendFromClipboard() async {
        guard let text = pasteboardRepository.getText() else {
            showErrorAlert(
                title: "エラー",
                message: "クリップボードにテキストがありません"
            )
            return
        }
        
        await sendText(text)
    }
    
    func sendText(_ text: String) async {
        let template = settingsRepository.getPromptTemplate()
        let chatMode: ChatMode = useNewChatMode ? .newChat : .currentChat
        
        let request = SendRequest(
            text: text,
            template: template,
            chatMode: chatMode
        )
        
        do {
            try await sendTextUseCase.execute(request)
        } catch {
            handleError(error)
        }
    }
    
    private func handleError(_ error: Error) {
        if let senderError = error as? ChatGPTSenderError {
            switch senderError {
            case .emptyText:
                showErrorAlert(
                    title: "エラー",
                    message: "テキストが選択されていません"
                )
            case .chatGPTNotInstalled:
                showErrorAlert(
                    title: "ChatGPTアプリが見つかりません",
                    message: "ChatGPTデスクトップアプリをインストールしてください。\nhttps://help.openai.com/en/articles/9275200"
                )
            case .accessibilityPermissionDenied:
                showErrorAlert(
                    title: "アクセシビリティ権限が必要です",
                    message: "システム設定 > プライバシーとセキュリティ > アクセシビリティで、このアプリを有効にしてください。"
                )
            default:
                showErrorAlert(
                    title: "エラー",
                    message: error.localizedDescription
                )
            }
        }
    }
    
    private func showErrorAlert(title: String, message: String) {
        errorTitle = title
        errorMessage = message
        showError = true
    }
}
```

### Application Layer

#### 3. SendTextToChatGPTUseCase（Use Case）

テキスト送信のユースケース。ドメインサービスとインフラストラクチャを組み合わせる。

```swift
protocol SendTextToChatGPTUseCase {
    func execute(_ request: SendRequest) async throws
}

class SendTextToChatGPTUseCaseImpl: SendTextToChatGPTUseCase {
    private let textCombiner: TextCombiner
    private let chatGPTSender: ChatGPTSender
    
    init(
        textCombiner: TextCombiner,
        chatGPTSender: ChatGPTSender
    ) {
        self.textCombiner = textCombiner
        self.chatGPTSender = chatGPTSender
    }
    
    func execute(_ request: SendRequest) async throws {
        // 1. テキストの検証
        guard !request.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ChatGPTSenderError.emptyText
        }
        
        // 2. ドメインサービスでテキストを組み合わせ
        let combinedText = textCombiner.combine(
            text: request.text,
            template: request.template
        )
        
        // 3. ChatGPTアプリに送信
        try await chatGPTSender.send(
            text: combinedText,
            mode: request.chatMode
        )
    }
}
```

### Domain Layer

#### 4. SendRequest（Entity）

送信リクエストを表現するエンティティ。

```swift
struct SendRequest {
    let text: String
    let template: PromptTemplate?
    let chatMode: ChatMode
}
```

#### 5. PromptTemplate（Value Object）

プロンプトテンプレートの値オブジェクト。

```swift
struct PromptTemplate: Equatable {
    let content: String
    
    init?(_ content: String?) {
        guard let content = content?.trimmingCharacters(in: .whitespacesAndNewlines),
              !content.isEmpty else {
            return nil
        }
        self.content = content
    }
    
    var isEmpty: Bool {
        content.isEmpty
    }
}
```

#### 6. ChatMode（Value Object）

チャットモードの値オブジェクト。

```swift
enum ChatMode {
    case newChat
    case currentChat
}
```

#### 7. TextCombiner（Domain Service）

テキストとテンプレートを組み合わせるドメインロジック。

```swift
protocol TextCombiner {
    func combine(text: String, template: PromptTemplate?) -> String
}

class TextCombinerImpl: TextCombiner {
    func combine(text: String, template: PromptTemplate?) -> String {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard let template = template else {
            return trimmedText
        }
        
        return "\(template.content)\n\n\(trimmedText)"
    }
}
```

### Infrastructure Layer

#### 8. ChatGPTSender

ChatGPTアプリへのテキスト送信を担当する。

```swift
protocol ChatGPTSender {
    func send(text: String, mode: ChatMode) async throws
}

class ChatGPTSenderImpl: ChatGPTSender {
    private let pasteboardRepository: PasteboardRepository
    private let keyboardSimulator: KeyboardSimulator
    
    init(
        pasteboardRepository: PasteboardRepository,
        keyboardSimulator: KeyboardSimulator
    ) {
        self.pasteboardRepository = pasteboardRepository
        self.keyboardSimulator = keyboardSimulator
    }
    
    func send(text: String, mode: ChatMode) async throws {
        // 1. ペーストボードにコピー
        pasteboardRepository.copyText(text)
        
        // 2. ChatGPTアプリを起動
        guard let url = URL(string: "chatgpt://") else {
            throw ChatGPTSenderError.invalidURL
        }
        
        guard NSWorkspace.shared.open(url) else {
            throw ChatGPTSenderError.chatGPTNotInstalled
        }
        
        // 3. アプリが起動するまで待機
        try await Task.sleep(nanoseconds: 50_000_000) // 50ms
        
        // 4. 新規チャットモードの場合、Command+Nを送信
        if mode == .newChat {
            try keyboardSimulator.pressKey(.n, modifiers: [.command])
            try await Task.sleep(nanoseconds: 800_000_000) // 800ms
        }
        
        // 5. Command+Vでペースト
        try keyboardSimulator.pressKey(.v, modifiers: [.command])
        try await Task.sleep(nanoseconds: 100_000_000) // 100ms
        
        // 6. Returnで送信
        try keyboardSimulator.pressKey(.return, modifiers: [])
    }
}
```

#### 9. KeyboardSimulator

キーボード入力をシミュレートする（CGEventを使用）。

```swift
protocol KeyboardSimulator {
    func pressKey(_ key: KeyCode, modifiers: [KeyModifier]) throws
}

class KeyboardSimulatorImpl: KeyboardSimulator {
    func pressKey(_ key: KeyCode, modifiers: [KeyModifier]) throws {
        // アクセシビリティ権限の確認
        guard AXIsProcessTrusted() else {
            throw ChatGPTSenderError.accessibilityPermissionDenied
        }
        
        let keyCode = key.cgKeyCode
        let flags = modifiers.cgEventFlags
        
        // Key down
        guard let keyDownEvent = CGEvent(
            keyboardEventSource: nil,
            virtualKey: keyCode,
            keyDown: true
        ) else {
            throw ChatGPTSenderError.automationFailed("Failed to create key down event")
        }
        keyDownEvent.flags = flags
        keyDownEvent.post(tap: .cghidEventTap)
        
        // Key up
        guard let keyUpEvent = CGEvent(
            keyboardEventSource: nil,
            virtualKey: keyCode,
            keyDown: false
        ) else {
            throw ChatGPTSenderError.automationFailed("Failed to create key up event")
        }
        keyUpEvent.flags = flags
        keyUpEvent.post(tap: .cghidEventTap)
    }
}

enum KeyCode {
    case n, v, `return`
    
    var cgKeyCode: CGKeyCode {
        switch self {
        case .n: return 45
        case .v: return 9
        case .return: return 36
        }
    }
}

enum KeyModifier {
    case command, shift, option, control
    
    var cgEventFlags: CGEventFlags {
        switch self {
        case .command: return .maskCommand
        case .shift: return .maskShift
        case .option: return .maskAlternate
        case .control: return .maskControl
        }
    }
}

extension Array where Element == KeyModifier {
    var cgEventFlags: CGEventFlags {
        var flags: CGEventFlags = []
        for modifier in self {
            flags.insert(modifier.cgEventFlags)
        }
        return flags
    }
}
```

#### 10. PasteboardRepository

システムペーストボードへのアクセスを提供する。

```swift
protocol PasteboardRepository {
    func copyText(_ text: String)
    func getText() -> String?
}

class PasteboardRepositoryImpl: PasteboardRepository {
    private let pasteboard = NSPasteboard.general
    
    func copyText(_ text: String) {
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }
    
    func getText() -> String? {
        return pasteboard.string(forType: .string)
    }
}
```

#### 11. SettingsRepository

ユーザー設定の永続化を担当する。

```swift
protocol SettingsRepository {
    func getChatMode() -> ChatMode
    func setChatMode(_ mode: ChatMode)
    func getPromptTemplate() -> PromptTemplate?
    func setPromptTemplate(_ template: PromptTemplate?)
}

class SettingsRepositoryImpl: SettingsRepository {
    private let userDefaults = UserDefaults.standard
    
    private enum Keys {
        static let chatMode = "chatMode"
        static let promptTemplate = "promptTemplate"
        static let popupMenuEnabled = "popupMenuEnabled"
    }
    
    func getChatMode() -> ChatMode {
        let rawValue = userDefaults.string(forKey: Keys.chatMode) ?? "newChat"
        return rawValue == "newChat" ? .newChat : .currentChat
    }
    
    func setChatMode(_ mode: ChatMode) {
        let rawValue = mode == .newChat ? "newChat" : "currentChat"
        userDefaults.set(rawValue, forKey: Keys.chatMode)
    }
    
    func getPromptTemplate() -> PromptTemplate? {
        let content = userDefaults.string(forKey: Keys.promptTemplate)
        return PromptTemplate(content)
    }
    
    func setPromptTemplate(_ template: PromptTemplate?) {
        userDefaults.set(template?.content, forKey: Keys.promptTemplate)
    }
    
    func getPopupMenuEnabled() -> Bool {
        return userDefaults.bool(forKey: Keys.popupMenuEnabled)
    }
    
    func setPopupMenuEnabled(_ enabled: Bool) {
        userDefaults.set(enabled, forKey: Keys.popupMenuEnabled)
    }
}

#### 12. TextSelectionMonitor

システム全体のテキスト選択イベントを監視する。

```swift
protocol TextSelectionMonitor {
    func startMonitoring(onSelection: @escaping (CGRect) -> Void)
    func stopMonitoring()
}

class TextSelectionMonitorImpl: TextSelectionMonitor {
    private var eventTap: CFMachPort?
    private var onSelectionCallback: ((CGRect) -> Void)?
    
    func startMonitoring(onSelection: @escaping (CGRect) -> Void) {
        // アクセシビリティ権限の確認
        guard AXIsProcessTrusted() else {
            print("Accessibility permission not granted")
            return
        }
        
        self.onSelectionCallback = onSelection
        
        // CGEventTapを使用してマウスイベントを監視
        let eventMask = (1 << CGEventType.leftMouseUp.rawValue)
        
        guard let eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: { (proxy, type, event, refcon) -> Unmanaged<CGEvent>? in
                let monitor = Unmanaged<TextSelectionMonitorImpl>.fromOpaque(refcon!).takeUnretainedValue()
                monitor.handleEvent(type: type, event: event)
                return Unmanaged.passRetained(event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            print("Failed to create event tap")
            return
        }
        
        self.eventTap = eventTap
        
        let runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: eventTap, enable: true)
    }
    
    func stopMonitoring() {
        if let eventTap = eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: false)
            CFMachPortInvalidate(eventTap)
            self.eventTap = nil
        }
        self.onSelectionCallback = nil
    }
    
    private func handleEvent(type: CGEventType, event: CGEvent) {
        guard type == .leftMouseUp else { return }
        
        // マウスアップ後、少し待ってからテキスト選択を確認
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            self?.checkTextSelection()
        }
    }
    
    private func checkTextSelection() {
        // システムのアクセシビリティAPIを使用して選択されたテキストを確認
        let systemWideElement = AXUIElementCreateSystemWide()
        var focusedElement: CFTypeRef?
        
        let result = AXUIElementCopyAttributeValue(
            systemWideElement,
            kAXFocusedUIElementAttribute as CFString,
            &focusedElement
        )
        
        guard result == .success,
              let element = focusedElement else {
            return
        }
        
        // 選択されたテキストの範囲を取得
        var selectedTextRange: CFTypeRef?
        let rangeResult = AXUIElementCopyAttributeValue(
            element as! AXUIElement,
            kAXSelectedTextRangeAttribute as CFString,
            &selectedTextRange
        )
        
        guard rangeResult == .success,
              let range = selectedTextRange as? AXValueRef else {
            return
        }
        
        var cfRange = CFRange()
        guard AXValueGetValue(range, .cfRange, &cfRange),
              cfRange.length > 0 else {
            return
        }
        
        // 選択範囲の座標を取得
        var bounds: CFTypeRef?
        let boundsResult = AXUIElementCopyParameterizedAttributeValue(
            element as! AXUIElement,
            kAXBoundsForRangeParameterizedAttribute as CFString,
            range,
            &bounds
        )
        
        guard boundsResult == .success,
              let boundsValue = bounds as? AXValueRef else {
            return
        }
        
        var rect = CGRect.zero
        guard AXValueGetValue(boundsValue, .cgRect, &rect) else {
            return
        }
        
        // コールバックを呼び出す
        onSelectionCallback?(rect)
    }
}

#### 13. PopupMenuView（View）

テキスト選択時に表示されるポップアップメニュー。

```swift
struct PopupMenuView: View {
    @ObservedObject var viewModel: PopupMenuViewModel
    
    var body: some View {
        if viewModel.isVisible {
            VStack(spacing: 0) {
                Button(action: {
                    Task {
                        await viewModel.sendSelectedText()
                    }
                }) {
                    HStack {
                        Image(systemName: "paperplane.fill")
                        Text("Send to ChatGPT")
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                }
                .buttonStyle(.plain)
                .background(Color.accentColor)
                .foregroundColor(.white)
                .cornerRadius(6)
            }
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(NSColor.windowBackgroundColor))
                    .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 2)
            )
            .position(x: viewModel.position.x, y: viewModel.position.y)
        }
    }
}

#### 14. PopupMenuViewModel（ViewModel）

ポップアップメニューの状態管理とテキスト選択の監視。

```swift
@MainActor
class PopupMenuViewModel: ObservableObject {
    @Published var isVisible: Bool = false
    @Published var position: CGPoint = .zero
    
    private let textSelectionMonitor: TextSelectionMonitor
    private let sendTextUseCase: SendTextToChatGPTUseCase
    private let pasteboardRepository: PasteboardRepository
    private let settingsRepository: SettingsRepository
    
    init(
        textSelectionMonitor: TextSelectionMonitor,
        sendTextUseCase: SendTextToChatGPTUseCase,
        pasteboardRepository: PasteboardRepository,
        settingsRepository: SettingsRepository
    ) {
        self.textSelectionMonitor = textSelectionMonitor
        self.sendTextUseCase = sendTextUseCase
        self.pasteboardRepository = pasteboardRepository
        self.settingsRepository = settingsRepository
        
        if settingsRepository.getPopupMenuEnabled() {
            startMonitoring()
        }
    }
    
    func startMonitoring() {
        textSelectionMonitor.startMonitoring { [weak self] rect in
            Task { @MainActor in
                self?.showPopupMenu(at: rect)
            }
        }
    }
    
    func stopMonitoring() {
        textSelectionMonitor.stopMonitoring()
        hidePopupMenu()
    }
    
    private func showPopupMenu(at rect: CGRect) {
        // ポップアップメニューの位置を計算（選択範囲の上部中央）
        let x = rect.midX
        let y = rect.minY - 40 // 選択範囲の上に表示
        
        position = CGPoint(x: x, y: y)
        isVisible = true
    }
    
    func hidePopupMenu() {
        isVisible = false
    }
    
    func sendSelectedText() async {
        // Command+Cで選択テキストをコピー
        let source = CGEventSource(stateID: .hidSystemState)
        
        let keyDownEvent = CGEvent(keyboardEventSource: source, virtualKey: 8, keyDown: true) // C key
        keyDownEvent?.flags = .maskCommand
        keyDownEvent?.post(tap: .cghidEventTap)
        
        let keyUpEvent = CGEvent(keyboardEventSource: source, virtualKey: 8, keyDown: false)
        keyUpEvent?.flags = .maskCommand
        keyUpEvent?.post(tap: .cghidEventTap)
        
        // クリップボードからテキストを取得するまで少し待つ
        try? await Task.sleep(nanoseconds: 100_000_000) // 100ms
        
        guard let text = pasteboardRepository.getText() else {
            hidePopupMenu()
            return
        }
        
        let template = settingsRepository.getPromptTemplate()
        let chatMode = settingsRepository.getChatMode()
        
        let request = SendRequest(
            text: text,
            template: template,
            chatMode: chatMode
        )
        
        do {
            try await sendTextUseCase.execute(request)
            hidePopupMenu()
        } catch {
            print("Error sending text: \(error)")
            hidePopupMenu()
        }
    }
}
```

## データモデル

### ドメインモデル

#### SendRequest（エンティティ）

送信リクエストを表現するドメインエンティティ。

```swift
struct SendRequest {
    let text: String
    let template: PromptTemplate?
    let chatMode: ChatMode
    
    init(text: String, template: PromptTemplate?, chatMode: ChatMode) {
        self.text = text
        self.template = template
        self.chatMode = chatMode
    }
}
```

#### PromptTemplate（値オブジェクト）

プロンプトテンプレートを表現する値オブジェクト。不変で、空の場合はnilを返す。

```swift
struct PromptTemplate: Equatable {
    let content: String
    
    init?(_ content: String?) {
        guard let content = content?.trimmingCharacters(in: .whitespacesAndNewlines),
              !content.isEmpty else {
            return nil
        }
        self.content = content
    }
}
```

#### ChatMode（値オブジェクト）

チャットモードを表現する値オブジェクト。

```swift
enum ChatMode: String {
    case newChat = "newChat"
    case currentChat = "currentChat"
}
```

### エラー型

```swift
enum ChatGPTSenderError: LocalizedError {
    case emptyText
    case invalidURL
    case chatGPTNotInstalled
    case accessibilityPermissionDenied
    case automationFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .emptyText:
            return "テキストが空です"
        case .invalidURL:
            return "無効なURLスキームです"
        case .chatGPTNotInstalled:
            return "ChatGPTデスクトップアプリがインストールされていません"
        case .accessibilityPermissionDenied:
            return "アクセシビリティ権限が必要です"
        case .automationFailed(let reason):
            return "自動化に失敗しました: \(reason)"
        }
    }
}
```

### 依存性注入コンテナ

アプリケーション起動時に依存関係を構築する。

```swift
@MainActor
class DependencyContainer {
    // Infrastructure
    let pasteboardRepository: PasteboardRepository
    let settingsRepository: SettingsRepository
    let keyboardSimulator: KeyboardSimulator
    let chatGPTSender: ChatGPTSender
    let textSelectionMonitor: TextSelectionMonitor
    
    // Domain
    let textCombiner: TextCombiner
    
    // Application
    let sendTextUseCase: SendTextToChatGPTUseCase
    
    // Presentation
    let popupMenuViewModel: PopupMenuViewModel
    let menuBarViewModel: MenuBarViewModel
    
    init() {
        // Infrastructure
        self.pasteboardRepository = PasteboardRepositoryImpl()
        self.settingsRepository = SettingsRepositoryImpl()
        self.keyboardSimulator = KeyboardSimulatorImpl()
        self.textSelectionMonitor = TextSelectionMonitorImpl()
        
        // Domain
        self.textCombiner = TextCombinerImpl()
        
        // Infrastructure (depends on other infrastructure)
        self.chatGPTSender = ChatGPTSenderImpl(
            pasteboardRepository: pasteboardRepository,
            keyboardSimulator: keyboardSimulator
        )
        
        // Application
        self.sendTextUseCase = SendTextToChatGPTUseCaseImpl(
            textCombiner: textCombiner,
            chatGPTSender: chatGPTSender
        )
        
        // Presentation
        self.popupMenuViewModel = PopupMenuViewModel(
            textSelectionMonitor: textSelectionMonitor,
            sendTextUseCase: sendTextUseCase,
            pasteboardRepository: pasteboardRepository,
            settingsRepository: settingsRepository
        )
        
        self.menuBarViewModel = MenuBarViewModel(
            sendTextUseCase: sendTextUseCase,
            pasteboardRepository: pasteboardRepository,
            settingsRepository: settingsRepository,
            popupMenuViewModel: popupMenuViewModel
        )
    }
}
```


## 正確性プロパティ

*プロパティとは、システムのすべての有効な実行において真であるべき特性または動作です。本質的には、システムが何をすべきかについての形式的な記述です。プロパティは、人間が読める仕様と機械で検証可能な正確性保証との橋渡しとなります。*

### Property 1: テキストとテンプレートの組み合わせ

*任意の*テキストとプロンプトテンプレートに対して、TextProcessorで組み合わせた結果は、テンプレートが空でない場合は「テンプレート + 改行2つ + テキスト」の形式になり、テンプレートが空またはnilの場合はテキストのみになる

**検証: 要件 1.2, 5.1, 5.3**

### Property 2: テキストフォーマットの保持

*任意の*改行やスペースを含むテキストに対して、TextProcessorで処理した後も元のフォーマット（改行、スペース）が保持される

**検証: 要件 5.4**

### Property 3: ペーストボードへのコピー

*任意の*テキストに対して、PasteboardHelperでコピーした後、同じヘルパーで取得すると元のテキストと同じ内容が返される（ラウンドトリップ）

**検証: 要件 6.1**

### Property 4: 空テキストの検出と通知

*任意の*空文字列または空白文字のみの文字列に対して、AppStateのsendTextメソッドを呼び出すと、エラー通知が表示され、ChatGPTSenderは呼び出されない

**検証: 要件 3.1, 3.2, 3.3**

### Property 5: キーボードシミュレーション - Command+N

*任意の*KeyboardSimulatorに対して、Command+Nをシミュレートする際、正しいキーコード（n）とモディファイア（command）が使用される

**検証: 要件 6.4**

### Property 6: キーボードシミュレーション - Command+V

*任意の*KeyboardSimulatorに対して、Command+Vをシミュレートする際、正しいキーコード（v）とモディファイア（command）が使用される

**検証: 要件 6.6**

### Property 7: キーボードシミュレーション - Return

*任意の*KeyboardSimulatorに対して、Returnキーをシミュレートする際、正しいキーコード（return）とモディファイアなしが使用される

**検証: 要件 6.7**

### Property 8: チャットモードによる条件分岐

*任意の*useNewChatフラグに対して、ChatGPTSenderがテキストを送信する際、useNewChat=trueの場合はCommand+Nがシミュレートされ、useNewChat=falseの場合はCommand+Nがスキップされる

**検証: 要件 8.2, 8.3, 8.4**

### Property 9: 設定の読み込みと使用

*任意の*AppSettingsの設定値に対して、AppStateが初期化される際、設定値が正しく読み込まれ、送信操作で一貫して使用される

**検証: 要件 8.1, 8.5**

### Property 10: エラーハンドリング - 自動化失敗

*任意の*ChatGPTSenderの自動化ステップで例外が発生した場合、エラーがキャッチされ、ユーザー通知が表示される

**検証: 要件 6.8**

### Property 11: アクセシビリティ権限エラー

*任意の*アクセシビリティ権限が不足している状態で、キーボードシミュレーションを試みた場合、適切なエラーメッセージとシステム設定への案内が表示される

**検証: 要件 7.2, 7.5**

### Property 12: テキスト選択イベントの検出

*任意の*テキスト選択に対して、TextSelectionMonitorがイベントを検出し、コールバックが呼び出される

**検証: 要件 9.1**

### Property 13: 選択範囲座標の取得

*任意の*テキスト選択イベントに対して、有効な座標（CGRect）が取得される

**検証: 要件 9.2**

### Property 14: ポップアップメニューの表示

*任意の*有効な座標に対して、PopupMenuViewModelがポップアップメニューを表示状態にする

**検証: 要件 9.3**

### Property 15: ポップアップメニューからのテキスト送信

*任意の*選択されたテキストに対して、ポップアップメニューの送信ボタンをクリックすると、SendTextToChatGPTUseCaseが実行される

**検証: 要件 9.5**

### Property 16: メニュー外クリックでの非表示

*任意の*ポップアップメニュー表示状態で、メニュー外をクリックすると、メニューが非表示になる

**検証: 要件 9.6**

### Property 17: テキスト選択解除での非表示

*任意の*ポップアップメニュー表示状態で、テキスト選択が解除されると、メニューが非表示になる

**検証: 要件 9.7**

### Property 18: ポップアップメニュー設定の読み込み

*任意の*ポップアップメニューの有効/無効設定値に対して、起動時に正しく読み込まれる

**検証: 要件 10.1**

### Property 19: 無効時の監視停止

*任意の*ポップアップメニューが無効に設定されている状態で、TextSelectionMonitorが監視を行わない

**検証: 要件 10.2**

### Property 20: 有効時の監視開始

*任意の*ポップアップメニューが有効に設定されている状態で、TextSelectionMonitorが監視を開始する

**検証: 要件 10.3**

### Property 21: ポップアップメニュー設定の永続化

*任意の*ポップアップメニューの有効/無効設定値に対して、保存後に読み込むと同じ値が返される（ラウンドトリップ）

**検証: 要件 10.4**

### Property 22: 他機能への影響なし

*任意の*ポップアップメニューが無効の状態で、macOSサービスとメニューバーからの送信機能が正常に動作する

**検証: 要件 10.5**

### Property 23: 権限不足時の機能無効化

*任意の*アクセシビリティ権限が付与されていない状態で、ポップアップメニュー機能が無効化される

**検証: 要件 11.2**

### Property 24: 権限付与時の監視開始

*任意の*アクセシビリティ権限が付与されている状態で、テキスト選択イベントの監視が開始される

**検証: 要件 11.3**

### Property 25: プライバシー保護

*任意の*テキスト選択監視中でも、明示的なユーザーアクション（送信ボタンクリック）なしには、選択されたテキストの内容を読み取らない

**検証: 要件 11.5**

## エラーハンドリング

### エラーの種類と対応

1. **テキスト未選択エラー**
   - 検出: `text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty`
   - 対応: ユーザー通知を表示、処理を中断

2. **ChatGPTアプリ未インストールエラー**
   - 検出: URLスキーム起動の失敗、またはアプリケーションの存在確認
   - 対応: アラートダイアログを表示、インストールガイダンスを提供

3. **アクセシビリティ権限エラー**
   - 検出: CGEventの作成失敗、またはAXIsProcessTrustedの確認
   - 対応: アラートダイアログを表示、システム設定への案内

4. **自動化失敗エラー**
   - 検出: キーボードシミュレーションの失敗、タイムアウト
   - 対応: エラーログ記録、ユーザー通知を表示

5. **テキスト選択監視エラー**
   - 検出: アクセシビリティ権限の不足、イベントタップの作成失敗
   - 対応: ポップアップメニュー機能を無効化、権限付与の案内を表示

### エラーログ

すべてのエラーは、以下の情報とともにログに記録されます：
- タイムスタンプ
- エラーの種類
- エラーメッセージ
- スタックトレース（該当する場合）

```swift
func logError(_ error: Error, context: String) {
    let timestamp = ISO8601DateFormatter().string(from: Date())
    print("[\(timestamp)] ERROR in \(context): \(error.localizedDescription)")
    
    if let detailedError = error as? ChatGPTSenderError {
        print("  Details: \(detailedError)")
    }
}
```

## テスト戦略

### デュアルテストアプローチ

このプロジェクトでは、ユニットテストとプロパティベーステストの両方を使用します：

- **ユニットテスト**: 特定の例、エッジケース、エラー条件を検証
- **プロパティベーステスト**: すべての入力にわたって保持されるべき普遍的なプロパティを検証

両者は補完的であり、包括的なカバレッジを提供します：ユニットテストは具体的なバグを捕捉し、プロパティテストは一般的な正確性を検証します。

### プロパティベーステスト

**使用ライブラリ**: [swift-check](https://github.com/typelift/SwiftCheck)

SwiftCheckは、Haskellの QuickCheckに触発されたSwift用のプロパティベーステストライブラリです。ランダムな入力を生成し、プロパティが保持されることを検証します。

**設定**:
- 各プロパティテストは最低100回の反復を実行
- 各プロパティテストには、設計書のプロパティ番号を参照するコメントを付ける
- フォーマット: `// Feature: chatgpt-text-sender, Property 1: テキストとテンプレートの組み合わせ`

**例**:

```swift
import XCTest
import SwiftCheck
@testable import GPTTextSender

class TextProcessorPropertyTests: XCTestCase {
    // Feature: chatgpt-text-sender, Property 1: テキストとテンプレートの組み合わせ
    func testCombineTextWithTemplate() {
        property("Combined text follows template + newlines + text format") <- forAll { (text: String, template: String?) in
            let processor = TextProcessor()
            let result = processor.combineTextWithTemplate(
                text: text,
                template: template
            )
            
            let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
            
            if let template = template?.trimmingCharacters(in: .whitespacesAndNewlines),
               !template.isEmpty {
                return result == "\(template)\n\n\(trimmedText)"
            } else {
                return result == trimmedText
            }
        }.withSize(100)
    }
    
    // Feature: chatgpt-text-sender, Property 2: テキストフォーマットの保持
    func testPreserveTextFormatting() {
        property("Text formatting is preserved") <- forAll { (text: String) in
            let processor = TextProcessor()
            let result = processor.combineTextWithTemplate(
                text: text,
                template: nil
            )
            
            let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
            return result == trimmedText
        }.withSize(100)
    }
}
```

### ユニットテスト

ユニットテストは以下をカバーします：

1. **特定の例**:
   - メニューバーアイコンの表示
   - メニュー項目の存在確認
   - アラートメッセージの内容確認

2. **エッジケース**:
   - 空文字列の処理
   - 空白文字のみの文字列
   - 非常に長いテキスト
   - 特殊文字を含むテキスト

3. **統合ポイント**:
   - macOSサービスとの統合
   - ペーストボードとの統合
   - URLスキームの起動

**例**:

```swift
class AppStateTests: XCTestCase {
    func testEmptyTextShowsNotification() {
        let mockNotifier = MockNotificationService()
        let appState = AppState(notificationService: mockNotifier)
        
        appState.sendText("")
        
        XCTAssertTrue(mockNotifier.notificationShown)
        XCTAssertEqual(mockNotifier.lastTitle, "エラー")
        XCTAssertEqual(mockNotifier.lastMessage, "テキストが選択されていません")
    }
    
    func testWhitespaceOnlyTextShowsNotification() {
        let mockNotifier = MockNotificationService()
        let appState = AppState(notificationService: mockNotifier)
        
        appState.sendText("   \n\t  ")
        
        XCTAssertTrue(mockNotifier.notificationShown)
    }
}
```

### テストの実行

```bash
# すべてのテストを実行
swift test

# 特定のテストスイートを実行
swift test --filter TextProcessorPropertyTests

# カバレッジレポートを生成
swift test --enable-code-coverage
```

### モックとスタブ

テストでは、以下のコンポーネントをモック化します：

1. **KeyboardSimulator**: 実際のキーボードイベントを送信しない
2. **PasteboardHelper**: 実際のシステムペーストボードを使用しない
3. **NotificationService**: 実際の通知を表示しない
4. **NSWorkspace**: 実際のアプリケーションを起動しない

```swift
protocol NotificationService {
    func showNotification(title: String, message: String)
    func showAlert(title: String, message: String)
}

class MockNotificationService: NotificationService {
    var notificationShown = false
    var alertShown = false
    var lastTitle: String?
    var lastMessage: String?
    
    func showNotification(title: String, message: String) {
        notificationShown = true
        lastTitle = title
        lastMessage = message
    }
    
    func showAlert(title: String, message: String) {
        alertShown = true
        lastTitle = title
        lastMessage = message
    }
}
```

## セキュリティとプライバシー

### 必要な権限

1. **アクセシビリティ権限**
   - 目的: キーボードイベントのシミュレーション、テキスト選択イベントの監視
   - 要求タイミング: 初回のキーボードシミュレーション時、またはポップアップメニュー機能の有効化時
   - Info.plist設定: `NSAppleEventsUsageDescription`

2. **ペーストボードアクセス**
   - 目的: テキストのコピー
   - 制限: ユーザーアクションによって明示的にトリガーされた場合のみ

### プライバシー保護

- テキストはローカルでのみ処理され、外部サーバーに送信されない
- ペーストボードの内容は一時的にのみ使用され、保存されない
- ユーザー設定はUserDefaultsにローカル保存される
- ログには個人情報を含めない
- テキスト選択の監視は、選択範囲の座標のみを取得し、テキスト内容は明示的なユーザーアクション（送信ボタンクリック）時のみ読み取る
- ポップアップメニュー機能は、ユーザーが設定で無効化できる

### Info.plist設定

```xml
<key>NSAppleEventsUsageDescription</key>
<string>このアプリは、選択したテキストをChatGPTアプリに送信するために、キーボードイベントをシミュレートする必要があります。</string>

<key>NSServicesMenu</key>
<dict>
    <key>NSMenuItem</key>
    <dict>
        <key>default</key>
        <string>Send to ChatGPT</string>
    </dict>
    <key>NSMessage</key>
    <string>sendTextToChatGPT</string>
    <key>NSPortName</key>
    <string>GPTTextSender</string>
    <key>NSSendTypes</key>
    <array>
        <string>public.utf8-plain-text</string>
    </array>
</dict>
```

## パフォーマンス考慮事項

### 待機時間の最適化

PopClipの実装を参考に、以下の待機時間を使用します：

- ChatGPTアプリ起動後: 50ms
- Command+N実行後（新規チャット作成）: 800ms
- Command+V実行後（テキスト貼り付け）: 100ms

これらの値は、信頼性とレスポンスのバランスを取るために調整されています。

### メモリ使用量

- メニューバーアプリとして常駐するため、メモリフットプリントを最小限に保つ
- 大きなテキストの処理時も、一時的なメモリ使用のみ
- 不要なオブジェクトは適切に解放

### バックグラウンド動作

- メニューバーアイコンのみを表示し、Dockアイコンは非表示
- Info.plist設定: `LSUIElement = YES`

## 将来の拡張

### v2以降の機能

1. **設定UI**
   - プロンプトテンプレートの編集
   - チャットモードのデフォルト設定
   - キーボードショートカットのカスタマイズ
   - ポップアップメニューの表示位置のカスタマイズ

2. **複数テンプレート対応**
   - テンプレートのプリセット管理
   - テンプレートの切り替え
   - テンプレート変数のサポート
   - ポップアップメニューから複数テンプレートを選択

3. **他のLLMアプリ対応**
   - Gemini、Claudeなどのサポート
   - アプリごとの設定管理
   - ポップアップメニューから送信先を選択

4. **画像送信**
   - クリップボードの画像を送信
   - ファイルからの画像読み込み

5. **履歴機能**
   - 送信履歴の表示
   - 履歴からの再送信

6. **ポップアップメニューの拡張**
   - カスタマイズ可能なアクションボタン
   - アニメーション効果
   - テーマのカスタマイズ

## 実装の優先順位

### Phase 1: MVP（最小限の実装）
1. TextProcessor - テキストとテンプレートの組み合わせ
2. PasteboardHelper - ペーストボードアクセス
3. KeyboardSimulator - キーボードイベントのシミュレーション
4. ChatGPTSender - ChatGPTアプリへの送信ロジック
5. AppState - アプリケーション状態管理
6. MenuBarView - メニューバーUI
7. macOSサービスの統合

### Phase 2: エラーハンドリングと通知
1. エラー型の定義
2. 通知サービスの実装
3. アラートダイアログの実装
4. エラーログの実装

### Phase 3: ポップアップメニュー機能
1. TextSelectionMonitor - テキスト選択イベントの監視
2. PopupMenuView - ポップアップメニューUI
3. PopupMenuViewModel - ポップアップメニューの状態管理
4. 設定の統合（有効/無効の切り替え）
5. アクセシビリティ権限の処理

### Phase 4: テスト
1. プロパティベーステストの実装
2. ユニットテストの実装
3. 統合テストの実装

### Phase 5: ポリッシュ
1. アイコンとUI の改善
2. パフォーマンスの最適化
3. ドキュメントの作成
