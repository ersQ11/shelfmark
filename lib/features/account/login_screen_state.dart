part of 'login_screen.dart';

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_form.currentState?.validate() != true) return;
    await context.read<AccountModel>().signIn(
      _email.text.trim(),
      _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountModel>();
    final error = account.error;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _form,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.auto_stories_outlined, size: 56),
                    Text(
                      'Shelfmark',
                      style: Theme.of(context).textTheme.headlineLarge,
                      textAlign: TextAlign.center,
                    ),
                    const Text(
                      'Find your next book and track your reading.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ..._fields(account.busy),
                    if (error != null)
                      Text(
                        error is UnauthorizedException
                            ? 'Sign-in failed or expired. Use the demo credentials below.'
                            : requestMessage(error),
                      ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: account.busy ? null : _submit,
                      child: account.busy
                          ? const CircularProgressIndicator.adaptive()
                          : const Text('Sign in'),
                    ),
                    const SizedBox(height: 12),
                    const Text('Demo: reader@example.com / shelfmark'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _fields(bool busy) => [
    TextFormField(
      controller: _email,
      enabled: !busy,
      decoration: const InputDecoration(labelText: 'Email'),
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      validator: (value) =>
          RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value?.trim() ?? '')
          ? null
          : 'Enter a valid email',
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _password,
      enabled: !busy,
      obscureText: true,
      decoration: const InputDecoration(labelText: 'Password'),
      textInputAction: TextInputAction.done,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      onFieldSubmitted: (_) => _submit(),
      validator: (value) =>
          (value ?? '').length >= 8 ? null : 'Use at least eight characters',
    ),
  ];
}
