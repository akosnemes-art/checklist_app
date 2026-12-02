part of 'main.dart';

const _donationMessage =
    'Me and my partner Lydia would love to connect our lives together, but '
    "I'm living in England and she lives in Australia. The cheapest visa "
    'costs AU\$12000 and we are both poor so if you like the app please '
    'consider donating. Thank you kindly!';

class _DonationDialog extends StatelessWidget {
  const _DonationDialog({required this.onOpenLink});

  final ValueChanged<Uri> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    const viewType = 'checklist/donation_widget';
    return Dialog.fullscreen(
      key: const ValueKey('donation-dialog'),
      backgroundColor: theme.colorScheme.surface,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: LayoutBuilder(
              builder: (context, size) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 4, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: AppText('donate',
                              style: theme.textTheme.titleLarge),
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
                  if (!keyboardVisible)
                    ConstrainedBox(
                      constraints:
                          BoxConstraints(maxHeight: size.maxHeight * .42),
                      child: const SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: Text(_donationMessage,
                            key: ValueKey('donation-message')),
                      ),
                    ),
                  Expanded(
                    key: const ValueKey('donation-widget-slot'),
                    child: switch (defaultTargetPlatform) {
                      TargetPlatform.android =>
                        const AndroidView(viewType: viewType),
                      TargetPlatform.iOS => const UiKitView(viewType: viewType),
                      _ => const SizedBox.shrink(),
                    },
                  ),
                  if (!keyboardVisible)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          key: const ValueKey('donation-browser'),
                          onPressed: () =>
                              onOpenLink(Uri.https('ko-fi.com', '/akosnemes')),
                          child: const AppText('Open Ko-fi in browser'),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
