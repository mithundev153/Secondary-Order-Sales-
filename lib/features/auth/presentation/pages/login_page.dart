import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/common/localization/locale_cubit.dart';
import 'package:gbserp/core/constants/app_test_keys.dart';
import 'package:gbserp/core/di/service_locator.dart';
import 'package:gbserp/core/error/error_text.dart';
import 'package:gbserp/core/local/local_storage.dart';
import 'package:gbserp/core/local/local_storage_key.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_event.dart';
import 'package:gbserp/features/auth/presentation/bloc/auth_state.dart';
import 'package:gbserp/features/auth/presentation/widgets/login_hero.dart';
import 'package:gbserp/l10n/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Sign-in for GBSERP: the brand header across the top (tile, name, role, language switch), the
/// sign-in card riding over its edge — employee ID, password, "Log in to GBSERP", "Forgot
/// password?" — and under it who to ask for access or help. The last ID is filled in for next time.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  late final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  static const double _maxFormWidth = 480;

  /// How far the sign-in card rides up over the brand header.
  static const double _overlap = 56;

  @override
  void initState() {
    super.initState();
    _fillRememberedUsername();
  }

  Future<void> _fillRememberedUsername() async {
    try {
      final saved = await sl<LocalStorage>().getData<String>(LocalStorageKey.rememberedUsername);
      if (saved != null && mounted && _username.text.isEmpty) _username.text = saved;
    } catch (_) {
      // Nothing remembered.
    }
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (context.read<AuthBloc>().state is AuthLoading) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(LoginSubmitted(username: _username.text, password: _password.text));
  }

  void _switchLanguage() {
    final locale = context.read<LocaleCubit>();
    locale.changeLanguage(locale.state.languageCode == 'en' ? 'bn' : 'en');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) {
          // Signed in on the phone (no internet): say what that means.
          if (state.offline) SmartToast.info(context, l.offlineLoginSuccess);
          Navigator.of(context).pushNamedAndRemoveUntil(state.user.userRole.homeRoute, (_) => false);
        } else if (state is Unauthenticated && state.error != null) {
          SmartToast.error(context, ErrorText.of(l, state.error!, unauthorized: l.errorWrongCredentials));
        }
      },
      builder: (context, state) {
        final loading = state is AuthLoading;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          // White status bar icons over the brand header.
          value: SystemUiOverlayStyle.light,
          child: Scaffold(
            backgroundColor: AppColors.bg,
            body: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LoginHeader(
                    appName: l.appName,
                    roleTag: l.loginRoleTag,
                    languageLabel: l.switchLanguage,
                    onLanguageTap: _switchLanguage,
                    overlap: _overlap,
                  ),
                  // The card rides up over the header's lower edge.
                  Transform.translate(
                    offset: const Offset(0, -_overlap),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: _maxFormWidth),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            UISpace.paddingM,
                            0,
                            UISpace.paddingM,
                            MediaQuery.paddingOf(context).bottom + UISpace.space2,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              LoginFadeIn(delay: const Duration(milliseconds: 120), child: _form(context, l, loading)),
                              const SizedBox(height: UISpace.space6),
                              LoginFadeIn(delay: const Duration(milliseconds: 220), child: _Help(packageInfo: _packageInfo)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// The sign-in card: "Sign In" and what it is for, centred; employee ID and password; the
  /// button; "Forgot password?" under it.
  Widget _form(BuildContext context, AppLocalizations l, bool loading) {
    return SmartCard(
      depth: SmartDepth.high,
      padding: const EdgeInsets.fromLTRB(UISpace.space5, UISpace.space6, UISpace.space5, UISpace.space4),
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TitleLarge(l.loginTitle, align: TextAlign.center),
              const SizedBox(height: UISpace.space1),
              BodySmall(l.loginSubtitle, color: AppColors.fgMuted, align: TextAlign.center),
              const SizedBox(height: UISpace.space5),
              SmartTextField(
                key: AppTestKeys.loginUsernameField,
                controller: _username,
                label: l.loginUsernameLabel,
                hint: l.loginUsernameHint,
                prefixIcon: Icons.person_outline_rounded,
                enabled: !loading,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                onSubmitted: (_) => _passwordFocus.requestFocus(),
                validator: (value) => (value ?? '').trim().isEmpty ? l.loginUsernameRequired : null,
              ),
              const SizedBox(height: UISpace.space4),
              SmartTextField(
                key: AppTestKeys.loginPasswordField,
                controller: _password,
                focusNode: _passwordFocus,
                label: l.loginPasswordLabel,
                hint: l.loginPasswordHint,
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: true,
                enabled: !loading,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => _submit(),
                validator: (value) => (value ?? '').isEmpty ? l.loginPasswordRequired : null,
              ),
              const SizedBox(height: UISpace.space5),
              SmartButton.primary(
                key: AppTestKeys.loginSubmitButton,
                label: l.loginToApp(l.appName),
                trailingIcon: Icons.arrow_forward_rounded,
                loading: loading,
                onPressed: _submit,
              ),
              const SizedBox(height: UISpace.space2),
              Center(
                child: SmartButton.ghost(
                  label: l.loginForgotPassword,
                  size: SmartButtonSize.sm,
                  onPressed: loading ? null : () => SmartToast.info(context, l.needHelpContactManager),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Under the card: who to ask for access, "Need help? Contact IT Support", and the version.
class _Help extends StatelessWidget {
  final Future<PackageInfo> packageInfo;

  const _Help({required this.packageInfo});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space4),
      child: Column(
        children: [
          Container(
            width: UISpace.space10,
            height: UISpace.space10,
            decoration: const BoxDecoration(color: AppColors.brand50, shape: BoxShape.circle),
            child: const Icon(Icons.phonelink_lock_outlined, size: 20, color: AppColors.primary),
          ),
          const SizedBox(height: UISpace.space3),
          BodySmall(l.loginAccessHelp, color: AppColors.fgMuted, align: TextAlign.center),
          const SizedBox(height: UISpace.space2),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: UISpace.space1,
            children: [
              Caption(l.loginNeedHelp, color: AppColors.fgMuted),
              SmartPressable(
                onTap: () => SmartToast.info(context, l.loginItSupportInfo),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: UISpace.space1),
                  child: CaptionBold(l.loginContactIt, color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: UISpace.space4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.verified_user_outlined, size: 14, color: AppColors.success),
              const SizedBox(width: UISpace.space1),
              Caption(l.loginSecure, color: AppColors.fgFaint),
              FutureBuilder<PackageInfo>(
                future: packageInfo,
                builder: (context, snapshot) {
                  final version = snapshot.data?.version;
                  return Caption(version == null ? '' : '  ·  ${l.appVersion(version)}', color: AppColors.fgFaint);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
