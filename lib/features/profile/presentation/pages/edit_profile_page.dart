import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// Edit the contact details the user may change themselves (email, phone, mobile), saved to their
/// Odoo contact. Each number field says what it takes:
/// * Mobile — a Bangladesh mobile, 01XXXXXXXXX (11 digits); +880 / 880 in front is fine, and it
///   is saved as +8801XXXXXXXXX.
/// * Phone — an office / land line with its area code (e.g. 02-9123456), or a mobile; 6–15 digits,
///   with spaces, dashes, brackets or a leading + allowed.
/// When this Odoo keeps only one number (no "Mobile" field), the one field takes either.
/// Opened from the Profile tab with its [ProfileCubit].
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  /// Opens the page on [cubit] (the Profile tab's).
  static Future<void> open(BuildContext context, ProfileCubit cubit) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider.value(value: cubit, child: const EditProfilePage()),
    ),
  );

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _form = GlobalKey<FormState>();
  late final _profile = context.read<ProfileCubit>().state.profile;
  late final _email = TextEditingController(text: _profile?.email ?? '');
  late final _phone = TextEditingController(text: _profile?.phone ?? '');
  late final _mobile = TextEditingController(text: _profile?.mobile ?? '');
  late final int _savedBefore = context.read<ProfileCubit>().state.saved;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// What a phone may hold besides digits: spaces, dashes, dots, brackets, a leading +.
  static final _phoneChars = RegExp(r'^\+?[0-9 ().-]+$');

  /// A Bangladesh mobile once spaces and dashes are gone: 01XXXXXXXXX, with +880 / 880 optional.
  static final _bdMobile = RegExp(r'^(?:\+?88)?(01[3-9]\d{8})$');

  static String _compact(String value) => value.replaceAll(RegExp(r'[\s().-]'), '');

  /// "01712-345678", "+880 1712 345678" → "+8801712345678"; anything else (a land line) as typed.
  static String _mobileForOdoo(String value) {
    final match = _bdMobile.firstMatch(_compact(value.trim()));
    return match == null ? value.trim() : '+88${match.group(1)}';
  }

  @override
  void dispose() {
    _email.dispose();
    _phone.dispose();
    _mobile.dispose();
    super.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (_form.currentState?.validate() ?? false) {
      context.read<ProfileCubit>().saveContact(
        email: _email.text,
        phone: _mobileForOdoo(_phone.text),
        mobile: _mobileForOdoo(_mobile.text),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final hasMobile = _profile?.hasMobile ?? true;

    String? mobileCheck(String? value) {
      final v = (value ?? '').trim();
      return v.isEmpty || _bdMobile.hasMatch(_compact(v)) ? null : l.profileMobileInvalid;
    }

    String? phoneCheck(String? value) {
      final v = (value ?? '').trim();
      if (v.isEmpty) return null;
      final digits = v.replaceAll(RegExp(r'\D'), '').length;
      return _phoneChars.hasMatch(v) && digits >= 6 && digits <= 15 ? null : l.profilePhoneInvalid;
    }

    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state.saveFailure case final failure?) SmartToast.error(context, ErrorText.ofFailure(l, failure));
        if (state.saved > _savedBefore) {
          SmartToast.success(context, l.profileSaved);
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: PrimaryAppBarWidget(title: l.profileEditTitle),
          body: SafeArea(
            top: false,
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space5, UISpace.paddingM, UISpace.space8),
                children: [
                  DashboardSectionCard(
                    spacing: UISpace.space4,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(color: SmartTone.brand.soft, borderRadius: UIRadius.md),
                            child: Icon(Icons.contact_mail_outlined, color: SmartTone.brand.ink),
                          ),
                          const SizedBox(width: UISpace.space3),
                          Expanded(child: BodySmall(l.profileEditBody, color: AppColors.fgMuted)),
                        ],
                      ),
                      SmartTextField(
                        controller: _email,
                        label: l.profileEmail,
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        enabled: !state.saving,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        validator: (value) {
                          final v = (value ?? '').trim();
                          return v.isEmpty || _emailPattern.hasMatch(v) ? null : l.profileEmailInvalid;
                        },
                      ),
                      SmartTextField(
                        controller: _phone,
                        label: hasMobile ? l.dashboardAccountPhone : l.profilePhoneOrMobile,
                        hint: hasMobile ? '02-9123456' : '01712345678',
                        helper: hasMobile ? l.profilePhoneHelper : l.profilePhoneOnlyHelper,
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        enabled: !state.saving,
                        textInputAction: hasMobile ? TextInputAction.next : TextInputAction.done,
                        onSubmitted: hasMobile ? null : (_) => _save(),
                        validator: phoneCheck,
                      ),
                      if (hasMobile)
                        SmartTextField(
                          controller: _mobile,
                          label: l.profileMobile,
                          hint: '01712345678',
                          helper: l.profileMobileHelper,
                          prefixIcon: Icons.phone_iphone_rounded,
                          keyboardType: TextInputType.phone,
                          maxLength: 17,
                          enabled: !state.saving,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _save(),
                          validator: mobileCheck,
                        ),
                    ],
                  ),
                  const SizedBox(height: UISpace.space5),
                  SmartButton.primary(label: l.profileSave, loading: state.saving, onPressed: _save),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
