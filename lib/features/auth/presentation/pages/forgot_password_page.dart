import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:gbserp/features/auth/presentation/widgets/password_rules.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// Forgot password, from the sign-in page, in three steps on one card:
/// 1. the employee ID (the one typed on sign-in comes along) → "Send code";
/// 2. the code sent to the account's phone or email, a new password twice → "Reset password"
///    (with "Resend code" after a countdown, and "Use another ID");
/// 3. done → "Back to sign in".
class ForgotPasswordPage extends StatelessWidget {
  /// The ID typed on the sign-in page, if any.
  final String username;

  const ForgotPasswordPage({super.key, this.username = ''});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<ForgotPasswordCubit>(), child: _ForgotPasswordView(username: username));
  }
}

class _ForgotPasswordView extends StatefulWidget {
  final String username;

  const _ForgotPasswordView({required this.username});

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final _idForm = GlobalKey<FormState>();
  final _resetForm = GlobalKey<FormState>();
  late final _username = TextEditingController(text: widget.username);
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  ForgotPasswordCubit get _cubit => context.read<ForgotPasswordCubit>();

  void _sendCode() {
    FocusScope.of(context).unfocus();
    if (_idForm.currentState?.validate() ?? false) _cubit.sendCode(_username.text);
  }

  void _reset(AppLocalizations l) {
    FocusScope.of(context).unfocus();
    final codeLength = _cubit.state.challenge?.codeLength ?? 6;
    if (_code.text.trim().length != codeLength) {
      SmartToast.error(context, l.passwordCodeRequired(codeLength));
      return;
    }
    if (_resetForm.currentState?.validate() ?? false) {
      _cubit.resetPassword(code: _code.text, newPassword: _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
      listenWhen: (previous, current) => current.failure != null && previous.failure != current.failure,
      listener: (context, state) => SmartToast.error(context, ErrorText.ofFailure(l, state.failure!)),
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: PrimaryAppBarWidget(title: l.passwordForgotTitle),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space5, UISpace.paddingM, UISpace.space8),
              children: [
                _StepHeader(step: state.step),
                const SizedBox(height: UISpace.space5),
                SmartCard(
                  depth: SmartDepth.mid,
                  padding: const EdgeInsets.all(UISpace.space5),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: switch (state.step) {
                      ForgotPasswordStep.enterId => _idStep(l, state),
                      ForgotPasswordStep.enterCode => _codeStep(l, state),
                      ForgotPasswordStep.done => _doneStep(l, state),
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _idStep(AppLocalizations l, ForgotPasswordState state) {
    return Form(
      key: _idForm,
      child: Column(
        key: const ValueKey('id'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BodySmall(l.passwordForgotBody, color: AppColors.fgMuted),
          const SizedBox(height: UISpace.space4),
          SmartTextField(
            controller: _username,
            label: l.loginUsernameLabel,
            hint: l.loginUsernameHint,
            prefixIcon: Icons.person_outline_rounded,
            enabled: !state.loading,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.username],
            onSubmitted: (_) => _sendCode(),
            validator: (value) => (value ?? '').trim().isEmpty ? l.loginUsernameRequired : null,
          ),
          const SizedBox(height: UISpace.space5),
          SmartButton.primary(
            label: l.passwordSendLink,
            trailingIcon: Icons.arrow_forward_rounded,
            loading: state.loading,
            onPressed: _sendCode,
          ),
        ],
      ),
    );
  }

  Widget _codeStep(AppLocalizations l, ForgotPasswordState state) {
    final challenge = state.challenge!;
    final sentTo = challenge.sentTo.isEmpty ? l.passwordCodeSentGeneric : l.passwordCodeSentTo(challenge.sentTo);

    return Form(
      key: _resetForm,
      child: Column(
        key: const ValueKey('code'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BodySmall(sentTo, color: AppColors.fgMuted),
          const SizedBox(height: UISpace.space4),
          Label(l.passwordCodeLabel),
          const SizedBox(height: UISpace.space2),
          OtpInputFieldWidget(length: challenge.codeLength, controller: _code, enabled: !state.loading, autofocus: true),
          const SizedBox(height: UISpace.space2),
          Row(
            children: [
              Expanded(
                child: SmartButton.ghost(
                  label: l.passwordUseAnotherId,
                  size: SmartButtonSize.sm,
                  expand: false,
                  onPressed: state.loading ? null : _cubit.changeId,
                ),
              ),
              SmartButton.ghost(
                label: state.resendIn > 0 ? l.passwordResendIn(state.resendIn) : l.passwordResendCode,
                size: SmartButtonSize.sm,
                expand: false,
                onPressed: state.loading || state.resendIn > 0 ? null : () => _cubit.sendCode(),
              ),
            ],
          ),
          const SizedBox(height: UISpace.space3),
          SmartTextField(
            controller: _password,
            label: l.passwordNewLabel,
            hint: l.passwordRules(PasswordRules.minLength),
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: true,
            enabled: !state.loading,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            validator: (value) => PasswordRules.check(l, value),
          ),
          const SizedBox(height: UISpace.space4),
          SmartTextField(
            controller: _confirm,
            label: l.passwordConfirmLabel,
            hint: l.passwordConfirmHint,
            prefixIcon: Icons.lock_reset_rounded,
            obscureText: true,
            enabled: !state.loading,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _reset(l),
            validator: (value) => PasswordRules.confirm(l, value, _password.text),
          ),
          const SizedBox(height: UISpace.space5),
          SmartButton.primary(label: l.passwordResetButton, loading: state.loading, onPressed: () => _reset(l)),
        ],
      ),
    );
  }

  Widget _doneStep(AppLocalizations l, ForgotPasswordState state) {
    // Odoo resets by an emailed link: say where it went instead of "password reset".
    final challenge = state.challenge;
    final byEmail = challenge != null && challenge.codeLength == 0;
    final title = byEmail ? l.passwordResetLinkTitle : l.passwordResetDoneTitle;
    final body = !byEmail
        ? l.passwordResetDoneBody
        : challenge.sentTo.isEmpty
        ? l.passwordResetLinkBodyGeneric
        : l.passwordResetLinkBody(challenge.sentTo);

    return Column(
      key: const ValueKey('done'),
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(color: SmartTone.success.soft, shape: BoxShape.circle),
          child: Icon(byEmail ? Icons.mark_email_read_outlined : Icons.check_rounded, color: SmartTone.success.ink, size: 34),
        ),
        const SizedBox(height: UISpace.space4),
        TitleLarge(title, align: TextAlign.center),
        const SizedBox(height: UISpace.space2),
        BodySmall(body, color: AppColors.fgMuted, align: TextAlign.center),
        if (byEmail) ...[
          const SizedBox(height: UISpace.space4),
          // What to do with the email, and when it does not come.
          Container(
            padding: const EdgeInsets.all(UISpace.space3),
            decoration: BoxDecoration(color: AppColors.bgMuted, borderRadius: BorderRadius.circular(14)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (icon, tip) in [
                  (Icons.mail_outline_rounded, l.passwordResetTipSpam),
                  (Icons.wifi_rounded, l.passwordResetTipNetwork),
                  (Icons.timer_outlined, l.passwordResetTipExpiry),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: UISpace.space1),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icon, size: 16, color: AppColors.fgMuted),
                        const SizedBox(width: UISpace.space2),
                        Expanded(child: Caption(tip, color: AppColors.fgSoft)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: UISpace.space5),
        SmartButton.primary(label: l.passwordBackToSignIn, onPressed: () => Navigator.of(context).pop()),
        if (byEmail) ...[
          const SizedBox(height: UISpace.space2),
          Row(
            children: [
              Expanded(
                child: SmartButton.ghost(
                  label: l.passwordUseAnotherId,
                  size: SmartButtonSize.sm,
                  onPressed: state.loading ? null : _cubit.changeId,
                ),
              ),
              Expanded(
                child: SmartButton.ghost(
                  label: state.resendIn > 0 ? l.passwordResendIn(state.resendIn) : l.passwordResendEmail,
                  size: SmartButtonSize.sm,
                  loading: state.loading,
                  onPressed: state.loading || state.resendIn > 0 ? null : () => _cubit.sendCode(),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The three steps as numbered dots joined by lines, the current one in brand colour.
class _StepHeader extends StatelessWidget {
  final ForgotPasswordStep step;

  const _StepHeader({required this.step});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final labels = [l.passwordStepId, l.passwordStepCode, l.passwordStepDone];
    final current = step.index;

    Widget dot(int i) {
      final done = i < current || step == ForgotPasswordStep.done;
      final active = i == current;
      return Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done || active ? AppColors.primary : AppColors.bgDefault,
              border: Border.all(color: done || active ? AppColors.primary : AppColors.borderStrong),
            ),
            child: done
                ? const Icon(Icons.check_rounded, size: 18, color: AppColors.fgInverse)
                : CaptionBold('${i + 1}', color: active ? AppColors.fgInverse : AppColors.fgMuted),
          ),
          const SizedBox(height: UISpace.space1Half),
          Caption(labels[i], color: active ? AppColors.primary : AppColors.fgMuted),
        ],
      );
    }

    Widget line(int i) => Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 22),
        color: i < current ? AppColors.primary : AppColors.borderDefault,
      ),
    );

    return Row(children: [dot(0), line(0), dot(1), line(1), dot(2)]);
  }
}
