import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/gallery/gallery_models.dart' show initialsOf;
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/app_primary_button.dart';
import '../controllers/profile_form_controller.dart';
import '../services/profile_settings_actions.dart';

/// Figma "Edit Profile Form/mobile" (M-ME-03), opened by "Edit profile" on Me.
// shortcut: there is no profile API yet (R-74), so "Update & continue" saves
// nothing and only goes back to Me. Save the fields here when the API comes.
/// The profile's language code (`en`) as its name (`English`). An unknown value
/// is shown as it is.
String languageName(String code) =>
    const {
      'en': 'English',
      'hi': 'Hindi',
      'kn': 'Kannada',
      'mr': 'Marathi',
      'pa': 'Punjabi',
    }[code.trim().toLowerCase()] ??
    code;

/// Figma "98XXXXXX21": only the first and last 2 digits show. With no number, or
/// too few digits, nothing shows.
String maskPhone(String phone) {
  final d = phone.replaceAll(RegExp(r'\D'), '');
  if (d.length < 5) return '•' * (d.length < 4 ? 10 : d.length);
  return '${d.substring(0, 2)}${'X' * (d.length - 4)}${d.substring(d.length - 2)}';
}

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = ProfileFormController();
  String _phone = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final s = await const ProfileSettingsActions().load(ref);
      if (!mounted) return;
      setState(() {
        _form.sync(
          activeProfile: s.activeProfile,
          learnerState: s.learnerState,
        );
        _phone = s.activeProfile?.phone ?? '';
      });
    } catch (e) {
      // The form stays empty: the student can still go back.
      debugPrint('Failed to load profile for Edit profile: $e');
    }
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditProfileForm(
    firstName: _form.firstName,
    lastName: _form.lastName,
    language: _form.languageValue,
    phone: _phone,
    onBack: () => context.go(AppRoutes.me),
    onDone: () => context.go(AppRoutes.me),
  );
}

class EditProfileForm extends StatefulWidget {
  const EditProfileForm({
    required this.firstName,
    required this.lastName,
    required this.language,
    required this.onBack,
    required this.onDone,
    this.phone = '',
    super.key,
  });

  final TextEditingController firstName;
  final TextEditingController lastName;
  final String language;
  final String phone;
  final VoidCallback onBack;
  final VoidCallback onDone;

  @override
  State<EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends State<EditProfileForm> {
  static const _secondary = Color(0xFF6E6E7A);
  bool _sibling = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkResponse(
                  key: const ValueKey('edit-back'),
                  onTap: widget.onBack,
                  child: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEEEEF1),
                      shape: BoxShape.circle,
                    ),
                    child: const AppIcon(AppIcons.arrowLeft, size: 24),
                  ),
                ),
                const SizedBox(height: 8),
                _header(),
                const SizedBox(height: 16),
                Text(l.settingsPersonal, style: AppText.heading()),
                const SizedBox(height: 16),
                _field(l.settingsFirstName, widget.firstName),
                const SizedBox(height: 16),
                _field(l.settingsLastName, widget.lastName),
                const SizedBox(height: 16),
                _dropdown(l.settingsLanguage, languageName(widget.language)),
                const SizedBox(height: 16),
                _siblingQuestion(),
                const SizedBox(height: 16),
                _phone(),
                const SizedBox(height: 16),
                AppPrimaryButton(
                  label: l.editUpdate,
                  tall: true,
                  onPressed: widget.onDone,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() => ListenableBuilder(
    listenable: Listenable.merge([widget.firstName, widget.lastName]),
    builder: (context, _) => Row(
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFFE8E8FB),
            shape: BoxShape.circle,
          ),
          // R-60: initials, never a photo of the student.
          child: Text(
            initialsOf('${widget.firstName.text} ${widget.lastName.text}'),
            style: AppText.body(color: const Color(0xFF3E3EA8)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.editProfile, style: AppText.title()),
              const SizedBox(height: 2),
              Text(
                context.l10n.editProfileSubtitle,
                style: AppText.caption(color: _secondary),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _label(String text) =>
      Text(text, style: AppText.label(color: _secondary));

  BoxDecoration get _box => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: AppTheme.borderColor),
  );

  Widget _field(String label, TextEditingController c) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label(label),
      const SizedBox(height: 4),
      TextField(
        controller: c,
        style: AppText.body(),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppTheme.borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppTheme.borderColor),
          ),
        ),
      ),
    ],
  );

  // shortcut: the language box only shows the profile's language; the picker
  // comes with the profile API.
  Widget _dropdown(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label(label),
      const SizedBox(height: 4),
      Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: _box,
        child: Row(
          children: [
            Expanded(child: Text(value, style: AppText.body())),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 24),
          ],
        ),
      ),
    ],
  );

  Widget _siblingQuestion() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(context.l10n.settingsSibling, style: AppText.label()),
      const SizedBox(height: 8),
      Row(
        children: [
          _radio(context.l10n.settingsNo, !_sibling, () {
            setState(() => _sibling = false);
          }),
          const SizedBox(width: 24),
          _radio(context.l10n.settingsYes, _sibling, () {
            setState(() => _sibling = true);
          }),
        ],
      ),
    ],
  );

  Widget _radio(String label, bool on, VoidCallback onTap) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            key: ValueKey('sibling-$label${on ? '-on' : ''}'),
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(
                color: on ? const Color(0xFF5B5BD6) : const Color(0xFFC3C3CC),
                width: 2,
              ),
            ),
            child: on
                ? Container(
                    width: 14,
                    height: 14,
                    decoration: const BoxDecoration(
                      color: Color(0xFF5B5BD6),
                      shape: BoxShape.circle,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Text(label, style: AppText.body()),
        ],
      ),
    ),
  );

  // The Worker sends no phone number yet, so it stays hidden until it does.
  Widget _phone() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label(context.l10n.settingsPhone),
      const SizedBox(height: 4),
      Container(
        height: 44,
        width: double.infinity,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: _box,
        child: Text(maskPhone(widget.phone), style: AppText.body()),
      ),
      const SizedBox(height: 4),
      Text(
        '${context.l10n.settingsVerified} ✓',
        style: AppText.caption(color: AppTheme.successGreen),
      ),
    ],
  );
}
