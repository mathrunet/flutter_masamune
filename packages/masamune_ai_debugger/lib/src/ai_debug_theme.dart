part of '/masamune_ai_debugger.dart';

// Colors and parts shared by every screen of the overlay. They follow the AI
// debugger of SamuraiAI (and its port, `masamune-whisker-ai-debugger`).
const _backgroundColor = Color(0xFF0B0C0E);
const _cardColor = Color(0xFF151619);
const _lineColor = Color(0xFF272C34);
const _frameColor = Color(0xFF525252);
const _toolColor = Color(0xFF404040);
const _toolIconColor = Color(0xFFD4D4D4);
const _textColor = Color(0xFFF9FAFA);
const _subTextColor = Color(0xFF9FA5AD);
const _errorColor = Color(0xFFF87171);
const _primaryColor = Color(0xFFDC2626);
const _disabledColor = Color(0xFFA3A3A3);
const _placeholderColor = Color(0xFF737373);

const _toggleSize = 48.0;
// First place of the button: from the right edge and from the top of the safe
// area.
const _toggleRight = 8.0;
const _toggleTop = 64.0;
// Between the button, the panel and the edges of the screen.
const _panelGap = 8.0;
// How much the input gives up before the panel covers the button.
const _panelShrink = 40.0;
const _controlSize = 36.0;
const _iconSize = 16.0;
const _panelMaxWidth = 384.0;
// Header, project and AI selectors, a five-line input and the bottom bar.
const _panelHeight = 344.0;
const _toolsHeight = 45.0;
const _attachmentsHeight = 72.0;
const _attachmentSize = 56.0;
// Up to three lines of a status or error message.
const _messageHeight = 56.0;
// Top of the AI list: the header and both selectors.
const _providerListTop = 142.0;
const _providerListMaxHeight = 190.0;

// Tailwind's `shadow-md` and `shadow-xl`.
const _toggleShadow = [
  BoxShadow(
    color: Color(0x1A000000),
    offset: Offset(0, 4),
    blurRadius: 6,
    spreadRadius: -1,
  ),
  BoxShadow(
    color: Color(0x1A000000),
    offset: Offset(0, 2),
    blurRadius: 4,
    spreadRadius: -2,
  ),
];
const _panelShadow = [
  BoxShadow(
    color: Color(0x1A000000),
    offset: Offset(0, 20),
    blurRadius: 25,
    spreadRadius: -5,
  ),
  BoxShadow(
    color: Color(0x1A000000),
    offset: Offset(0, 8),
    blurRadius: 10,
    spreadRadius: -6,
  ),
];

/// Border, fill (drawn at 20 %) and icon color of a selector.
class _Tone {
  const _Tone(this.border, this.fill, this.icon);

  final Color border;
  final Color fill;
  final Color icon;
}

const _redTone = _Tone(Color(0xFFE7000B), Color(0xFF82181A), Color(0xFFFFA2A2));
const _tealTone =
    _Tone(Color(0xFF009689), Color(0xFF0B4F4A), Color(0xFF46ECD5));
const _blueTone =
    _Tone(Color(0xFF155DFC), Color(0xFF1C398E), Color(0xFF8EC5FF));
const _orangeTone =
    _Tone(Color(0xFFF54900), Color(0xFF7E2A0C), Color(0xFFFFB86A));
const _purpleTone =
    _Tone(Color(0xFF9810FA), Color(0xFF59168B), Color(0xFFDAB2FF));
const _emeraldTone =
    _Tone(Color(0xFF009966), Color(0xFF004F3B), Color(0xFF5EE9B5));

OutlinedBorder _framed(Color color, [double radius = 8]) =>
    RoundedRectangleBorder(
      side: BorderSide(color: color),
      borderRadius: BorderRadius.circular(radius),
    );

OutlineInputBorder _inputBorder(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color),
    );

final ThemeData _aiDebugTheme = () {
  final base = ThemeData.dark();
  return base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      primary: _primaryColor,
      onPrimary: Colors.white,
      secondary: _primaryColor,
      surface: _cardColor,
      onSurface: _textColor,
      error: _errorColor,
    ),
    scaffoldBackgroundColor: _cardColor,
    canvasColor: _cardColor,
    dividerTheme: const DividerThemeData(color: _lineColor),
    iconTheme: const IconThemeData(color: _textColor, size: _iconSize),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: _textColor,
      selectionColor: Color(0x66DC2626),
      selectionHandleColor: _primaryColor,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: _textColor),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: _backgroundColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      hintStyle: const TextStyle(color: _placeholderColor, fontSize: 14),
      labelStyle: const TextStyle(color: _subTextColor, fontSize: 14),
      floatingLabelStyle: const TextStyle(color: _subTextColor),
      border: _inputBorder(_frameColor),
      enabledBorder: _inputBorder(_frameColor),
      focusedBorder: _inputBorder(_subTextColor),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, _controlSize),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: _backgroundColor,
        foregroundColor: _textColor,
        minimumSize: const Size(0, 30),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: const TextStyle(fontSize: 12),
        side: const BorderSide(color: _lineColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: _backgroundColor,
      selectedColor: const Color(0x3382181A),
      labelStyle: const TextStyle(color: _textColor, fontSize: 12),
      side: WidgetStateBorderSide.resolveWith(
        (states) => BorderSide(
          color: states.contains(WidgetState.selected)
              ? _primaryColor
              : _lineColor,
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );
}();

/// Framed icon button of the headers and rows. The tap area is wider than the
/// frame.
class _FramedIconButton extends StatelessWidget {
  const _FramedIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.color = _textColor,
    this.tooltip,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final Color color;
  final String? tooltip;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 40, height: 40),
        icon: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _backgroundColor,
            border: Border.all(color: _lineColor),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            icon,
            size: _iconSize,
            color: color,
            semanticLabel: semanticLabel,
          ),
        ),
      );
}

/// A 36×36 button of the bottom bar.
class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.child,
    required this.onPressed,
    this.color = _toolColor,
    this.borderColor = _frameColor,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) => Material(
        color: color,
        shape: _framed(borderColor),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: _controlSize,
            child: Center(child: child),
          ),
        ),
      );
}

/// Keeps the panel contents at least [minHeight] high, scrolling them on
/// screens which are too small.
class _MinHeightScroll extends StatelessWidget {
  const _MinHeightScroll({required this.minHeight, required this.child});

  final double minHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: SizedBox(
            height: math.max(minHeight, constraints.maxHeight),
            child: child,
          ),
        ),
      );
}

/// How SamuraiAI names a provider; unknown ids are shown as they are.
String _providerLabel(String? provider) => switch (provider) {
      null => "自動",
      "claude" => "Claude",
      "codex" => "Codex",
      "gemini" || "agy" => "Gemini",
      "agy_claude" => "Claude (agy)",
      "grok" => "Grok",
      "muse" => "Muse",
      _ => provider,
    };

/// The brand mark of a provider.
Widget _providerMark(String? provider) {
  final (String, Color)? mark = switch (provider) {
    "claude" || "agy_claude" => (_claudeMark, const Color(0xFFD97757)),
    "codex" => (_codexMark, _textColor),
    "gemini" || "agy" => (_geminiMark, const Color(0xFF4E86F8)),
    "grok" => (_grokMark, _textColor),
    "muse" => (_museMark, const Color(0xFF0668E1)),
    _ => null,
  };
  if (mark == null) {
    return const Icon(LucideIcons.sparkles, size: _iconSize);
  }
  return SvgPicture.string(
    mark.$1,
    width: _iconSize,
    height: _iconSize,
    colorFilter: ColorFilter.mode(mark.$2, BlendMode.srcIn),
  );
}

// Shapes from lobehub/icons (MIT).
const _claudeMark =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor"><path d="M4.709 15.955l4.72-2.647.08-.23-.08-.128H9.2l-.79-.048-2.698-.073-2.339-.097-2.266-.122-.571-.121L0 11.784l.055-.352.48-.321.686.06 1.52.103 2.278.158 1.652.097 2.449.255h.389l.055-.157-.134-.098-.103-.097-2.358-1.596-2.552-1.688-1.336-.972-.724-.491-.364-.462-.158-1.008.656-.722.881.06.225.061.893.686 1.908 1.476 2.491 1.833.365.304.145-.103.019-.073-.164-.274-1.355-2.446-1.446-2.49-.644-1.032-.17-.619a2.97 2.97 0 01-.104-.729L6.283.134 6.696 0l.996.134.42.364.62 1.414 1.002 2.229 1.555 3.03.456.898.243.832.091.255h.158V9.01l.128-1.706.237-2.095.23-2.695.08-.76.376-.91.747-.492.584.28.48.685-.067.444-.286 1.851-.559 2.903-.364 1.942h.212l.243-.242.985-1.306 1.652-2.064.73-.82.85-.904.547-.431h1.033l.76 1.129-.34 1.166-1.064 1.347-.881 1.142-1.264 1.7-.79 1.36.073.11.188-.02 2.856-.606 1.543-.28 1.841-.315.833.388.091.395-.328.807-1.969.486-2.309.462-3.439.813-.042.03.049.061 1.549.146.662.036h1.622l3.02.225.79.522.474.638-.079.485-1.215.62-1.64-.389-3.829-.91-1.312-.329h-.182v.11l1.093 1.068 2.006 1.81 2.509 2.33.127.578-.322.455-.34-.049-2.205-1.657-.851-.747-1.926-1.62h-.128v.17l.444.649 2.345 3.521.122 1.08-.17.353-.608.213-.668-.122-1.374-1.925-1.415-2.167-1.143-1.943-.14.08-.674 7.254-.316.37-.729.28-.607-.461-.322-.747.322-1.476.389-1.924.315-1.53.286-1.9.17-.632-.012-.042-.14.018-1.434 1.967-2.18 2.945-1.726 1.845-.414.164-.717-.37.067-.662.401-.589 2.388-3.036 1.44-1.882.93-1.086-.006-.158h-.055L4.132 18.56l-1.13.146-.487-.456.061-.746.231-.243 1.908-1.312-.006.006z"/></svg>';
const _codexMark =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor"><path d="M9.205 8.658v-2.26c0-.19.072-.333.238-.428l4.543-2.616c.619-.357 1.356-.523 2.117-.523 2.854 0 4.662 2.212 4.662 4.566 0 .167 0 .357-.024.547l-4.71-2.759a.797.797 0 00-.856 0l-5.97 3.473zm10.609 8.8V12.06c0-.333-.143-.57-.429-.737l-5.97-3.473 1.95-1.118a.433.433 0 01.476 0l4.543 2.617c1.309.76 2.189 2.378 2.189 3.948 0 1.808-1.07 3.473-2.76 4.163zM7.802 12.703l-1.95-1.142c-.167-.095-.239-.238-.239-.428V5.899c0-2.545 1.95-4.472 4.591-4.472 1 0 1.927.333 2.712.928L8.23 5.067c-.285.166-.428.404-.428.737v6.898zM12 15.128l-2.795-1.57v-3.33L12 8.658l2.795 1.57v3.33L12 15.128zm1.796 7.23c-1 0-1.927-.332-2.712-.927l4.686-2.712c.285-.166.428-.404.428-.737v-6.898l1.974 1.142c.167.095.238.238.238.428v5.233c0 2.545-1.974 4.472-4.614 4.472zm-5.637-5.303l-4.544-2.617c-1.308-.761-2.188-2.378-2.188-3.948A4.482 4.482 0 014.21 6.327v5.423c0 .333.143.571.428.738l5.947 3.449-1.95 1.118a.432.432 0 01-.476 0zm-.262 3.9c-2.688 0-4.662-2.021-4.662-4.519 0-.19.024-.38.047-.57l4.686 2.71c.286.167.571.167.856 0l5.97-3.448v2.26c0 .19-.07.333-.237.428l-4.543 2.616c-.619.357-1.356.523-2.117.523zm5.899 2.83a5.947 5.947 0 005.827-4.756C22.287 18.339 24 15.84 24 13.296c0-1.665-.713-3.282-1.998-4.448.119-.5.19-.999.19-1.498 0-3.401-2.759-5.947-5.946-5.947-.642 0-1.26.095-1.88.31A5.962 5.962 0 0010.205 0a5.947 5.947 0 00-5.827 4.757C1.713 5.447 0 7.945 0 10.49c0 1.666.713 3.283 1.998 4.448-.119.5-.19 1-.19 1.499 0 3.401 2.759 5.946 5.946 5.946.642 0 1.26-.095 1.88-.309a5.96 5.96 0 004.162 1.713z"/></svg>';
const _geminiMark =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor"><path d="M20.616 10.835a14.147 14.147 0 01-4.45-3.001 14.111 14.111 0 01-3.678-6.452.503.503 0 00-.975 0 14.134 14.134 0 01-3.679 6.452 14.155 14.155 0 01-4.45 3.001c-.65.28-1.318.505-2.002.678a.502.502 0 000 .975c.684.172 1.35.397 2.002.677a14.147 14.147 0 014.45 3.001 14.112 14.112 0 013.679 6.453.502.502 0 00.975 0c.172-.685.397-1.351.677-2.003a14.145 14.145 0 013.001-4.45 14.113 14.113 0 016.453-3.678.503.503 0 000-.975 13.245 13.245 0 01-2.003-.678z"/></svg>';
const _grokMark =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor"><path d="M9.27 15.29l7.978-5.897c.391-.29.95-.177 1.137.272.98 2.369.542 5.215-1.41 7.169-1.951 1.954-4.667 2.382-7.149 1.406l-2.711 1.257c3.889 2.661 8.611 2.003 11.562-.953 2.341-2.344 3.066-5.539 2.388-8.42l.006.007c-.983-4.232.242-5.924 2.75-9.383.06-.082.12-.164.179-.248l-3.301 3.305v-.01L9.267 15.292M7.623 16.723c-2.792-2.67-2.31-6.801.071-9.184 1.761-1.763 4.647-2.483 7.166-1.425l2.705-1.25a7.808 7.808 0 00-1.829-1A8.975 8.975 0 005.984 5.83c-2.533 2.536-3.33 6.436-1.962 9.764 1.022 2.487-.653 4.246-2.34 6.022-.599.63-1.199 1.259-1.682 1.925l7.62-6.815"/></svg>';
const _museMark =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor"><path d="M6.897 4c1.915 0 3.516.932 5.43 3.376l.282-.373c.19-.246.383-.484.58-.71l.313-.35C14.588 4.788 15.792 4 17.225 4c1.273 0 2.469.557 3.491 1.516l.218.213c1.73 1.765 2.917 4.71 3.053 8.026l.011.392.002.25c0 1.501-.28 2.759-.818 3.7l-.14.23-.108.153c-.301.42-.664.758-1.086 1.009l-.265.142-.087.04a3.493 3.493 0 01-.302.118 4.117 4.117 0 01-1.33.208c-.524 0-.996-.067-1.438-.215-.614-.204-1.163-.56-1.726-1.116l-.227-.235c-.753-.812-1.534-1.976-2.493-3.586l-1.43-2.41-.544-.895-1.766 3.13-.343.592C7.597 19.156 6.227 20 4.356 20c-1.21 0-2.205-.42-2.936-1.182l-.168-.184c-.484-.573-.837-1.311-1.043-2.189l-.067-.32a8.69 8.69 0 01-.136-1.288L0 14.468c.002-.745.06-1.49.174-2.23l.1-.573c.298-1.53.828-2.958 1.536-4.157l.209-.34c1.177-1.83 2.789-3.053 4.615-3.16L6.897 4zm-.033 2.615l-.201.01c-.83.083-1.606.673-2.252 1.577l-.138.199-.01.018c-.67 1.017-1.185 2.378-1.456 3.845l-.004.022a12.591 12.591 0 00-.207 2.254l.002.188c.004.18.017.36.04.54l.043.291c.092.503.257.908.486 1.208l.117.137c.303.323.698.492 1.17.492 1.1 0 1.796-.676 3.696-3.641l2.175-3.4.454-.701-.139-.198C9.11 7.3 8.084 6.616 6.864 6.616zm10.196-.552l-.176.007c-.635.048-1.223.359-1.82.933l-.196.198c-.439.462-.887 1.064-1.367 1.807l.266.398c.18.274.362.56.55.858l.293.475 1.396 2.335.695 1.114c.583.926 1.03 1.6 1.408 2.082l.213.262c.282.326.529.54.777.673l.102.05c.227.1.457.138.718.138.176.002.35-.023.518-.073.338-.104.61-.32.813-.637l.095-.163.077-.162c.194-.459.29-1.06.29-1.785l-.006-.449c-.08-2.871-.938-5.372-2.2-6.798l-.176-.189c-.67-.683-1.444-1.074-2.27-1.074z"/></svg>';
