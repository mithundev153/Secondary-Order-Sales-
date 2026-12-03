import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:job_play/core/common/localization/locale_cubit.dart';
import 'package:job_play/core/constants/app_test_keys.dart';
import 'package:job_play/core/di/service_locator.dart';
import 'package:job_play/core/error/error_text.dart';
import 'package:job_play/core/local/local_storage.dart';
import 'package:job_play/core/local/local_storage_key.dart';
import 'package:job_play/core/presentation/smart/smart.dart';
import 'package:job_play/core/theme/app_colors.dart';
import 'package:job_play/core/utils/ui_spacing.dart';
import 'package:job_play/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:job_play/features/auth/presentation/bloc/auth_event.dart';
import 'package:job_play/features/auth/presentation/bloc/auth_state.dart';
import 'package:job_play/features/auth/presentation/widgets/login_hero.dart';
import 'package:job_play/l10n/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Sign-in, in the home's style: the app tile and a language switch, a raised brand card with the
/// greeting, and the form on a raised white card — all smart widgets. The last username is filled
/// in for next time.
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
          value: SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: AppColors.bg,
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.space4, UISpace.paddingM, UISpace.space6),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _maxFormWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LoginTopBar(appName: l.appName, languageLabel: l.switchLanguage, onLanguageTap: _switchLanguage),
                        const SizedBox(height: UISpace.space5),
                        LoginHeroCard(
                          title: l.loginWelcome,
                          subtitle: l.loginHeroSubtitle,
                          features: [
                            (Icons.shopping_bag_outlined, l.loginFeatureOrders),
                            (Icons.storefront_outlined, l.loginFeatureOutlets),
                            (Icons.local_shipping_outlined, l.loginFeatureDeliveries),
                          ],
                        ),
                        const SizedBox(height: UISpace.space5),
                        LoginFadeIn(delay: const Duration(milliseconds: 120), child: _form(context, l, loading)),
                        const SizedBox(height: UISpace.space6),
                        _Footer(packageInfo: _packageInfo),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// The form on a raised white card: title, the two fields, "Forgot password?" and the button.
  Widget _form(BuildContext context, AppLocalizations l, bool loading) {
    final text = Theme.of(context).textTheme;

    return SmartCard(
      depth: SmartDepth.mid,
      padding: const EdgeInsets.all(UISpace.space5),
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.loginTitle,
                style: text.titleLarge?.copyWith(color: AppColors.fgDefault, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: UISpace.space1),
              Text(l.loginSubtitle, style: text.bodyMedium?.copyWith(color: AppColors.fgMuted, height: 1.4)),
              const SizedBox(height: UISpace.space5),
              SmartTextField(
                key: AppTestKeys.loginUsernameField,
                controller: _username,
                label: l.loginUsernameLabel,
                hint: l.loginUsernameHint,
                prefixIcon: Icons.alternate_email_rounded,
                enabled: !loading,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username, AutofillHints.email],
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
              Align(
                alignment: Alignment.centerRight,
                child: SmartButton.ghost(
                  label: l.loginForgotPassword,
                  size: SmartButtonSize.sm,
                  onPressed: loading ? null : () => SmartToast.info(context, l.needHelpContactManager),
                ),
              ),
              const SizedBox(height: UISpace.space2),
              SmartButton.primary(
                key: AppTestKeys.loginSubmitButton,
                label: l.loginButton,
                trailingIcon: Icons.arrow_forward_rounded,
                loading: loading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Secured connection" and the app's version, quietly at the bottom.
class _Footer extends StatelessWidget {
  final Future<PackageInfo> packageInfo;

  const _Footer({required this.packageInfo});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.fgFaint);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.verified_user_outlined, size: 16, color: AppColors.success),
            const SizedBox(width: UISpace.space1Half),
            Text(l.loginSecure, style: style),
          ],
        ),
        const SizedBox(height: UISpace.space1),
        FutureBuilder<PackageInfo>(
          future: packageInfo,
          builder: (context, snapshot) {
            final version = snapshot.data?.version;
            return Text(version == null ? '' : l.appVersion(version), style: style);
          },
        ),
      ],
    );
  }
}
