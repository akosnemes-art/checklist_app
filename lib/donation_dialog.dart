part of 'main.dart';

const _donationMessage =
    'Me and my partner Lydia would love to connect our lives together, but '
    "I'm living in England and she lives in Australia. The cheapest visa "
    'costs AU\$12000 and we are both poor so if you like the app please '
    'consider donating. Thank you kindly! ❤️';

class _DonationDialog extends StatelessWidget {
  const _DonationDialog({required this.onOpenLink});

  final ValueChanged<Uri> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appearance = theme.appearance;
    final typography = appearance == AppTheme.sv
        ? _svDialogTheme(theme).textTheme
        : theme.textTheme;
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    final body = typography.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurface,
      height: appearance == AppTheme.sv ? 1.08 : 1.25,
      fontFamily: switch (appearance) {
        AppTheme.cyberpunk => _cyberpunkFont,
        AppTheme.copper || AppTheme.blackMetal => _metalSerif,
        _ => null,
      },
    );
    final linkInk = appearance == AppTheme.cyberpunk
        ? _cyberpunkRed
        : _noteLinkColour(theme);
    const viewType = 'checklist/donation_widget';
    return Dialog.fullscreen(
      key: const ValueKey('donation-dialog'),
      backgroundColor: theme.scaffoldBackgroundColor,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: _donationFrame(
                theme,
                key: const ValueKey('donation-page-frame'),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
                  child: LayoutBuilder(
                    builder: (context, size) {
                      final gap =
                          ((size.maxHeight - 465) * .10).clamp(4.0, 30.0);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding:
                                const EdgeInsetsDirectional.only(start: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: AppText(
                                    'donate',
                                    style: typography.titleLarge?.copyWith(
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  key: const ValueKey('donation-close'),
                                  tooltip: MaterialLocalizations.of(context)
                                      .closeButtonTooltip,
                                  onPressed: () => Navigator.pop(context),
                                  icon: const _AppIcon(Icons.close),
                                ),
                              ],
                            ),
                          ),
                          if (!keyboardVisible) ...[
                            SizedBox(height: gap * .5),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: size.maxHeight *
                                    (appearance == AppTheme.sv ? .35 : .26),
                              ),
                              child: SingleChildScrollView(
                                padding:
                                    const EdgeInsets.fromLTRB(10, 4, 10, 8),
                                child: Text(
                                  _donationMessage,
                                  key: const ValueKey('donation-message'),
                                  style: body,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            SizedBox(height: gap),
                            Center(
                              child: _donationFrame(
                                theme,
                                key: const ValueKey('donation-logo-frame'),
                                inset: true,
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Image.asset(
                                    'assets/donations/kofi_symbol.png',
                                    key: const ValueKey('donation-logo'),
                                    width: size.maxHeight < 460 ? 48 : 64,
                                    height: size.maxHeight < 460 ? 39 : 52,
                                    fit: BoxFit.contain,
                                    semanticLabel: 'Ko-fi',
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: gap),
                            Center(
                              child: OutlinedButton(
                                key: const ValueKey('donation-browser'),
                                style: _cyberpunkCutAction(context),
                                onPressed: () => onOpenLink(
                                    Uri.https('ko-fi.com', '/akosnemes')),
                                child: const AppText('Open Ko-fi in browser',
                                    textAlign: TextAlign.center),
                              ),
                            ),
                            SizedBox(height: gap * .65),
                            Center(
                              child: TextButton(
                                key: const ValueKey('donation-email'),
                                style: TextButton.styleFrom(
                                  foregroundColor: linkInk,
                                  side: BorderSide.none,
                                  textStyle: body?.copyWith(
                                    fontSize: typography.bodyMedium?.fontSize,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                                onPressed: () => onOpenLink(Uri(
                                    scheme: 'mailto', path: _designerEmail)),
                                child: const Text(_designerEmail,
                                    textAlign: TextAlign.center),
                              ),
                            ),
                            SizedBox(height: gap),
                          ],
                          Expanded(
                            key: const ValueKey('donation-widget-slot'),
                            child: switch (defaultTargetPlatform) {
                              TargetPlatform.android =>
                                const AndroidView(viewType: viewType),
                              TargetPlatform.iOS =>
                                const UiKitView(viewType: viewType),
                              _ => const SizedBox.shrink(),
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _donationFrame(ThemeData theme,
    {required Key key, required Widget child, bool inset = false}) {
  final appearance = theme.appearance;
  final surface =
      theme.dialogTheme.backgroundColor ?? theme.colorScheme.surface;
  if (appearance == AppTheme.pastel) {
    return KeyedSubtree(
      key: key,
      child: _pastelLift(theme, child, inset: inset, colour: surface),
    );
  }
  final accent = theme.colorScheme.primary;
  final shape = switch (appearance) {
    AppTheme.cyberpunk => _CyberpunkPopupFrame(
        side: BorderSide(color: theme.colorScheme.outline, width: 1.5),
        accent: accent,
        cutCorners: true,
      ),
    AppTheme.pixel => RoundedRectangleBorder(
        side: BorderSide(color: accent, width: 1.5),
      ),
    _ =>
      _copperFrame(theme, theme.dialogTheme.shape! as RoundedRectangleBorder),
  };
  return DecoratedBox(
    key: key,
    decoration: ShapeDecoration(
      color: surface,
      shape: shape,
      shadows: appearance == AppTheme.pixel
          ? [BoxShadow(color: accent.withValues(alpha: .24), blurRadius: 8)]
          : null,
    ),
    child: child,
  );
}
