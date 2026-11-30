part of 'main.dart';

class _MilkTimePicker extends StatefulWidget {
  const _MilkTimePicker({required this.initialTime, required this.helpText});

  final TimeOfDay initialTime;
  final String helpText;

  @override
  State<_MilkTimePicker> createState() => _MilkTimePickerState();
}

class _MilkTimePickerState extends State<_MilkTimePicker> {
  late TimeOfDay _time = widget.initialTime;
  final _form = GlobalKey<FormState>();
  final _hourInput = TextEditingController();
  final _minuteInput = TextEditingController();
  bool _minutes = false;
  bool _keyboard = false;

  bool get _use24Hours {
    final clockFormat = MaterialLocalizations.of(context).timeOfDayFormat(
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return hourFormat(of: clockFormat) != HourFormat.h;
  }

  void _toggleMode(MaterialLocalizations labels) {
    if (_keyboard) {
      if (!_readInput()) return;
      FocusScope.of(context).unfocus();
    } else {
      _hourInput.text =
          labels.formatHour(_time, alwaysUse24HourFormat: _use24Hours);
      _minuteInput.text = labels.formatMinute(_time);
    }
    setState(() => _keyboard = !_keyboard);
  }

  int? _inputNumber(String text) {
    final labels = MaterialLocalizations.of(context);
    var digits = text.trim();
    for (var number = 0; number <= 9; number++) {
      digits = digits.replaceAll(labels.formatDecimal(number), '$number');
    }
    return RegExp(r'^[0-9]{1,2}$').hasMatch(digits) ? int.parse(digits) : null;
  }

  bool _readInput() {
    if (!_form.currentState!.validate()) return false;
    final hour = _inputNumber(_hourInput.text)!;
    _time = TimeOfDay(
      hour: _use24Hours ? hour : hour % 12 + _time.periodOffset,
      minute: _inputNumber(_minuteInput.text)!,
    );
    return true;
  }

  void _confirm() {
    if (_keyboard && !_readInput()) return;
    Navigator.of(context).pop(_time);
  }

  void _selectValue(int value, {bool advance = false}) {
    setState(() {
      if (_minutes) {
        _time = _time.replacing(minute: value);
      } else {
        _time = _time.replacing(
            hour: _use24Hours ? value : value % 12 + _time.periodOffset);
        if (advance) _minutes = true;
      }
    });
  }

  @override
  void dispose() {
    _hourInput.dispose();
    _minuteInput.dispose();
    super.dispose();
  }

  Widget _keyboardField(MaterialLocalizations labels, {required bool minutes}) {
    return Expanded(
      child: TextFormField(
        key: ValueKey(
            minutes ? 'milk-time-input-minute' : 'milk-time-input-hour'),
        controller: minutes ? _minuteInput : _hourInput,
        keyboardType: TextInputType.number,
        textInputAction: minutes ? TextInputAction.done : TextInputAction.next,
        onFieldSubmitted: minutes ? (_) => _confirm() : null,
        style: const TextStyle(fontFeatures: [ui.FontFeature.tabularFigures()]),
        decoration: InputDecoration(
          labelText: minutes
              ? labels.timePickerMinuteLabel
              : labels.timePickerHourLabel,
        ),
        validator: (text) {
          final value = _inputNumber(text ?? '');
          final min = minutes || _use24Hours ? 0 : 1;
          final max = minutes
              ? 59
              : _use24Hours
                  ? 23
                  : 12;
          return value != null && value >= min && value <= max
              ? null
              : labels.invalidTimeLabel;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labels = MaterialLocalizations.of(context);
    final hour = labels.formatHour(_time, alwaysUse24HourFormat: _use24Hours);
    final minute = labels.formatMinute(_time);
    final foreground = theme.custom(_ThemeColour.text);
    final decorationInk = foreground ?? const Color(0xFF788BA5);
    final viewport = MediaQuery.of(context);
    // Leave room for the dialog's horizontal inset and content padding.
    final diameter = (viewport.size.width - viewport.padding.horizontal - 80)
        .clamp(1.0, 280.0);
    final selected = _minutes
        ? _time.minute
        : _use24Hours
            ? _time.hour
            : _time.hourOfPeriod % 12;

    return SafeArea(
      child: _popupAlert(
        context,
        key: const ValueKey('milk-time-picker'),
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        title: Text(widget.helpText, style: theme.textTheme.titleLarge),
        content: SizedBox(
          width: 330,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_keyboard)
                Form(
                  key: _form,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _keyboardField(labels, minutes: false),
                      const SizedBox(width: 12),
                      _keyboardField(labels, minutes: true),
                    ],
                  ),
                )
              else ...[
                Row(
                  textDirection: TextDirection.ltr,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                        child: _MilkTimeSegment(
                      label: labels.timePickerHourLabel,
                      value: hour,
                      selected: !_minutes,
                      ink: decorationInk,
                      onPressed: () => setState(() => _minutes = false),
                    )),
                    ExcludeSemantics(
                        child: _MilkDigits(':', ink: decorationInk, size: 48)),
                    Expanded(
                        child: _MilkTimeSegment(
                      label: labels.timePickerMinuteLabel,
                      value: minute,
                      selected: _minutes,
                      ink: decorationInk,
                      onPressed: () => setState(() => _minutes = true),
                    )),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox.square(
                  dimension: diameter,
                  child: _MilkClockDial(
                    key: ValueKey(_minutes),
                    diameter: diameter,
                    minutes: _minutes,
                    use24Hours: _use24Hours,
                    selected: selected,
                    ink: foreground ?? const Color(0xFF56778A),
                    onChanged: _selectValue,
                  ),
                ),
              ],
              if (!_use24Hours)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final period in DayPeriod.values)
                        ChoiceChip(
                          label: Text(period == DayPeriod.am
                              ? labels.anteMeridiemAbbreviation
                              : labels.postMeridiemAbbreviation),
                          selected: _time.period == period,
                          selectedColor:
                              theme.custom(_ThemeColour.checklistAccent) ??
                                  _pastelLavender,
                          onSelected: (_) => setState(() => _time =
                              _time.replacing(
                                  hour: _time.hourOfPeriod % 12 +
                                      (period == DayPeriod.pm ? 12 : 0))),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actions: [
          IconButton(
            key: const ValueKey('milk-time-mode-toggle'),
            tooltip: _keyboard
                ? labels.dialModeButtonLabel
                : labels.inputTimeModeButtonLabel,
            icon: _AppIcon(
                _keyboard ? Icons.schedule_rounded : Icons.keyboard_outlined),
            onPressed: () => _toggleMode(labels),
          ),
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(labels.cancelButtonLabel)),
          FilledButton(
            key: const ValueKey('milk-time-confirm'),
            onPressed: _confirm,
            child: Text(labels.okButtonLabel),
          ),
        ],
      ),
    );
  }
}

class _MilkTimeSegment extends StatelessWidget {
  const _MilkTimeSegment({
    required this.label,
    required this.value,
    required this.selected,
    required this.ink,
    required this.onPressed,
  });

  final String label;
  final String value;
  final bool selected;
  final Color ink;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: label,
        value: value,
        onTap: onPressed,
        excludeSemantics: true,
        child: InkWell(
          onTap: onPressed,
          focusColor: _pastelLavender.withValues(alpha: .36),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: _MilkDigits(value,
                  ink: selected ? ink : Color.lerp(ink, _milkInk, .06)!,
                  size: 64),
            ),
          ),
        ),
      );
}

class _MilkDigits extends StatelessWidget {
  const _MilkDigits(this.value, {required this.ink, required this.size});

  final String value;
  final Color ink;
  final double size;

  @override
  Widget build(BuildContext context) {
    final style = _milkNumeralStyle(size);
    final scaler = MediaQuery.textScalerOf(context);
    final metrics = _milkNumeral(value, style, scaler);
    final bounds = metrics.size;
    metrics.dispose();
    return RepaintBoundary(
      child: CustomPaint(
        key: ValueKey('milk-engraved-$value'),
        size: bounds,
        painter: _MilkGlyphs(
          labels: [
            (
              value: value,
              position: Offset(bounds.width / 2, bounds.height / 2)
            )
          ],
          style: style,
          scaler: scaler,
          ink: ink,
          depth: 2.3,
        ),
      ),
    );
  }
}

typedef _MilkDialLabel = ({String value, Offset position});

TextStyle _milkNumeralStyle(double size) => TextStyle(
      fontFamily: _milkFont,
      fontFamilyFallback: const [_pastelReadingFont],
      fontWeight: FontWeight.w700,
      fontVariations: const [ui.FontVariation('wght', 700)],
      fontFeatures: const [ui.FontFeature.tabularFigures()],
      fontSize: size,
      height: 1.19,
    );

TextPainter _milkNumeral(String value, TextStyle style, TextScaler scaler) =>
    TextPainter(
      text: TextSpan(text: value, style: style.copyWith(color: Colors.white)),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();

class _MilkGlyphs extends CustomPainter {
  const _MilkGlyphs({
    required this.labels,
    required this.style,
    required this.scaler,
    required this.ink,
    required this.depth,
  });

  final List<_MilkDialLabel> labels;
  final TextStyle style;
  final TextScaler scaler;
  final Color ink;
  final double depth;

  @override
  void paint(Canvas canvas, Size size) {
    final texts = [
      for (final label in labels)
        (
          text: _milkNumeral(label.value, style, scaler),
          center: label.position
        ),
    ];
    void drawGlyphs(Offset shift) {
      for (final glyph in texts) {
        glyph.text.paint(
            canvas, glyph.center - glyph.text.size.center(Offset.zero) + shift);
      }
    }

    final bounds = (Offset.zero & size).inflate(depth * 3);
    canvas.saveLayer(bounds, Paint());
    drawGlyphs(Offset.zero);
    canvas.drawRect(
        bounds,
        Paint()
          ..color = ink
          ..blendMode = BlendMode.srcIn);

    // Source-atop keeps the bevel inside the actual text alpha, including counters.
    // Subtract a blurred, shifted copy of the glyph mask to light only an inner edge.
    void innerEdge(Offset shift, Color colour) {
      canvas.saveLayer(bounds, Paint()..blendMode = BlendMode.srcATop);
      canvas.drawRect(bounds, Paint()..color = colour);
      canvas.saveLayer(
          bounds,
          Paint()
            ..blendMode = BlendMode.dstOut
            ..imageFilter =
                ui.ImageFilter.blur(sigmaX: depth * .7, sigmaY: depth * .7));
      drawGlyphs(shift);
      canvas.restore();
      canvas.restore();
    }

    innerEdge(Offset(depth, depth), Color.lerp(ink, _milkInk, .64)!);
    innerEdge(Offset(-depth, -depth), const Color(0xE8FFFFFF));
    canvas.restore();
    for (final glyph in texts) {
      glyph.text.dispose();
    }
  }

  @override
  bool shouldRepaint(_MilkGlyphs oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.scaler != scaler ||
      oldDelegate.ink != ink ||
      oldDelegate.depth != depth ||
      oldDelegate.labels.length != labels.length ||
      oldDelegate.labels.indexed.any((entry) => entry.$2 != labels[entry.$1]);
}

class _MilkClockDial extends StatefulWidget {
  const _MilkClockDial({
    super.key,
    required this.diameter,
    required this.minutes,
    required this.use24Hours,
    required this.selected,
    required this.ink,
    required this.onChanged,
  });

  final double diameter;
  final bool minutes;
  final bool use24Hours;
  final int selected;
  final Color ink;
  final void Function(int value, {bool advance}) onChanged;

  @override
  State<_MilkClockDial> createState() => _MilkClockDialState();
}

class _MilkClockDialState extends State<_MilkClockDial> {
  bool _dragging = false;
  late double _turn = _turnOf(widget.selected);
  bool get _doubleDial => widget.use24Hours && !widget.minutes;
  int get _steps => widget.minutes ? 60 : 12;

  double _turnOf(int value) => value % _steps / _steps;
  double _radiusOf(int value) => _doubleDial && value >= 12 ? .264 : .395;

  Offset _clockPoint(double turn, double radius) => Offset(
        .5 + math.sin(turn * math.pi * 2) * radius,
        .5 - math.cos(turn * math.pi * 2) * radius,
      );

  @override
  void didUpdateWidget(_MilkClockDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    final delta = _turnOf(widget.selected) - _turn;
    _turn += delta - delta.round();
  }

  int _valueAt(Offset position, double width) {
    final relative = position / width - const Offset(.5, .5);
    final turn = math.atan2(relative.dx, -relative.dy) / (2 * math.pi);
    final step = (turn * _steps).round() % _steps;
    return step + (_doubleDial && relative.distance < .329 ? 12 : 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labels = MaterialLocalizations.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    final accent = theme.custom(_ThemeColour.checklistAccent) ?? _milkAccent;
    final face = theme.custom(_ThemeColour.panel) ?? _milkAqua;
    final values = widget.minutes
        ? [for (var i = 0; i < 60; i += 5) i]
        : List<int>.generate(_doubleDial ? 24 : 12, (index) => index);
    final betweenMinutes = widget.minutes && widget.selected % 5 != 0;
    if (betweenMinutes) {
      values[((widget.selected / 5).round()) % 12] = widget.selected;
    }

    final width = widget.diameter;
    Offset point(int value) =>
        _clockPoint(_turnOf(value), _radiusOf(value)) * width;
    String label(int value) => widget.minutes
        ? labels.formatMinute(TimeOfDay(hour: 0, minute: value))
        : !_doubleDial && value == 0
            ? labels.formatDecimal(12)
            : _doubleDial && value == 0
                ? labels.formatHour(const TimeOfDay(hour: 0, minute: 0),
                    alwaysUse24HourFormat: true)
                : labels.formatDecimal(value);
    final digitSize = (width * (_doubleDial ? .063 : .076)).clamp(12.0, 20.0);
    // The dial can scale text up until adjacent numbers would overlap.
    final labelScaler =
        TextScaler.linear(math.min(scaler.scale(digitSize) / digitSize, 1.18));
    final tapSize = math.min(44.0, width * (_doubleDial ? .127 : .17));
    return GestureDetector(
      key: const ValueKey('milk-clock-dial'),
      excludeFromSemantics: true,
      behavior: HitTestBehavior.opaque,
      onPanStart: (details) {
        setState(() => _dragging = true);
        widget.onChanged(_valueAt(details.localPosition, width));
      },
      onPanUpdate: (details) =>
          widget.onChanged(_valueAt(details.localPosition, width)),
      onPanEnd: (_) {
        setState(() => _dragging = false);
        widget.onChanged(widget.selected, advance: true);
      },
      onPanCancel: () => setState(() => _dragging = false),
      onTapUp: (details) => widget
          .onChanged(_valueAt(details.localPosition, width), advance: true),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
              child: CustomPaint(
            painter: _PastelFacePainter(
              BorderRadius.circular(width / 2),
              .32,
              face,
            ),
          )),
          TweenAnimationBuilder<Offset>(
            duration: reduced || _dragging
                ? Duration.zero
                : const Duration(milliseconds: 150),
            tween: Tween(end: Offset(_turn, _radiusOf(widget.selected))),
            curve: Curves.easeOutCubic,
            builder: (context, position, _) => CustomPaint(
              painter:
                  _MilkClockHand(_clockPoint(position.dx, position.dy), accent),
            ),
          ),
          RepaintBoundary(
              child: CustomPaint(
            painter: _MilkGlyphs(
              labels: [
                for (final value in values)
                  (value: label(value), position: point(value))
              ],
              style: _milkNumeralStyle(digitSize),
              scaler: labelScaler,
              ink: widget.ink,
              depth: .7,
            ),
          )),
          for (final value in values)
            Positioned(
              left: point(value).dx - tapSize / 2,
              top: point(value).dy - tapSize / 2,
              width: tapSize,
              height: tapSize,
              child: Semantics(
                label: label(value),
                button: true,
                selected: value == widget.selected,
                onTap: () => widget.onChanged(value, advance: true),
                excludeSemantics: true,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    key: ValueKey(
                        'milk-clock-${widget.minutes ? 'minute' : 'hour'}-$value'),
                    onTap: () => widget.onChanged(value, advance: true),
                    focusColor: _pastelLavender.withValues(alpha: .34),
                    borderRadius: BorderRadius.circular(tapSize / 2),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MilkClockHand extends CustomPainter {
  const _MilkClockHand(this.tip, this.colour);

  final Offset tip;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final end = Offset(tip.dx * size.width, tip.dy * size.height);
    final radius = size.width * .069;
    final hand = Paint()
      ..color = colour
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, end, hand);
    canvas.drawCircle(center, 4, hand);
    final face = Rect.fromCircle(center: end, radius: radius);
    _paintPastelRelief(canvas, face, BorderRadius.circular(radius), .18,
        Color.lerp(colour, _pastelLavender, .7));
  }

  @override
  bool shouldRepaint(_MilkClockHand oldDelegate) =>
      oldDelegate.tip != tip || oldDelegate.colour != colour;
}
