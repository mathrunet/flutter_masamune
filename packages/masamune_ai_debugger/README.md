<p align="center">
  <a href="https://mathru.net">
    <img width="240px" src="https://raw.githubusercontent.com/mathrunet/flutter_masamune/master/.github/images/icon.png" alt="Masamune logo" style="border-radius: 32px"s><br/>
  </a>
  <h1 align="center">Masamune AI Debugger</h1>
</p>

<p align="center">
  <a href="https://github.com/mathrunet">
    <img src="https://img.shields.io/static/v1?label=GitHub&message=Follow&logo=GitHub&color=333333&link=https://github.com/mathrunet" alt="Follow on GitHub" />
  </a>
  <a href="https://x.com/mathru">
    <img src="https://img.shields.io/static/v1?label=@mathru&message=Follow&logo=X&color=0F1419&link=https://x.com/mathru" alt="Follow on X" />
  </a>
  <a href="https://www.youtube.com/c/mathrunetchannel">
    <img src="https://img.shields.io/static/v1?label=YouTube&message=Follow&logo=YouTube&color=FF0000&link=https://www.youtube.com/c/mathrunetchannel" alt="Follow on YouTube" />
  </a>
  <a href="https://github.com/invertase/melos">
    <img src="https://img.shields.io/static/v1?label=maintained%20with&message=melos&color=FF1493&link=https://github.com/invertase/melos" alt="Maintained with Melos" />
  </a>
</p>

<p align="center">
  <a href="https://github.com/sponsors/mathrunet"><img src="https://img.shields.io/static/v1?label=Sponsor&message=%E2%9D%A4&logo=GitHub&color=ff69b4&link=https://github.com/sponsors/mathrunet" alt="GitHub Sponsor" /></a>
</p>

---

[[GitHub]](https://github.com/mathrunet) | [[YouTube]](https://www.youtube.com/c/mathrunetchannel) | [[Packages]](https://pub.dev/publishers/mathru.net/packages) | [[X]](https://x.com/mathru) | [[LinkedIn]](https://www.linkedin.com/in/mathrunet/) | [[mathru.net]](https://mathru.net)

---

Plug-in packages that add functionality to the Masamune Framework.

For more information about Masamune Framework, please click here.

[https://pub.dev/packages/masamune](https://pub.dev/packages/masamune)

# Usage

A floating UI will be added to the Debug build of the Masamune app that sends instructions, screenshots, and unhandled errors to SamuraiAI. Neither the UI nor the communication will be active in Release/Profile builds. The public controller's lifecycle, upload, send, incident, and log methods are also no-ops outside Debug builds.

```dart
import "package:masamune_ai_debugger/masamune_ai_debugger.dart";

final aiDebugger = AIDebuggerMasamuneAdapter(
  manualModel: AIDebugModel.sol,
  manualPermissionMode: AIDebugPermissionMode.bypassPermissions,
  errorModel: AIDebugModel.sol,
  errorPermissionMode: AIDebugPermissionMode.bypassPermissions,
  performanceModel: AIDebugModel.sol,
  performancePermissionMode: AIDebugPermissionMode.bypassPermissions,
  modelLoadTimeout: const Duration(seconds: 5),
  indicatorTimeout: const Duration(seconds: 10),
);

void main() {
  runMasamuneApp(
    (ref) => MasamuneApp(
      masamuneAdapters: [aiDebugger],
      home: const MyHomePage(),
    ),
    masamuneAdapters: [aiDebugger],
  );
}
```

Create one adapter instance and pass that same instance to both `MasamuneApp` and `runMasamuneApp`. `projectId` is read from `MASAMUNE_AI_DEBUGGER_PROJECT_ID` by default. You can still pass it directly to the constructor when using a custom integration.

Do not embed the connection target and API key in the source code; specify them during debug startup.

```bash
flutter run \
  --dart-define=MASAMUNE_AI_DEBUGGER_PROJECT_ID=Users-mathru-Documents-github-myapp \
  --dart-define=MASAMUNE_AI_DEBUGGER_ENDPOINT=https://your-tailnet-host/__samurai \
  --dart-define=MASAMUNE_AI_DEBUGGER_API_KEY=your-key \
  --dart-define=MASAMUNE_AI_DEBUGGER_ACCOUNTS=admin@example.com:pass1,user@example.com:pass2
```

`MASAMUNE_AI_DEBUGGER_ACCOUNTS` is optional. When set, the debug login panel
replaces the email/password text fields with a list of selectable IDs so an AI
operator never has to type credentials. Passwords are resolved internally and
never shown in the UI. The format is `id1:pass1,id2:pass2` and each entry is
split on the first colon so passwords may contain colons. When the value is
empty or unset, the panel keeps the traditional email/password form.

`MASAMUNE_AI_DEBUGGER_ACCOUNTS` は省略可能です。値を設定すると、デバッグ
ログインパネルはメール・パスワード入力欄の代わりに選択可能なID一覧を表示し、
AIオペレーターが機密情報を入力する必要をなくします。パスワードは内部で
解決されUIには一切表示されません。形式は`id1:pass1,id2:pass2`で、各エントリは
最初のコロンで分割されるためパスワードにコロンを含めることが可能です。
未設定または空の場合は従来のメール・パスワード入力式パネルになります。

APIキーは SamuraiAI の Settings で作成します。Debug APK/IPAにも値は含まれるため、配布せず、不要になったキーは無効化してください。スクリーンショットは手動操作時、未処理エラー検出時、性能閾値超過時だけ送信されます。

`projectId` / `endpoint` / `apiKey` をコンストラクタで省略すると、上記の dart-define が読み込まれます。既定の SamuraiAI コールバックを利用する場合は3つの値が必要です。明示的なコンストラクタ引数は dart-define より優先されます。

フローティングアイコンはタップするとそのまま開き、長押しすると現在画面のスクリーンショットを撮影してから開きます。

## Authentication observations for shared automation

`authSnapshot` is an optional **read-only** callback. `authListenable` notifies the
overlay when authentication or startup changes, even while the panel is closed.
The application owns and disposes the listenable. Existing `login`, `logout`,
`anonymousLogin`, and `isLoggedIn` callbacks remain compatible.

```dart
final aiDebugger = AIDebuggerMasamuneAdapter(
  authListenable: authDiagnostics,
  authSnapshot: () => AIDebugAuthSnapshot(
    state: authDiagnostics.state,
    restoreState: authDiagnostics.restoreState,
    bootState: authDiagnostics.bootState,
    identity: authDiagnostics.opaqueUserIdentity,
    loginCount: authDiagnostics.signInAttemptCount,
  ),
  // Keep the existing login/logout/isLoggedIn callbacks here.
);
```

Here `authDiagnostics` is application-owned instrumentation around the **real**
authentication and startup operations. Set restoration to `completed` only after
the actual restore future succeeds; do not infer it from a visible screen or a
signed-in flag. `identity` must be a stable non-secret opaque token derived from
the actual authenticated user ID, never the selected debug account, email,
password, or token. Count **all** explicit sign-in attempts since process startup
in `loginCount`, including automatic sign-in and failed attempts, excluding the
restore operation itself. Leave `loginCount` null when that guarantee is absent.

In debug builds only, independent semantics identifiers expose single labels:

| Identifier suffix after `ai_debugger_auth_` | Label |
| --- | --- |
| `schema_version` | `1` |
| `state` | `unknown`, `initializing`, `authenticated`, `unauthenticated`, `error` |
| `identity` | Real opaque user identity, `none` when unauthenticated, or `unsupported` |
| `restore_state` | `unsupported`, `pending`, `running`, `completed`, `failed` |
| `boot_state` | `initializing`, `ready`, `error` |
| `boot_id` | SDK-generated ID stable within a Dart isolate |
| `login_count` | Application-wide sign-in attempt count, or `unsupported` |

These observations remain accessible with the panel closed. Missing callbacks
produce `unknown`/`unsupported`, not successful restoration. Hot restart also
changes `boot_id`, so automation must record an actual process stop/start rather
than use this ID alone as proof of a cold restart. Verify persistence by comparing
the real identity before/after that restart, requiring a new boot ID, completed
restoration, ready startup, and a zero post-restart login count. Do not log in or
clear application data during the verification interval.

For credential-free account selection, configure `AIDebugAccount` with an optional
unique `alias` matching `[A-Za-z0-9][A-Za-z0-9_-]{0,63}`. It replaces the displayed
email/ID and exposes `ai_debugger_auth_account_<alias>`; the original ID and password
still go only to the login callback. Accounts without an alias expose stable slot IDs
`account_0`, `account_1`, and so on in their current list order. Shared automation can
refer to these slots without copying account IDs or credentials into project config.
Keep the account order stable when using slot IDs. Invalid or duplicate explicit
aliases do not receive automation identifiers.

Automation opens `ai_debugger_open`, then taps `ai_debugger_auth_login` to reveal
the account list. When signed in, that button becomes `ai_debugger_auth_logout`
and signs out directly. `ai_debugger_close` closes any panel. The floating button stays while a panel is
open, but its identifier is then `ai_debugger_toggle`. Observation never
performs login, logout, credential restoration, or account selection.

## デバッグ認証・デバッグ課金・デバッグカメラ

認証用の3コールバックをすべて指定すると、AI指示欄の上にログイン／ログアウトボタンが表示されます。
さらに`anonymousLogin`を指定すると、認証情報入力フォームに匿名ログインボタンが表示されます。
課金用の4コールバックをすべて指定すると、同じ行に課金管理ボタンが表示されます。これらのUIと
コールバックは他のAIデバッガー機能と同様にDebugビルドでのみ有効です。

`AIDebugPurchaseProduct`はAIデバッガー専用の軽量な商品型です。`masamune_purchase`には依存しないため、
アプリ側でIDを実際の`PurchaseProduct`へ変換してください。

```dart
const debugProducts = [
  AIDebugPurchaseProduct(id: "premium_monthly", label: "プレミアム（月額）"),
  AIDebugPurchaseProduct(id: "premium_yearly", label: "プレミアム（年額）"),
];

final purchaseProductsById = <String, PurchaseProduct>{
  monthlyProduct.productId: monthlyProduct,
  yearlyProduct.productId: yearlyProduct,
};

final aiDebugger = AIDebuggerMasamuneAdapter(
  login: (email, password) => appAuth.signIn(
    EmailAndPasswordAuthQuery.signIn(
      email: email,
      password: password,
    ),
  ),
  anonymousLogin: () => appAuth.signIn(AnonymouslyAuthQuery.signIn()),
  logout: appAuth.signOut,
  isLoggedIn: () => appAuth.isSignedIn,
  purchaseProducts: () => debugProducts,
  purchase: (item) => debugPurchase.forcePurchase(
    purchaseProductsById[item.id]!,
  ),
  cancelPurchase: (item) => debugPurchase.forceCancel(
    purchaseProductsById[item.id]!,
  ),
  isPurchased: (item) => debugPurchase.isPurchased(
    purchaseProductsById[item.id]!,
  ),
);
```

ログイン／ログアウト／課金／解約後は、それぞれ同期getterの`isLoggedIn`／`isPurchased`が再評価され、
UIへ即座に反映されます。コールバック内で実際のストア購入や解約を行うのではなく、アプリのデバッグ用
状態を切り替える実装を渡してください。

### デバッグカメラ画像

カメラ用の4コールバックをすべて指定すると、AI Debuggerからカメラのデバッグ画像を
選択・解除できます。画像そのものはAI Debuggerへ渡さず、軽量な
`AIDebugCameraPicture`のIDをアプリ側で`ImageProvider`へ変換します。
テスト画像はFlutter assetとしてアプリへ同梱しておくと、ネットワークや端末ギャラリーに
依存せず、Maestroから決定的に選択できます。

```dart
const debugCameraPictures = [
  AIDebugCameraPicture(id: "receipt", label: "レシート"),
  AIDebugCameraPicture(id: "identity_card", label: "本人確認書類"),
];

const debugCameraProviders = <String, ImageProvider>{
  "receipt": AssetImage("assets/debug/receipt.png"),
  "identity_card": AssetImage("assets/debug/identity_card.png"),
};

String? activeDebugCameraPictureId;

final aiDebugger = AIDebuggerMasamuneAdapter(
  cameraPictures: () => debugCameraPictures,
  setCameraPicture: (picture) {
    camera.setDebugPicture(debugCameraProviders[picture.id]!);
    activeDebugCameraPictureId = picture.id;
  },
  unsetCameraPicture: () {
    camera.unsetDebugPicture();
    activeDebugCameraPictureId = null;
  },
  isCameraPictureSet: (picture) =>
      activeDebugCameraPictureId == picture.id,
);
```

画像assetはアプリの`pubspec.yaml`へ登録してください。対象の`Camera`が作り直された場合は、
`activeDebugCameraPictureId`も同時に`null`へ戻してください。

MaestroではOSの画像ピッカーを開かず、次のように固定Semanticsラベルと候補名を操作します。

```yaml
- tapOn: "AI Debuggerを開く"
- tapOn: "AIデバッガーカメラ管理"
- tapOn: "デバッグカメラ 画像選択"
- tapOn: "レシート"
- tapOn: "デバッグカメラ画像設定実行"
# カメラを使うテストを実行
- tapOn: "AI Debuggerを開く"
- tapOn: "AIデバッガーカメラ管理"
- tapOn: "カメラ画像解除 receipt"
```

`masamune_picker`を利用することもできますが、モバイルではOSのメディアピッカーが開き、
OS・バージョンごとの要素指定や権限処理が必要になります。任意画像を手動で試す用途には適しますが、
Maestroの標準E2Eフローには上記のassetプリセット方式を推奨します。

Maestroからは次の固定Semanticsラベルを利用できます。

- `AI Debuggerを開く`（パネルを開いている間は`AI Debuggerを折りたたむ`）
- `AIデバッガー指示入力`
- `AIデバッガー認証`
- `デバッグログイン メールアドレス`
- `デバッグログイン パスワード`
- `デバッグログイン実行`
- `デバッグ匿名ログイン実行`
- `AIデバッガー課金管理`
- `デバッグ課金 商品選択`
- `デバッグ強制課金実行`
- `課金解除 <商品ID>`
- `AIデバッガーカメラ管理`
- `デバッグカメラ 画像選択`
- `デバッグカメラ画像設定実行`
- `カメラ画像解除 <画像ID>`
- `AI入力へ戻る`

Maestroの`pressKey`は修飾キー付きショートカットを送信できないため、フォームを直接開くショートカットは
提供していません。固定Semanticsラベルを`tapOn`／`inputText`で操作してください。

メッセージフォーム下部のMode／Modelボタンでは、次に手動送信するセッションの
`plan / bypassPermissions`と`luna / terra / sol / astra`を選択できます。
設定ボタンでは、未処理エラー時と計測超過時のMode／Model、およびモデル読込と
インジケーターの超過判定時間を個別に設定できます。これらの値は端末内へ保存され、
同じproject IDの次回起動時に復元されます。

手動送信と未処理エラー／性能閾値超過の自動送信には、現在のWidget構成が
Debugビルド内で自動的に添付されます。ページ名、ルート、調査に必要な状態値も
渡す場合は`contextProvider`を指定してください。providerは送信の直前に呼ばれるため、
その時点の状態を返します。

```dart
final aiDebugger = AIDebuggerMasamuneAdapter(
  contextProvider: () => AIDebugContextSnapshot(
    pageName: "CheckoutPage",
    route: "/checkout",
    values: {
      "cartCount": cartController.items.length,
      "isSubmitting": cartController.isSubmitting,
    },
  ),
);
```

`values`にはAIの調査に必要なJSON互換値だけを明示してください。任意のローカル変数を
自動収集する機能ではありません。token、API key、password、secretなどのキーと、
メールアドレスを含む文字列は送信前に秘匿され、ツリー・値の深さ、件数、文字数にも
上限が適用されます。独自AI providerの既存callbackシグネチャは変わらず、callback内では
`controller.currentContext`から、その送信に対応するスナップショットを参照できます。

## Panel

The panel follows the design of the AI debugger of SamuraiAI: the project of the run (read
from the default SamuraiAI registration), the provider selector, the instruction input, the
attached screenshots and a bottom bar with the screenshot and voice buttons, the request type,
the permission mode, the model and the send button. The request type button cycles through
"不具合修正" (sent as is), "要件修正" (prepends `/dev:kiwame:edit`) and "基準改善" (prepends
`/dev:kiwame:improve`).

## Execution provider selection

Configure string candidates for the provider selector of the panel and the settings
dialog:

```dart
final aiDebugger = AIDebuggerMasamuneAdapter(
  providers: const ["codex", "claude", "gemini"],
  initialProvider: "codex",
);
```

The selection applies to manual requests, error incidents, and performance
incidents, and is persisted per project on the device. Choose **自動** to let the
backend select the provider. By default, `providers` is
`const ["codex", "claude", "gemini"]`; pass `const []` to hide the
selector and preserve automatic selection. Blank candidates and duplicates are
removed. A non-null `initialProvider` must match a configured candidate.
If a saved candidate is removed, the selection falls back to `initialProvider`
or automatic selection. Existing settings without a provider use the initial
selection; an explicitly saved automatic selection remains automatic.

Candidates are strings, so custom integrations can supply their own identifiers.
The backend must support the selected identifier. SamuraiAI must include the
app-debug provider forwarding update for the selection to control execution.
Custom callbacks keep their existing signatures and can read
`controller.currentProvider` to obtain the selection captured for that request,
including during concurrent requests. A null value means automatic selection.

## Real-time voice input

The instruction field can be dictated with a microphone button. Speech is
transcribed in real time by the provider selected in SamuraiAI: Google Cloud
Vertex AI Live (`gemini-3.5-transcribe-live`, the default) or OpenAI Realtime
transcription (`gpt-live-transcribe`); interim text is shown faintly under the field and
each committed sentence is inserted at the cursor (a half-width space is added
only between adjacent ASCII words).
The button's accessibility label is fixed to `AI debugger voice input`
(`kAIDebugVoiceInputLabel`), the same as the Whisker implementation.

SamuraiAI issues the connection with
`POST /api/app-debug/runs/{runId}/speech-token` (authenticated with the same
`x-api-key`); its `provider` decides the protocol. Register the Vertex AI
service account or the OpenAI API key in SamuraiAI under
**Settings → Voice input**. Without it, the overlay shows where to register it.

### Vertex AI (`provider: "vertex"`)

- The app connects to the `/ws/speech-live` relay of SamuraiAI with the
  single-use ticket in the URL, and the relay sets up Vertex AI.
- Audio is sent as 16 kHz mono PCM16 `realtimeInput` messages, only around
  speech (300 ms before it and up to 2 seconds of silence after it), and
  `audioStreamEnd` is sent on stop. Vertex AI detects the turns itself.
- In `SMART` mode the session text is shown as the interim text and committed
  on stop; in `VERBATIM` mode each turn is committed at once. Sentences that
  generative recognizers make up from noise (such as video outros) are
  removed when they stand alone.
- Errors from the relay (`{"error": {"code", "message"}}`) are shown with
  their code.

### OpenAI (`provider: "openai"`)

The app connects to OpenAI directly with the single-use key in the WebSocket
subprotocols; audio never passes through SamuraiAI.

- Audio is captured as 24 kHz mono PCM16 (the rate is taken from the token)
  and sent every 100 ms with `input_audio_buffer.append`. Up to 15 seconds of
  audio captured while connecting is buffered and sent once connected.
- The model has no server-side VAD, so the client ends a turn with
  `input_audio_buffer.commit` after speech followed by silence
  (`client.commitSilenceMs`, 700 ms by default). Chunks quieter than
  `client.noiseGateDb` are sent as silence.
- `client.replacements` (reading to spelling, e.g. `フラッター` to `Flutter`)
  are applied to interim and committed text.
- Recording stops automatically when the text does not change for
  `client.autoStopSilenceSec` seconds (5 by default, `0` disables it). On
  stop the remaining audio and the last turn are sent, and the outstanding
  transcripts are awaited for up to 3 seconds.

The feature is compiled in only for development builds. Without the flags
below, the app contains no recording code, no `RECORD_AUDIO` permission, no
`NSMicrophoneUsageDescription`, and no microphone API symbols, and the button
is not shown. Release builds never show the overlay regardless of the flags.

### Development build

```bash
FLUTTER_XCODE_MASAMUNE_AI_DEBUGGER_VOICE=YES flutter run \
  --dart-define=MASAMUNE_AI_DEBUGGER_VOICE=true \
  --dart-define=MASAMUNE_AI_DEBUGGER_PROJECT_ID=... \
  --dart-define=MASAMUNE_AI_DEBUGGER_ENDPOINT=... \
  --dart-define=MASAMUNE_AI_DEBUGGER_API_KEY=...
```

- `--dart-define=MASAMUNE_AI_DEBUGGER_VOICE=true` enables the Dart code
  (`kAIDebugVoiceEnabled`) and, on Android, the native recorder and the
  `RECORD_AUDIO` permission. No other Android setup is needed.
- `FLUTTER_XCODE_MASAMUNE_AI_DEBUGGER_VOICE=YES` is passed by Flutter to Xcode
  as the `MASAMUNE_AI_DEBUGGER_VOICE=YES` build setting, which compiles the iOS
  recorder (`AVAudioEngine`). When building from Xcode directly, set the
  `MASAMUNE_AI_DEBUGGER_VOICE` build setting instead.

Both are required on iOS. The microphone permission is requested the first
time the button is pressed.

### iOS: microphone usage description

Add a Run Script build phase to the **Runner** target (after
"Copy Bundle Resources") so that `NSMicrophoneUsageDescription` is added to
the built `Info.plist` only when `MASAMUNE_AI_DEBUGGER_VOICE=YES`:

```sh
/bin/sh "${SRCROOT}/.symlinks/plugins/masamune_ai_debugger/ios/scripts/ai_debugger_microphone_usage.sh"
```

- Input Files: `$(TARGET_BUILD_DIR)/$(INFOPLIST_PATH)`
- Output Files: `$(DERIVED_FILE_DIR)/masamune_ai_debugger_microphone_usage.stamp`
- Uncheck "Based on dependency analysis" (always out of date).

Do not list the `Info.plist` as an output file (Xcode fails with
"Multiple commands produce"), and do not use Info.plist preprocessing, which
breaks `//` in URLs. A usage description defined by the app itself is never
changed. Set `MASAMUNE_AI_DEBUGGER_MICROPHONE_USAGE` to customize the text.

The iOS implementation is distributed with CocoaPods. Apps that use Swift
Package Manager fall back to CocoaPods for this plugin.

### Web and desktop

The voice input is available only on Android and iOS. On other platforms the
button is not shown, and the Web build does not import `dart:io`.

## Custom AI provider

SamuraiAI is the default provider. To connect another AI or backend, pass callbacks for each API operation. Custom callbacks receive semantic values instead of SamuraiAI-specific URLs or JSON payloads, so `endpoint` and `apiKey` are not required when all callbacks are supplied.

```dart
final customDebugger = AIDebuggerMasamuneAdapter(
  projectId: "my-project",
  registerRun: myRegisterRun,
  heartbeat: myHeartbeat,
  endRun: myEndRun,
  uploadScreenshot: myUploadScreenshot,
  sendRequest: mySendRequest,
  reportIncident: myReportIncident,
  uploadEvents: myUploadEvents,
);
```

The callback typedefs are `AIDebugRegisterRunCallback`, `AIDebugHeartbeatCallback`, `AIDebugEndRunCallback`, `AIDebugUploadScreenshotCallback`, `AIDebugSendRequestCallback`, `AIDebugReportIncidentCallback`, and `AIDebugUploadEventsCallback`. To receive the selected model and permission mode, use `configuredSendRequest` (`AIDebugConfiguredSendRequestCallback`) and `configuredReportIncident` (`AIDebugConfiguredReportIncidentCallback`). The legacy callbacks remain available for integrations that do not use session settings. The corresponding `AIDebuggerMasamuneAdapter.default*` static functions expose the default SamuraiAI implementations. The existing `post` callback remains available for replacing only the low-level HTTP transport used by those defaults.

`upload()` returns the provider-specific screenshot identifier, not a URL. `AIDebugHttpException` represents a non-2xx response returned by the AI debug API; connection and transport failures may use other exception types.

例外と性能閾値超過による自動incidentには、セッションの過剰生成を防ぐセーフティが適用されます。
同じ種別・メッセージのincidentは、同じアプリ起動中には最初の1回だけ送信します。
内容が異なるincidentも1秒以内に連続した場合は最初の1回だけを送信し、残りは破棄します。
手動で送信したAI Debuggerリクエストはこの制限の対象外です。

## 遅延の自動検出

Debugビルドでは、既存の `LoggerAdapter` のperformance traceを使って次を自動計測します。

- MasamuneのDocument／Collectionモデルの `load`・`reload`・`next`（既定5秒）
- `Future.showIndicator` 経由のインジケーター表示（既定10秒）
- `MeasuredCircularProgressIndicator` / `MeasuredLinearProgressIndicator` の表示時間（既定10秒）

処理が終わらなくても閾値へ達した時点で、現在画面と直近ログをperformance incidentとして送信し、SamuraiAIにbypassPermissionsモード（既定）の調査・修正セッションを作成します。同一処理はアプリ起動中の重複排除と時間当たり上限の対象です。閾値以下で完了した処理は `duration_ms` の通常ログだけを送ります。

Widgetツリーへ待機表示を直接配置する場合は、固定かつ機密情報を含まない`traceName`を付けた
`MeasuredCircularProgressIndicator`または`MeasuredLinearProgressIndicator`を使用してください。
常設の進捗率表示は標準ProgressIndicatorを使い、すでに計測済みの`showIndicator`へ計測版を渡して
二重計測してはいけません。閾値に `Duration.zero` を指定すると、そのカテゴリの自動incidentを無効化できます。

## 想定内／想定外エラーのcatchと報告

自動で設定される `runZonedGuarded`・`FlutterError.onError`・`PlatformDispatcher.onError` の3つは、いずれも
**誰にもハンドリングされなかった例外**専用のフックです。Dartの仕様上 `try-catch` でキャッチされた例外は
これらに一切到達しないため、握り潰すとAI Debuggerからは完全に不可視になります。

想定内エラーは型付きの `on XxxException catch` で個別に処理し、そのtryの最後に想定外エラー用の型指定なしcatchを置きます。型指定なしcatchで処理を継続する場合は `Logger.error` で明示的に報告してください。アプリテンプレートが生成する `appLogger` を使えば `ref` や `BuildContext` なしでどこからでも呼び出せます。

```dart
try {
  await something();
} on ValidationException catch (e) {
  handleValidationError(e);
} catch (e, stackTrace) {
  await appLogger.error(e, stackTrace);
  handleUnexpectedError();
}
```

これによりスクリーンショットとスタックトレース付きの `exception` incidentが送信されます。
`LoggerAdapter` が一つも設定されていない場合は何もしないため、想定外エラーを処理する際に常に呼び出しても安全です。

`masamune_lints` の `masamune_expected_error_should_have_unexpected_catch` が最終catchの不足を、`masamune_caught_error_should_report` が想定外エラーの報告漏れを警告します。`rethrow` や `throw` で伝播させている場合はグローバルハンドラーが報告するため対象外です。同じエラーをローカル報告してから再送出すると二重報告になるため避けてください。

lintはエラーの業務上の意味を推論しません。想定内エラーは型付きcatchで明示し、型なしcatch内の型判定で振り分けないでください。

握り潰した例外をincident化せずパンくずログ（severity `error`）だけに留めたい場合は
`reportHandledErrors` に `false` を指定します。

```dart
AIDebuggerMasamuneAdapter(
  reportHandledErrors: false,
);
```


# GitHub Sponsors

Sponsors are always welcome. Thank you for your support!

[https://github.com/sponsors/mathrunet](https://github.com/sponsors/mathrunet)
