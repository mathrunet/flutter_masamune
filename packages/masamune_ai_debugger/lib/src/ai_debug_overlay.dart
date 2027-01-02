part of '/masamune_ai_debugger.dart';

// Stable across adapter/overlay recreation, different in a new Dart isolate.
final _authBootId =
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-'
    '${math.Random.secure().nextInt(1 << 32).toRadixString(36)}';

enum _AIDebugRequestType {
  bugFix,
  requirementsEdit,
  workflowImprove,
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
  // Where the button was dragged to; null is the top right corner.
  Offset? _position;
  bool _expanded = false;
  bool _hidden = false;
  bool _sending = false;
  bool _debugOperationRunning = false;
  bool _settingsOpen = false;
  bool _loggedIn = false;
  bool _loginStateKnown = false;
  bool _projectLoading = false;
  bool _providerListOpen = false;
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

  @override
  void didChangeMetrics() {
    // The panel moves away from the keyboard.
    if (mounted && _expanded) setState(() {});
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
    _expand();
    if (captureError != null) {
      setState(() => _status = "Screenshot failed: $captureError");
    }
  }

  void _expand() {
    setState(() => _expanded = true);
    unawaited(_loadProject());
  }

  /// Closes the panel; it opens with the prompt the next time.
  void _collapse() {
    _cancelVoice();
    setState(() {
      _panelView = _AIDebugPanelView.prompt;
      _providerListOpen = false;
      _expanded = false;
    });
  }

  /// Shows the project of the run, registering the run when that has not
  /// succeeded yet.
  Future<void> _loadProject() async {
    if (widget.controller.projectName != null || _projectLoading) return;
    setState(() => _projectLoading = true);
    try {
      await widget.controller.register();
    } catch (error) {
      debugPrint("AI Debugger project is unknown: $error");
    } finally {
      if (mounted) setState(() => _projectLoading = false);
    }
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
      onTap: _sending ? null : () => unawaited(_toggleVoice()),
      child: Tooltip(
        message: recording ? "音声入力を停止" : "音声入力",
        child: _ControlButton(
          color: recording ? _redTone.fill.withValues(alpha: 0.2) : _toolColor,
          borderColor: recording ? _redTone.border : _frameColor,
          onPressed: _sending ? null : () => unawaited(_toggleVoice()),
          child: busy
              ? const SizedBox.square(
                  dimension: _iconSize,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  recording ? LucideIcons.circleStop : LucideIcons.mic,
                  color: recording ? _redTone.icon : _toolIconColor,
                ),
        ),
      ),
    );
  }

  String _buildInstruction(String text) {
    final command = switch (_requestType) {
      _AIDebugRequestType.bugFix => null,
      _AIDebugRequestType.requirementsEdit => "/dev:kiwame:edit",
      _AIDebugRequestType.workflowImprove => "/dev:kiwame:improve",
    };
    if (command == null) return text;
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
        const values = _AIDebugRequestType.values;
        _requestType = values[(_requestType.index + 1) % values.length];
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

  _Tone _modelTone(AIDebugModel model) => switch (model) {
        AIDebugModel.astra => _redTone,
        AIDebugModel.sol => _purpleTone,
        AIDebugModel.terra => _orangeTone,
        AIDebugModel.luna => _emeraldTone,
      };

  IconData _modelIcon(AIDebugModel model) => switch (model) {
        AIDebugModel.astra => LucideIcons.crown,
        AIDebugModel.sol => LucideIcons.star,
        AIDebugModel.terra => LucideIcons.zap,
        AIDebugModel.luna => LucideIcons.wind,
      };

  String _modelLabel(AIDebugModel model) => switch (model) {
        AIDebugModel.astra => "Astra",
        AIDebugModel.sol => "Sol",
        AIDebugModel.terra => "Terra",
        AIDebugModel.luna => "Luna",
      };

  _Tone _modeTone(AIDebugPermissionMode mode) =>
      mode == AIDebugPermissionMode.plan ? _blueTone : _orangeTone;

  IconData _modeIcon(AIDebugPermissionMode mode) =>
      mode == AIDebugPermissionMode.plan
          ? LucideIcons.clipboardList
          : LucideIcons.zap;

  String _modeLabel(AIDebugPermissionMode mode) =>
      mode == AIDebugPermissionMode.plan ? "Plan" : "bypassPermissions";

  _Tone get _requestTypeTone => switch (_requestType) {
        _AIDebugRequestType.bugFix => _redTone,
        _AIDebugRequestType.requirementsEdit => _tealTone,
        _AIDebugRequestType.workflowImprove => _purpleTone,
      };

  IconData get _requestTypeIcon => switch (_requestType) {
        _AIDebugRequestType.bugFix => LucideIcons.bug,
        _AIDebugRequestType.requirementsEdit => LucideIcons.notebookPen,
        _AIDebugRequestType.workflowImprove => LucideIcons.ruler,
      };

  String get _requestTypeLabel => switch (_requestType) {
        _AIDebugRequestType.bugFix => "不具合修正",
        _AIDebugRequestType.requirementsEdit => "要件修正",
        _AIDebugRequestType.workflowImprove => "基準改善",
      };

  /// Top left of the button, inside the safe area.
  Offset _buttonPosition(Size area, EdgeInsets safe) {
    final position = _position ??
        Offset(
          area.width - safe.right - _toggleRight - _toggleSize,
          safe.top + _toggleTop,
        );
    return Offset(
      position.dx
          .clamp(safe.left,
              math.max(safe.left, area.width - safe.right - _toggleSize))
          .toDouble(),
      position.dy
          .clamp(safe.top,
              math.max(safe.top, area.height - safe.bottom - _toggleSize))
          .toDouble(),
    );
  }

  /// The panel's place, as in SamuraiAI: right-aligned with the button, above
  /// it when the button is in the lower half of the screen and below it
  /// otherwise. Where the room there is too small, the panel shrinks a little
  /// and then covers the button. The on-screen keyboard never covers it.
  Rect _panelRect(Offset button, Size area, EdgeInsets safe, double keyboard) {
    var wanted = _panelHeight;
    if (_hasAuthentication || _hasPurchase || _hasCamera) {
      wanted += _toolsHeight;
    }
    if (_screenshots.isNotEmpty) wanted += _attachmentsHeight;
    if (_status != null) wanted += _messageHeight;
    final width = (area.width - safe.horizontal - _panelGap * 2)
        .clamp(160.0, _panelMaxWidth)
        .toDouble();
    final minLeft = safe.left + _panelGap;
    final maxLeft = area.width - safe.right - _panelGap - width;
    final minTop = safe.top + _panelGap;
    final end = area.height - math.max(safe.bottom, keyboard) - _panelGap;
    final below = button.dy + _toggleSize + _panelGap;
    final above = button.dy > area.height / 2;
    final room = above ? button.dy - _panelGap - minTop : end - below;
    final height = math.min(
      math.min(wanted, math.max(room, wanted - _panelShrink)),
      math.max(0.0, end - minTop),
    );
    final top = above ? button.dy - _panelGap - height : below;
    return Rect.fromLTWH(
      (button.dx + _toggleSize - width)
          .clamp(minLeft, math.max(minLeft, maxLeft))
          .toDouble(),
      top.clamp(minTop, math.max(minTop, end - height)).toDouble(),
      width,
      height,
    );
  }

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
            final view = MediaQueryData.fromView(View.of(context));
            final safe = view.padding;
            final button = _buttonPosition(area, safe);
            final panel =
                _panelRect(button, area, safe, view.viewInsets.bottom);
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
                  data: _aiDebugTheme,
                  child: Stack(children: [
                    if (_incidentNotification != null)
                      _buildIncidentNotification(safe),
                    Positioned(
                      left: button.dx,
                      top: button.dy,
                      width: _toggleSize,
                      height: _toggleSize,
                      child: GestureDetector(
                        onTap: _expanded ? _collapse : _expand,
                        onPanUpdate: (details) => setState(() {
                          _position = button + details.delta;
                          _position = _buttonPosition(area, safe);
                        }),
                        onLongPress: _expanded ? null : _captureAndOpen,
                        child: _buildToggle(),
                      ),
                    ),
                    if (_expanded)
                      Positioned.fromRect(
                        rect: panel,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: _panelShadow,
                          ),
                          child: _buildPanel(),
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

  /// The button stays while the panel is open. `ai_debugger_open` is its
  /// identifier only while the panel is closed, so automation never closes the
  /// panel with it.
  Widget _buildToggle() => Semantics(
        identifier: _expanded ? "ai_debugger_toggle" : "ai_debugger_open",
        label: _expanded ? "AI Debuggerを折りたたむ" : "AI Debuggerを開く",
        button: true,
        child: const Opacity(
          opacity: 0.7,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: _toggleShadow,
            ),
            child: Material(
              color: _cardColor,
              shape: CircleBorder(side: BorderSide(color: _lineColor)),
              child: Icon(LucideIcons.sparkles, size: 24, color: _subTextColor),
            ),
          ),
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
                  color: _cardColor,
                  shape: _framed(_lineColor, 12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          LucideIcons.sparkles,
                          color: _primaryColor,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            _incidentNotification!,
                            style: const TextStyle(
                              color: _textColor,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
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
          theme: _aiDebugTheme,
          home: Material(
            color: _cardColor,
            shape: _framed(_lineColor, 12),
            clipBehavior: Clip.antiAlias,
            child: switch (_panelView) {
              _AIDebugPanelView.prompt => _buildPromptPanel(),
              _AIDebugPanelView.login => _buildLoginPanel(),
              _AIDebugPanelView.purchase => _buildPurchasePanel(),
              _AIDebugPanelView.camera => _buildCameraPanel(),
            },
          ),
        ),
      );

  /// The close button, the title and the settings button, or the back button,
  /// the title and the close button in the other views.
  Widget _buildPanelHeader(
    String title, {
    bool showBack = false,
  }) {
    final close = Semantics(
      identifier: "ai_debugger_close",
      child: _FramedIconButton(
        icon: LucideIcons.x,
        semanticLabel: "閉じる",
        onPressed: _collapse,
      ),
    );
    return Container(
      height: 49,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _lineColor)),
      ),
      child: Row(children: [
        if (showBack)
          _FramedIconButton(
            icon: LucideIcons.arrowLeft,
            tooltip: "AI入力へ戻る",
            semanticLabel: "AI入力へ戻る",
            onPressed: _debugOperationRunning ? null : _backToPrompt,
          )
        else
          close,
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        if (showBack)
          close
        else
          _FramedIconButton(
            icon: LucideIcons.settings,
            color: _subTextColor,
            tooltip: "AI Debugger設定",
            semanticLabel: "設定",
            onPressed: _sending ? null : _openSettings,
          ),
      ]),
    );
  }

  Widget _buildSelect({
    required Widget? leading,
    required String text,
    required Color borderColor,
    required IconData chevron,
    VoidCallback? onTap,
  }) =>
      Material(
        color: _backgroundColor,
        shape: _framed(borderColor),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: _controlSize,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              if (leading != null) ...[leading, const SizedBox(width: 8)],
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              Icon(chevron, color: _subTextColor),
            ]),
          ),
        ),
      );

  /// The project (always disabled: the server decides it) and the AI that
  /// handles the request.
  Widget _buildSelectors() {
    final project = widget.controller.projectName ??
        (_projectLoading ? "読み込み中…" : "プロジェクトを取得できません");
    final provider = _providerLabel(_settings.provider);
    void toggle() => setState(() => _providerListOpen = !_providerListOpen);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: const BoxDecoration(
        color: _backgroundColor,
        border: Border(bottom: BorderSide(color: _lineColor)),
      ),
      child: Column(children: [
        Semantics(
          label: "プロジェクト $project",
          button: true,
          enabled: false,
          excludeSemantics: true,
          child: Opacity(
            opacity: 0.5,
            child: _buildSelect(
              leading: null,
              text: project,
              borderColor: _lineColor,
              chevron: LucideIcons.chevronDown,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: "AIの選択 $provider",
          button: true,
          excludeSemantics: true,
          onTap: _sending ? null : toggle,
          child: _buildSelect(
            leading: _providerMark(_settings.provider),
            text: provider,
            borderColor: _frameColor,
            chevron: _providerListOpen
                ? LucideIcons.chevronUp
                : LucideIcons.chevronDown,
            onTap: _sending ? null : toggle,
          ),
        ),
      ]),
    );
  }

  /// The open AI list over the panel; a tap outside closes it.
  Widget _buildProviderList() => Positioned.fill(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _providerListOpen = false),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, _providerListTop, 8, 8),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxHeight: _providerListMaxHeight,
                ),
                child: Material(
                  color: _cardColor,
                  shape: _framed(_frameColor),
                  clipBehavior: Clip.antiAlias,
                  child: ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    children: [
                      for (final provider in <String?>[
                        null,
                        ...widget.controller.providers,
                      ])
                        _buildProviderItem(provider),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildProviderItem(String? provider) {
    final selected = _settings.provider == provider;
    void select() {
      setState(() => _providerListOpen = false);
      unawaited(_persistSettings(_settings.copyWith(
        provider: provider,
        clearProvider: provider == null,
      )));
    }

    return Semantics(
      label: "AI ${_providerLabel(provider)}",
      button: true,
      selected: selected,
      excludeSemantics: true,
      onTap: select,
      child: Material(
        color: selected ? _lineColor : _cardColor,
        child: InkWell(
          onTap: select,
          child: Container(
            height: _controlSize,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              _providerMark(provider),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _providerLabel(provider),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              if (selected) const Icon(LucideIcons.check, color: _primaryColor),
            ]),
          ),
        ),
      ),
    );
  }

  /// A status line between the input and the bottom bar. Long errors scroll.
  Widget _buildMessage(String text, Color color) => ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: _messageHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: SizedBox(
            width: double.infinity,
            child: Text(text, style: TextStyle(fontSize: 12, color: color)),
          ),
        ),
      );

  Widget _buildTools() => Container(
        height: _toolsHeight,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: const BoxDecoration(
          color: _backgroundColor,
          border: Border(bottom: BorderSide(color: _lineColor)),
        ),
        child: Row(children: [
          if (_hasAuthentication)
            Semantics(
              identifier: _loggedIn
                  ? "ai_debugger_auth_logout"
                  : "ai_debugger_auth_login",
              label: "AIデバッガー認証",
              button: true,
              excludeSemantics: true,
              onTap: _debugOperationRunning ? null : _openAuthentication,
              child: OutlinedButton(
                onPressed: _debugOperationRunning ? null : _openAuthentication,
                child: Text(_loggedIn ? "ログアウト" : "ログイン"),
              ),
            ),
          if (_hasAuthentication && (_hasPurchase || _hasCamera))
            const SizedBox(width: 8),
          if (_hasPurchase)
            Semantics(
              label: "AIデバッガー課金管理",
              button: true,
              excludeSemantics: true,
              onTap: _debugOperationRunning ? null : _openPurchase,
              child: OutlinedButton(
                onPressed: _debugOperationRunning ? null : _openPurchase,
                child: const Text("課金管理"),
              ),
            ),
          if (_hasPurchase && _hasCamera) const SizedBox(width: 8),
          if (_hasCamera)
            Semantics(
              label: "AIデバッガーカメラ管理",
              button: true,
              excludeSemantics: true,
              onTap: _debugOperationRunning ? null : _openCamera,
              child: OutlinedButton(
                onPressed: _debugOperationRunning ? null : _openCamera,
                child: const Text("カメラ"),
              ),
            ),
        ]),
      );

  Widget _buildAttachments() => SizedBox(
        height: _attachmentsHeight,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          itemCount: _screenshots.length,
          separatorBuilder: (context, index) => const SizedBox(width: 8),
          itemBuilder: (context, index) => Stack(children: [
            InkWell(
              onTap: () => setState(() => _preview = _screenshots[index]),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.memory(
                  _screenshots[index],
                  width: _attachmentSize,
                  height: _attachmentSize,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              top: 2,
              right: 2,
              child: InkWell(
                onTap: () => setState(() => _screenshots.removeAt(index)),
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    LucideIcons.x,
                    size: 12,
                    color: Colors.white,
                    semanticLabel: "スクリーンショットを削除",
                  ),
                ),
              ),
            ),
          ]),
        ),
      );

  Widget _buildBottomBar() => LayoutBuilder(builder: (context, constraints) {
        // Narrow phones get smaller gaps, then a send button without text.
        final gap = constraints.maxWidth >= 372 ? 8.0 : 4.0;
        final showSendText = constraints.maxWidth >= 340;
        return Container(
          height: _controlSize + 16,
          color: _backgroundColor,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(children: [
            Semantics(
              button: true,
              child: _ControlButton(
                onPressed: _addScreenshot,
                child: const Icon(
                  LucideIcons.camera,
                  color: _toolIconColor,
                  semanticLabel: "スクリーンショット",
                ),
              ),
            ),
            if (_voiceAvailable) ...[
              SizedBox(width: gap),
              _buildVoiceButton(),
            ],
            const Spacer(),
            _buildCompactSelector(
              tooltip: "送信種別: $_requestTypeLabel",
              semanticLabel: _requestTypeLabel,
              tone: _requestTypeTone,
              icon: _requestTypeIcon,
              onPressed: _sending ? null : _cycleRequestType,
            ),
            SizedBox(width: gap),
            _buildCompactSelector(
              tooltip: "Mode: ${_modeLabel(_settings.manualPermissionMode)}",
              semanticLabel:
                  "Mode ${_modeLabel(_settings.manualPermissionMode)}",
              tone: _modeTone(_settings.manualPermissionMode),
              icon: _modeIcon(_settings.manualPermissionMode),
              onPressed: _sending ? null : _cycleManualMode,
            ),
            SizedBox(width: gap),
            _buildCompactSelector(
              tooltip: "Model: ${_modelLabel(_settings.manualModel)}",
              semanticLabel: "Model ${_modelLabel(_settings.manualModel)}",
              tone: _modelTone(_settings.manualModel),
              icon: _modelIcon(_settings.manualModel),
              onPressed: _sending ? null : _cycleManualModel,
            ),
            SizedBox(width: gap),
            _buildSendButton(showSendText),
          ]),
        );
      });

  Widget _buildSendButton(bool showText) =>
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: _textController,
        builder: (context, value, child) {
          final ready = !_sending && value.text.trim().isNotEmpty;
          // [_send] ignores empty input, so the button only looks disabled.
          return Semantics(
            button: true,
            enabled: ready,
            child: Material(
              color: ready ? _primaryColor : _disabledColor,
              borderRadius: BorderRadius.circular(8),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _sending ? null : _send,
                child: Container(
                  height: _controlSize,
                  constraints: const BoxConstraints(minWidth: _controlSize),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_sending)
                        const SizedBox.square(
                          dimension: _iconSize,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      else
                        Icon(
                          LucideIcons.send,
                          color: Colors.white,
                          semanticLabel: showText ? null : "送信",
                        ),
                      if (showText) ...const [
                        SizedBox(width: 4),
                        Text(
                          "送信",
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );

  Widget _buildPromptPanel() {
    final hasTools = _hasAuthentication || _hasPurchase || _hasCamera;
    final hasVoicePartial = _voiceAvailable && _voicePartial.isNotEmpty;
    // Selectors and a two-line input.
    var minHeight = 180.0;
    if (hasTools) minHeight += _toolsHeight;
    if (_screenshots.isNotEmpty) minHeight += _attachmentsHeight;
    if (_status != null) minHeight += _messageHeight;
    if (hasVoicePartial) minHeight += _messageHeight;
    return Stack(children: [
      Column(children: [
        _buildPanelHeader("AIデバッガー"),
        // The header and the bottom bar stay visible on low screens.
        Expanded(
          child: _MinHeightScroll(
            minHeight: minHeight,
            child: Column(children: [
              _buildSelectors(),
              if (hasTools) _buildTools(),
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
                      hintText: "問題や修正したい内容を入力",
                      filled: false,
                      contentPadding: EdgeInsets.all(12),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
              ),
              if (_screenshots.isNotEmpty) _buildAttachments(),
              if (hasVoicePartial)
                _buildMessage(
                  _voicePartial,
                  _subTextColor.withValues(alpha: 0.7),
                ),
              if (_status != null) _buildMessage(_status!, _subTextColor),
            ]),
          ),
        ),
        _buildBottomBar(),
      ]),
      if (_providerListOpen) _buildProviderList(),
    ]);
  }

  /// Header and padded body of the login, purchase and camera views.
  Widget _buildSubPanel(String title, List<Widget> children) =>
      _MinHeightScroll(
        minHeight: 300,
        child: Column(children: [
          _buildPanelHeader(title, showBack: true),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: children),
            ),
          ),
        ]),
      );

  Widget _buildError({int? maxLines}) => Align(
        alignment: Alignment.centerLeft,
        child: Text(
          _debugOperationError!,
          maxLines: maxLines,
          overflow: maxLines == null ? null : TextOverflow.ellipsis,
          style: const TextStyle(color: _errorColor, fontSize: 12),
        ),
      );

  Widget _buildNote(String text) => Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: const TextStyle(color: _subTextColor, fontSize: 12),
        ),
      );

  Widget _buildSectionTitle(String text) => Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
      );

  /// A framed row of the account, purchase and camera lists.
  Widget _buildListRow({
    required Widget title,
    Widget? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: ListTile(
          dense: true,
          visualDensity: VisualDensity.compact,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          tileColor: _backgroundColor,
          shape: _framed(_lineColor),
          title: title,
          subtitle: subtitle,
          trailing: trailing,
          onTap: onTap,
        ),
      );

  Widget _buildLoginPanel() {
    if (widget.accounts.isNotEmpty) {
      return _buildAccountSelectionLoginPanel();
    }
    return _buildManualLoginPanel();
  }

  Widget _buildManualLoginPanel() => _buildSubPanel("デバッグログイン", [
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
                  style: const TextStyle(fontSize: 14),
                  decoration: const InputDecoration(labelText: "メールアドレス"),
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
                  style: const TextStyle(fontSize: 14),
                  decoration: const InputDecoration(labelText: "パスワード"),
                ),
              ),
              if (_debugOperationError != null) ...[
                const SizedBox(height: 8),
                _buildError(),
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

  Widget _buildAccountSelectionLoginPanel() => _buildSubPanel("デバッグログイン", [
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
                child: _buildListRow(
                  title: Text(account.alias ?? account.id),
                  trailing: _debugOperationRunning
                      ? const SizedBox.square(
                          dimension: _iconSize,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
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
          _buildError(),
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
          child: FilledButton(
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
    return _buildSubPanel("デバッグ課金", [
      _buildSectionTitle("課金中"),
      const SizedBox(height: 6),
      Expanded(
        child: purchased.isEmpty
            ? const Align(
                alignment: Alignment.topLeft,
                child: Text(
                  "課金中のアイテムはありません",
                  style: TextStyle(color: _subTextColor, fontSize: 12),
                ),
              )
            : ListView.builder(
                itemCount: purchased.length,
                itemBuilder: (context, index) {
                  final product = purchased[index];
                  return _buildListRow(
                    title: Text(product.label),
                    subtitle: Text(product.id),
                    trailing: _FramedIconButton(
                      icon: LucideIcons.x,
                      tooltip: "課金解除: ${product.label}",
                      semanticLabel: "課金解除 ${product.id}",
                      onPressed: _debugOperationRunning
                          ? null
                          : () => _performCancelPurchase(product),
                    ),
                  );
                },
              ),
      ),
      const Divider(),
      if (_purchaseProducts.isEmpty)
        _buildNote("課金アイテムがありません")
      else if (available.isEmpty)
        _buildNote("すべてのアイテムが課金中です")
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
            icon: const Icon(LucideIcons.chevronDown, color: _subTextColor),
            decoration: const InputDecoration(labelText: "課金アイテム"),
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
        _buildError(maxLines: 2),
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
    return _buildSubPanel("デバッグカメラ", [
      _buildSectionTitle("設定中"),
      const SizedBox(height: 6),
      if (_activeCameraPicture == null)
        _buildNote("デバッグ画像は設定されていません")
      else
        _buildListRow(
          title: Text(_activeCameraPicture!.label),
          subtitle: Text(_activeCameraPicture!.id),
          trailing: _FramedIconButton(
            icon: LucideIcons.x,
            tooltip: "カメラ画像解除: ${_activeCameraPicture!.label}",
            semanticLabel: "カメラ画像解除 ${_activeCameraPicture!.id}",
            onPressed:
                _debugOperationRunning ? null : _performUnsetCameraPicture,
          ),
        ),
      const Divider(),
      const SizedBox(height: 6),
      if (_cameraPictures.isEmpty)
        _buildNote("カメラ画像がありません")
      else if (available.isEmpty)
        _buildNote("選択できるカメラ画像がありません")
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
            icon: const Icon(LucideIcons.chevronDown, color: _subTextColor),
            decoration: const InputDecoration(labelText: "カメラ画像"),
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
        _buildError(maxLines: 2),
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
    required _Tone tone,
    required IconData icon,
    required VoidCallback? onPressed,
  }) =>
      Tooltip(
        message: tooltip,
        child: Semantics(
          label: semanticLabel,
          button: true,
          child: _ControlButton(
            color: tone.fill.withValues(alpha: 0.2),
            borderColor: tone.border,
            onPressed: onPressed,
            child: Icon(icon, color: tone.icon),
          ),
        ),
      );

  Widget _buildSettingsDialog() => Positioned.fill(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: _aiDebugTheme,
          home: ColoredBox(
            color: Colors.black.withValues(alpha: 0.5),
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: 420, maxHeight: 560),
                child: Material(
                  color: _cardColor,
                  shape: _framed(_lineColor, 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(children: [
                          _FramedIconButton(
                            icon: LucideIcons.x,
                            semanticLabel: "設定を閉じる",
                            onPressed: () =>
                                setState(() => _settingsOpen = false),
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              "AIデバッガー設定",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        Flexible(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (widget.controller.providers.isNotEmpty) ...[
                                  _buildSectionTitle("プロバイダー"),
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
                                                label: Text(
                                                    _providerLabel(provider)),
                                                showCheckmark: false,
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
                                _buildSectionTitle("超過判定時間（秒）"),
                                const SizedBox(height: 8),
                                Row(children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _modelTimeoutController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      style: const TextStyle(fontSize: 14),
                                      decoration: const InputDecoration(
                                        labelText: "モデル読込",
                                        suffixText: "秒",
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
                                      style: const TextStyle(fontSize: 14),
                                      decoration: const InputDecoration(
                                        labelText: "インジケーター",
                                        suffixText: "秒",
                                      ),
                                    ),
                                  ),
                                ]),
                                if (_settingsError != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    _settingsError!,
                                    style: const TextStyle(
                                      color: _errorColor,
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
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, _controlSize),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                              ),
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
          _buildSectionTitle(title),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final value in AIDebugModel.values)
                ChoiceChip(
                  selected: value == model,
                  showCheckmark: false,
                  label: Text(_modelLabel(value)),
                  onSelected: (_) => onModelChanged(value),
                ),
              for (final value in AIDebugPermissionMode.values)
                ChoiceChip(
                  selected: value == mode,
                  showCheckmark: false,
                  label: Text(_modeLabel(value)),
                  onSelected: (_) => onModeChanged(value),
                ),
            ],
          ),
        ],
      );

  Widget _buildPreview() => Positioned.fill(
        child: ColoredBox(
          color: Colors.black.withValues(alpha: 0.85),
          child: Stack(children: [
            Center(child: InteractiveViewer(child: Image.memory(_preview!))),
            Positioned(
              right: 12,
              top: MediaQueryData.fromView(View.of(context)).padding.top + 12,
              child: Material(
                type: MaterialType.transparency,
                child: _FramedIconButton(
                  icon: LucideIcons.x,
                  semanticLabel: "プレビューを閉じる",
                  onPressed: () => setState(() => _preview = null),
                ),
              ),
            ),
          ]),
        ),
      );
}
