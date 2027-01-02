import "dart:async";
import "dart:convert";
import "dart:typed_data";

import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:masamune/masamune.dart";
import "package:masamune_ai_debugger/masamune_ai_debugger.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test("provider candidates normalize and saved selection migrates", () async {
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "provider-migration",
      providers: [" codex ", "", "claude", "codex", " custom-engine "],
      initialProvider: "codex",
    );
    expect(adapter.providers, ["codex", "claude", "custom-engine"]);
    expect(() => adapter.providers.add("gemini"), throwsUnsupportedError);
    expect((await adapter.controller.loadSettings()).provider, "codex");
    await adapter.controller.updateSettings(
      adapter.controller.settings.copyWith(provider: "custom-engine"),
    );
    final restored = AIDebuggerMasamuneAdapter(
      projectId: "provider-migration",
      providers: ["custom-engine"],
    );
    expect(
        (await restored.controller.loadSettings()).provider, "custom-engine");
    final removed = AIDebuggerMasamuneAdapter(
      projectId: "provider-migration",
      providers: ["gemini"],
      initialProvider: "gemini",
    );
    expect((await removed.controller.loadSettings()).provider, "gemini");
    final automatic =
        AIDebuggerMasamuneAdapter(projectId: "provider-migration");
    expect(automatic.providers, ["codex", "claude", "gemini"]);
    expect((await automatic.controller.loadSettings()).provider, isNull);
    await removed.controller.updateSettings(
      removed.controller.settings.copyWith(clearProvider: true),
    );
    final savedAutomatic = AIDebuggerMasamuneAdapter(
      projectId: "provider-migration",
      providers: ["gemini"],
      initialProvider: "gemini",
    );
    expect((await savedAutomatic.controller.loadSettings()).provider, isNull);
    expect(
        () => AIDebuggerMasamuneAdapter(
              providers: ["codex"],
              initialProvider: "claude",
            ),
        throwsArgumentError);
  });

  test("old settings retain models and use the initial provider", () async {
    SharedPreferences.setMockInitialValues({
      "masamune_ai_debugger.settings.v2.provider-old": jsonEncode({
        "manualModel": "astra",
      }),
    });
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "provider-old",
      providers: ["claude"],
      initialProvider: "claude",
    );
    final settings = await adapter.controller.loadSettings();
    expect(settings.provider, "claude");
    expect(settings.manualModel, AIDebugModel.astra);
  });

  test("all request kinds forward the selected provider", () async {
    for (final kind in ["manual", "error", "performance"]) {
      final bodies = <Map<String, Object?>>[];
      final adapter = AIDebuggerMasamuneAdapter(
        projectId: "provider-payload-$kind",
        endpoint: "https://example.test",
        apiKey: "test-key",
        providers: ["gemini"],
        initialProvider: "gemini",
        post: (url, headers, body) async {
          if (url.endsWith("/request") || url.endsWith("/incidents")) {
            bodies.add(body);
          }
          return {};
        },
      );
      if (kind == "manual") {
        await adapter.controller.send("test", []);
      } else if (kind == "error") {
        await adapter.controller
            .reportError(StateError("test"), StackTrace.current);
      } else {
        await adapter.controller.reportPerformanceTrace(
          category: "model",
          traceName: "test",
          startedAt: DateTime.now(),
          elapsed: const Duration(seconds: 10),
          threshold: const Duration(seconds: 5),
        );
      }
      expect(bodies.single["provider"], "gemini");
    }
    final bodies = <Map<String, Object?>>[];
    final automatic = AIDebuggerMasamuneAdapter(
      projectId: "provider-auto-payload",
      endpoint: "https://example.test",
      apiKey: "test-key",
      post: (url, headers, body) async {
        bodies.add(body);
        return {};
      },
    );
    await automatic.controller.send("test", []);
    expect(bodies.last.containsKey("provider"), isFalse);
  });

  test(
      "legacy callbacks capture providers independently during concurrent sends",
      () async {
    final entered = Completer<void>();
    final release = Completer<void>();
    final observed = <String, String?>{};
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "provider-concurrent",
      providers: ["codex", "claude"],
      initialProvider: "codex",
      registerRun: (_) async {},
      uploadEvents: (_, __) async {},
      sendRequest: (controller, instruction, screenshots) async {
        if (instruction == "first") {
          entered.complete();
          await release.future;
        }
        observed[instruction] = controller.currentProvider;
        return null;
      },
    );
    final first = adapter.controller.send("first", []);
    await entered.future;
    await adapter.controller.updateSettings(
      adapter.controller.settings.copyWith(provider: "claude"),
    );
    await adapter.controller.send("second", []);
    await adapter.controller.updateSettings(
      adapter.controller.settings.copyWith(clearProvider: true),
    );
    await adapter.controller.send("automatic", []);
    release.complete();
    await first;
    expect(observed, {"first": "codex", "second": "claude", "automatic": null});
  });

  testWidgets("provider dialog saves, cancels, and selects automatic",
      (tester) async {
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "provider-ui",
      providers: ["codex", "claude", "gemini"],
      initialProvider: "codex",
      registerRun: (_) async {},
      heartbeat: (_) async {},
      endRun: (_) async {},
    );
    await tester.pumpWidget(Builder(
        builder: (context) => adapter.onBuildApp(
              context,
              const MaterialApp(home: SizedBox()),
            )));
    await tester.pump();
    await tester.tap(find.byIcon(LucideIcons.sparkles));
    await tester.pump();
    Future<void> open() async {
      await tester.tap(find.byIcon(LucideIcons.settings));
      await tester.pump();
    }

    await open();
    expect(find.text("プロバイダー"), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, "Claude"));
    await tester.tap(find.text("キャンセル"));
    await tester.pump();
    expect(adapter.controller.settings.provider, "codex");
    await open();
    await tester.tap(find.widgetWithText(ChoiceChip, "Gemini"));
    await tester.tap(find.widgetWithText(FilledButton, "保存"));
    await tester.pumpAndSettle();
    expect(adapter.controller.settings.provider, "gemini");
    await open();
    await tester.tap(find.widgetWithText(ChoiceChip, "自動"));
    await tester.tap(find.widgetWithText(FilledButton, "保存"));
    await tester.pumpAndSettle();
    expect(adapter.controller.settings.provider, isNull);
    await tester.pumpWidget(const SizedBox());
    await adapter.controller.end();
  });

  testWidgets("auth snapshots stay observable and update while collapsed",
      (tester) async {
    final notifier = ChangeNotifier();
    var snapshot = const AIDebugAuthSnapshot(
      state: AIDebugAuthState.initializing,
      restoreState: AIDebugAuthRestoreState.running,
    );
    final adapter = AIDebuggerMasamuneAdapter(
      authSnapshot: () => snapshot,
      authListenable: notifier,
    );
    final semantics = tester.ensureSemantics();
    String observed(String field) => tester
        .getSemantics(find.bySemanticsIdentifier("ai_debugger_auth_$field"))
        .label;
    await tester.pumpWidget(Builder(
      builder: (context) =>
          adapter.onBuildApp(context, const MaterialApp(home: SizedBox())),
    ));
    await tester.pump();
    expect(observed("state"), "initializing");
    expect(observed("restore_state"), "running");
    expect(observed("login_count"), "unsupported");
    final bootId = observed("boot_id");
    snapshot = const AIDebugAuthSnapshot(
      state: AIDebugAuthState.authenticated,
      restoreState: AIDebugAuthRestoreState.completed,
      bootState: AIDebugAuthBootState.ready,
      identity: "opaque-user-1",
      loginCount: 0,
    );
    notifier.notifyListeners();
    await tester.pump();
    expect(observed("identity"), "opaque-user-1");
    expect(observed("state"), "authenticated");
    expect(observed("restore_state"), "completed");
    expect(observed("boot_state"), "ready");
    expect(observed("login_count"), "0");
    expect(observed("boot_id"), bootId);
    snapshot = const AIDebugAuthSnapshot(
      state: AIDebugAuthState.unauthenticated,
      restoreState: AIDebugAuthRestoreState.completed,
      bootState: AIDebugAuthBootState.ready,
      identity: "stale-user-must-not-leak",
      loginCount: 1,
    );
    notifier.notifyListeners();
    await tester.pump();
    expect(observed("identity"), "none");
    expect(observed("login_count"), "1");
    await tester.pumpWidget(const SizedBox());
    notifier.notifyListeners();
    notifier.dispose();
    semantics.dispose();
    await adapter.controller.end();
  });

  testWidgets("failed snapshots invalidate all previous identity evidence",
      (tester) async {
    final notifier = ChangeNotifier();
    var fail = false;
    final adapter = AIDebuggerMasamuneAdapter(
      authListenable: notifier,
      authSnapshot: () {
        if (fail) throw StateError("observation failed");
        return const AIDebugAuthSnapshot(
          state: AIDebugAuthState.authenticated,
          restoreState: AIDebugAuthRestoreState.completed,
          bootState: AIDebugAuthBootState.ready,
          identity: "opaque-real-user",
          loginCount: 0,
        );
      },
    );
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(Builder(
      builder: (context) =>
          adapter.onBuildApp(context, const MaterialApp(home: SizedBox())),
    ));
    await tester.pump();
    fail = true;
    notifier.notifyListeners();
    await tester.pump();
    expect(tester.takeException(), isA<StateError>());
    expect(
        tester
            .getSemantics(find.bySemanticsIdentifier("ai_debugger_auth_state"))
            .label,
        "error");
    for (final field in ["identity", "restore_state", "login_count"]) {
      expect(
          tester
              .getSemantics(
                  find.bySemanticsIdentifier("ai_debugger_auth_$field"))
              .label,
          "unsupported");
    }
    await tester.pumpWidget(const SizedBox());
    notifier.dispose();
    semantics.dispose();
    await adapter.controller.end();
  });

  testWidgets("incomplete snapshots never invent identity or login evidence",
      (tester) async {
    final adapter = AIDebuggerMasamuneAdapter(
      authSnapshot: () => const AIDebugAuthSnapshot(
        state: AIDebugAuthState.authenticated,
        identity: "",
        restoreState: AIDebugAuthRestoreState.failed,
        bootState: AIDebugAuthBootState.error,
      ),
    );
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(Builder(
      builder: (context) =>
          adapter.onBuildApp(context, const MaterialApp(home: SizedBox())),
    ));
    await tester.pump();
    for (final field in ["identity", "login_count"]) {
      expect(
          tester
              .getSemantics(
                  find.bySemanticsIdentifier("ai_debugger_auth_$field"))
              .label,
          "unsupported");
    }
    expect(
        tester
            .getSemantics(
                find.bySemanticsIdentifier("ai_debugger_auth_restore_state"))
            .label,
        "failed");
    expect(
        tester
            .getSemantics(
                find.bySemanticsIdentifier("ai_debugger_auth_boot_state"))
            .label,
        "error");
    semantics.dispose();
    await adapter.controller.end();
  });

  testWidgets("legacy auth cannot claim supported restore observation",
      (tester) async {
    final adapter = AIDebuggerMasamuneAdapter(
      login: (_, __) {},
      logout: () {},
      isLoggedIn: () => true,
    );
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(Builder(
      builder: (context) =>
          adapter.onBuildApp(context, const MaterialApp(home: SizedBox())),
    ));
    await tester.pump();
    for (final field in ["identity", "restore_state", "login_count"]) {
      expect(
          tester
              .getSemantics(
                  find.bySemanticsIdentifier("ai_debugger_auth_$field"))
              .label,
          "unsupported");
    }
    expect(
        tester
            .getSemantics(find.bySemanticsIdentifier("ai_debugger_auth_state"))
            .label,
        "unknown");
    semantics.dispose();
    await adapter.controller.end();
  });

  testWidgets("automation account aliases hide credentials and preserve login",
      (tester) async {
    String? receivedEmail;
    String? receivedPassword;
    var loggedIn = false;
    final adapter = AIDebuggerMasamuneAdapter(
      accounts: const [
        AIDebugAccount(
            id: "private@example.test",
            password: "secret-test-password",
            alias: "member")
      ],
      login: (email, password) {
        receivedEmail = email;
        receivedPassword = password;
        loggedIn = true;
      },
      logout: () => loggedIn = false,
      isLoggedIn: () => loggedIn,
    );
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(Builder(
      builder: (context) =>
          adapter.onBuildApp(context, const MaterialApp(home: SizedBox())),
    ));
    await tester.pump();
    await tester.tap(find.bySemanticsIdentifier("ai_debugger_open"));
    await tester.pump();
    await tester.tap(find.bySemanticsIdentifier("ai_debugger_auth_login"));
    await tester.pump();
    expect(find.text("private@example.test"), findsNothing);
    expect(find.text("secret-test-password"), findsNothing);
    await tester
        .tap(find.bySemanticsIdentifier("ai_debugger_auth_account_member"));
    await tester.pump();
    expect(receivedEmail, "private@example.test");
    expect(receivedPassword, "secret-test-password");
    await tester.tap(find.bySemanticsIdentifier("ai_debugger_auth_logout"));
    await tester.pump();
    expect(loggedIn, false);
    expect(find.bySemanticsIdentifier("ai_debugger_close"), findsOneWidget);
    semantics.dispose();
    await adapter.controller.end();
  });

  testWidgets("accounts without aliases expose stable slot identifiers",
      (tester) async {
    final adapter = AIDebuggerMasamuneAdapter(
      accounts: const [
        AIDebugAccount(id: "private@example.test", password: "test-password"),
        AIDebugAccount(id: "second@example.test", password: "second-password"),
      ],
      login: (_, __) {},
      logout: () {},
      isLoggedIn: () => false,
    );
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(Builder(
      builder: (context) =>
          adapter.onBuildApp(context, const MaterialApp(home: SizedBox())),
    ));
    await tester.pump();
    await tester.tap(find.bySemanticsIdentifier("ai_debugger_open"));
    await tester.pump();
    await tester.tap(find.bySemanticsIdentifier("ai_debugger_auth_login"));
    await tester.pump();

    expect(
      find.bySemanticsIdentifier("ai_debugger_auth_account_account_0"),
      findsOneWidget,
    );
    expect(
      find.bySemanticsIdentifier("ai_debugger_auth_account_account_1"),
      findsOneWidget,
    );
    expect(find.text("test-password"), findsNothing);

    semantics.dispose();
    await adapter.controller.end();
  });

  test("adapter reads the project ID from dart-define by default", () {
    final adapter = AIDebuggerMasamuneAdapter();

    expect(
      adapter.projectId,
      const String.fromEnvironment("MASAMUNE_AI_DEBUGGER_PROJECT_ID"),
    );
  });

  test("an explicit project ID overrides the dart-define", () {
    final adapter = AIDebuggerMasamuneAdapter(projectId: "explicit-project");

    expect(adapter.projectId, "explicit-project");
  });

  test("default SamuraiAI callbacks require a project ID", () async {
    AIDebugController.debugModeOverride = true;
    addTearDown(() => AIDebugController.debugModeOverride = null);
    final controller = AIDebugController(
      projectId: "",
      endpoint: "https://ai-debugger.example.test",
      apiKey: "test-key",
      maxSessionsPerHour: 6,
    );

    await expectLater(
      AIDebuggerMasamuneAdapter.defaultRegisterRun(controller),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          "message",
          "MASAMUNE_AI_DEBUGGER_PROJECT_ID is not configured",
        ),
      ),
    );
  });

  test("one reported error uses only the explicit incident endpoint", () async {
    final requests = <String>[];
    final controller = AIDebugController(
      projectId: "Users-example-app",
      endpoint: "https://ai-debugger.example.test",
      apiKey: "test-key",
      maxSessionsPerHour: 6,
      post: (url, headers, body) async {
        requests.add(Uri.parse(url).path);
        return {"success": true};
      },
    );

    await controller.reportError(StateError("boom"), StackTrace.current);
    await controller.reportError(StateError("boom"), StackTrace.current);

    expect(requests, hasLength(2));
    expect(requests.first, "/api/app-debug/runs");
    expect(requests.last, startsWith("/api/app-debug/runs/app-"));
    expect(requests.last, endsWith("/incidents"));
    expect(requests, isNot(contains(endsWith("/events"))));
  });

  test("numeric error fingerprints stay within normalized message bounds",
      () async {
    var incidentCount = 0;
    final controller = AIDebugController(
      projectId: "Users-example-app",
      endpoint: "https://ai-debugger.example.test",
      apiKey: "test-key",
      maxSessionsPerHour: 6,
      registerRun: (_) async {},
      reportIncident: (
        _, {
        required kind,
        required message,
        required stackTrace,
        required timestamp,
        required metadata,
      }) async {
        incidentCount += 1;
      },
    );

    await controller.reportError(
      StateError("challenge 123 failed"),
      StackTrace.current,
    );
    await controller.reportError(
      StateError("challenge 456 failed"),
      StackTrace.current,
    );

    expect(incidentCount, 1);
  });

  test("automatic incidents are deduplicated per launch and burst limited",
      () async {
    final incidents = <String>[];
    Future<void> report(
      AIDebugController _, {
      required String kind,
      required String message,
      required String stackTrace,
      required DateTime timestamp,
      required Map<String, Object?> metadata,
    }) async {
      incidents.add("$kind:$message");
    }

    final controller = AIDebugController(
      projectId: "Users-example-safety",
      endpoint: "https://ai-debugger.example.test",
      apiKey: "test-key",
      maxSessionsPerHour: 6,
      registerRun: (_) async {},
      reportIncident: report,
    );

    await controller.reportError(
      StateError("first failure"),
      StackTrace.current,
    );
    await controller.reportPerformanceTrace(
      category: "model_load",
      traceName: "SlowModel.load",
      startedAt: DateTime.now(),
      elapsed: const Duration(seconds: 6),
      threshold: const Duration(seconds: 5),
    );

    expect(incidents, ["exception:Bad state: first failure"]);

    await Future<void>.delayed(const Duration(milliseconds: 1100));
    await controller.reportError(
      StateError("first failure"),
      StackTrace.current,
    );
    expect(incidents, ["exception:Bad state: first failure"]);

    await controller.reportPerformanceTrace(
      category: "model_load",
      traceName: "SlowModel.load",
      startedAt: DateTime.now(),
      elapsed: const Duration(seconds: 6),
      threshold: const Duration(seconds: 5),
    );
    expect(incidents, [
      "exception:Bad state: first failure",
      "performance:Performance threshold exceeded: SlowModel.load",
    ]);

    final nextLaunchController = AIDebugController(
      projectId: "Users-example-safety",
      endpoint: "https://ai-debugger.example.test",
      apiKey: "test-key",
      maxSessionsPerHour: 6,
      registerRun: (_) async {},
      reportIncident: report,
    );
    await nextLaunchController.reportError(
      StateError("first failure"),
      StackTrace.current,
    );

    expect(incidents.last, "exception:Bad state: first failure");
    expect(incidents, hasLength(3));
  });

  test("foreground heartbeat and end use the same run", () async {
    final requests = <String>[];
    final controller = AIDebugController(
      projectId: "Users-example-app",
      endpoint: "https://ai-debugger.example.test",
      apiKey: "test-key",
      maxSessionsPerHour: 6,
      post: (url, headers, body) async {
        requests.add(Uri.parse(url).path);
        return {"success": true};
      },
    );

    final runId = controller.runId;
    await controller.resume();
    controller.pause();
    await controller.end();
    await controller.end();

    expect(requests, [
      "/api/app-debug/runs",
      "/api/app-debug/runs/$runId/heartbeat",
      "/api/app-debug/runs/$runId/end",
    ]);
  });

  test("failed registration can be retried", () async {
    var registrationAttempts = 0;
    final controller = AIDebugController(
      projectId: "Users-example-app",
      endpoint: "https://ai-debugger.example.test",
      apiKey: "test-key",
      maxSessionsPerHour: 6,
      post: (url, headers, body) async {
        if (Uri.parse(url).path == "/api/app-debug/runs") {
          registrationAttempts += 1;
          if (registrationAttempts == 1) throw StateError("offline");
        }
        return {"success": true};
      },
    );

    await expectLater(controller.register(), throwsStateError);
    await controller.register();

    expect(registrationAttempts, 2);
  });

  test("expired heartbeat rotates the run and registers again", () async {
    final requests = <String>[];
    var heartbeatAttempts = 0;
    final controller = AIDebugController(
      projectId: "Users-example-app",
      endpoint: "https://ai-debugger.example.test",
      apiKey: "test-key",
      maxSessionsPerHour: 6,
      post: (url, headers, body) async {
        final path = Uri.parse(url).path;
        requests.add(path);
        if (path.endsWith("/heartbeat") && heartbeatAttempts++ == 0) {
          throw const AIDebugHttpException(410, "stopped");
        }
        return {"success": true};
      },
    );

    final expiredRunId = controller.runId;
    await controller.heartbeat();

    expect(controller.runId, isNot(expiredRunId));
    expect(
        requests.where((path) => path == "/api/app-debug/runs"), hasLength(2));
    expect(requests, contains("/api/app-debug/runs/$expiredRunId/heartbeat"));
    expect(requests.last, "/api/app-debug/runs/${controller.runId}/heartbeat");
  });

  test("custom callbacks work without SamuraiAI configuration", () async {
    final calls = <String>[];
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "custom-project",
      contextProvider: () => const AIDebugContextSnapshot(
        pageName: "CustomPage",
        values: {"count": 3},
      ),
      registerRun: (controller) async {
        calls.add("register:${controller.runId}");
      },
      heartbeat: (controller) async {
        calls.add("heartbeat:${controller.runId}");
      },
      endRun: (controller) async {
        calls.add("end:${controller.runId}");
      },
      uploadScreenshot: (controller, bytes, {required name}) async {
        calls.add("screenshot:$name:${bytes.length}");
        return "custom-screenshot";
      },
      sendRequest: (controller, instruction, screenshotNames) async {
        calls.add(
          "request:$instruction:${screenshotNames.join(",")}:${controller.currentContext?.pageName}",
        );
        return "custom-session";
      },
      reportIncident: (
        controller, {
        required kind,
        required message,
        required stackTrace,
        required timestamp,
        required metadata,
      }) async {
        calls.add("incident:$kind:$message");
      },
      uploadEvents: (controller, events) async {
        calls.add("events:${events.length}");
      },
    );
    final controller = adapter.controller;

    await controller.resume();
    controller.pause();
    expect(
      await controller.upload(Uint8List.fromList([1, 2, 3]), name: "image.png"),
      "custom-screenshot",
    );
    expect(await controller.send("custom instruction", const []),
        "custom-session");
    controller.addLog("custom-log", const {"value": 1});
    await controller.flushLogs();
    await controller.reportError(
        StateError("custom error"), StackTrace.current);
    await controller.end();

    expect(calls.where((call) => call.startsWith("register:")), hasLength(1));
    expect(calls, contains(startsWith("heartbeat:")));
    expect(calls, contains("screenshot:image.png:3"));
    expect(calls, contains("request:custom instruction::CustomPage"));
    expect(calls, contains("events:1"));
    expect(calls,
        contains(contains("incident:exception:Bad state: custom error")));
    expect(calls, contains(startsWith("end:")));
  });

  test("disabled debug mode prevents controller communication", () async {
    final calls = <String>[];
    AIDebugController.debugModeOverride = false;
    addTearDown(() => AIDebugController.debugModeOverride = null);
    final controller = AIDebugController(
      projectId: "Users-example-app",
      endpoint: "",
      apiKey: "",
      maxSessionsPerHour: 6,
      registerRun: (_) async => calls.add("register"),
      heartbeatCallback: (_) async => calls.add("heartbeat"),
      endRun: (_) async => calls.add("end"),
      uploadScreenshot: (_, __, {required name}) async {
        calls.add("upload");
        return name;
      },
      sendRequest: (_, __, ___) async {
        calls.add("send");
        return "session";
      },
      reportIncident: (
        _, {
        required kind,
        required message,
        required stackTrace,
        required timestamp,
        required metadata,
      }) async =>
          calls.add("incident"),
      uploadEvents: (_, __) async => calls.add("events"),
    );

    await controller.register();
    await controller.resume();
    await controller.heartbeat();
    expect(
      await controller.upload(Uint8List.fromList([1]), name: "image.png"),
      isEmpty,
    );
    expect(await controller.send("instruction", const []), isNull);
    await controller.reportError(StateError("boom"), StackTrace.current);
    await controller.reportPerformanceTrace(
      category: "model_load",
      traceName: "ExampleModel.load",
      startedAt: DateTime.now(),
      elapsed: const Duration(seconds: 6),
      threshold: const Duration(seconds: 5),
    );
    controller.addLog("event", const {"value": 1});
    await controller.flushLogs();
    await controller.end();

    await AIDebuggerMasamuneAdapter.defaultRegisterRun(controller);
    expect(
      await AIDebuggerMasamuneAdapter.defaultUploadScreenshot(
        controller,
        Uint8List.fromList([1]),
        name: "image.png",
      ),
      isEmpty,
    );
    expect(
      await AIDebuggerMasamuneAdapter.defaultSendRequest(
        controller,
        "instruction",
        const [],
      ),
      isNull,
    );
    expect(calls, isEmpty);
  });

  test("all requests default to bypassPermissions", () {
    const settings = AIDebugSettings();
    expect(
      settings.manualPermissionMode,
      AIDebugPermissionMode.bypassPermissions,
    );
    expect(
      settings.errorPermissionMode,
      AIDebugPermissionMode.bypassPermissions,
    );
    expect(
      settings.performancePermissionMode,
      AIDebugPermissionMode.bypassPermissions,
    );
  });

  test("settings persist per project", () async {
    final first = AIDebugController(
      projectId: "Users-example-settings-a",
      endpoint: "",
      apiKey: "",
      maxSessionsPerHour: 6,
    );
    const saved = AIDebugSettings(
      manualModel: AIDebugModel.astra,
      manualPermissionMode: AIDebugPermissionMode.bypassPermissions,
      errorModel: AIDebugModel.sol,
      errorPermissionMode: AIDebugPermissionMode.bypassPermissions,
      performanceModel: AIDebugModel.luna,
      modelLoadTimeout: Duration(milliseconds: 2500),
      indicatorTimeout: Duration(seconds: 17),
    );
    await first.updateSettings(saved);

    final restored = await AIDebugController(
      projectId: "Users-example-settings-a",
      endpoint: "",
      apiKey: "",
      maxSessionsPerHour: 6,
    ).loadSettings();
    final otherProject = await AIDebugController(
      projectId: "Users-example-settings-b",
      endpoint: "",
      apiKey: "",
      maxSessionsPerHour: 6,
    ).loadSettings();

    expect(restored.manualModel, AIDebugModel.astra);
    expect(
      restored.manualPermissionMode,
      AIDebugPermissionMode.bypassPermissions,
    );
    expect(restored.errorModel, AIDebugModel.sol);
    expect(restored.performanceModel, AIDebugModel.luna);
    expect(restored.modelLoadTimeout, const Duration(milliseconds: 2500));
    expect(restored.indicatorTimeout, const Duration(seconds: 17));
    expect(otherProject.manualModel, AIDebugModel.sol);
  });

  test("legacy model aliases migrate from persisted settings", () async {
    const aliases = {
      "mythos": AIDebugModel.astra,
      "opus": AIDebugModel.sol,
      "sonnet": AIDebugModel.terra,
      "haiku": AIDebugModel.luna,
    };
    SharedPreferences.setMockInitialValues({
      for (final alias in aliases.keys)
        "masamune_ai_debugger.settings.v2.Users-example-settings-$alias":
            jsonEncode({
          "manualModel": alias,
          "manualPermissionMode": "plan",
          "errorModel": alias,
          "errorPermissionMode": "plan",
          "performanceModel": alias,
          "performancePermissionMode": "bypassPermissions",
          "modelLoadTimeoutMs": 5000,
          "indicatorTimeoutMs": 10000,
        }),
    });

    for (final entry in aliases.entries) {
      final restored = await AIDebugController(
        projectId: "Users-example-settings-${entry.key}",
        endpoint: "",
        apiKey: "",
        maxSessionsPerHour: 6,
      ).loadSettings();

      expect(restored.manualModel, entry.value);
      expect(restored.errorModel, entry.value);
      expect(restored.performanceModel, entry.value);
      expect(
        restored.performancePermissionMode,
        AIDebugPermissionMode.bypassPermissions,
      );
    }
  });

  test("legacy public model aliases resolve to canonical names", () {
    // ignore: deprecated_member_use
    expect(AIDebugModel.mythos.name, "astra");
    // ignore: deprecated_member_use
    expect(AIDebugModel.opus.name, "sol");
    // ignore: deprecated_member_use
    expect(AIDebugModel.sonnet.name, "terra");
    // ignore: deprecated_member_use
    expect(AIDebugModel.haiku.name, "luna");
  });

  test("manual and incident requests include selected model and mode",
      () async {
    final requests = <MapEntry<String, Map<String, Object?>>>[];
    final controller = AIDebugController(
      projectId: "Users-example-options",
      endpoint: "https://ai-debugger.example.test",
      apiKey: "test-key",
      maxSessionsPerHour: 6,
      contextProvider: () => const AIDebugContextSnapshot(
        pageName: "CheckoutPage",
        route: "/checkout",
        values: {
          "cartCount": 2,
          "apiToken": "must-not-leak",
          "email": "customer@example.com",
        },
      ),
      settings: const AIDebugSettings(
        errorModel: AIDebugModel.sol,
        errorPermissionMode: AIDebugPermissionMode.bypassPermissions,
      ),
      post: (url, headers, body) async {
        requests.add(MapEntry(Uri.parse(url).path, body));
        return {"success": true};
      },
    );

    await controller.send(
      "manual",
      const [],
      model: AIDebugModel.astra,
      permissionMode: AIDebugPermissionMode.bypassPermissions,
    );
    await controller.reportError(StateError("configured"), StackTrace.current);

    final manual = requests.singleWhere(
      (request) => request.key.endsWith("/request"),
    );
    final incident = requests.singleWhere(
      (request) => request.key.endsWith("/incidents"),
    );
    expect(manual.value["model"], "astra");
    expect(manual.value["permissionMode"], "bypassPermissions");
    expect(incident.value["model"], "sol");
    expect(incident.value["permissionMode"], "bypassPermissions");
    for (final request in [manual, incident]) {
      final context = request.value["context"] as Map<String, Object?>;
      expect(context["pageName"], "CheckoutPage");
      expect(context["route"], "/checkout");
      final values = context["values"] as Map<String, Object?>;
      expect(values["cartCount"], 2);
      expect(values["apiToken"], "[REDACTED]");
      expect(values["email"], "[REDACTED_EMAIL]");
    }
  });

  test("context provider failures do not block a manual request", () async {
    final requests = <Map<String, Object?>>[];
    final controller = AIDebugController(
      projectId: "Users-example-context-failure",
      endpoint: "https://ai-debugger.example.test",
      apiKey: "test-key",
      maxSessionsPerHour: 6,
      contextProvider: () => throw StateError("context unavailable"),
      post: (url, headers, body) async {
        if (Uri.parse(url).path.endsWith("/request")) requests.add(body);
        return {"success": true, "sessionId": "session-test"};
      },
    );

    expect(await controller.send("manual", const []), "session-test");
    expect(requests, hasLength(1));
    expect(requests.single.containsKey("context"), isFalse);
  });

  test("slow model trace reports one performance incident", () async {
    final requests = <MapEntry<String, Map<String, Object?>>>[];
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-app",
      endpoint: "https://ai-debugger.example.test",
      apiKey: "test-key",
      modelLoadTimeout: const Duration(milliseconds: 5),
      indicatorTimeout: const Duration(seconds: 1),
      post: (url, headers, body) async {
        requests.add(MapEntry(Uri.parse(url).path, body));
        return {"success": true};
      },
    );
    final trace = adapter.loggerAdapters.single.trace(
      "katana.model.load|document|load|ExampleModel",
    );
    final startedAt = DateTime.now();

    await trace.start(startedAt);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    await trace.stop(startedAt, DateTime.now());
    await Future<void>.delayed(const Duration(milliseconds: 10));

    final incidents = requests.where(
      (request) => request.key.endsWith("/incidents"),
    );
    expect(incidents, hasLength(1));
    expect(incidents.single.value["kind"], "performance");
    expect(
      (incidents.single.value["metadata"] as Map)["category"],
      "model_load",
    );
    await adapter.controller.end();
  });

  test("completed indicator trace cancels its performance timer", () async {
    final requests = <String>[];
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-app",
      endpoint: "https://ai-debugger.example.test",
      apiKey: "test-key",
      modelLoadTimeout: const Duration(seconds: 1),
      indicatorTimeout: const Duration(milliseconds: 30),
      post: (url, headers, body) async {
        requests.add(Uri.parse(url).path);
        return {"success": true};
      },
    );
    final trace = adapter.loggerAdapters.single.trace(
      "katana.indicator.show|ExamplePage.load@package:example/page.dart",
    );
    final startedAt = DateTime.now();

    await trace.start(startedAt);
    await trace.stop(startedAt, DateTime.now());
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(requests.where((path) => path.endsWith("/incidents")), isEmpty);
    await adapter.controller.end();
  });

  for (final clockChange in ["fixed", "changed", "cleared"]) {
    test("trace elapsed ignores $clockChange application clock", () async {
      final incidents = <Map<String, Object?>>[];
      final events = <Map<String, Object?>>[];
      final controllerAdapter = AIDebuggerMasamuneAdapter(
        projectId: "trace-clock-observed-$clockChange",
        modelLoadTimeout: const Duration(milliseconds: 5),
        registerRun: (_) async {},
        uploadEvents: (_, batch) async => events.addAll(batch),
        reportIncident: (
          _, {
          required kind,
          required message,
          required stackTrace,
          required timestamp,
          required metadata,
        }) async =>
            incidents.add(metadata),
      );
      Clock.setTestCurrentTime(DateTime(2020));
      addTearDown(() => Clock.setTestCurrentTime(null));
      final startedAt = Clock.now();
      final trace = controllerAdapter.loggerAdapters.single.trace(
        "katana.model.load|document|load|ClockModel",
      );
      final wallStartedAt = DateTime.now().toUtc();
      await trace.start(startedAt);
      if (clockChange == "changed") {
        Clock.setTestCurrentTime(DateTime(2030));
      } else if (clockChange == "cleared") {
        Clock.setTestCurrentTime(null);
      }
      await Future<void>.delayed(const Duration(milliseconds: 30));
      await trace.stop(startedAt, Clock.now());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await controllerAdapter.controller.flushLogs();
      expect(incidents, hasLength(1));
      final recordedStart =
          DateTime.parse(incidents.single["startedAt"] as String);
      expect(recordedStart.isBefore(wallStartedAt), isFalse);
      expect(recordedStart.isAfter(DateTime.now().toUtc()), isFalse);
      expect(incidents.single["elapsedMs"], inInclusiveRange(5, 2000));
      final event = events.single["message"]! as String;
      final parameters = jsonDecode(event.substring(event.indexOf("{"))) as Map;
      expect(parameters["duration_ms"], inInclusiveRange(5, 2000));
      expect(parameters["threshold_exceeded"], true);
      await controllerAdapter.controller.end();
    });
  }

  test("stopping while settings load never arms a timeout", () async {
    final incidents = <Map<String, Object?>>[];
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "trace-settings-race",
      indicatorTimeout: const Duration(milliseconds: 5),
      registerRun: (_) async {},
      uploadEvents: (_, __) async {},
      reportIncident: (
        _, {
        required kind,
        required message,
        required stackTrace,
        required timestamp,
        required metadata,
      }) async =>
          incidents.add(metadata),
    );
    final trace = adapter.loggerAdapters.single.trace(
      "katana.indicator.show|SettingsRace",
    );
    final startedAt = DateTime.now();
    final start = trace.start(startedAt);
    await trace.stop(startedAt, startedAt);
    await start;
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(incidents, isEmpty);
    await adapter.controller.end();
  });

  testWidgets("debug toggle opens the AI Debugger panel and stays on screen",
      (tester) async {
    final adapter = AIDebuggerMasamuneAdapter(projectId: "Users-example-app");
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => adapter.onBuildApp(
            context,
            const ColoredBox(color: Colors.blue),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byIcon(LucideIcons.sparkles), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.sparkles));
    await tester.pump();
    expect(find.text("AIデバッガー"), findsOneWidget);
    expect(find.byIcon(LucideIcons.camera), findsOneWidget);
    expect(find.byIcon(LucideIcons.settings), findsOneWidget);
    expect(find.bySemanticsLabel("不具合修正"), findsOneWidget);
    expect(find.byIcon(LucideIcons.bug), findsOneWidget);
    expect(find.bySemanticsLabel("Mode bypassPermissions"), findsOneWidget);
    expect(find.bySemanticsLabel("Model Sol"), findsOneWidget);
    expect(find.byIcon(LucideIcons.send), findsOneWidget);
    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.textAlignVertical, TextAlignVertical.top);
    expect(textField.style?.fontSize, 14);
    expect(
      tester.getSize(find.byType(TextField)).height,
      greaterThanOrEqualTo(130),
    );

    await tester.drag(
      find.byIcon(LucideIcons.sparkles).first,
      const Offset(2000, 2000),
    );
    await tester.pump();
    final panel = tester.getRect(find.text("AIデバッガー"));
    expect(panel.right, lessThanOrEqualTo(800));
    expect(panel.bottom, lessThanOrEqualTo(600));
  });

  testWidgets("the panel opens next to the button, which also closes it",
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();
    final adapter = AIDebuggerMasamuneAdapter(projectId: "Users-example-place");
    await tester.pumpWidget(
      Builder(
        builder: (context) => adapter.onBuildApp(
          context,
          const MaterialApp(home: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    await tester.pump();
    final open = find.bySemanticsIdentifier("ai_debugger_open");
    final toggle = find.bySemanticsIdentifier("ai_debugger_toggle");
    final panel = find.byType(Navigator).last;
    // The top right corner, like SamuraiAI.
    expect(tester.getRect(open), const Rect.fromLTWH(304, 64, 48, 48));

    await tester.tap(open);
    await tester.pump();
    expect(open, findsNothing);
    expect(tester.getRect(toggle), const Rect.fromLTWH(304, 64, 48, 48));
    // 344 and the status line (the endpoint is not configured).
    expect(tester.getRect(panel), const Rect.fromLTWH(8, 120, 344, 400));

    // The keyboard does not cover the panel.
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pump();
    expect(tester.getRect(panel).bottom, 412);
    expect(tester.takeException(), isNull);
    tester.view.resetViewInsets();
    await tester.pump();

    // In the lower half the panel is above the button.
    await tester.drag(toggle, const Offset(0, 500));
    await tester.pump();
    expect(
      tester.getRect(panel).bottom,
      closeTo(tester.getRect(toggle).top - 8, 0.01),
    );

    await tester.tap(toggle);
    await tester.pump();
    expect(find.text("AIデバッガー"), findsNothing);
    expect(open, findsOneWidget);
    semantics.dispose();
    await adapter.controller.end();
  });

  testWidgets("settings dialog edits and persists incident settings",
      (tester) async {
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-settings-widget",
    );
    await tester.pumpWidget(
      Builder(
        builder: (context) => adapter.onBuildApp(
          context,
          const MaterialApp(home: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(LucideIcons.sparkles));
    await tester.pump();
    await tester.tap(find.byIcon(LucideIcons.settings));
    await tester.pump();

    expect(find.text("AIデバッガー設定"), findsOneWidget);
    expect(find.text("エラー時"), findsOneWidget);
    expect(find.text("計測超過時"), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, "Sol").first);
    await tester.tap(find.widgetWithText(ChoiceChip, "Plan").first);
    final timeoutFields = find.byType(TextField);
    await tester.enterText(timeoutFields.at(1), "7.5");
    await tester.enterText(timeoutFields.at(2), "12");
    await tester.tap(find.widgetWithText(FilledButton, "保存"));
    await tester.pumpAndSettle();

    final settings = adapter.controller.settings;
    expect(settings.errorModel, AIDebugModel.sol);
    expect(settings.errorPermissionMode, AIDebugPermissionMode.plan);
    expect(settings.modelLoadTimeout, const Duration(milliseconds: 7500));
    expect(settings.indicatorTimeout, const Duration(seconds: 12));
  });

  testWidgets("successful manual send closes the AI Debugger panel",
      (tester) async {
    final requests = <MapEntry<String, Map<String, Object?>>>[];
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-app",
      endpoint: "https://ai-debugger.example.test",
      apiKey: "test-key",
      post: (url, headers, body) async {
        final path = Uri.parse(url).path;
        requests.add(MapEntry(path, body));
        if (path.endsWith("/request")) {
          return {"success": true, "sessionId": "session-test"};
        }
        return {"success": true};
      },
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => adapter.onBuildApp(
            context,
            const ColoredBox(color: Colors.blue),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byIcon(LucideIcons.sparkles));
    await tester.pump();
    await tester.enterText(find.byType(TextField), "調査してください");
    await tester.tap(find.byIcon(LucideIcons.send));
    await tester.pumpAndSettle();

    expect(find.text("AIデバッガー"), findsNothing);
    expect(find.byIcon(LucideIcons.sparkles), findsOneWidget);
    final request = requests.singleWhere(
      (request) => request.key.endsWith("/request"),
    );
    expect(request.value["instruction"], "調査してください");
    final context = request.value["context"] as Map<String, Object?>;
    expect(context["widgetTree"], contains("ColoredBox"));
    await adapter.controller.end();
  });

  testWidgets("panel selects the AI and shows the project of the run",
      (tester) async {
    final requests = <MapEntry<String, Map<String, Object?>>>[];
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-selectors",
      endpoint: "https://ai-debugger.example.test",
      apiKey: "test-key",
      post: (url, headers, body) async {
        requests.add(MapEntry(Uri.parse(url).path, body));
        return {
          "success": true,
          "project": {"name": "example-project"},
        };
      },
    );
    await tester.pumpWidget(Builder(
        builder: (context) => adapter.onBuildApp(
              context,
              const MaterialApp(home: SizedBox()),
            )));
    await tester.pump();
    await tester.tap(find.byIcon(LucideIcons.sparkles));
    await tester.pumpAndSettle();

    expect(find.text("example-project"), findsOneWidget);
    expect(find.bySemanticsLabel("プロジェクト example-project"), findsOneWidget);
    await tester.tap(find.bySemanticsLabel("AIの選択 自動"));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("AI Claude"));
    await tester.pumpAndSettle();
    expect(adapter.controller.settings.provider, "claude");
    expect(find.bySemanticsLabel("AIの選択 Claude"), findsOneWidget);
    expect(find.bySemanticsLabel("AI Claude"), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await adapter.controller.end();
  });

  testWidgets("workflow improvement send prepends the kiwame improve command",
      (tester) async {
    final instructions = <Object?>[];
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-improve",
      endpoint: "https://ai-debugger.example.test",
      apiKey: "test-key",
      post: (url, headers, body) async {
        if (url.endsWith("/request")) instructions.add(body["instruction"]);
        return {"success": true};
      },
    );
    await tester.pumpWidget(Builder(
        builder: (context) => adapter.onBuildApp(
              context,
              const MaterialApp(home: SizedBox()),
            )));
    await tester.pump();
    await tester.tap(find.byIcon(LucideIcons.sparkles));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("不具合修正"));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("要件修正"));
    await tester.pump();
    expect(find.bySemanticsLabel("基準改善"), findsOneWidget);
    await tester.enterText(find.byType(TextField), "基準を直してください");
    await tester.tap(find.byIcon(LucideIcons.send));
    await tester.pumpAndSettle();

    expect(instructions, ["/dev:kiwame:improve\n\n基準を直してください"]);
    await tester.pumpWidget(const SizedBox());
    await adapter.controller.end();
  });

  testWidgets("created incident sessions show a temporary notification",
      (tester) async {
    var sessionCreated = true;
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-incident-notification",
      endpoint: "https://ai-debugger.example.test",
      apiKey: "test-key",
      post: (url, headers, body) async {
        if (Uri.parse(url).path.endsWith("/incidents")) {
          return {
            "success": true,
            "sessionCreated": sessionCreated,
            "sessionId": sessionCreated ? "incident-session" : null,
          };
        }
        return {"success": true};
      },
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => adapter.onBuildApp(
            context,
            const ColoredBox(color: Colors.blue),
          ),
        ),
      ),
    );
    await tester.pump();

    await AIDebuggerMasamuneAdapter.defaultConfiguredReportIncident(
      adapter.controller,
      kind: "exception",
      message: "boom",
      stackTrace: "stack",
      timestamp: DateTime.now(),
      metadata: const {},
      model: AIDebugModel.sol,
      permissionMode: AIDebugPermissionMode.plan,
    );
    await tester.pump();
    expect(
      find.text("想定外エラーを検出し、AIセッションを作成しました"),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 4));
    expect(
      find.text("想定外エラーを検出し、AIセッションを作成しました"),
      findsNothing,
    );

    sessionCreated = false;
    await AIDebuggerMasamuneAdapter.defaultConfiguredReportIncident(
      adapter.controller,
      kind: "exception",
      message: "deduplicated",
      stackTrace: "stack",
      timestamp: DateTime.now(),
      metadata: const {},
      model: AIDebugModel.sol,
      permissionMode: AIDebugPermissionMode.plan,
    );
    await tester.pump();
    expect(
      find.text("想定外エラーを検出し、AIセッションを作成しました"),
      findsNothing,
    );

    sessionCreated = true;
    await AIDebuggerMasamuneAdapter.defaultConfiguredReportIncident(
      adapter.controller,
      kind: "performance",
      message: "slow trace",
      stackTrace: "",
      timestamp: DateTime.now(),
      metadata: const {"thresholdMs": 5000},
      model: AIDebugModel.terra,
      permissionMode: AIDebugPermissionMode.plan,
    );
    await tester.pump();
    expect(
      find.text("処理時間のしきい値超過を検出し、AIセッションを作成しました"),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 4));
    await adapter.controller.end();
  });

  testWidgets("requirements edit send prepends the kiwame edit command",
      (tester) async {
    final requests = <MapEntry<String, Map<String, Object?>>>[];
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-requirements-edit",
      endpoint: "https://ai-debugger.example.test",
      apiKey: "test-key",
      post: (url, headers, body) async {
        requests.add(MapEntry(Uri.parse(url).path, body));
        return {"success": true, "sessionId": "session-test"};
      },
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => adapter.onBuildApp(
            context,
            const ColoredBox(color: Colors.blue),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byIcon(LucideIcons.sparkles));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("不具合修正"));
    await tester.pump();

    expect(find.bySemanticsLabel("要件修正"), findsOneWidget);
    expect(find.byIcon(LucideIcons.notebookPen), findsOneWidget);

    await tester.enterText(find.byType(TextField), "要件を変更してください");
    await tester.tap(find.byIcon(LucideIcons.send));
    await tester.pumpAndSettle();

    final request = requests.singleWhere(
      (request) => request.key.endsWith("/request"),
    );
    expect(
      request.value["instruction"],
      "/dev:kiwame:edit\n\n要件を変更してください",
    );
    await adapter.controller.end();
  });

  group("AIDebugAccount.parse", () {
    test("returns empty list for empty source", () {
      expect(AIDebugAccount.parse(""), isEmpty);
    });

    test("parses simple id:password entries", () {
      final accounts =
          AIDebugAccount.parse("a@example.com:p1,b@example.com:p2");
      expect(accounts, hasLength(2));
      expect(accounts[0].id, "a@example.com");
      expect(accounts[0].password, "p1");
      expect(accounts[1].id, "b@example.com");
      expect(accounts[1].password, "p2");
    });

    test("trims whitespace around entries and ids", () {
      final accounts = AIDebugAccount.parse(" a:p1 , b:p2 ");
      expect(accounts.map((e) => e.id).toList(), ["a", "b"]);
      expect(accounts.map((e) => e.password).toList(), ["p1", "p2"]);
    });

    test("skips empty entries such as trailing commas", () {
      final accounts = AIDebugAccount.parse("a:p1,,b:p2,");
      expect(accounts.map((e) => e.id).toList(), ["a", "b"]);
    });

    test("splits on the first colon so passwords may contain colons", () {
      final accounts = AIDebugAccount.parse("user:pa:ss:word");
      expect(accounts, hasLength(1));
      expect(accounts[0].id, "user");
      expect(accounts[0].password, "pa:ss:word");
    });

    test("skips entries without colon, without id, or without password", () {
      expect(AIDebugAccount.parse("invalid"), isEmpty);
      expect(AIDebugAccount.parse(":password"), isEmpty);
      expect(AIDebugAccount.parse("id:"), isEmpty);
    });

    test("keeps only the first entry for a duplicated id", () {
      final accounts = AIDebugAccount.parse("a:p1,a:p2");
      expect(accounts, hasLength(1));
      expect(accounts[0].password, "p1");
    });
  });

  testWidgets("debug login UI shows account list when accounts are provided",
      (tester) async {
    var loggedIn = false;
    String? receivedEmail;
    String? receivedPassword;
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-debug-accounts",
      accounts: const [
        AIDebugAccount(id: "admin@example.com", password: "adminPass"),
        AIDebugAccount(id: "user@example.com", password: "userPass"),
      ],
      login: (email, password) {
        receivedEmail = email;
        receivedPassword = password;
        loggedIn = true;
      },
      logout: () => loggedIn = false,
      isLoggedIn: () => loggedIn,
    );
    await tester.pumpWidget(
      Builder(
        builder: (context) => adapter.onBuildApp(
          context,
          const MaterialApp(home: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("AI Debuggerを開く"));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("AIデバッガー認証"));
    await tester.pump();

    expect(
      find.bySemanticsLabel("デバッグログイン メールアドレス"),
      findsNothing,
    );
    expect(
      find.bySemanticsLabel("デバッグログイン パスワード"),
      findsNothing,
    );
    expect(find.bySemanticsLabel("デバッグログイン実行"), findsNothing);
    expect(find.text("admin@example.com"), findsOneWidget);
    expect(find.text("user@example.com"), findsOneWidget);
    expect(find.text("adminPass"), findsNothing);
    expect(find.text("userPass"), findsNothing);

    await tester.tap(
      find.bySemanticsLabel("デバッグアカウントログイン admin@example.com"),
    );
    await tester.pump();

    expect(receivedEmail, "admin@example.com");
    expect(receivedPassword, "adminPass");
    expect(loggedIn, isTrue);
    expect(find.text("AIデバッガー"), findsOneWidget);
    await adapter.controller.end();
  });

  testWidgets("debug login account UI keeps anonymous login button",
      (tester) async {
    var loggedIn = false;
    var anonymousCalls = 0;
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-debug-accounts-anonymous",
      accounts: const [
        AIDebugAccount(id: "a@example.com", password: "p1"),
      ],
      login: (email, password) => loggedIn = true,
      anonymousLogin: () {
        anonymousCalls += 1;
        loggedIn = true;
      },
      logout: () => loggedIn = false,
      isLoggedIn: () => loggedIn,
    );
    await tester.pumpWidget(
      Builder(
        builder: (context) => adapter.onBuildApp(
          context,
          const MaterialApp(home: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("AI Debuggerを開く"));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("AIデバッガー認証"));
    await tester.pump();

    expect(find.text("a@example.com"), findsOneWidget);
    expect(find.bySemanticsLabel("デバッグ匿名ログイン実行"), findsOneWidget);

    await tester.tap(find.bySemanticsLabel("デバッグ匿名ログイン実行"));
    await tester.pump();

    expect(anonymousCalls, 1);
    expect(loggedIn, isTrue);
    await adapter.controller.end();
  });

  test("debug feature callbacks must be provided as complete groups", () {
    expect(
      () => AIDebuggerMasamuneAdapter(login: (email, password) {}),
      throwsAssertionError,
    );
    expect(
      () => AIDebuggerMasamuneAdapter(anonymousLogin: () {}),
      throwsAssertionError,
    );
    expect(
      () => AIDebuggerMasamuneAdapter(purchaseProducts: () => const []),
      throwsAssertionError,
    );
    expect(
      () => AIDebuggerMasamuneAdapter(cameraPictures: () => const []),
      throwsAssertionError,
    );
  });

  testWidgets(
      "debug authentication semantics refresh without exposing credentials",
      (tester) async {
    var loggedIn = false;
    var failStateRead = false;
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-debug-auth-semantics",
      login: (email, password) => loggedIn = true,
      logout: () => loggedIn = false,
      isLoggedIn: () {
        if (failStateRead) throw StateError("state unavailable");
        return loggedIn;
      },
    );
    await tester.pumpWidget(
      Builder(
        builder: (context) => adapter.onBuildApp(
          context,
          const MaterialApp(home: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("AI Debuggerを開く"));
    await tester.pump();
    expect(find.bySemanticsLabel("AI Debugger auth unauthenticated"),
        findsOneWidget);
    expect(find.bySemanticsLabel("AIデバッガー認証"), findsOneWidget);

    // A sign-in outside the overlay must be observed when reopening it.
    await tester.tap(find.bySemanticsLabel("閉じる"));
    await tester.pump();
    loggedIn = true;
    await tester.tap(find.bySemanticsLabel("AI Debuggerを開く"));
    await tester.pump();
    expect(find.bySemanticsLabel("AI Debugger auth authenticated"),
        findsOneWidget);
    expect(
      tester
          .getSemantics(find.bySemanticsLabel("AI Debugger auth authenticated"))
          .label,
      "AI Debugger auth authenticated",
    );
    expect(find.bySemanticsLabel("AIデバッガー認証"), findsOneWidget);

    // A failed observation must invalidate the previously successful result.
    await tester.tap(find.bySemanticsLabel("閉じる"));
    await tester.pump();
    failStateRead = true;
    await tester.tap(find.bySemanticsLabel("AI Debuggerを開く"));
    await tester.pump();
    expect(find.bySemanticsLabel("AI Debugger auth unknown"), findsOneWidget);
    expect(
        find.bySemanticsLabel("AI Debugger auth authenticated"), findsNothing);
    expect(find.bySemanticsLabel("AI Debugger auth unauthenticated"),
        findsNothing);
    await adapter.controller.end();
  });

  testWidgets("debug authentication UI signs in and signs out", (tester) async {
    var loggedIn = false;
    String? receivedEmail;
    String? receivedPassword;
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-debug-auth",
      login: (email, password) {
        receivedEmail = email;
        receivedPassword = password;
        loggedIn = true;
      },
      logout: () => loggedIn = false,
      isLoggedIn: () => loggedIn,
    );
    await tester.pumpWidget(
      Builder(
        builder: (context) => adapter.onBuildApp(
          context,
          const MaterialApp(home: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    await tester.pump();

    expect(find.bySemanticsLabel("AI Debuggerを開く"), findsOneWidget);
    await tester.tap(find.bySemanticsLabel("AI Debuggerを開く"));
    await tester.pump();
    expect(find.bySemanticsLabel("AIデバッガー認証"), findsOneWidget);
    expect(find.bySemanticsLabel("AIデバッガー課金管理"), findsNothing);
    expect(find.bySemanticsLabel("AIデバッガー指示入力"), findsOneWidget);

    await tester.tap(find.bySemanticsLabel("AIデバッガー認証"));
    await tester.pump();
    expect(find.text("デバッグログイン"), findsOneWidget);
    expect(
      find.bySemanticsLabel("デバッグログイン メールアドレス"),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel("デバッグログイン パスワード"),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel("デバッグ匿名ログイン実行"),
      findsNothing,
    );
    expect(find.bySemanticsLabel("AI入力へ戻る"), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), "debug@example.com");
    await tester.enterText(find.byType(TextField).at(1), "password123");
    await tester.tap(find.bySemanticsLabel("デバッグログイン実行"));
    await tester.pump();

    expect(find.bySemanticsLabel("AI Debugger auth authenticated"),
        findsOneWidget);
    expect(receivedEmail, "debug@example.com");
    expect(receivedPassword, "password123");
    expect(loggedIn, isTrue);
    expect(find.text("AIデバッガー"), findsOneWidget);

    await tester.tap(find.bySemanticsLabel("AIデバッガー認証"));
    await tester.pump();
    expect(loggedIn, isFalse);
    expect(find.bySemanticsLabel("AI Debugger auth unauthenticated"),
        findsOneWidget);
    expect(find.text("デバッグログイン"), findsNothing);
    await adapter.controller.end();
  });

  testWidgets("debug authentication UI signs in anonymously", (tester) async {
    var calls = 0;
    var loggedIn = false;
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-debug-anonymous-auth",
      login: (email, password) {},
      anonymousLogin: () {
        calls += 1;
        loggedIn = true;
      },
      logout: () => loggedIn = false,
      isLoggedIn: () => loggedIn,
    );
    await tester.pumpWidget(
      Builder(
        builder: (context) => adapter.onBuildApp(
          context,
          const MaterialApp(home: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("AI Debuggerを開く"));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("AIデバッガー認証"));
    await tester.pump();

    expect(
      find.bySemanticsLabel("デバッグ匿名ログイン実行"),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(FilledButton, "匿名ログイン"),
      findsOneWidget,
    );

    await tester.tap(find.bySemanticsLabel("デバッグ匿名ログイン実行"));
    await tester.pump();

    expect(calls, 1);
    expect(loggedIn, isTrue);
    expect(find.text("AIデバッガー"), findsOneWidget);
    await adapter.controller.end();
  });

  testWidgets("debug anonymous authentication prevents duplicate submits",
      (tester) async {
    var calls = 0;
    var loggedIn = false;
    final completion = Completer<void>();
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-debug-anonymous-auth-async",
      login: (email, password) {},
      anonymousLogin: () async {
        calls += 1;
        await completion.future;
        loggedIn = true;
      },
      logout: () => loggedIn = false,
      isLoggedIn: () => loggedIn,
    );
    await tester.pumpWidget(
      Builder(
        builder: (context) => adapter.onBuildApp(
          context,
          const MaterialApp(home: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("AI Debuggerを開く"));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("AIデバッガー認証"));
    await tester.pump();

    await tester.tap(find.bySemanticsLabel("デバッグ匿名ログイン実行"));
    await tester.tap(find.bySemanticsLabel("デバッグ匿名ログイン実行"));
    await tester.pump();
    expect(calls, 1);

    completion.complete();
    await tester.pumpAndSettle();
    expect(loggedIn, isTrue);
    await adapter.controller.end();
  });

  testWidgets("debug authentication prevents duplicate asynchronous submits",
      (tester) async {
    var calls = 0;
    var loggedIn = false;
    final completion = Completer<void>();
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-debug-auth-async",
      login: (email, password) async {
        calls += 1;
        await completion.future;
        loggedIn = true;
      },
      logout: () => loggedIn = false,
      isLoggedIn: () => loggedIn,
    );
    await tester.pumpWidget(
      Builder(
        builder: (context) => adapter.onBuildApp(
          context,
          const MaterialApp(home: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(LucideIcons.sparkles));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("AIデバッガー認証"));
    await tester.pump();
    await tester.enterText(find.byType(TextField).at(0), "debug@example.com");
    await tester.enterText(find.byType(TextField).at(1), "password123");

    await tester.tap(find.bySemanticsLabel("デバッグログイン実行"));
    await tester.tap(find.bySemanticsLabel("デバッグログイン実行"));
    await tester.pump();
    expect(calls, 1);
    expect(find.text("ログイン中…"), findsOneWidget);
    expect(find.bySemanticsLabel("AI Debugger auth unknown"), findsOneWidget);
    expect(
        find.bySemanticsLabel("AI Debugger auth authenticated"), findsNothing);

    completion.complete();
    await tester.pumpAndSettle();
    expect(loggedIn, isTrue);
    await adapter.controller.end();
  });

  testWidgets("debug purchase UI purchases and cancels individual products",
      (tester) async {
    const basic = AIDebugPurchaseProduct(id: "basic", label: "Basic");
    const pro = AIDebugPurchaseProduct(id: "pro", label: "Pro");
    const premium = AIDebugPurchaseProduct(id: "premium", label: "Premium");
    final purchasedIds = <String>{pro.id};
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-debug-purchase",
      purchaseProducts: () => const [basic, pro, premium],
      purchase: (product) => purchasedIds.add(product.id),
      cancelPurchase: (product) => purchasedIds.remove(product.id),
      isPurchased: (product) => purchasedIds.contains(product.id),
    );
    await tester.pumpWidget(
      Builder(
        builder: (context) => adapter.onBuildApp(
          context,
          const MaterialApp(home: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(LucideIcons.sparkles));
    await tester.pump();

    expect(find.bySemanticsLabel("AIデバッガー課金管理"), findsOneWidget);
    expect(find.bySemanticsLabel("AIデバッガー認証"), findsNothing);
    await tester.tap(find.bySemanticsLabel("AIデバッガー課金管理"));
    await tester.pump();

    expect(find.text("デバッグ課金"), findsOneWidget);
    expect(find.bySemanticsLabel("デバッグ課金 商品選択"), findsOneWidget);
    expect(find.bySemanticsLabel("課金解除 pro"), findsOneWidget);
    await tester.tap(find.byType(DropdownButton<AIDebugPurchaseProduct>));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Premium").last);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel("デバッグ強制課金実行"));
    await tester.pump();

    expect(purchasedIds, containsAll([pro.id, premium.id]));
    expect(find.bySemanticsLabel("課金解除 premium"), findsOneWidget);
    await tester.tap(find.bySemanticsLabel("課金解除 pro"));
    await tester.pump();
    expect(purchasedIds, isNot(contains(pro.id)));
    expect(find.bySemanticsLabel("課金解除 pro"), findsNothing);
    await adapter.controller.end();
  });

  testWidgets("debug camera UI sets and unsets a selected picture",
      (tester) async {
    const document = AIDebugCameraPicture(
      id: "document",
      label: "Document",
    );
    const receipt = AIDebugCameraPicture(id: "receipt", label: "Receipt");
    String? activePictureId;
    AIDebugCameraPicture? receivedPicture;
    var unsetCalls = 0;
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-debug-camera",
      cameraPictures: () => const [document, receipt],
      setCameraPicture: (picture) {
        receivedPicture = picture;
        activePictureId = picture.id;
      },
      unsetCameraPicture: () {
        unsetCalls += 1;
        activePictureId = null;
      },
      isCameraPictureSet: (picture) => activePictureId == picture.id,
    );
    await tester.pumpWidget(
      Builder(
        builder: (context) => adapter.onBuildApp(
          context,
          const MaterialApp(home: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(LucideIcons.sparkles));
    await tester.pump();

    expect(find.bySemanticsLabel("AIデバッガーカメラ管理"), findsOneWidget);
    expect(find.bySemanticsLabel("AIデバッガー認証"), findsNothing);
    expect(find.bySemanticsLabel("AIデバッガー課金管理"), findsNothing);
    await tester.tap(find.bySemanticsLabel("AIデバッガーカメラ管理"));
    await tester.pump();

    expect(find.text("デバッグカメラ"), findsOneWidget);
    expect(find.bySemanticsLabel("デバッグカメラ 画像選択"), findsOneWidget);
    await tester.tap(find.byType(DropdownButton<AIDebugCameraPicture>));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Receipt").last);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel("デバッグカメラ画像設定実行"));
    await tester.pump();

    expect(receivedPicture, receipt);
    expect(activePictureId, receipt.id);
    expect(find.bySemanticsLabel("カメラ画像解除 receipt"), findsOneWidget);
    await tester.tap(find.bySemanticsLabel("カメラ画像解除 receipt"));
    await tester.pump();

    expect(unsetCalls, 1);
    expect(activePictureId, isNull);
    expect(find.bySemanticsLabel("カメラ画像解除 receipt"), findsNothing);
    await adapter.controller.end();
  });

  testWidgets("debug camera prevents duplicate asynchronous submits",
      (tester) async {
    const picture = AIDebugCameraPicture(id: "receipt", label: "Receipt");
    final completion = Completer<void>();
    var calls = 0;
    var active = false;
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-debug-camera-async",
      cameraPictures: () => const [picture],
      setCameraPicture: (picture) async {
        calls += 1;
        await completion.future;
        active = true;
      },
      unsetCameraPicture: () => active = false,
      isCameraPictureSet: (picture) => active,
    );
    await tester.pumpWidget(
      Builder(
        builder: (context) => adapter.onBuildApp(
          context,
          const MaterialApp(home: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(LucideIcons.sparkles));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("AIデバッガーカメラ管理"));
    await tester.pump();

    await tester.tap(find.bySemanticsLabel("デバッグカメラ画像設定実行"));
    await tester.tap(find.bySemanticsLabel("デバッグカメラ画像設定実行"));
    await tester.pump();
    expect(calls, 1);
    expect(find.text("処理中…"), findsOneWidget);

    completion.complete();
    await tester.pumpAndSettle();
    expect(active, isTrue);
    await adapter.controller.end();
  });

  testWidgets("debug camera reports duplicate picture IDs", (tester) async {
    const first = AIDebugCameraPicture(id: "same", label: "First");
    const second = AIDebugCameraPicture(id: "same", label: "Second");
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-debug-camera-duplicates",
      cameraPictures: () => const [first, second],
      setCameraPicture: (picture) {},
      unsetCameraPicture: () {},
      isCameraPictureSet: (picture) => false,
    );
    await tester.pumpWidget(
      Builder(
        builder: (context) => adapter.onBuildApp(
          context,
          const MaterialApp(home: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(LucideIcons.sparkles));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("AIデバッガーカメラ管理"));
    await tester.pump();

    expect(find.textContaining("カメラ画像IDが重複しています"), findsOneWidget);
    await adapter.controller.end();
  });

  testWidgets("debug camera operation errors remain visible", (tester) async {
    const picture = AIDebugCameraPicture(id: "receipt", label: "Receipt");
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-debug-camera-error",
      cameraPictures: () => const [picture],
      setCameraPicture: (picture) => throw StateError("camera failed"),
      unsetCameraPicture: () {},
      isCameraPictureSet: (picture) => false,
    );
    await tester.pumpWidget(
      Builder(
        builder: (context) => adapter.onBuildApp(
          context,
          const MaterialApp(home: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(LucideIcons.sparkles));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("AIデバッガーカメラ管理"));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("デバッグカメラ画像設定実行"));
    await tester.pump();

    expect(find.textContaining("camera failed"), findsOneWidget);
    expect(find.text("デバッグカメラ"), findsOneWidget);
    await adapter.controller.end();
  });

  testWidgets("debug feature buttons fit together", (tester) async {
    const product = AIDebugPurchaseProduct(id: "pro", label: "Pro");
    const picture = AIDebugCameraPicture(id: "receipt", label: "Receipt");
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-all-debug-features",
      login: (email, password) {},
      logout: () {},
      isLoggedIn: () => false,
      purchaseProducts: () => const [product],
      purchase: (product) {},
      cancelPurchase: (product) {},
      isPurchased: (product) => false,
      cameraPictures: () => const [picture],
      setCameraPicture: (picture) {},
      unsetCameraPicture: () {},
      isCameraPictureSet: (picture) => false,
    );
    await tester.pumpWidget(
      Builder(
        builder: (context) => adapter.onBuildApp(
          context,
          const MaterialApp(home: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(LucideIcons.sparkles));
    await tester.pump();

    expect(find.bySemanticsLabel("AIデバッガー認証"), findsOneWidget);
    expect(find.bySemanticsLabel("AIデバッガー課金管理"), findsOneWidget);
    expect(find.bySemanticsLabel("AIデバッガーカメラ管理"), findsOneWidget);
    expect(tester.takeException(), isNull);
    await adapter.controller.end();
  });

  testWidgets("debug operation errors remain visible in their form",
      (tester) async {
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-debug-auth-error",
      login: (email, password) => throw StateError("login failed"),
      logout: () {},
      isLoggedIn: () => false,
    );
    await tester.pumpWidget(
      Builder(
        builder: (context) => adapter.onBuildApp(
          context,
          const MaterialApp(home: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(LucideIcons.sparkles));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("AIデバッガー認証"));
    await tester.pump();
    await tester.enterText(find.byType(TextField).at(0), "debug@example.com");
    await tester.enterText(find.byType(TextField).at(1), "password123");
    await tester.tap(find.bySemanticsLabel("デバッグログイン実行"));
    await tester.pump();

    expect(find.textContaining("login failed"), findsOneWidget);
    expect(find.text("デバッグログイン"), findsOneWidget);
    await adapter.controller.end();
  });

  testWidgets("debug anonymous login errors remain visible in the form",
      (tester) async {
    final adapter = AIDebuggerMasamuneAdapter(
      projectId: "Users-example-debug-anonymous-auth-error",
      login: (email, password) {},
      anonymousLogin: () => throw StateError("anonymous login failed"),
      logout: () {},
      isLoggedIn: () => false,
    );
    await tester.pumpWidget(
      Builder(
        builder: (context) => adapter.onBuildApp(
          context,
          const MaterialApp(home: ColoredBox(color: Colors.blue)),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("AI Debuggerを開く"));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("AIデバッガー認証"));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel("デバッグ匿名ログイン実行"));
    await tester.pump();

    expect(find.textContaining("anonymous login failed"), findsOneWidget);
    expect(find.text("デバッグログイン"), findsOneWidget);
    await adapter.controller.end();
  });

  testWidgets("long pressing the toggle captures a screenshot before opening",
      (tester) async {
    final adapter = AIDebuggerMasamuneAdapter(projectId: "Users-example-app");
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => adapter.onBuildApp(
            context,
            const ColoredBox(color: Colors.blue),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.longPress(find.byIcon(LucideIcons.sparkles));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(find.text("AIデバッガー"), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });
}
