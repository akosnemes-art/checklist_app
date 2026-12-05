part of 'main.dart';

const _financeControlHeight = 40.0;
const _financeMenuHeight = 216.0;

InputDecoration _financeControlDecoration(
  String? label, {
  Widget? action,
  String? suffix,
}) =>
    InputDecoration(
      labelText: label,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      counterText: '',
      suffixText: suffix,
      // Reserve the same field height for a dropdown and an inline icon action.
      suffixIcon: action ?? const SizedBox.shrink(),
      suffixIconConstraints: BoxConstraints.tightFor(
        width: action == null ? 0 : _financeControlHeight,
        height: _financeControlHeight,
      ),
    );

Widget _financeDropdown<T>({
  Key? key,
  T? initialValue,
  String? label,
  required List<DropdownMenuItem<T>> items,
  required ValueChanged<T?> onChanged,
  FormFieldValidator<T>? validator,
}) =>
    DropdownButtonFormField<T>(
      key: key,
      initialValue: initialValue,
      isDense: true,
      isExpanded: true,
      decoration: _financeControlDecoration(label),
      icon: const SizedBox(
        height: _financeControlHeight,
        child: Center(
          widthFactor: 1,
          child: _AppIcon(Icons.arrow_drop_down, size: 19),
        ),
      ),
      iconSize: 19,
      menuMaxHeight: _financeMenuHeight,
      items: items,
      onChanged: onChanged,
      validator: validator,
    );

class _FinanceSwitchTile extends StatelessWidget {
  const _FinanceSwitchTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final Widget title;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final appearance = theme.appearance;
    final enabled = onChanged != null;
    final pastel = appearance == AppTheme.pastel;
    final edge = BorderSide(color: value ? scheme.primary : scheme.outline);
    final shape = switch (appearance) {
      AppTheme.cyberpunk => _cyberpunkBevel.copyWith(side: edge),
      AppTheme.sv => _svControlFrame(theme),
      _ => _copperFrame(theme, RoundedRectangleBorder(side: edge)),
    };
    final thumbColor = switch (appearance) {
      AppTheme.pastel => value ? _pastelLavender : _milkSurface,
      AppTheme.sv => value ? scheme.primary : _svPaper,
      _ => value ? scheme.primary : scheme.outline,
    };
    final motion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 150);
    final thumb = SizedBox.square(
      dimension: 18,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: thumbColor,
          shape: pastel
              ? const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(9)))
              : appearance == AppTheme.cyberpunk
                  ? _cyberpunkBevel.copyWith(side: BorderSide.none)
                  : const RoundedRectangleBorder(),
          shadows: appearance == AppTheme.pixel && value
              ? [
                  BoxShadow(
                      color: thumbColor.withValues(alpha: .48), blurRadius: 5)
                ]
              : null,
        ),
      ),
    );
    final slider = SizedBox(
      width: 46,
      height: 26,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: AnimatedAlign(
          duration: motion,
          alignment: value
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: thumb,
        ),
      ),
    );
    final track = pastel
        ? _pastelLift(theme, slider,
            colour: _milkAqua,
            inset: true,
            radius: const BorderRadius.all(Radius.circular(13)))
        : DecoratedBox(
            decoration: ShapeDecoration(
              color: appearance == AppTheme.sv
                  ? _svControlFace(theme, selected: value)
                  : Color.alphaBlend(
                      scheme.primary.withValues(alpha: value ? .18 : 0),
                      scheme.surface),
              shape: shape,
            ),
            child: slider,
          );
    void toggle() => onChanged?.call(!value);
    return Semantics(
      toggled: value,
      enabled: enabled,
      onTap: enabled ? toggle : null,
      child: InkWell(
        onTap: enabled ? toggle : null,
        excludeFromSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(children: [
            Expanded(child: title),
            const SizedBox(width: 8),
            Opacity(opacity: enabled ? 1 : .5, child: track),
          ]),
        ),
      ),
    );
  }
}

class _FinanceCategoryField extends StatelessWidget {
  const _FinanceCategoryField({
    required this.controller,
    required this.suggestions,
  });

  final TextEditingController controller;
  final List<String> suggestions;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: const ValueKey('finance-category'),
      controller: controller,
      maxLength: 48,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.next,
      decoration: _financeControlDecoration(
        localizeText(context, 'category'),
        action: PopupMenuButton<String>(
          key: const ValueKey('finance-category-dropdown'),
          tooltip: localizeText(context, 'choose category'),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(
              minWidth: 144, maxWidth: 280, maxHeight: _financeMenuHeight),
          menuPadding: const EdgeInsets.symmetric(vertical: 4),
          onSelected: (name) => controller.text = name,
          icon: const _AppIcon(Icons.arrow_drop_down, size: 19),
          itemBuilder: (context) => [
            for (final name in suggestions)
              PopupMenuItem(
                  value: name,
                  height: _financeControlHeight,
                  child: Text(name)),
          ],
        ),
      ),
      validator: (value) => value == null || value.trim().isEmpty
          ? localizeText(context, 'Enter a category.')
          : null,
    );
  }
}

class _FinanceAmountField extends StatelessWidget {
  const _FinanceAmountField(
      {required this.controller, required this.currency, this.onCalculate});

  final TextEditingController controller;
  final String currency;
  final VoidCallback? onCalculate;

  @override
  Widget build(BuildContext context) => TextFormField(
        key: const ValueKey('finance-amount'),
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.next,
        maxLength: 12,
        decoration: _financeControlDecoration(
          localizeText(context, 'amount'),
          suffix: currency,
          action: onCalculate == null
              ? null
              : IconButton(
                  key: const ValueKey('finance-calculator-button'),
                  tooltip: localizeText(context, 'calculator'),
                  padding: EdgeInsets.zero,
                  onPressed: onCalculate,
                  icon: const _AppIcon(Icons.calculate_outlined, size: 19),
                ),
        ),
        validator: (value) => parseFinanceAmount(value ?? '') == null
            ? localizeText(
                context, 'Enter an amount with up to two decimal places.')
            : null,
      );
}

class _FinanceTransactionDialog extends StatefulWidget {
  const _FinanceTransactionDialog({
    required this.entry,
    required this.template,
    required this.ledger,
  });

  final FinanceTransaction? entry;
  final FinanceTransaction? template;
  final FinanceLedger ledger;

  @override
  State<_FinanceTransactionDialog> createState() =>
      _FinanceTransactionDialogState();
}

class _FinanceTransactionDialogState extends State<_FinanceTransactionDialog> {
  final _form = GlobalKey<FormState>();
  FinanceTransaction? get _source => widget.entry ?? widget.template;
  late FinanceKind _kind = _source?.kind ?? FinanceKind.expense;
  late DateTime _date =
      widget.entry?.date ?? DateUtils.dateOnly(DateTime.now());
  late TimeOfDay _time = switch (widget.entry?.minute) {
    final minute? => TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    null => TimeOfDay.now(),
  };
  late String _account = _source?.account ?? widget.ledger.accounts.first.id;
  late String? _destination = _source?.destination;
  late bool _favourite = widget.entry?.favourite ?? false;
  late String? _receipt = widget.entry?.receipt;
  late final _category = TextEditingController(text: _source?.category);
  late final _note = TextEditingController(text: _source?.note);
  late final _tags = TextEditingController(text: _source?.tags.join(', '));
  late final _description = TextEditingController(text: _source?.description);
  late final _amount = TextEditingController(
    text: _source == null ? null : financeAmountInput(_source!.amount),
  );
  FinanceSchedule _schedule = FinanceSchedule.once;
  int _count = 2;
  bool _loadingPhoto = false;

  @override
  void dispose() {
    _category.dispose();
    _note.dispose();
    _tags.dispose();
    _description.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
        context: context,
        initialDate: _date,
        firstDate: DateTime(1),
        lastDate: DateTime(9999, 12, 31));
    if (date != null && mounted) setState(() => _date = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(context: context, initialTime: _time);
    if (time != null && mounted) setState(() => _time = time);
  }

  Future<void> _pickReceipt(bool camera) async {
    if (_loadingPhoto) return;
    setState(() => _loadingPhoto = true);
    String? captured;
    try {
      final PlatformFile? selected;
      if (camera) {
        captured = await showDialog<String>(
          context: context,
          barrierDismissible: false,
          builder: (_) => _PhotoCameraDialog(ocrService: OcrService()),
        );
        selected = null;
      } else {
        selected = await FilePicker.pickFile(type: FileType.image);
      }
      if (!mounted || (captured == null && selected == null)) return;
      final path = captured ?? selected?.path;
      if (path == null) {
        throw const FormatException('Receipt photo is not local.');
      }
      final file = File(path);
      if (await file.length() > 12000000) {
        throw const FormatException('Receipt photo too large.');
      }
      final bytes = await file.readAsBytes();
      final receipt = await compute(_financeReceiptThumbnail, bytes);
      if (mounted) setState(() => _receipt = receipt);
    } catch (_) {
      if (mounted) {
        await showDialog<void>(
          context: context,
          builder: (context) => _popupAlert(
            context,
            content: const AppText('Could not open this receipt photo.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const AppText('close'))
            ],
          ),
        );
      }
    } finally {
      if (captured != null) await _deleteCameraPhoto(captured);
      if (mounted) setState(() => _loadingPhoto = false);
    }
  }

  Future<void> _calculator() async {
    final result = await showDialog<int>(
        context: context,
        builder: (context) =>
            _FinanceCalculator(amount: parseFinanceAmount(_amount.text)));
    if (result != null && mounted) _amount.text = financeAmountInput(result);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final entry = FinanceTransaction(
      id: widget.entry?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      kind: _kind,
      date: _date,
      amount: parseFinanceAmount(_amount.text)!,
      category: _kind == FinanceKind.transfer ? '' : _category.text.trim(),
      note: _note.text.trim(),
      account: _account,
      destination: _kind == FinanceKind.transfer ? _destination : null,
      minute: _time.hour * 60 + _time.minute,
      tags: _tags.text
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toSet()
          .toList(),
      description: _description.text.trim(),
      favourite: _favourite,
      receipt: _receipt,
    );
    final latest = DateTime(_date.year,
        _date.month + (_schedule == FinanceSchedule.once ? 0 : _count - 1));
    if (latest.year > 9999 ||
        (_schedule == FinanceSchedule.instalments && entry.amount < _count)) {
      showDialog<void>(
        context: context,
        builder: (context) => _popupAlert(
          context,
          content: const AppText(
              'The schedule needs a valid date and a positive amount for each payment.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const AppText('close'))
          ],
        ),
      );
      return;
    }
    Navigator.pop(context, financeSchedule(entry, _schedule, _count));
  }

  @override
  Widget build(BuildContext context) {
    final transfer = _kind == FinanceKind.transfer;
    final labels = MaterialLocalizations.of(context);
    return _popupAlert(
      context,
      key: const ValueKey('finance-transaction-editor'),
      title: Row(children: [
        Expanded(
            child: AppText(
                widget.entry == null ? 'add transaction' : 'edit transaction')),
        IconButton(
          tooltip: localizeText(context, 'save as favourite'),
          isSelected: _favourite,
          onPressed: () => setState(() => _favourite = !_favourite),
          icon: _AppIcon(_favourite ? Icons.star_rounded : Icons.star_border,
              active: _favourite),
        ),
      ]),
      scrollable: true,
      content: SizedBox(
        width: 360,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(spacing: 5, children: [
                for (final (kind, label) in [
                  (FinanceKind.expense, 'expense'),
                  (FinanceKind.income, 'income'),
                  (FinanceKind.transfer, 'transfer'),
                ])
                  ChoiceChip(
                    key: ValueKey('finance-kind-${kind.name}'),
                    label: AppText(label),
                    selected: kind == _kind,
                    onSelected: kind == FinanceKind.transfer &&
                            widget.ledger.accounts.length < 2
                        ? null
                        : (_) => setState(() {
                              if (_kind != kind) _category.clear();
                              _kind = kind;
                              if (kind == FinanceKind.transfer &&
                                  (_destination == null ||
                                      _destination == _account)) {
                                _destination = widget.ledger.accounts
                                    .firstWhere((item) => item.id != _account)
                                    .id;
                              }
                            }),
                  ),
              ]),
              Wrap(spacing: 6, children: [
                OutlinedButton.icon(
                  key: const ValueKey('finance-date'),
                  onPressed: _pickDate,
                  icon: const _AppIcon(Icons.calendar_month_outlined),
                  label: Text(labels.formatMediumDate(_date)),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('finance-time'),
                  onPressed: _pickTime,
                  icon: const _AppIcon(Icons.schedule),
                  label: Text(labels.formatTimeOfDay(_time)),
                ),
              ]),
              const SizedBox(height: 8),
              _FinanceAmountField(
                  controller: _amount,
                  currency: widget.ledger.currency,
                  onCalculate: _calculator),
              if (!transfer) ...[
                const SizedBox(height: 8),
                _FinanceCategoryField(
                    controller: _category,
                    suggestions:
                        _financeCategoryNames(context, widget.ledger, _kind)),
              ],
              const SizedBox(height: 8),
              _accountField(destination: false),
              if (transfer) ...[
                const SizedBox(height: 8),
                _accountField(destination: true),
              ],
              const SizedBox(height: 8),
              _textField('note', _note, limit: 240),
              const SizedBox(height: 8),
              _textField('tags', _tags,
                  limit: 120, hint: 'separate tags with commas'),
              const SizedBox(height: 8),
              _textField('description', _description, limit: 480),
              const SizedBox(height: 8),
              Wrap(spacing: 5, children: [
                OutlinedButton.icon(
                  onPressed: _loadingPhoto ? null : () => _pickReceipt(false),
                  icon: const _AppIcon(Icons.image_outlined),
                  label: const AppText('attach receipt'),
                ),
                if (defaultTargetPlatform == TargetPlatform.android ||
                    defaultTargetPlatform == TargetPlatform.iOS)
                  IconButton(
                    tooltip: localizeText(context, 'take a photo'),
                    onPressed: _loadingPhoto ? null : () => _pickReceipt(true),
                    icon: const _AppIcon(Icons.photo_camera_outlined),
                  ),
                if (_receipt != null)
                  IconButton(
                      tooltip: localizeText(context, 'remove receipt'),
                      onPressed: () => setState(() => _receipt = null),
                      icon: const _AppIcon(Icons.close)),
              ]),
              if (_receipt case final receipt?)
                Image.memory(base64Decode(receipt),
                    height: 110,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stack) =>
                        const AppText('Could not open this receipt photo.')),
              if (widget.entry == null) ...[
                const SizedBox(height: 8),
                _financeDropdown<FinanceSchedule>(
                  key: const ValueKey('finance-schedule'),
                  label: localizeText(context, 'schedule'),
                  initialValue: _schedule,
                  items: const [
                    DropdownMenuItem(
                        value: FinanceSchedule.once, child: AppText('once')),
                    DropdownMenuItem(
                        value: FinanceSchedule.monthly,
                        child: AppText('repeat monthly')),
                    DropdownMenuItem(
                        value: FinanceSchedule.instalments,
                        child: AppText('monthly instalments')),
                  ],
                  onChanged: (value) => setState(() => _schedule = value!),
                ),
                if (_schedule != FinanceSchedule.once)
                  _financeDropdown<int>(
                    initialValue: _count,
                    label: localizeText(context, 'number of payments'),
                    items: [
                      for (var index = 2; index <= 36; index++)
                        DropdownMenuItem(
                            value: index,
                            child: Text(labels.formatDecimal(index))),
                    ],
                    onChanged: (value) => setState(() => _count = value!),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const AppText('cancel')),
        FilledButton(
            key: const ValueKey('finance-save'),
            onPressed: _loadingPhoto ? null : _save,
            child: const AppText('save')),
      ],
    );
  }

  Widget _accountField({required bool destination}) => _financeDropdown<String>(
        key: ValueKey(
            destination ? 'finance-destination' : 'finance-account-input'),
        initialValue: destination ? _destination : _account,
        label: localizeText(
            context,
            destination
                ? 'to account'
                : _kind == FinanceKind.transfer
                    ? 'from account'
                    : 'account'),
        items: [
          for (final account in widget.ledger.accounts)
            DropdownMenuItem(
              value: account.id,
              enabled: destination
                  ? account.id != _account
                  : _kind != FinanceKind.transfer || account.id != _destination,
              child: Text(_accountName(context, account)),
            ),
        ],
        onChanged: (value) => setState(() {
          if (destination) {
            _destination = value;
          } else {
            _account = value!;
          }
        }),
        validator: (value) =>
            value == null || (destination && value == _account)
                ? localizeText(context, 'Choose an account.')
                : null,
      );

  Widget _textField(String label, TextEditingController controller,
          {required int limit, String? hint}) =>
      TextFormField(
        key: ValueKey('finance-$label'),
        controller: controller,
        maxLength: limit,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
            labelText: localizeText(context, label),
            hintText: hint == null ? null : localizeText(context, hint),
            counterText: ''),
      );
}

String _financeReceiptThumbnail(Uint8List bytes) {
  final decoder = image_library.findDecoderForData(bytes);
  final info = decoder?.startDecode(bytes);
  if (info == null || info.width * info.height > 16000000) {
    throw const FormatException('Invalid receipt image.');
  }
  final decoded = decoder!.decodeFrame(0);
  if (decoded == null) throw const FormatException('Invalid receipt image.');
  final image = image_library.bakeOrientation(decoded);
  final longest = math.max(image.width, image.height);
  final bounded = longest <= 640
      ? image
      : image_library.copyResize(
          image,
          width: (image.width * 640 / longest).round().clamp(1, 640),
        );
  final result = base64Encode(image_library.encodeJpg(bounded, quality: 62));
  if (result.length > 200000) {
    throw const FormatException('Receipt thumbnail too large.');
  }
  return result;
}

class _FinanceCalculator extends StatefulWidget {
  const _FinanceCalculator({required this.amount});
  final int? amount;

  @override
  State<_FinanceCalculator> createState() => _FinanceCalculatorState();
}

class _FinanceCalculatorState extends State<_FinanceCalculator> {
  late final _left = TextEditingController(
      text: widget.amount == null ? '' : financeAmountInput(widget.amount!));
  final _right = TextEditingController();
  String _operator = '+';

  @override
  void dispose() {
    _left.dispose();
    _right.dispose();
    super.dispose();
  }

  int? get _result {
    final left = parseFinanceAmount(_left.text);
    final right = parseFinanceAmount(_right.text);
    if (left == null || right == null) return null;
    final value = switch (_operator) {
      '+' => left + right,
      '−' => left - right,
      '×' => (left / 100 * right).round(),
      _ => (left * 100 / right).round(),
    };
    return value > 0 && value <= 99999999999 ? value : null;
  }

  @override
  Widget build(BuildContext context) => _popupAlert(
        context,
        title: const AppText('calculator'),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final controller in [_left, _right]) ...[
              if (controller == _right)
                Wrap(spacing: 4, children: [
                  for (final operator in ['+', '−', '×', '÷'])
                    ChoiceChip(
                        label: Text(operator),
                        selected: operator == _operator,
                        onSelected: (_) =>
                            setState(() => _operator = operator)),
                ]),
              TextField(
                  controller: controller,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {})),
            ],
            if (_result case final amount?) Text(financeAmountInput(amount)),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const AppText('cancel')),
          FilledButton(
              onPressed: _result == null
                  ? null
                  : () => Navigator.pop(context, _result),
              child: const AppText('done')),
        ],
      );
}

class _FinanceBudgetDialog extends StatefulWidget {
  const _FinanceBudgetDialog({
    required this.ledger,
    required this.month,
    required this.budget,
  });

  final FinanceLedger ledger;
  final DateTime month;
  final FinanceBudget? budget;

  @override
  State<_FinanceBudgetDialog> createState() => _FinanceBudgetDialogState();
}

class _FinanceBudgetDialogState extends State<_FinanceBudgetDialog> {
  final _form = GlobalKey<FormState>();
  late bool _overall = widget.budget?.category == null;
  late final _category = TextEditingController(text: widget.budget?.category);
  late final _amount = TextEditingController(
    text:
        widget.budget == null ? null : financeAmountInput(widget.budget!.limit),
  );

  @override
  void dispose() {
    _category.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, (
      budget: FinanceBudget(
        month: widget.month,
        limit: parseFinanceAmount(_amount.text)!,
        category: _overall ? null : _category.text.trim(),
      ),
      remove: false,
    ));
  }

  @override
  Widget build(BuildContext context) => _popupAlert(
        context,
        key: const ValueKey('finance-budget-editor'),
        title: AppText(widget.budget == null ? 'set budget' : 'edit budget'),
        scrollable: true,
        content: SizedBox(
          width: 360,
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(MaterialLocalizations.of(context)
                    .formatMonthYear(widget.month)),
                if (widget.budget == null)
                  _FinanceSwitchTile(
                    key: const ValueKey('finance-budget-overall'),
                    title: const AppText('overall budget'),
                    value: _overall,
                    onChanged: (value) => setState(() => _overall = value),
                  ),
                if (!_overall) ...[
                  _FinanceCategoryField(
                    controller: _category,
                    suggestions: _financeCategoryNames(
                        context, widget.ledger, FinanceKind.expense),
                  ),
                  const SizedBox(height: 8),
                ],
                _FinanceAmountField(
                    controller: _amount, currency: widget.ledger.currency),
              ],
            ),
          ),
        ),
        actions: [
          if (widget.budget != null)
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, (budget: null, remove: true)),
              child: const AppText('remove'),
            ),
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const AppText('cancel')),
          FilledButton(
            key: const ValueKey('finance-save'),
            onPressed: _save,
            child: const AppText('save'),
          ),
        ],
      );
}
