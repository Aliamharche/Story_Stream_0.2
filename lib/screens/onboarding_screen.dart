import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_components.dart';
import '../widgets/privacy_policy_document.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    required this.hasAcceptedPolicy,
    required this.onAcceptPolicy,
    required this.onComplete,
    super.key,
  });

  final bool hasAcceptedPolicy;
  final Future<void> Function() onAcceptPolicy;
  final Future<void> Function() onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  late bool _policyAccepted = widget.hasAcceptedPolicy;
  bool _isSignUp = true;
  bool _isPasswordVisible = false;
  bool _isSubmitting = false;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _continueFromPolicy() async {
    if (!_policyAccepted) return;
    await widget.onAcceptPolicy();
    if (!mounted) return;
    setState(() => _step = 2);
  }

  Future<void> _completeWithPreview({bool submitForm = false}) async {
    if (submitForm && !_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    _passwordController.clear();
    await widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 790),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 15, 20, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      const AppBrand(compact: true),
                      const Spacer(),
                      Text(
                        'STEP ${_step + 1} OF 3',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 11),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: LinearProgressIndicator(
                      value: (_step + 1) / 3,
                      minHeight: 4,
                      color: AppTheme.seaGlass,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(height: 17),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.025, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: KeyedSubtree(
                        key: ValueKey(_step),
                        child: switch (_step) {
                          0 => _welcomeStep(),
                          1 => _privacyStep(),
                          _ => _accountStep(),
                        },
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

  Widget _welcomeStep() {
    final theme = Theme.of(context);
    return Column(
      key: const ValueKey('welcome-step'),
      children: [
        const Spacer(),
        Container(
          height: 186,
          width: 186,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(42),
            boxShadow: [
              BoxShadow(
                color: AppTheme.electricBlue.withValues(alpha: 0.1),
                blurRadius: 35,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Image.asset(
            'assets/images/story_stream_logo.png',
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 25),
        Text(
          'A universe of stories,\nyour way.',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.06,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Text(
            'Discover worlds to read and listen to, tune your reading space, and create stories of your own.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => setState(() => _step = 1),
            child: const Text('Get started'),
          ),
        ),
        const SizedBox(height: 5),
      ],
    );
  }

  Widget _privacyStep() {
    final theme = Theme.of(context);
    return Column(
      key: const ValueKey('privacy-step'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your privacy matters',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Please read the policy and accept it before continuing.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Card(
            clipBehavior: Clip.antiAlias,
            margin: EdgeInsets.zero,
            child: const PrivacyPolicyDocument(),
          ),
        ),
        const SizedBox(height: 9),
        CheckboxListTile(
          key: const Key('privacy-policy-accept'),
          value: _policyAccepted,
          onChanged: (value) => setState(() {
            _policyAccepted = value ?? false;
          }),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: const Text(
            'I have read and agree to the StoryStream Privacy Policy.',
          ),
          subtitle: Text('Last Updated: 12/16/26'),
        ),
        Row(
          children: [
            TextButton(
              onPressed: () => setState(() => _step = 0),
              child: const Text('Back'),
            ),
            const Spacer(),
            FilledButton(
              onPressed: _policyAccepted ? _continueFromPolicy : null,
              child: const Text('Accept & continue'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _accountStep() {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      key: const ValueKey('account-step'),
      padding: const EdgeInsets.only(bottom: 8),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 15),
              Text(
                'Make it yours',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Create a preview account or log in to explore the mock flow.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              const PreviewNotice(
                message: 'Mock sign-up and log-in only. Credentials are not sent, stored, or used to create an account.',
              ),
              const SizedBox(height: 16),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('Sign up')),
                  ButtonSegment(value: false, label: Text('Log in')),
                ],
                selected: {_isSignUp},
                onSelectionChanged: (selection) {
                  setState(() => _isSignUp = selection.first);
                },
              ),
              const SizedBox(height: 14),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    if (_isSignUp) ...[
                      TextFormField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Name',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        validator: (value) =>
                            _isSignUp && (value == null || value.trim().isEmpty)
                            ? 'Enter a display name for this preview.'
                            : null,
                      ),
                      const SizedBox(height: 11),
                    ],
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [],
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.mail_outline_rounded),
                      ),
                      validator: (value) =>
                          value == null || !value.contains('@')
                          ? 'Enter an email-shaped value for the mock form.'
                          : null,
                    ),
                    const SizedBox(height: 11),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [],
                      decoration: InputDecoration(
                        labelText: 'Password',
                        helperText:
                            'Mock field only — it is cleared and never saved.',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          tooltip: _isPasswordVisible
                              ? 'Hide password'
                              : 'Show password',
                          onPressed: () => setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          }),
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Enter any value to preview the mock flow.'
                          : null,
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => _completeWithPreview(submitForm: true),
                        child: Text(
                          _isSignUp
                              ? 'Create preview account'
                              : 'Log in to preview',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Center(
                child: TextButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => _completeWithPreview(),
                  child: const Text('Explore without signing in'),
                ),
              ),
              Center(
                child: TextButton(
                  onPressed: () => setState(() => _step = 1),
                  child: const Text('Review Privacy Policy'),
                ),
              ),
              Text(
                'Passkeys authenticate users; they do not prevent SQL injection. SQL injection prevention belongs on the server, using parameterized database queries.',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
