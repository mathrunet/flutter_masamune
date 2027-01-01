// Copyright (c) 2025 mathru. All rights reserved.

// ignore_for_file: implementation_imports

/// AI debug overlay, incident reporting, and performance monitoring for
/// Masamune apps running in debug mode.
///
/// To use, import `package:masamune_ai_debugger/masamune_ai_debugger.dart`.
/// The default SamuraiAI integration reads its project ID, endpoint, and API
/// key from `MASAMUNE_AI_DEBUGGER_PROJECT_ID`,
/// `MASAMUNE_AI_DEBUGGER_ENDPOINT`, and `MASAMUNE_AI_DEBUGGER_API_KEY`.
///
/// [mathru.net]: https://mathru.net
/// [YouTube]: https://www.youtube.com/c/mathrunetchannel
library;

import "dart:async";
import "dart:convert";
import "dart:math" as math;
import "dart:typed_data" show BytesBuilder;
import "dart:ui" as ui;

import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:flutter/rendering.dart";
import "package:flutter/services.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:masamune/masamune.dart";
import "package:shared_preferences/shared_preferences.dart";

import "src/voice/ai_debug_voice_socket.dart";
import "src/voice/ai_debug_voice_socket_stub.dart"
    if (dart.library.io) "src/voice/ai_debug_voice_socket_io.dart";

export "src/voice/ai_debug_voice_socket.dart";

part "adapter/ai_debugger_masamune_adapter.dart";
part "src/ai_debug_post.dart";
part "src/ai_debug_http_exception.dart";
part "src/ai_debug_controller.dart";
part "src/ai_debug_logger_adapter.dart";
part "src/ai_debug_overlay.dart";
part "src/ai_debug_theme.dart";
part "src/ai_debug_voice.dart";

const _modelLoadTracePrefix = "katana.model.load";
const _indicatorTracePrefix = "katana.indicator.show";
