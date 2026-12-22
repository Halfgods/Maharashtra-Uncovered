import 'package:maharashtra_uncovered/core/data/user_profile.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a bottom sheet to set or update the local explorer username.
Future<void> showUsernameSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.creamSoft,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _UsernameSheet(),
  );
}

class _UsernameSheet extends StatefulWidget {
  const _UsernameSheet();

  @override
  State<_UsernameSheet> createState() => _UsernameSheetState();
}

class _UsernameSheetState extends State<_UsernameSheet> {
  late final TextEditingController _controller;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: UserProfile.instance.username);
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final value = _controller.text.trim();
    if (value.isEmpty) {
      setState(() => _error = 'Please enter a username.');
      return;
    }
    if (value.length < 2) {
      setState(() => _error = 'Use at least 2 characters.');
      return;
    }
    if (value.length > 24) {
      setState(() => _error = 'Keep it under 25 characters.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    await UserProfile.instance.setUsername(value);
    if (!mounted) return;
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Welcome, $value! Your profile is ready.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final preview = _controller.text.trim();
    final initial = preview.isEmpty
        ? '?'
        : String.fromCharCode(preview.runes.first).toUpperCase();
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 18,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 22,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF9A2B3C), AppColors.maroonDark],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initial,
                  style: AppText.heading(
                    size: 23,
                    weight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your explorer profile',
                      style: AppText.heading(size: 21, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Your name personalises greetings and prefills contributions.',
                      style: AppText.body(
                        size: 12,
                        color: AppColors.textMuted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            maxLength: 24,
            onChanged: (_) => setState(() => _error = null),
            onSubmitted: (_) => _saving ? null : _save(),
            decoration: InputDecoration(
              hintText: 'Enter your username',
              prefixIcon: const Icon(Icons.badge_outlined, size: 19),
              errorText: _error,
              counterText: '',
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Save profile'),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
