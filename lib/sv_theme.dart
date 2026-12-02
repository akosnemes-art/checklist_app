part of 'main.dart';

const _scribbleValleyLabel = 'Scribble Valley';
const _svWood = Color(0xFF764330);
const _svInk = Color(0xFF422A22);
const _svButtonFont = 'Press Start 2P';
const _svTextFont = 'VT323';
const _svFrameSide = BorderSide(color: _svWood, width: 2);
const _svPalette = _ModernPalette(
  background: Color(0xFFD1E7D3),
  panel: Color(0xFFFFE8BB),
  checklistSidebar: Color(0xFFF3D19B),
  notesSidebar: Color(0xFFF6DCB0),
  ink: _svInk,
  border: _svWood,
  checklistAccent: Color(0xFF426438),
  notesAccent: Color(0xFF305F71),
  buttonInk: _svInk,
  priorities: [Color(0xFF3D6776), Color(0xFF506632), Color(0xFF943F4B)],
);
const _svOchre = Color(0xFFE5A867);
const _svPaper = Color(0xFFFFECC8);
const _svCheckPanel = Color(0xFFE7EDBA);

TextStyle _svMenuStyle(ThemeData theme) =>
    (theme.textTheme.bodyMedium ?? const TextStyle()).copyWith(
      fontFamily: _svTextFont,
      fontFamilyFallback: const [_pastelReadingFont, 'sans-serif'],
      color: theme.colorScheme.onSurface,
      fontSize: 20,
      fontWeight: FontWeight.w700,
      height: 1.1,
    );

class _SvLiquidProgress extends CustomPainter {
  const _SvLiquidProgress(this.value);

  final double value;
  static const _pixel = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    canvas.drawRect(Offset.zero & size, paint..color = _svWood);
    if (value == 0) return;
    final head = size.width * value;
    final phase = (head / _pixel).floor();
    final fill = Path()
      ..moveTo(0, 0)
      ..lineTo(math.max(0, head - (value < 1 ? _pixel * 2 : 0)), 0)
      ..relativeLineTo(0, _pixel)
      ..lineTo(head, _pixel)
      ..lineTo(head, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.save();
    canvas.clipPath(fill, doAntiAlias: false);
    canvas.drawPaint(paint..color = const Color(0xFF245A9B));
    for (var index = phase % 10 - 10; index * _pixel < head; index += 10) {
      final x = index * _pixel;
      canvas.drawRect(Rect.fromLTWH(x, 0, _pixel * 4, _pixel),
          paint..color = const Color(0xFF65C8F6));
      canvas.drawRect(Rect.fromLTWH(x + _pixel * 3, _pixel, _pixel * 3, _pixel),
          paint..color = const Color(0xFF398DCE));
      canvas.drawRect(
          Rect.fromLTWH(x + _pixel * 5, _pixel * 2, _pixel * 2, _pixel),
          paint..color = const Color(0xFF8CDBF4));
    }
    canvas.drawRect(
      Rect.fromLTRB(math.max(0, head - _pixel * 2), 0, head, size.height),
      paint..color = const Color(0xFF65C8F6),
    );
    canvas.drawRect(
      Rect.fromLTRB(math.max(0, head - _pixel), 0, head, size.height),
      paint..color = const Color(0xFFB4E9FA),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SvLiquidProgress oldDelegate) =>
      oldDelegate.value != value;
}

/// Shared text roles for Scribble Valley dialogs, including nested pickers.
ThemeData _svDialogTheme(ThemeData theme) {
  final base = theme.textTheme;
  final text = base.copyWith(
    titleLarge: base.titleLarge?.copyWith(fontSize: 28),
    titleMedium: base.titleMedium?.copyWith(fontSize: 22),
    titleSmall: base.titleSmall?.copyWith(fontSize: 20),
    bodyLarge: base.bodyLarge?.copyWith(fontSize: 22),
    bodyMedium: base.bodyMedium?.copyWith(fontSize: 22),
    bodySmall: base.bodySmall?.copyWith(fontSize: 18),
    labelLarge: base.labelLarge?.copyWith(fontSize: 20),
    labelMedium: base.labelMedium?.copyWith(fontSize: 18),
    labelSmall: base.labelSmall?.copyWith(fontSize: 16),
  );
  return theme.copyWith(
    textTheme: text,
    dialogTheme: theme.dialogTheme.copyWith(
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium,
    ),
    listTileTheme: theme.listTileTheme.copyWith(
      titleTextStyle: text.bodyLarge,
      subtitleTextStyle: text.bodySmall,
    ),
    datePickerTheme: theme.datePickerTheme.copyWith(
      dayStyle: text.labelLarge,
      yearStyle: text.labelLarge,
    ),
    timePickerTheme: theme.timePickerTheme.copyWith(
      helpTextStyle: text.titleLarge,
      dialTextStyle: text.labelLarge,
      hourMinuteTextStyle: text.titleLarge?.copyWith(fontSize: 38),
      dayPeriodTextStyle: text.labelLarge,
    ),
  );
}

ThemeData _buildSvTheme(ThemeData light, {required bool notes}) {
  final base = _buildModernTheme(light, _svPalette, notes: notes, pixel: false);
  final typography = base.textTheme.apply(
    fontFamily: _svTextFont,
    fontFamilyFallback: const [_pastelReadingFont, 'sans-serif'],
  );
  const frame = _SvFrame();
  const buttonStyle = ButtonStyle(
    foregroundColor: WidgetStatePropertyAll(_svInk),
    backgroundColor: WidgetStatePropertyAll(_svOchre),
    shape: WidgetStatePropertyAll(frame),
    side: WidgetStatePropertyAll(_svFrameSide),
    elevation: WidgetStatePropertyAll(0),
  );
  final field = base.inputDecorationTheme;
  return base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      onPrimary: _svPaper,
      onSurfaceVariant: const Color(0xFF5E4737),
      surfaceContainer: _svPaper,
    ),
    textTheme: typography.copyWith(
      titleLarge: typography.titleLarge?.copyWith(fontSize: 29),
      bodyLarge: typography.bodyLarge?.copyWith(fontSize: 22),
      bodyMedium: typography.bodyMedium?.copyWith(fontSize: 20),
      bodySmall: typography.bodySmall?.copyWith(fontSize: 14),
    ),
    filledButtonTheme: const FilledButtonThemeData(style: buttonStyle),
    outlinedButtonTheme: const OutlinedButtonThemeData(style: buttonStyle),
    textButtonTheme: const TextButtonThemeData(style: buttonStyle),
    iconButtonTheme: const IconButtonThemeData(style: buttonStyle),
    inputDecorationTheme: field.copyWith(
      hintStyle: const TextStyle(color: Color(0xFF6C5041)),
    ),
    checkboxTheme: const CheckboxThemeData(
      checkColor: WidgetStatePropertyAll(_svPaper),
      shape: RoundedRectangleBorder(),
      side: _svFrameSide,
    ),
    dialogTheme: base.dialogTheme.copyWith(
      shape: frame,
      surfaceTintColor: Colors.transparent,
    ),
    popupMenuTheme: base.popupMenuTheme.copyWith(
      shape: frame,
      surfaceTintColor: Colors.transparent,
      textStyle: _svMenuStyle(base),
      labelTextStyle: WidgetStatePropertyAll(_svMenuStyle(base)),
      menuPadding: const EdgeInsets.symmetric(vertical: 4),
    ),
    timePickerTheme: base.timePickerTheme.copyWith(shape: frame),
    tooltipTheme: base.tooltipTheme.copyWith(
      decoration: const ShapeDecoration(color: _svPaper, shape: frame),
    ),
  );
}

Color _svControlFace(ThemeData theme, {bool selected = false}) =>
    selected ? _svCheckPanel : theme.custom(_ThemeColour.buttons) ?? _svOchre;

_SvFrame _svControlFrame(ThemeData theme) =>
    _SvFrame(side: BorderSide(color: theme.colorScheme.outline, width: 2));

Color _svControlInk(ThemeData theme, {bool selected = false}) =>
    theme.custom(_ThemeColour.buttons) == null || selected
        ? _svInk
        : _contrastingInk(_svControlFace(theme));

ButtonStyle _svNoteButtonStyle(ThemeData theme, {bool selected = false}) {
  final frame = _svControlFrame(theme);
  return IconButton.styleFrom(
    backgroundColor: _svControlFace(theme, selected: selected),
    foregroundColor: _svControlInk(theme, selected: selected),
    shape: frame,
    side: frame.side,
  );
}

class _SvFrame extends RoundedRectangleBorder {
  const _SvFrame({super.side = _svFrameSide});

  @override
  _SvFrame copyWith({BorderSide? side, BorderRadiusGeometry? borderRadius}) =>
      _SvFrame(side: side ?? this.side);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    super.paint(canvas, rect, textDirection: textDirection);
    if (rect.shortestSide < 10) return;
    final edge = rect.deflate(side.width + 1);
    final trim = Paint()..strokeWidth = 2;
    canvas.drawLine(
        edge.topLeft, edge.topRight, trim..color = const Color(0xFFFFDEA4));
    canvas.drawLine(edge.topLeft, edge.bottomLeft, trim);
    canvas.drawLine(edge.bottomLeft, edge.bottomRight,
        trim..color = const Color(0xFFB87A51));
    canvas.drawLine(edge.topRight, edge.bottomRight, trim);
  }
}

Widget _taskSurface(ThemeData theme, Widget child, {required bool completed}) {
  final panel = theme.custom(_ThemeColour.panel);
  if (theme.appearance == AppTheme.sv) {
    return DecoratedBox(
      key: const ValueKey('sv-task-card'),
      decoration: ShapeDecoration(
        color: panel ?? (completed ? _svCheckPanel : _svPaper),
        shape: _SvFrame(
            side: BorderSide(color: theme.colorScheme.outline, width: 2)),
        shadows: const [
          BoxShadow(color: Color(0x44764230), offset: Offset(2, 3))
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: child,
      ),
    );
  }
  return _pastelLift(theme, child, colour: panel);
}

class _SvLandscape extends CustomPainter {
  const _SvLandscape(this.sky);
  final Color sky;

  static const _hills = [
    (
      crest: [.73, .675, .646, .662, .706, .725, .688, .638, .632, .661, .716],
      grass: Color(0xFFA8BE8F),
      light: Color(0xFFC0CCA0),
      shade: Color(0xFF98B186),
    ),
    (
      crest: [.755, .738, .748, .78, .789, .754, .731, .744, .785, .801, .785],
      grass: Color(0xFFA2BA79),
      light: Color(0xFFBACB91),
      shade: Color(0xFF92AD72),
    ),
    (
      crest: [.872, .858, .834, .832, .854, .892, .896, .865, .842, .846, .874],
      grass: Color(0xFFBCC887),
      light: Color(0xFFD4D79E),
      shade: Color(0xFFA7BA79),
    ),
  ];

  double _ridge(List<double> crest, double x, double height, double pixel) {
    final position = x * (crest.length - 1);
    final index = math.min(position.floor(), crest.length - 2);
    final fraction = position - index;
    final blend = fraction * fraction * (3 - 2 * fraction);
    return (ui.lerpDouble(crest[index], crest[index + 1], blend)! *
                height /
                pixel)
            .round() *
        pixel;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()..isAntiAlias = false;
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      paint
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(sky, const Color(0xFFB9DDE4), .45)!,
            sky,
            const Color(0xFFF6E1B1)
          ],
          stops: const [0, .52, 1],
        ).createShader(bounds),
    );
    paint.shader = null;
    final pixel = (size.width / 94).clamp(2.0, 7.0).floorToDouble();
    final random = math.Random(628);
    canvas.save();
    canvas.clipRect(bounds);
    for (final (crest: crest, grass: grass, light: light, shade: shade)
        in _hills) {
      for (var x = 0.0; x < size.width; x += pixel) {
        final top = _ridge(crest, x / size.width, size.height, pixel);
        canvas.drawRect(Rect.fromLTRB(x, top, x + pixel, size.height),
            paint..color = grass);
        canvas.drawRect(
            Rect.fromLTWH(x, top, pixel, pixel), paint..color = light);
        canvas.drawRect(Rect.fromLTWH(x, top + pixel * 3, pixel, pixel),
            paint..color = shade);
      }
      for (var i = 0; i < 110; i++) {
        final x = (random.nextDouble() * size.width / pixel).floor() * pixel;
        final ridge = _ridge(crest, x / size.width, size.height, pixel);
        final y = ridge + (5 + random.nextInt(19)) * pixel;
        final colour = i % 4 == 0 ? light : shade;
        canvas.drawRect(Rect.fromLTWH(x, y, (i % 3 + 1) * pixel, pixel),
            paint..color = colour.withValues(alpha: .68));
        if (i % 3 == 0) {
          canvas.drawRect(
              Rect.fromLTWH(x + pixel, y - pixel, pixel, pixel), paint);
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SvLandscape oldDelegate) => oldDelegate.sky != sky;
}

class _SvKookaburra extends StatefulWidget {
  const _SvKookaburra();

  @override
  State<_SvKookaburra> createState() => _SvKookaburraState();
}

class _SvKookaburraState extends State<_SvKookaburra>
    with SingleTickerProviderStateMixin {
  final _random = math.Random();
  Timer? _nextFlight;
  late final AppLifecycleListener _lifecycle;
  late final AnimationController _flight;
  bool _workspaceVisible = false;
  ({bool fromLeft, double height, double climb})? _path;

  bool get _canFly {
    final state = WidgetsBinding.instance.lifecycleState;
    return _workspaceVisible &&
        (state == null || state == AppLifecycleState.resumed);
  }

  @override
  void initState() {
    super.initState();
    _flight = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) setState(() => _path = null);
      });
    _lifecycle = AppLifecycleListener(onStateChange: (_) => _updateSchedule());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _workspaceVisible = (ModalRoute.isCurrentOf(context) ?? true) &&
        !MediaQuery.disableAnimationsOf(context);
    _updateSchedule();
  }

  void _updateSchedule() {
    if (_canFly) {
      _nextFlight ??= Timer(
        Duration(milliseconds: 30000 + _random.nextInt(150001)),
        _takeOff,
      );
      return;
    }
    _nextFlight?.cancel();
    _nextFlight = null;
    if (_path != null) {
      _flight.stop();
      setState(() => _path = null);
    }
  }

  void _takeOff() {
    _nextFlight = null;
    if (!_canFly) return;
    setState(() {
      _path = (
        fromLeft: _random.nextBool(),
        height: .10 + _random.nextDouble() * .28,
        climb: (_random.nextDouble() - .5) * .09,
      );
    });
    _flight.forward(from: 0);
    _updateSchedule();
  }

  @override
  void dispose() {
    _nextFlight?.cancel();
    _lifecycle.dispose();
    _flight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final path = _path;
    if (path == null) return const SizedBox.expand();
    return LayoutBuilder(
      builder: (context, bounds) {
        final size = (bounds.maxWidth * .25).clamp(64.0, 112.0);
        return AnimatedBuilder(
          animation: _flight,
          child: Transform.flip(
            key: const ValueKey('sv-kookaburra'),
            flipX: !path.fromLeft,
            child: Image.asset(
              'assets/scribble_valley/kookaburra.gif',
              width: size,
              height: size,
              filterQuality: FilterQuality.none,
              excludeFromSemantics: true,
            ),
          ),
          builder: (context, sprite) {
            final progress = _flight.value;
            final travel = (bounds.maxWidth + size) * progress;
            final x = path.fromLeft ? travel - size : bounds.maxWidth - travel;
            final y = (path.height + progress * path.climb) * bounds.maxHeight;
            return Stack(
              clipBehavior: Clip.none,
              children: [Positioned(left: x, top: y, child: sprite!)],
            );
          },
        );
      },
    );
  }
}
