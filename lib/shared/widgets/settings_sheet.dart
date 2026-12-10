import 'package:flutter/material.dart';

import '../../core/theme/app_text.dart';
import '../../l10n/l10n.dart';
import 'app_icon.dart';

/// Opens the Figma "Settings Sheet/mobile" (M-ME-04) from the bottom, 70 below
/// the top, over a dark scrim.
// shortcut: every card is shown disabled (grey, no taps): v1 has no setting that
// works yet (R-17, R-36, R-73, no settings API). Enable a card when it works.
Future<void> showSettingsSheet(BuildContext context, {required String name}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x801C1C21), // Figma scrim: #1C1C21 at 50%
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height - 70,
      ),
      builder: (_) => SettingsSheet(name: name),
    );

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({required this.name, super.key});

  final String name;

  static const _accent = Color(0xFF3E3EA8);
  static const _purple = Color(0xFF5B5BD6);
  static const _soft = Color(0xFFE8E8FB);

  // Figma shows English and Light selected, and the toggle off.
  static const _language = 0;
  static const _theme = 1;
  static const _readAloud = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      key: const ValueKey('settings-sheet'),
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: Color(0xFFF7F7F8),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          _header(context),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                _card(l.settingsAppLanguage, [
                  _segmented(
                    const ['English', 'हिंदी', null],
                    _language,
                    otherLabel: l.settingsLangOther,
                  ),
                ]),
                const SizedBox(height: 12),
                _card(l.settingsReadAloud, [_toggle(l.settingsReadAloudHint)]),
                const SizedBox(height: 12),
                _card(l.settingsTheme, [
                  _segmented([
                    l.settingsThemeDefault,
                    l.settingsThemeLight,
                    l.settingsThemeDark,
                  ], _theme),
                ]),
                const SizedBox(height: 12),
                _card(l.settingsAccount, [
                  Text(l.settingsAccountBody(name), style: AppText.body()),
                  _accountButton(
                    l.settingsDeactivate,
                    const Color(0xFF9A5B00),
                    const Color(0xFFFCEFD6),
                  ),
                  _accountButton(
                    l.settingsDelete,
                    const Color(0xFFA33636),
                    Colors.transparent,
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) => Container(
    color: Colors.white,
    child: Column(
      children: [
        const SizedBox(height: 8),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: const Color(0xFFC3C3CC),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.meSettings, style: AppText.title()),
                    const SizedBox(height: 2),
                    Text(
                      context.l10n.settingsSheetSubtitle,
                      style: AppText.caption(color: const Color(0xFF6E6E7A)),
                    ),
                  ],
                ),
              ),
              // 48 tap target, 44 grey circle (Figma "Close (48 target)").
              InkResponse(
                key: const ValueKey('settings-close'),
                onTap: () => Navigator.of(context).pop(),
                radius: 24,
                child: Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  child: Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEEEEF1),
                      shape: BoxShape.circle,
                    ),
                    child: const AppIcon(AppIcons.close, size: 24),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _card(String title, List<Widget> children) => Opacity(
    key: ValueKey('settings-card-$title'),
    opacity: 0.5, // disabled look
    child: IgnorePointer(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: AppText.heading()),
            for (final c in children) ...[const SizedBox(height: 12), c],
          ],
        ),
      ),
    ),
  );

  /// A null label is the "Other" segment.
  Widget _segmented(List<String?> labels, int selected, {String? otherLabel}) =>
      ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: Container(
                  height: 48,
                  alignment: Alignment.center,
                  color: i == selected ? _purple : _soft,
                  child: Text(
                    labels[i] ?? otherLabel!,
                    style: AppText.labelLarge(
                      color: i == selected ? Colors.white : _accent,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );

  Widget _toggle(String label) => Row(
    children: [
      Container(
        width: 52,
        height: 32,
        padding: const EdgeInsets.all(3),
        alignment: _readAloud ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          color: _readAloud ? _purple : const Color(0xFFEEEEF1),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFC3C3CC)),
        ),
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFDEDEE3)),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(child: Text(label, style: AppText.body())),
    ],
  );

  Widget _accountButton(String label, Color color, Color fill) => Container(
    height: 48,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(label, style: AppText.labelLarge(color: color)),
  );
}
