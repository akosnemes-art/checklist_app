part of 'main.dart';

/// Keeps one lighting direction for the workspace, drawer and open routes.
class _CopperLighting extends StatefulWidget {
  const _CopperLighting({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  State<_CopperLighting> createState() => _CopperLightingState();
}

class _CopperLightingState extends State<_CopperLighting> {
  StreamSubscription<AccelerometerEvent>? _accelerometer;
  StreamSubscription<GyroscopeEvent>? _gyroscope;
  late final AppLifecycleListener _lifecycle;
  Offset _gravity = Offset.zero;
  Offset _rotation = Offset.zero;
  Offset _tilt = Offset.zero;
  bool _resumed = true;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _resumed = state == null || state == AppLifecycleState.resumed;
    _lifecycle = AppLifecycleListener(onStateChange: (state) {
      _resumed = state == AppLifecycleState.resumed;
      _syncSensors();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _syncSensors();
  }

  @override
  void didUpdateWidget(covariant _CopperLighting oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncSensors();
  }

  void _syncSensors() {
    if (!widget.enabled || !_resumed || _reduceMotion) {
      _stopSensors();
      if (!widget.enabled || _reduceMotion) {
        _tilt = _gravity = _rotation = Offset.zero;
      }
      return;
    }
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return;
    const interval = Duration(milliseconds: 65);
    _accelerometer ??=
        accelerometerEventStream(samplingPeriod: interval).listen((event) {
      _gravity = Offset(-event.x / 9.81, event.z / 9.81);
      _updateTilt();
    }, onError: (Object _) {});
    _gyroscope ??= gyroscopeEventStream(samplingPeriod: interval).listen(
      (event) {
        _rotation = Offset(event.y, -event.x) * .19;
        _updateTilt();
      },
      onError: (Object _) {},
    );
  }

  void _updateTilt() {
    if (!mounted || !widget.enabled || _reduceMotion || !_resumed) return;
    final target = _gravity + _rotation;
    final next = Offset.lerp(
      _tilt,
      Offset(
          target.dx.clamp(-1, 1).toDouble(), target.dy.clamp(-1, 1).toDouble()),
      .29,
    )!;
    if ((next - _tilt).distance >= .012) setState(() => _tilt = next);
  }

  void _stopSensors() {
    _accelerometer?.cancel();
    _gyroscope?.cancel();
    _accelerometer = null;
    _gyroscope = null;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _stopSensors();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: widget.enabled ? _copperLightingTheme(theme, _tilt) : theme,
      child: widget.child,
    );
  }
}

class _CopperLight extends ThemeExtension<_CopperLight> {
  const _CopperLight(this.tilt);
  final Offset tilt;

  @override
  _CopperLight copyWith({Offset? tilt}) => _CopperLight(tilt ?? this.tilt);

  @override
  _CopperLight lerp(covariant _CopperLight? other, double t) =>
      _CopperLight(Offset.lerp(tilt, other?.tilt ?? tilt, t)!);

  @override
  bool operator ==(Object other) => other is _CopperLight && other.tilt == tilt;

  @override
  int get hashCode => tilt.hashCode;
}

extension _CopperTheme on ThemeData {
  bool get isCopper => appearance == AppTheme.copper;
  Offset get copperTilt => extension<_CopperLight>()?.tilt ?? Offset.zero;
}

Shader _copperShader(Rect rect, Color tint, Offset tilt) {
  final copper = Color.lerp(tint, const Color(0xFFBC703E), .36)!;
  final high = Color.lerp(copper, const Color(0xFFFFE3B5), .76)!;
  final dark = Color.lerp(copper, const Color(0xFF502B23), .57)!;
  final glint = .49 + tilt.dx * .19 + tilt.dy * .10;
  return LinearGradient(
    begin: Alignment(-1, -.75 + tilt.dy * .85),
    end: Alignment(1, .8 + tilt.dx * .62),
    colors: [
      dark,
      copper,
      high,
      copper,
      dark,
      high,
    ].map((color) => color.withValues(alpha: tint.a)).toList(),
    stops: [0, glint - .16, glint, glint + .09, .88, 1],
  ).createShader(rect);
}

ThemeData _copperLightingTheme(ThemeData theme, Offset tilt) {
  ShapeBorder? frame(ShapeBorder? shape) => switch (shape) {
        RoundedRectangleBorder() => _CopperFrame(tilt,
            side: shape.side, borderRadius: shape.borderRadius),
        _ => shape,
      };
  InputBorder? outline(InputBorder? border) => switch (border) {
        OutlineInputBorder() => _CopperOutline(
            tilt,
            borderSide: border.borderSide,
            borderRadius: border.borderRadius,
            gapPadding: border.gapPadding,
          ),
        _ => border,
      };
  ButtonStyle? metal(ButtonStyle? style) {
    if (style == null) return null;
    return style.copyWith(
      shape: WidgetStateProperty.resolveWith(
          (states) => frame(style.shape?.resolve(states)) as OutlinedBorder?),
    );
  }

  final fields = theme.inputDecorationTheme;
  return theme.copyWith(
    extensions: [...theme.extensions.values, _CopperLight(tilt)],
    filledButtonTheme:
        FilledButtonThemeData(style: metal(theme.filledButtonTheme.style)),
    outlinedButtonTheme:
        OutlinedButtonThemeData(style: metal(theme.outlinedButtonTheme.style)),
    textButtonTheme:
        TextButtonThemeData(style: metal(theme.textButtonTheme.style)),
    iconButtonTheme:
        IconButtonThemeData(style: metal(theme.iconButtonTheme.style)),
    dialogTheme:
        theme.dialogTheme.copyWith(shape: frame(theme.dialogTheme.shape)),
    popupMenuTheme:
        theme.popupMenuTheme.copyWith(shape: frame(theme.popupMenuTheme.shape)),
    inputDecorationTheme: fields.copyWith(
      border: outline(fields.border),
      enabledBorder: outline(fields.enabledBorder),
      focusedBorder: outline(fields.focusedBorder),
      errorBorder: outline(fields.errorBorder),
      focusedErrorBorder: outline(fields.focusedErrorBorder),
      disabledBorder: outline(fields.disabledBorder),
    ),
  );
}

RoundedRectangleBorder _copperFrame(
    ThemeData theme, RoundedRectangleBorder frame) {
  if (!theme.isCopper) return frame;
  return _CopperFrame(theme.copperTilt,
      side: frame.side, borderRadius: frame.borderRadius);
}

class _CopperFrame extends RoundedRectangleBorder {
  const _CopperFrame(this.tilt, {super.side, super.borderRadius});
  final Offset tilt;

  @override
  _CopperFrame copyWith(
          {BorderSide? side, BorderRadiusGeometry? borderRadius}) =>
      _CopperFrame(tilt,
          side: side ?? this.side,
          borderRadius: borderRadius ?? this.borderRadius);

  @override
  _CopperFrame scale(double t) =>
      copyWith(side: side.scale(t), borderRadius: borderRadius * t);

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is RoundedRectangleBorder) return _interpolate(a, this, t);
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is RoundedRectangleBorder) return _interpolate(this, b, t);
    return super.lerpTo(b, t);
  }

  _CopperFrame _interpolate(
      RoundedRectangleBorder a, RoundedRectangleBorder b, double t) {
    return _CopperFrame(
      Offset.lerp(a is _CopperFrame ? a.tilt : tilt,
          b is _CopperFrame ? b.tilt : tilt, t)!,
      side: BorderSide.lerp(a.side, b.side, t),
      borderRadius:
          BorderRadiusGeometry.lerp(a.borderRadius, b.borderRadius, t)!,
    );
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || rect.isEmpty) return;
    final rim = borderRadius.resolve(textDirection).toRRect(rect);
    final paint = (side.width == 0 ? side.toPaint() : Paint())
      ..shader = _copperShader(rect, side.color, tilt);
    if (side.width == 0) {
      canvas.drawRRect(rim, paint);
    } else {
      canvas.drawDRRect(
          rim.inflate(side.strokeOutset), rim.deflate(side.strokeInset), paint);
    }
  }

  @override
  bool operator ==(Object other) =>
      other is _CopperFrame && super == other && tilt == other.tilt;

  @override
  int get hashCode => Object.hash(super.hashCode, tilt);
}

OutlineInputBorder _copperOutline(ThemeData theme,
        {required BorderSide borderSide, BorderRadius? borderRadius}) =>
    theme.isCopper
        ? _CopperOutline(theme.copperTilt,
            borderSide: borderSide,
            borderRadius: borderRadius ?? BorderRadius.zero)
        : OutlineInputBorder(
            borderSide: borderSide,
            borderRadius:
                borderRadius ?? const BorderRadius.all(Radius.circular(4)),
          );

class _CopperOutline extends OutlineInputBorder {
  const _CopperOutline(this.tilt,
      {super.borderSide, super.borderRadius, super.gapPadding});
  final Offset tilt;

  @override
  _CopperOutline copyWith(
          {BorderSide? borderSide,
          BorderRadius? borderRadius,
          double? gapPadding}) =>
      _CopperOutline(tilt,
          borderSide: borderSide ?? this.borderSide,
          borderRadius: borderRadius ?? this.borderRadius,
          gapPadding: gapPadding ?? this.gapPadding);

  @override
  _CopperOutline scale(double t) => copyWith(
      borderSide: borderSide.scale(t),
      borderRadius: borderRadius * t,
      gapPadding: gapPadding * t);

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is OutlineInputBorder ? _interpolate(a, this, t) : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is OutlineInputBorder ? _interpolate(this, b, t) : super.lerpTo(b, t);

  _CopperOutline _interpolate(
      OutlineInputBorder a, OutlineInputBorder b, double t) {
    return _CopperOutline(
      Offset.lerp(a is _CopperOutline ? a.tilt : tilt,
          b is _CopperOutline ? b.tilt : tilt, t)!,
      borderSide: BorderSide.lerp(a.borderSide, b.borderSide, t),
      borderRadius: BorderRadius.lerp(a.borderRadius, b.borderRadius, t)!,
      gapPadding: ui.lerpDouble(a.gapPadding, b.gapPadding, t)!,
    );
  }

  @override
  void paint(Canvas canvas, Rect rect,
      {double? gapStart,
      double gapExtent = 0,
      double gapPercentage = 0,
      TextDirection? textDirection}) {
    if (borderSide.style == BorderStyle.none || rect.isEmpty) return;
    final bounds = rect.inflate(borderSide.width + 1);
    canvas.saveLayer(bounds, Paint());
    super.paint(canvas, rect,
        gapStart: gapStart,
        gapExtent: gapExtent,
        gapPercentage: gapPercentage,
        textDirection: textDirection);
    canvas.drawRect(
        bounds,
        Paint()
          ..shader =
              _copperShader(rect, borderSide.color.withValues(alpha: 1), tilt)
          ..blendMode = BlendMode.srcIn);
    canvas.restore();
  }

  @override
  bool operator ==(Object other) =>
      other is _CopperOutline && super == other && tilt == other.tilt;

  @override
  int get hashCode => Object.hash(super.hashCode, tilt);
}

Border _copperRim(ThemeData theme, Border border) =>
    theme.isCopper ? _CopperRim(theme.copperTilt, border) : border;

class _CopperRim extends Border {
  _CopperRim(this.tilt, Border border)
      : super(
            top: border.top,
            right: border.right,
            bottom: border.bottom,
            left: border.left);

  final Offset tilt;

  @override
  void paint(Canvas canvas, Rect rect,
      {TextDirection? textDirection,
      BoxShape shape = BoxShape.rectangle,
      BorderRadius? borderRadius}) {
    final side = [top, right, bottom, left].firstWhere(
        (side) => side.style != BorderStyle.none,
        orElse: () => BorderSide.none);
    if (side.style == BorderStyle.none || rect.isEmpty) return;
    if (isUniform && shape == BoxShape.rectangle) {
      _CopperFrame(tilt,
              side: side, borderRadius: borderRadius ?? BorderRadius.zero)
          .paint(canvas, rect, textDirection: textDirection);
      return;
    }
    if (side == right &&
        top == BorderSide.none &&
        bottom == BorderSide.none &&
        left == BorderSide.none &&
        shape == BoxShape.rectangle &&
        borderRadius == null &&
        right.width > 0) {
      final rim = Rect.fromLTRB(rect.right - right.strokeInset, rect.top,
          rect.right + right.strokeOutset, rect.bottom);
      canvas.drawRect(
          rim, Paint()..shader = _copperShader(rect, right.color, tilt));
      return;
    }
    final bounds = rect.inflate(side.width + 1);
    canvas.saveLayer(bounds, Paint());
    super.paint(canvas, rect,
        textDirection: textDirection, shape: shape, borderRadius: borderRadius);
    canvas.drawRect(
        bounds,
        Paint()
          ..shader = _copperShader(rect, side.color.withValues(alpha: 1), tilt)
          ..blendMode = BlendMode.srcIn);
    canvas.restore();
  }

  @override
  bool operator ==(Object other) =>
      other is _CopperRim && super == other && tilt == other.tilt;

  @override
  int get hashCode => Object.hash(super.hashCode, tilt);
}

Widget _copperCheckmark(double size, {bool polished = false}) =>
    ExcludeSemantics(
      child: _CopperGlyph(
        shine: true,
        tint: polished ? const Color(0xFFE59361) : null,
        child: Icon(
          Icons.check_rounded,
          key: const ValueKey('copper-checkmark'),
          color: _copperPalette.checklistAccent,
          size: size,
          shadows: polished
              ? const [
                  Shadow(
                      color: Color(0x66553122),
                      offset: Offset(0, 1),
                      blurRadius: 2)
                ]
              : null,
        ),
      ),
    );

class _CopperProgress extends CustomPainter {
  const _CopperProgress(this.tilt, this.value, this.tint, this.track);

  final Offset tilt;
  final double value;
  final Color tint;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(bounds, Paint()..color = track);
    if (value == 0) return;
    final fill = Rect.fromLTWH(0, 0, size.width * value, size.height);
    canvas.drawRect(fill, Paint()..shader = _copperShader(fill, tint, tilt));
    canvas.drawRect(
      Rect.fromLTWH(fill.left, fill.top, fill.width, 1),
      Paint()..color = const Color(0x63FFCC9B),
    );
    canvas.drawRect(
      Rect.fromLTWH(fill.left, fill.bottom - 1, fill.width, 1),
      Paint()..color = const Color(0x9E482318),
    );
  }

  @override
  bool shouldRepaint(_CopperProgress oldDelegate) =>
      tilt != oldDelegate.tilt ||
      value != oldDelegate.value ||
      tint != oldDelegate.tint ||
      track != oldDelegate.track;
}

class _CopperGlyph extends StatefulWidget {
  const _CopperGlyph({required this.child, this.shine = false, this.tint});

  final Widget child;
  final bool shine;
  final Color? tint;

  @override
  State<_CopperGlyph> createState() => _CopperGlyphState();
}

class _CopperGlyphState extends State<_CopperGlyph>
    with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 540),
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _sweep.value = 1;
    } else if (widget.shine && !_sweep.isAnimating && !_hasSwept) {
      _shine();
    }
  }

  bool _hasSwept = false;

  void _shine() {
    _hasSwept = true;
    if (!MediaQuery.disableAnimationsOf(context)) _sweep.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant _CopperGlyph oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shine && !oldWidget.shine) _shine();
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: _sweep,
      child: widget.child,
      builder: (context, child) {
        final progress = _sweep.value;
        final gleam = Curves.easeInOutCubic.transform(progress) * 1.4 - .2;
        return ShaderMask(
          key: ValueKey(progress > 0 && progress < 1
              ? 'copper-glyph-shine'
              : 'copper-glyph'),
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => progress > 0 && progress < 1
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFFA25F3B),
                    const Color(0xFFF8BA83),
                    const Color(0xFFFFFEF1),
                    const Color(0xFFF8BA83),
                    const Color(0xFF9B5431),
                  ],
                  stops: [0, gleam - .13, gleam, gleam + .075, 1]
                      .map((stop) => stop.clamp(0, 1).toDouble())
                      .toList(),
                ).createShader(bounds)
              : _copperShader(
                  bounds,
                  widget.tint ?? _copperPalette.checklistAccent,
                  theme.copperTilt),
          child: child,
        );
      },
    );
  }
}
