part of '/masamune_ai_debugger.dart';

// Stable across adapter/overlay recreation, different in a new Dart isolate.
final _authBootId =
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-'
    '${math.Random.secure().nextInt(1 << 32).toRadixString(36)}';

enum _AIDebugRequestType {
  bugFix,
  requirementsEdit,
}

enum _AIDebugPanelView {
  prompt,
  login,
  purchase,
  camera,
}

class _AIDebugOverlay extends StatefulWidget {
  const _AIDebugOverlay({
    required this.controller,
    required this.maxScreenshots,
    required this.accounts,
    required this.login,
    required this.anonymousLogin,
    required this.logout,
    required this.isLoggedIn,
    required this.authSnapshot,
    required this.authListenable,
    required this.purchaseProducts,
    required this.purchase,
    required this.cancelPurchase,
    required this.isPurchased,
    required this.cameraPictures,
    required this.setCameraPicture,
    required this.unsetCameraPicture,
    required this.isCameraPictureSet,
    required this.child,
  });

  final AIDebugController controller;
  final int maxScreenshots;
  final List<AIDebugAccount> accounts;
  final AIDebugLoginCallback? login;
  final AIDebugAnonymousLoginCallback? anonymousLogin;
  final AIDebugLogoutCallback? logout;
  final AIDebugIsLoggedInCallback? isLoggedIn;
  final AIDebugAuthSnapshotCallback? authSnapshot;
  final Listenable? authListenable;
  final AIDebugPurchaseProductsCallback? purchaseProducts;
  final AIDebugPurchaseCallback? purchase;
  final AIDebugCancelPurchaseCallback? cancelPurchase;
  final AIDebugIsPurchasedCallback? isPurchased;
  final AIDebugCameraPicturesCallback? cameraPictures;
  final AIDebugSetCameraPictureCallback? setCameraPicture;
  final AIDebugUnsetCameraPictureCallback? unsetCameraPicture;
  final AIDebugIsCameraPictureSetCallback? isCameraPictureSet;
  final Widget child;

  @override
  State<_AIDebugOverlay> createState() => _AIDebugOverlayState();
}

class _AIDebugOverlayState extends State<_AIDebugOverlay>
    with WidgetsBindingObserver {
  final _boundaryKey = GlobalKey();
  final _textController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _modelTimeoutController = TextEditingController();
  final _indicatorTimeoutController = TextEditingController();
  late final void Function(String kind, String sessionId)
      _incidentSessionCreated = _showIncidentSessionCreated;
  late final String? Function() _widgetTreeCapture = _captureWidgetTree;
  final List<Uint8List> _screenshots = [];
  Offset _position = const Offset(16, 80);
  bool _expanded = false;
  bool _hidden = false;
  bool _sending = false;
  bool _debugOperationRunning = false;
  bool _settingsOpen = false;
  bool _loggedIn = false;
  bool _loginStateKnown = false;
  _AIDebugPanelView _panelView = _AIDebugPanelView.prompt;
  _AIDebugRequestType _requestType = _AIDebugRequestType.bugFix;
  List<AIDebugPurchaseProduct> _purchaseProducts = const [];
  Set<String> _purchasedProductIds = const {};
  AIDebugPurchaseProduct? _selectedPurchaseProduct;
  List<AIDebugCameraPicture> _cameraPictures = const [];
  AIDebugCameraPicture? _activeCameraPicture;
  AIDebugCameraPicture? _selectedCameraPicture;
  String? _status;
  String? _debugOperationError;
  String? _incidentNotification;
  String? _settingsError;
  Uint8List? _preview;
  Timer? _incidentNotificationTimer;
  AIDebugVoiceSession? _voiceSession;
  AIDebugVoiceState _voiceState = AIDebugVoiceState.idle;
  String _voicePartial = "";
  late AIDebugSettings _settings;
  late AIDebugSettings _draftSettings;

  @override
  void initState() {
    super.initState();
    _settings = widget.controller.settings;
    _draftSettings = _settings;
    _settingsError = null;
    _readLoginState();
    widget.authListenable?.addListener(_authChanged);
    WidgetsBinding.instance.addObserver(this);
    widget.controller.attachCapture(_capture);
    widget.controller._attachWidgetTree(_widgetTreeCapture);
    widget.controller._attachIncidentSessionCreated(_incidentSessionCreated);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(widget.controller.loadSettings().then((settings) {
        if (mounted) setState(() => _settings = settings);
      }));
      unawaited(widget.controller.resume().catchError((Object error) {
        if (mounted) setState(() => _status = error.toString());
      }));
    });
  }

  void _authChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant _AIDebugOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.authListenable != widget.authListenable) {
      oldWidget.authListenable?.removeListener(_authChanged);
      widget.authListenable?.addListener(_authChanged);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(widget.controller.resume().catchError((Object error) {
        if (mounted) setState(() => _status = error.toString());
      }));
    } else if (state == AppLifecycleState.detached) {
      unawaited(widget.controller.end());
    } else {
      widget.controller.pause();
    }
  }

  @override
  void dispose() {
    widget.authListenable?.removeListener(_authChanged);
    WidgetsBinding.instance.removeObserver(this);
    widget.controller._detachIncidentSessionCreated(_incidentSessionCreated);
    widget.controller._detachWidgetTree(_widgetTreeCapture);
    _incidentNotificationTimer?.cancel();
    _cancelVoice();
    unawaited(widget.controller.end());
    _textController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _modelTimeoutController.dispose();
    _indicatorTimeoutController.dispose();
    super.dispose();
  }

  bool get _hasAuthentication =>
      widget.login != null &&
      widget.logout != null &&
      widget.isLoggedIn != null;

  bool get _hasPurchase =>
      widget.purchaseProducts != null &&
      widget.purchase != null &&
      widget.cancelPurchase != null &&
      widget.isPurchased != null;

  bool get _hasCamera =>
      widget.cameraPictures != null &&
      widget.setCameraPicture != null &&
      widget.unsetCameraPicture != null &&
      widget.isCameraPictureSet != null;

  bool _readLoginState() {
    if (!_hasAuthentication) return true;
    try {
      _loggedIn = widget.isLoggedIn!();
      _loginStateKnown = true;
      return true;
    } catch (error) {
      _loginStateKnown = false;
      _debugOperationError = error.toString();
      return false;
    }
  }

  Future<void> _openAuthentication() async {
    if (_debugOperationRunning) return;
    final stateRead = _readLoginState();
    if (!stateRead) {
      setState(() => _panelView = _AIDebugPanelView.login);
      return;
    }
    if (!_loggedIn) {
      setState(() {
        _debugOperationError = null;
        _panelView = _AIDebugPanelView.login;
      });
      return;
    }
    setState(() {
      _debugOperationRunning = true;
      _debugOperationError = null;
    });
    try {
      await widget.logout!();
      _readLoginState();
    } catch (error) {
      _debugOperationError = error.toString();
    } finally {
      if (mounted) setState(() => _debugOperationRunning = false);
    }
  }

  Future<void> _performLogin() async {
    if (_debugOperationRunning) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _debugOperationError = "メールアドレスとパスワードを入力してください");
      return;
    }
    setState(() {
      _debugOperationRunning = true;
      _debugOperationError = null;
    });
    try {
      await widget.login!(email, password);
      final stateRead = _readLoginState();
      if (!mounted) return;
      if (stateRead && _loggedIn) {
        _passwordController.clear();
        setState(() => _panelView = _AIDebugPanelView.prompt);
      } else if (stateRead) {
        setState(() => _debugOperationError = "ログイン状態を確認できませんでした");
      }
    } catch (error) {
      if (mounted) setState(() => _debugOperationError = error.toString());
    } finally {
      if (mounted) setState(() => _debugOperationRunning = false);
    }
  }

  Future<void> _performAccountLogin(AIDebugAccount account) async {
    if (_debugOperationRunning || widget.login == null) return;
    setState(() {
      _debugOperationRunning = true;
      _debugOperationError = null;
    });
    try {
      await widget.login!(account.id, account.password);
      final stateRead = _readLoginState();
      if (!mounted) return;
      if (stateRead && _loggedIn) {
        setState(() => _panelView = _AIDebugPanelView.prompt);
      } else if (stateRead) {
        setState(() => _debugOperationError = "ログイン状態を確認できませんでした");
      }
    } catch (error) {
      if (mounted) setState(() => _debugOperationError = error.toString());
    } finally {
      if (mounted) setState(() => _debugOperationRunning = false);
    }
  }

  Future<void> _performAnonymousLogin() async {
    if (_debugOperationRunning || widget.anonymousLogin == null) return;
    setState(() {
      _debugOperationRunning = true;
      _debugOperationError = null;
    });
    try {
      await widget.anonymousLogin!();
      final stateRead = _readLoginState();
      if (!mounted) return;
      if (stateRead && _loggedIn) {
        _passwordController.clear();
        setState(() => _panelView = _AIDebugPanelView.prompt);
      } else if (stateRead) {
        setState(() => _debugOperationError = "ログイン状態を確認できませんでした");
      }
    } catch (error) {
      if (mounted) setState(() => _debugOperationError = error.toString());
    } finally {
      if (mounted) setState(() => _debugOperationRunning = false);
    }
  }

  void _refreshPurchaseState() {
    final products = widget.purchaseProducts!();
    final productIds = <String>{};
    for (final product in products) {
      if (!productIds.add(product.id)) {
        throw StateError("課金商品IDが重複しています: ${product.id}");
      }
    }
    final purchasedIds = <String>{};
    for (final product in products) {
      if (widget.isPurchased!(product)) purchasedIds.add(product.id);
    }
    _purchaseProducts = products;
    _purchasedProductIds = purchasedIds;
    final available = products
        .where((product) => !purchasedIds.contains(product.id))
        .toList();
    _selectedPurchaseProduct = available.contains(_selectedPurchaseProduct)
        ? _selectedPurchaseProduct
        : available.firstOrNull;
  }

  void _openPurchase() {
    setState(() {
      _debugOperationError = null;
      _panelView = _AIDebugPanelView.purchase;
    });
    try {
      _refreshPurchaseState();
    } catch (error) {
      setState(() => _debugOperationError = error.toString());
    }
  }

  Future<void> _performPurchase() async {
    final product = _selectedPurchaseProduct;
    if (product == null || _debugOperationRunning) return;
    await _runPurchaseOperation(() => widget.purchase!(product));
  }

  Future<void> _performCancelPurchase(AIDebugPurchaseProduct product) async {
    if (_debugOperationRunning) return;
    await _runPurchaseOperation(() => widget.cancelPurchase!(product));
  }

  Future<void> _runPurchaseOperation(
      FutureOr<void> Function() operation) async {
    setState(() {
      _debugOperationRunning = true;
      _debugOperationError = null;
    });
    try {
      await operation();
      _refreshPurchaseState();
    } catch (error) {
      _debugOperationError = error.toString();
    } finally {
      if (mounted) setState(() => _debugOperationRunning = false);
    }
  }

  void _refreshCameraState() {
    final pictures = widget.cameraPictures!();
    final pictureIds = <String>{};
    for (final picture in pictures) {
      if (!pictureIds.add(picture.id)) {
        throw StateError("カメラ画像IDが重複しています: ${picture.id}");
      }
    }
    final active = pictures
        .where((picture) => widget.isCameraPictureSet!(picture))
        .toList();
    if (active.length > 1) {
      throw StateError("設定中のカメラ画像が複数あります。");
    }
    _cameraPictures = pictures;
    _activeCameraPicture = active.firstOrNull;
    final available =
        pictures.where((picture) => picture != _activeCameraPicture).toList();
    _selectedCameraPicture = available.contains(_selectedCameraPicture)
        ? _selectedCameraPicture
        : available.firstOrNull;
  }

  void _openCamera() {
    setState(() {
      _debugOperationError = null;
      _panelView = _AIDebugPanelView.camera;
    });
    try {
      _refreshCameraState();
    } catch (error) {
      setState(() => _debugOperationError = error.toString());
    }
  }

  Future<void> _performSetCameraPicture() async {
    final picture = _selectedCameraPicture;
    if (picture == null || _debugOperationRunning) return;
    await _runCameraOperation(() => widget.setCameraPicture!(picture));
  }

  Future<void> _performUnsetCameraPicture() async {
    if (_debugOperationRunning || _activeCameraPicture == null) return;
    await _runCameraOperation(widget.unsetCameraPicture!);
  }

  Future<void> _runCameraOperation(
    FutureOr<void> Function() operation,
  ) async {
    setState(() {
      _debugOperationRunning = true;
      _debugOperationError = null;
    });
    try {
      await operation();
      _refreshCameraState();
    } catch (error) {
      _debugOperationError = error.toString();
    } finally {
      if (mounted) setState(() => _debugOperationRunning = false);
    }
  }

  void _backToPrompt() => setState(() {
        _debugOperationError = null;
        _panelView = _AIDebugPanelView.prompt;
      });

  void _showIncidentSessionCreated(String kind, String _) {
    if (!mounted) return;
    _incidentNotificationTimer?.cancel();
    setState(() {
      _incidentNotification = kind == "performance"
          ? "処理時間のしきい値超過を検出し、AIセッションを作成しました"
          : "想定外エラーを検出し、AIセッションを作成しました";
    });
    _incidentNotificationTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _incidentNotification = null);
    });
  }

  Future<Uint8List?> _capture() async {
    if (!mounted) return null;
    setState(() => _hidden = true);
    await WidgetsBinding.instance.endOfFrame;
    try {
      if (!mounted) return null;
      final boundary = _boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final ratio = math.min(2.0, View.of(context).devicePixelRatio);
      final image = await boundary.toImage(pixelRatio: ratio);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return data?.buffer.asUint8List();
    } finally {
      if (mounted) setState(() => _hidden = false);
    }
  }

  String? _captureWidgetTree() {
    final root = _boundaryKey.currentContext as Element?;
    if (root == null) return null;
    final buffer = StringBuffer();
    var nodes = 0;
    var truncated = false;

    void visit(Element element, int depth) {
      if (nodes >= 300 || depth > 14 || buffer.length >= 16000) {
        truncated = true;
        return;
      }
      nodes += 1;
      buffer
        ..write(List.filled(depth, "  ").join())
        ..writeln(element.widget.runtimeType);
      element.visitChildren((child) => visit(child, depth + 1));
    }

    root.visitChildren((child) => visit(child, 0));
    if (truncated) buffer.writeln("... [TRUNCATED]");
    final result = buffer.toString().trimRight();
    return result.isEmpty ? null : result;
  }

  Future<void> _addScreenshot() async {
    final image = await _capture();
    if (image == null || !mounted) return;
    setState(() {
      if (_screenshots.length >= widget.maxScreenshots) {
        _screenshots.removeAt(0);
      }
      _screenshots.add(image);
    });
  }

  Future<void> _captureAndOpen() async {
    Object? captureError;
    try {
      await _addScreenshot();
    } catch (error) {
      captureError = error;
    }
    if (!mounted) return;
    setState(() {
      _expanded = true;
      if (captureError != null) {
        _status = "Screenshot failed: $captureError";
      }
    });
  }

  Future<void> _send() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _sending) return;
    final instruction = _buildInstruction(text);
    _cancelVoice();
    setState(() {
      _sending = true;
      _status = null;
    });
    try {
      final sessionId = await widget.controller.send(
        instruction,
        _screenshots,
        model: _settings.manualModel,
        permissionMode: _settings.manualPermissionMode,
      );
      if (!mounted) return;
      setState(() {
        _textController.clear();
        _screenshots.clear();
        _expanded = false;
        _status = sessionId == null ? "送信しました" : "Session: $sessionId";
      });
    } catch (error) {
      if (mounted) setState(() => _status = error.toString());
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// Whether the voice input button is shown. [kAIDebugVoiceEnabled] comes
  /// first so that the compiler drops the voice code when it is `false`.
  bool get _voiceAvailable =>
      kAIDebugVoiceEnabled && AIDebugVoiceSession.isSupported;

  bool get _voiceActive => _voiceState != AIDebugVoiceState.idle;

  Future<void> _toggleVoice() async {
    if (!_voiceAvailable) return;
    final current = _voiceSession;
    if (current != null) {
      if (current.state == AIDebugVoiceState.recording) {
        await current.stop();
      } else {
        current.cancel();
      }
      return;
    }
    late final AIDebugVoiceSession session;
    session = AIDebugVoiceSession(
      controller: widget.controller,
      onPartial: (text) {
        if (mounted && identical(_voiceSession, session)) {
          setState(() => _voicePartial = text);
        }
      },
      onCommitted: (text) {
        if (mounted) _insertTranscript(text);
      },
      onError: (error) {
        if (mounted) setState(() => _status = _voiceErrorMessage(error));
      },
      onStateChanged: (state) {
        if (!mounted || !identical(_voiceSession, session)) return;
        setState(() {
          _voiceState = state;
          if (state == AIDebugVoiceState.idle) {
            _voiceSession = null;
            _voicePartial = "";
          }
        });
      },
    );
    setState(() {
      _voiceSession = session;
      _voicePartial = "";
      _status = null;
    });
    await session.start();
  }

  void _cancelVoice() {
    final session = _voiceSession;
    if (session == null) return;
    _voiceSession = null;
    _voiceState = AIDebugVoiceState.idle;
    _voicePartial = "";
    session.cancel();
  }

  void _insertTranscript(String text) {
    final value = _textController.value;
    final selection = value.selection;
    final result = AIDebugVoiceProtocol.insertTranscript(
      value.text,
      text,
      start: selection.isValid ? selection.start : null,
      end: selection.isValid ? selection.end : null,
    );
    _textController.value = TextEditingValue(
      text: result.value,
      selection: TextSelection.collapsed(offset: result.cursor),
    );
  }

  String _voiceErrorMessage(Object error) {
    if (error is AIDebugHttpException) {
      if (error.statusCode == 412 || error.code == "not_configured") {
        return "音声入力を使うには Samurai の設定 → 音声入力 で Vertex AI のサービスアカウントまたは OpenAI の API キーを登録してください";
      }
      return "音声入力を開始できませんでした: ${error.message}";
    }
    if (error is AIDebugVoiceException) {
      return switch (error.code) {
        "permission_denied" => "マイクの使用が許可されていません。端末の設定でマイクを許可してください",
        "unavailable" => "このビルドでは音声入力を使えません: ${error.message}",
        _ => "音声入力でエラーが起きました: ${error.message}（${error.code}）",
      };
    }
    return "音声入力でエラーが起きました: $error";
  }

  Widget _buildVoiceButton() {
    final recording = _voiceState == AIDebugVoiceState.recording;
    final busy = _voiceState == AIDebugVoiceState.connecting ||
        _voiceState == AIDebugVoiceState.stopping;
    return Semantics(
      label: kAIDebugVoiceInputLabel,
      button: true,
      toggled: _voiceActive,
      excludeSemantics: true,
      child: IconButton(
        visualDensity: VisualDensity.compact,
        tooltip: recording ? "音声入力を停止" : "音声入力",
        onPressed: _sending ? null : () => unawaited(_toggleVoice()),
        icon: busy
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(
                recording ? Icons.stop_circle : Icons.mic,
                color: recording ? Colors.redAccent : null,
              ),
      ),
    );
  }

  String _buildInstruction(String text) {
    if (_requestType == _AIDebugRequestType.bugFix) return text;
    const command = "/dev:kiwame:edit";
    final firstCommand = RegExp(r"^/\S+").firstMatch(text)?.group(0);
    if (firstCommand == command) return text;
    return "$command\n\n$text";
  }

  Future<void> _persistSettings(AIDebugSettings settings) async {
    setState(() => _settings = settings);
    try {
      await widget.controller.updateSettings(settings);
    } catch (error) {
      if (mounted) setState(() => _status = "設定の保存に失敗しました: $error");
    }
  }

  void _cycleManualMode() {
    final values = AIDebugPermissionMode.values;
    final index = values.indexOf(_settings.manualPermissionMode);
    unawaited(_persistSettings(_settings.copyWith(
      manualPermissionMode: values[(index + 1) % values.length],
    )));
  }

  void _cycleRequestType() => setState(() {
        _requestType = _requestType == _AIDebugRequestType.bugFix
            ? _AIDebugRequestType.requirementsEdit
            : _AIDebugRequestType.bugFix;
      });

  void _cycleManualModel() {
    const values = [
      AIDebugModel.astra,
      AIDebugModel.sol,
      AIDebugModel.terra,
      AIDebugModel.luna,
    ];
    final index = values.indexOf(_settings.manualModel);
    unawaited(_persistSettings(_settings.copyWith(
      manualModel: values[(index + 1) % values.length],
    )));
  }

  void _openSettings() {
    _draftSettings = _settings;
    _modelTimeoutController.text = _settings.modelLoadTimeout.inMilliseconds /
                1000 ==
            _settings.modelLoadTimeout.inSeconds
        ? _settings.modelLoadTimeout.inSeconds.toString()
        : (_settings.modelLoadTimeout.inMilliseconds / 1000).toStringAsFixed(1);
    _indicatorTimeoutController
        .text = _settings.indicatorTimeout.inMilliseconds / 1000 ==
            _settings.indicatorTimeout.inSeconds
        ? _settings.indicatorTimeout.inSeconds.toString()
        : (_settings.indicatorTimeout.inMilliseconds / 1000).toStringAsFixed(1);
    setState(() => _settingsOpen = true);
  }

  Future<void> _saveSettings() async {
    final modelSeconds = double.tryParse(_modelTimeoutController.text.trim());
    final indicatorSeconds =
        double.tryParse(_indicatorTimeoutController.text.trim());
    if (modelSeconds == null ||
        indicatorSeconds == null ||
        modelSeconds <= 0 ||
        indicatorSeconds <= 0 ||
        modelSeconds > 86400 ||
        indicatorSeconds > 86400) {
      setState(
        () => _settingsError = "0より大きく86400以下の秒数を入力してください",
      );
      return;
    }
    final settings = _draftSettings.copyWith(
      modelLoadTimeout: Duration(milliseconds: (modelSeconds * 1000).round()),
      indicatorTimeout:
          Duration(milliseconds: (indicatorSeconds * 1000).round()),
    );
    setState(() => _settingsOpen = false);
    await _persistSettings(settings);
  }

  MaterialColor _modelColor(AIDebugModel model) => switch (model) {
        AIDebugModel.astra => Colors.red,
        AIDebugModel.sol => Colors.purple,
        AIDebugModel.terra => Colors.orange,
        AIDebugModel.luna => Colors.green,
      };

  IconData _modelIcon(AIDebugModel model) => switch (model) {
        AIDebugModel.astra => Icons.workspace_premium,
        AIDebugModel.sol => Icons.star,
        AIDebugModel.terra => Icons.bolt,
        AIDebugModel.luna => Icons.air,
      };

  String _modelLabel(AIDebugModel model) => switch (model) {
        AIDebugModel.astra => "Astra",
        AIDebugModel.sol => "Sol",
        AIDebugModel.terra => "Terra",
        AIDebugModel.luna => "Luna",
      };

  MaterialColor _modeColor(AIDebugPermissionMode mode) =>
      mode == AIDebugPermissionMode.plan ? Colors.blue : Colors.orange;

  IconData _modeIcon(AIDebugPermissionMode mode) =>
      mode == AIDebugPermissionMode.plan ? Icons.assignment : Icons.bolt;

  String _modeLabel(AIDebugPermissionMode mode) =>
      mode == AIDebugPermissionMode.plan ? "Plan" : "bypassPermissions";

  MaterialColor get _requestTypeColor =>
      _requestType == _AIDebugRequestType.bugFix ? Colors.red : Colors.teal;

  IconData get _requestTypeIcon => _requestType == _AIDebugRequestType.bugFix
      ? Icons.bug_report
      : Icons.edit_note;

  String get _requestTypeLabel =>
      _requestType == _AIDebugRequestType.bugFix ? "不具合修正" : "要件修正";

  Offset _clamp(Offset value, Size area, Size item, EdgeInsets safe) => Offset(
        value.dx
            .clamp(safe.left,
                math.max(safe.left, area.width - safe.right - item.width))
            .toDouble(),
        value.dy
            .clamp(safe.top,
                math.max(safe.top, area.height - safe.bottom - item.height))
            .toDouble(),
      );

  @override
  Widget build(BuildContext context) {
    // Sample the app callback on each rebuild, including reopening the panel.
    // An in-flight operation cannot provide a settled authentication result.
    if (!_debugOperationRunning) _readLoginState();
    return Stack(
      fit: StackFit.expand,
      alignment: Alignment.topLeft,
      children: [
        RepaintBoundary(key: _boundaryKey, child: widget.child),
        _buildAuthObservation(),
        if (!_hidden)
          LayoutBuilder(builder: (context, constraints) {
            final area = constraints.biggest;
            final safe = MediaQueryData.fromView(View.of(context)).padding;
            final availableWidth =
                math.max(160.0, area.width - safe.horizontal - 16);
            final panelWidth = math.min(360.0, availableWidth);
            final itemSize =
                _expanded ? Size(panelWidth, 360) : const Size(52, 52);
            final position = _clamp(_position, area, itemSize, safe);
            if (position != _position) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) setState(() => _position = position);
              });
            }
            // The overlay uses fixed-size panels, so it must not inherit the
            // host app's text scaling (e.g. iOS accessibility text sizes),
            // which would overflow the panel contents.
            final media = MediaQuery.maybeOf(context) ??
                MediaQueryData.fromView(View.of(context));
            return MediaQuery(
              data: media.copyWith(textScaler: TextScaler.noScaling),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Theme(
                  data: ThemeData.dark(),
                  child: Stack(children: [
                    if (_incidentNotification != null)
                      _buildIncidentNotification(safe),
                    Positioned(
                      left: position.dx,
                      top: position.dy,
                      width: itemSize.width,
                      height: itemSize.height,
                      child: GestureDetector(
                        onTap: _expanded
                            ? null
                            : () => setState(() => _expanded = true),
                        onPanUpdate: (details) => setState(() {
                          _position = _clamp(
                              _position + details.delta, area, itemSize, safe);
                        }),
                        onLongPress: _expanded ? null : _captureAndOpen,
                        child: _expanded ? _buildPanel() : _buildToggle(),
                      ),
                    ),
                    if (_preview != null) _buildPreview(),
                    if (_settingsOpen) _buildSettingsDialog(),
                  ]),
                ),
              ),
            );
          }),
      ],
    );
  }

  String? _accountIdentifier(int index) {
    final account = widget.accounts[index];
    final alias = account.alias ?? "account_$index";
    if (!RegExp(r"^[A-Za-z0-9][A-Za-z0-9_-]{0,63}$").hasMatch(alias) ||
        widget.accounts.asMap().entries.where((entry) {
              final entryAlias = entry.value.alias ?? "account_${entry.key}";
              return entryAlias == alias;
            }).length !=
            1) {
      return null;
    }
    return "ai_debugger_auth_account_$alias";
  }

  Widget _buildAuthObservation() {
    var snapshot = const AIDebugAuthSnapshot();
    try {
      snapshot = widget.authSnapshot?.call() ?? snapshot;
    } catch (error, stackTrace) {
      FlutterError.reportError(FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: "masamune_ai_debugger",
        context: ErrorDescription("while observing authentication"),
      ));
      snapshot = const AIDebugAuthSnapshot(state: AIDebugAuthState.error);
    }
    final values = <String, String>{
      "schema_version": "1",
      "state": snapshot.state.name,
      "identity": switch (snapshot.state) {
        AIDebugAuthState.authenticated => snapshot.identity?.isNotEmpty == true
            ? snapshot.identity!
            : "unsupported",
        AIDebugAuthState.unauthenticated => "none",
        _ => "unsupported",
      },
      "restore_state": snapshot.restoreState.name,
      "boot_state": snapshot.bootState.name,
      "boot_id": _authBootId,
      "login_count": snapshot.loginCount?.toString() ?? "unsupported",
    };
    return Positioned(
      top: MediaQueryData.fromView(View.of(context)).padding.top,
      right: 0,
      child: Column(
        children: values.entries
            .map((entry) => Semantics(
                  identifier: "ai_debugger_auth_${entry.key}",
                  label: entry.value,
                  textDirection: TextDirection.ltr,
                  container: true,
                  excludeSemantics: true,
                  child: const SizedBox(width: 1, height: 1),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildToggle() => Semantics(
        identifier: "ai_debugger_open",
        label: "AI Debuggerを開く",
        button: true,
        child: Material(
          color: Colors.black.withValues(alpha: 0.55),
          shape: const CircleBorder(),
          elevation: 8,
          child: const Icon(Icons.auto_awesome, color: Colors.white70),
        ),
      );

  Widget _buildIncidentNotification(EdgeInsets safe) => Positioned(
        top: safe.top + 12,
        left: 16,
        right: 16,
        child: IgnorePointer(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Semantics(
                liveRegion: true,
                label: _incidentNotification,
                child: Material(
                  color: const Color(0xF02A2A2A),
                  borderRadius: BorderRadius.circular(12),
                  elevation: 12,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: Colors.lightGreenAccent,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            _incidentNotification!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildPanel() => Semantics(
        container: true,
        explicitChildNodes: true,
        label: _hasAuthentication
            ? "AI Debugger auth ${_debugOperationRunning || !_loginStateKnown ? "unknown" : _loggedIn ? "authenticated" : "unauthenticated"}"
            : null,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Material(
            color: const Color(0xE6222222),
            borderRadius: BorderRadius.circular(16),
            elevation: 12,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: switch (_panelView) {
                _AIDebugPanelView.prompt => _buildPromptPanel(),
                _AIDebugPanelView.login => _buildLoginPanel(),
                _AIDebugPanelView.purchase => _buildPurchasePanel(),
                _AIDebugPanelView.camera => _buildCameraPanel(),
              },
            ),
          ),
        ),
      );

  Widget _buildPanelHeader(
    String title, {
    bool showBack = false,
    bool showSettings = false,
  }) =>
      Row(children: [
        if (showBack)
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: "AI入力へ戻る",
            onPressed: _debugOperationRunning ? null : _backToPrompt,
            icon: const Icon(
              Icons.arrow_back,
              size: 18,
              semanticLabel: "AI入力へ戻る",
            ),
          )
        else ...[
          const Icon(Icons.auto_awesome, size: 18),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        if (showSettings)
          IconButton(
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            tooltip: "AI Debugger設定",
            onPressed: _sending ? null : _openSettings,
            icon: const Icon(Icons.settings, size: 24, semanticLabel: "設定"),
          ),
        Semantics(
          identifier: "ai_debugger_close",
          child: IconButton(
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            onPressed: () {
              _cancelVoice();
              setState(() {
                _panelView = _AIDebugPanelView.prompt;
                _expanded = false;
              });
            },
            icon: const Icon(Icons.close, size: 24, semanticLabel: "閉じる"),
          ),
        ),
      ]);

  Widget _buildPromptPanel() => Column(children: [
        _buildPanelHeader("AI Debugger", showSettings: true),
        if (_hasAuthentication || _hasPurchase || _hasCamera) ...[
          SizedBox(
            height: 38,
            child: Row(children: [
              if (_hasAuthentication)
                Expanded(
                  child: Semantics(
                    identifier: _loggedIn
                        ? "ai_debugger_auth_logout"
                        : "ai_debugger_auth_login",
                    label: "AIデバッガー認証",
                    button: true,
                    excludeSemantics: true,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                      ),
                      onPressed:
                          _debugOperationRunning ? null : _openAuthentication,
                      icon: Icon(
                        _loggedIn ? Icons.logout : Icons.login,
                        size: 17,
                      ),
                      label: Text(_loggedIn ? "ログアウト" : "ログイン"),
                    ),
                  ),
                ),
              if (_hasAuthentication && (_hasPurchase || _hasCamera))
                const SizedBox(width: 8),
              if (_hasPurchase)
                Expanded(
                  child: Semantics(
                    label: "AIデバッガー課金管理",
                    button: true,
                    excludeSemantics: true,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                      ),
                      onPressed: _debugOperationRunning ? null : _openPurchase,
                      icon: const Icon(Icons.payments, size: 17),
                      label: const Text("課金管理"),
                    ),
                  ),
                ),
              if (_hasPurchase && _hasCamera) const SizedBox(width: 8),
              if (_hasCamera)
                Expanded(
                  child: Semantics(
                    label: "AIデバッガーカメラ管理",
                    button: true,
                    excludeSemantics: true,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                      ),
                      onPressed: _debugOperationRunning ? null : _openCamera,
                      icon: const Icon(Icons.camera_alt, size: 17),
                      label: const Text("カメラ"),
                    ),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 8),
        ],
        Expanded(
          child: Semantics(
            label: "AIデバッガー指示入力",
            textField: true,
            child: TextField(
              controller: _textController,
              expands: true,
              maxLines: null,
              minLines: null,
              textAlignVertical: TextAlignVertical.top,
              style: const TextStyle(fontSize: 14),
              decoration: const InputDecoration(
                hintText: "AIへの指示",
                border: OutlineInputBorder(),
              ),
            ),
          ),
        ),
        if (_voiceAvailable && _voicePartial.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              _voicePartial,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Colors.white54),
            ),
          ),
        const SizedBox(height: 8),
        SizedBox(
          height: 48,
          child: Row(children: [
            if (_voiceAvailable) _buildVoiceButton(),
            IconButton(
                onPressed: _addScreenshot,
                icon: const Icon(Icons.screenshot_monitor,
                    semanticLabel: "スクリーンショット")),
            Expanded(
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _screenshots.length,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Stack(children: [
                    InkWell(
                      onTap: () =>
                          setState(() => _preview = _screenshots[index]),
                      child: Image.memory(_screenshots[index],
                          width: 48, height: 48, fit: BoxFit.cover),
                    ),
                    Positioned(
                      right: 0,
                      child: InkWell(
                        onTap: () =>
                            setState(() => _screenshots.removeAt(index)),
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                              color: Colors.black87, shape: BoxShape.circle),
                          child: Icon(Icons.close, size: 14),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
            _buildCompactSelector(
              tooltip: "送信種別: $_requestTypeLabel",
              semanticLabel: _requestTypeLabel,
              color: _requestTypeColor,
              icon: _requestTypeIcon,
              onPressed: _sending ? null : _cycleRequestType,
            ),
            _buildCompactSelector(
              tooltip: "Mode: ${_modeLabel(_settings.manualPermissionMode)}",
              semanticLabel:
                  "Mode ${_modeLabel(_settings.manualPermissionMode)}",
              color: _modeColor(_settings.manualPermissionMode),
              icon: _modeIcon(_settings.manualPermissionMode),
              onPressed: _sending ? null : _cycleManualMode,
            ),
            _buildCompactSelector(
              tooltip: "Model: ${_modelLabel(_settings.manualModel)}",
              semanticLabel: "Model ${_modelLabel(_settings.manualModel)}",
              color: _modelColor(_settings.manualModel),
              icon: _modelIcon(_settings.manualModel),
              onPressed: _sending ? null : _cycleManualModel,
            ),
            IconButton(
              onPressed: _sending ? null : _send,
              icon: _sending
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send, semanticLabel: "送信"),
            ),
          ]),
        ),
        if (_status != null)
          Text(_status!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10)),
      ]);

  Widget _buildLoginPanel() {
    if (widget.accounts.isNotEmpty) {
      return _buildAccountSelectionLoginPanel();
    }
    return _buildManualLoginPanel();
  }

  Widget _buildManualLoginPanel() => Column(children: [
        _buildPanelHeader("デバッグログイン", showBack: true),
        Expanded(
          child: SingleChildScrollView(
            child: Column(children: [
              Semantics(
                label: "デバッグログイン メールアドレス",
                textField: true,
                child: TextField(
                  controller: _emailController,
                  enabled: !_debugOperationRunning,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.username],
                  decoration: const InputDecoration(
                    labelText: "メールアドレス",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Semantics(
                label: "デバッグログイン パスワード",
                textField: true,
                child: TextField(
                  controller: _passwordController,
                  enabled: !_debugOperationRunning,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onSubmitted: (_) => _performLogin(),
                  decoration: const InputDecoration(
                    labelText: "パスワード",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              if (_debugOperationError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _debugOperationError!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
              ],
            ]),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: Semantics(
            label: "デバッグログイン実行",
            button: true,
            excludeSemantics: true,
            child: FilledButton(
              onPressed: _debugOperationRunning ? null : _performLogin,
              child: Text(_debugOperationRunning ? "ログイン中…" : "ログイン"),
            ),
          ),
        ),
        _buildAnonymousLoginButton(),
      ]);

  Widget _buildAccountSelectionLoginPanel() => Column(children: [
        _buildPanelHeader("デバッグログイン", showBack: true),
        Expanded(
          child: ListView.builder(
            itemCount: widget.accounts.length,
            itemBuilder: (context, index) {
              final account = widget.accounts[index];
              return Semantics(
                identifier: _accountIdentifier(index),
                label: "デバッグアカウントログイン ${account.alias ?? account.id}",
                button: true,
                excludeSemantics: true,
                child: ListTile(
                  dense: true,
                  title: Text(account.alias ?? account.id),
                  trailing: _debugOperationRunning
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.login),
                  onTap: _debugOperationRunning
                      ? null
                      : () => _performAccountLogin(account),
                ),
              );
            },
          ),
        ),
        if (_debugOperationError != null) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              _debugOperationError!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 12),
            ),
          ),
        ],
        _buildAnonymousLoginButton(),
      ]);

  Widget _buildAnonymousLoginButton() {
    if (widget.anonymousLogin == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: SizedBox(
        width: double.infinity,
        child: Semantics(
          label: "デバッグ匿名ログイン実行",
          button: true,
          excludeSemantics: true,
          child: OutlinedButton(
            onPressed: _debugOperationRunning ? null : _performAnonymousLogin,
            child: Text(_debugOperationRunning ? "ログイン中…" : "匿名ログイン"),
          ),
        ),
      ),
    );
  }

  Widget _buildPurchasePanel() {
    final purchased = _purchaseProducts
        .where((product) => _purchasedProductIds.contains(product.id))
        .toList();
    final available = _purchaseProducts
        .where((product) => !_purchasedProductIds.contains(product.id))
        .toList();
    return Column(children: [
      _buildPanelHeader("デバッグ課金", showBack: true),
      const Align(
        alignment: Alignment.centerLeft,
        child: Text("課金中", style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      const SizedBox(height: 6),
      Expanded(
        child: purchased.isEmpty
            ? const Align(
                alignment: Alignment.topLeft,
                child: Text("課金中のアイテムはありません"),
              )
            : ListView.builder(
                itemCount: purchased.length,
                itemBuilder: (context, index) {
                  final product = purchased[index];
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(product.label),
                    subtitle: Text(product.id),
                    trailing: IconButton(
                      tooltip: "課金解除: ${product.label}",
                      onPressed: _debugOperationRunning
                          ? null
                          : () => _performCancelPurchase(product),
                      icon: Icon(
                        Icons.close,
                        semanticLabel: "課金解除 ${product.id}",
                      ),
                    ),
                  );
                },
              ),
      ),
      const Divider(),
      if (_purchaseProducts.isEmpty)
        const Align(
          alignment: Alignment.centerLeft,
          child: Text("課金アイテムがありません"),
        )
      else if (available.isEmpty)
        const Align(
          alignment: Alignment.centerLeft,
          child: Text("すべてのアイテムが課金中です"),
        )
      else
        Semantics(
          label: "デバッグ課金 商品選択",
          container: true,
          excludeSemantics: true,
          child: DropdownButtonFormField<AIDebugPurchaseProduct>(
            key: ValueKey(
              "debug-purchase-${_selectedPurchaseProduct?.id}-${purchased.length}",
            ),
            initialValue: _selectedPurchaseProduct,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: "課金アイテム",
              border: OutlineInputBorder(),
            ),
            items: available
                .map(
                  (product) => DropdownMenuItem(
                    value: product,
                    child: Text(product.label),
                  ),
                )
                .toList(),
            onChanged: _debugOperationRunning
                ? null
                : (value) => setState(() => _selectedPurchaseProduct = value),
          ),
        ),
      if (_debugOperationError != null) ...[
        const SizedBox(height: 8),
        Text(
          _debugOperationError!,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.redAccent, fontSize: 12),
        ),
      ],
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        child: Semantics(
          label: "デバッグ強制課金実行",
          button: true,
          excludeSemantics: true,
          child: FilledButton(
            onPressed:
                _debugOperationRunning || _selectedPurchaseProduct == null
                    ? null
                    : _performPurchase,
            child: Text(_debugOperationRunning ? "処理中…" : "課金する"),
          ),
        ),
      ),
    ]);
  }

  Widget _buildCameraPanel() {
    final available = _cameraPictures
        .where((picture) => picture != _activeCameraPicture)
        .toList();
    return Column(children: [
      _buildPanelHeader("デバッグカメラ", showBack: true),
      const Align(
        alignment: Alignment.centerLeft,
        child: Text("設定中", style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      const SizedBox(height: 6),
      if (_activeCameraPicture == null)
        const Align(
          alignment: Alignment.centerLeft,
          child: Text("デバッグ画像は設定されていません"),
        )
      else
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(_activeCameraPicture!.label),
          subtitle: Text(_activeCameraPicture!.id),
          trailing: IconButton(
            tooltip: "カメラ画像解除: ${_activeCameraPicture!.label}",
            onPressed:
                _debugOperationRunning ? null : _performUnsetCameraPicture,
            icon: Icon(
              Icons.close,
              semanticLabel: "カメラ画像解除 ${_activeCameraPicture!.id}",
            ),
          ),
        ),
      const Divider(),
      const SizedBox(height: 6),
      if (_cameraPictures.isEmpty)
        const Align(
          alignment: Alignment.centerLeft,
          child: Text("カメラ画像がありません"),
        )
      else if (available.isEmpty)
        const Align(
          alignment: Alignment.centerLeft,
          child: Text("選択できるカメラ画像がありません"),
        )
      else
        Semantics(
          label: "デバッグカメラ 画像選択",
          container: true,
          excludeSemantics: true,
          child: DropdownButtonFormField<AIDebugCameraPicture>(
            key: ValueKey(
              "debug-camera-${_selectedCameraPicture?.id}-${_activeCameraPicture?.id}",
            ),
            initialValue: _selectedCameraPicture,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: "カメラ画像",
              border: OutlineInputBorder(),
            ),
            items: available
                .map(
                  (picture) => DropdownMenuItem(
                    value: picture,
                    child: Text(picture.label),
                  ),
                )
                .toList(),
            onChanged: _debugOperationRunning
                ? null
                : (value) => setState(() => _selectedCameraPicture = value),
          ),
        ),
      if (_debugOperationError != null) ...[
        const SizedBox(height: 8),
        Text(
          _debugOperationError!,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.redAccent, fontSize: 12),
        ),
      ],
      const Spacer(),
      SizedBox(
        width: double.infinity,
        child: Semantics(
          label: "デバッグカメラ画像設定実行",
          button: true,
          excludeSemantics: true,
          child: FilledButton(
            onPressed: _debugOperationRunning || _selectedCameraPicture == null
                ? null
                : _performSetCameraPicture,
            child: Text(_debugOperationRunning ? "処理中…" : "設定する"),
          ),
        ),
      ),
    ]);
  }

  Widget _buildCompactSelector({
    required String tooltip,
    required String semanticLabel,
    required MaterialColor color,
    required IconData icon,
    required VoidCallback? onPressed,
  }) =>
      Tooltip(
        message: tooltip,
        child: Semantics(
          label: semanticLabel,
          button: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  border: Border.all(color: color.withValues(alpha: 0.75)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color.shade300, size: 19),
              ),
            ),
          ),
        ),
      );

  Widget _buildSettingsDialog() => Positioned.fill(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: ColoredBox(
            color: Colors.black.withValues(alpha: 0.58),
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: 360, maxHeight: 560),
                child: Material(
                  color: const Color(0xF0222222),
                  borderRadius: BorderRadius.circular(16),
                  elevation: 16,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(children: [
                          const Icon(Icons.settings, size: 19),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              "AI Debugger設定",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () =>
                                setState(() => _settingsOpen = false),
                            icon: const Icon(
                              Icons.close,
                              size: 18,
                              semanticLabel: "設定を閉じる",
                            ),
                          ),
                        ]),
                        Flexible(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (widget.controller.providers.isNotEmpty) ...[
                                  const Text("プロバイダー",
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: <String?>[
                                      null,
                                      ...widget.controller.providers,
                                    ]
                                        .map((provider) => Semantics(
                                              label:
                                                  "AI Debugger provider ${provider ?? 'automatic'}",
                                              child: ChoiceChip(
                                                label: Text(provider ?? "自動"),
                                                selected:
                                                    _draftSettings.provider ==
                                                        provider,
                                                onSelected: (_) => setState(() {
                                                  _draftSettings =
                                                      _draftSettings.copyWith(
                                                    provider: provider,
                                                    clearProvider:
                                                        provider == null,
                                                  );
                                                }),
                                              ),
                                            ))
                                        .toList(),
                                  ),
                                  const SizedBox(height: 14),
                                ],
                                _buildSettingsSection(
                                  title: "エラー時",
                                  model: _draftSettings.errorModel,
                                  mode: _draftSettings.errorPermissionMode,
                                  onModelChanged: (value) => setState(() {
                                    _draftSettings = _draftSettings.copyWith(
                                        errorModel: value);
                                  }),
                                  onModeChanged: (value) => setState(() {
                                    _draftSettings = _draftSettings.copyWith(
                                      errorPermissionMode: value,
                                    );
                                  }),
                                ),
                                const SizedBox(height: 14),
                                _buildSettingsSection(
                                  title: "計測超過時",
                                  model: _draftSettings.performanceModel,
                                  mode:
                                      _draftSettings.performancePermissionMode,
                                  onModelChanged: (value) => setState(() {
                                    _draftSettings = _draftSettings.copyWith(
                                      performanceModel: value,
                                    );
                                  }),
                                  onModeChanged: (value) => setState(() {
                                    _draftSettings = _draftSettings.copyWith(
                                      performancePermissionMode: value,
                                    );
                                  }),
                                ),
                                const SizedBox(height: 14),
                                const Text(
                                  "超過判定時間（秒）",
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 8),
                                Row(children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _modelTimeoutController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      decoration: const InputDecoration(
                                        labelText: "モデル読込",
                                        suffixText: "秒",
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextField(
                                      controller: _indicatorTimeoutController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      decoration: const InputDecoration(
                                        labelText: "インジケーター",
                                        suffixText: "秒",
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                ]),
                                if (_settingsError != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    _settingsError!,
                                    style: const TextStyle(
                                      color: Colors.redAccent,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  setState(() => _settingsOpen = false),
                              child: const Text("キャンセル"),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: _saveSettings,
                              child: const Text("保存"),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildSettingsSection({
    required String title,
    required AIDebugModel model,
    required AIDebugPermissionMode mode,
    required ValueChanged<AIDebugModel> onModelChanged,
    required ValueChanged<AIDebugPermissionMode> onModeChanged,
  }) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: AIDebugModel.values.map((value) {
              final color = _modelColor(value);
              final selected = value == model;
              return ChoiceChip(
                selected: selected,
                showCheckmark: false,
                avatar: Icon(
                  _modelIcon(value),
                  size: 16,
                  color: selected ? color.shade200 : color.shade300,
                ),
                label: Text(_modelLabel(value)),
                selectedColor: color.withValues(alpha: 0.28),
                side: BorderSide(color: color.withValues(alpha: 0.65)),
                onSelected: (_) => onModelChanged(value),
              );
            }).toList(),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: AIDebugPermissionMode.values.map((value) {
              final color = _modeColor(value);
              final selected = value == mode;
              return ChoiceChip(
                selected: selected,
                showCheckmark: false,
                avatar: Icon(
                  _modeIcon(value),
                  size: 16,
                  color: selected ? color.shade200 : color.shade300,
                ),
                label: Text(_modeLabel(value)),
                selectedColor: color.withValues(alpha: 0.28),
                side: BorderSide(color: color.withValues(alpha: 0.65)),
                onSelected: (_) => onModeChanged(value),
              );
            }).toList(),
          ),
        ],
      );

  Widget _buildPreview() => Positioned.fill(
        child: ColoredBox(
          color: Colors.black87,
          child: Stack(children: [
            Center(child: InteractiveViewer(child: Image.memory(_preview!))),
            Positioned(
              right: 12,
              top: 12,
              child: IconButton(
                  onPressed: () => setState(() => _preview = null),
                  icon: const Icon(Icons.close, semanticLabel: "プレビューを閉じる")),
            ),
          ]),
        ),
      );
}
