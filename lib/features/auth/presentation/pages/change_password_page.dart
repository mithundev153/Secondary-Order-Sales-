import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/constants/app_test_keys.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/auth/presentation/cubit/change_password_cubit.dart';
import 'package:gbserp/features/auth/presentation/widgets/password_rules.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// Change password, from the profile: the current password, the new one twice, and what a new
/// password must be. Done: a toast, and back to the profile.
class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<ChangePasswordCubit>(), child: const _ChangePasswordView());
  }
}

class _ChangePasswordView extends StatefulWidget {
  const _ChangePasswordView();

  @override
  State<_ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<_ChangePasswordView> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_form.currentState?.validate() ?? false) {
      context.read<ChangePasswordCubit>().submit(currentPassword: _current.text, newPassword: _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return BlocConsumer<ChangePasswordCubit, ChangePasswordState>(
      listener: (context, state) {
        if (state.failure case final failure?) SmartToast.error(context, ErrorText.ofFailure(l, failure));
        if (state.done) {
          SmartToast.success(context, l.passwordChanged);
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        return Scaffold(
          key: AppTestKeys.changePasswordScreen,
          backgroundColor: AppColors.bg,
          appBar: PrimaryAppBarWidget(title: l.passwordChangeTitle),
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
                            child: Icon(Icons.shield_outlined, color: SmartTone.brand.ink),
                          ),
                          const SizedBox(width: UISpace.space3),
                          Expanded(child: BodySmall(l.passwordChangeBody, color: AppColors.fgMuted)),
                        ],
                      ),
                      SmartTextField(
                        controller: _current,
                        label: l.passwordCurrentLabel,
                        hint: l.passwordCurrentHint,
                        prefixIcon: Icons.lock_outline_rounded,
                        obscureText: true,
                        enabled: !state.loading,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.password],
                        validator: (value) => (value ?? '').isEmpty ? l.passwordCurrentRequired : null,
                      ),
                      SmartTextField(
                        controller: _password,
                        label: l.passwordNewLabel,
                        // An example that meets the rules: 8+ characters, a letter and a number.
                        hint: l.passwordNewHint,
                        prefixIcon: Icons.lock_open_rounded,
                        obscureText: true,
                        enabled: !state.loading,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.newPassword],
                        validator: (value) =>
                            PasswordRules.check(l, value) ?? (value == _current.text ? l.passwordSameAsCurrent : null),
                      ),
                      SmartTextField(
                        controller: _confirm,
                        label: l.passwordConfirmLabel,
                        hint: l.passwordConfirmHint,
                        prefixIcon: Icons.lock_reset_rounded,
                        obscureText: true,
                        enabled: !state.loading,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        validator: (value) => PasswordRules.confirm(l, value, _password.text),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.fgMuted),
                          const SizedBox(width: UISpace.space2),
                          Expanded(child: Caption(l.passwordRules(PasswordRules.minLength), color: AppColors.fgMuted)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: UISpace.space5),
                  SmartButton.primary(label: l.passwordChangeButton, loading: state.loading, onPressed: _submit),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
