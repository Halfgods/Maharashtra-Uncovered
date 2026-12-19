import 'package:material_ui/material_ui.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/circle_icon_button.dart';

class ContributeScreen extends StatefulWidget {
  const ContributeScreen({super.key});

  @override
  State<ContributeScreen> createState() => _ContributeScreenState();
}

class _ContributeScreenState extends State<ContributeScreen> {
  static const _options = [
    (icon: Icons.location_on_outlined, label: 'Add a New Location'),
    (icon: Icons.image_outlined, label: 'Share an Old Photo'),
    (icon: Icons.chat_bubble_outline_rounded, label: 'Tell a Local Story'),
  ];

  int _selected = 0;

  void _submit() {
    final label = _options[_selected].label;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Thanks! Your contribution "$label" has been received.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFBF3EB), AppColors.background],
            stops: [0, 0.45],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: SizedBox(
                  height: 44,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: CircleIconButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: 'Back',
                          background: AppColors.surface,
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 56),
                        child: Text(
                          'Contribute',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.heading(
                            size: 22,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  child: Column(
                    children: [
                      const _ContributeIllustration(),
                      const SizedBox(height: 12),
                      Text(
                        'Share a Story',
                        textAlign: TextAlign.center,
                        style: AppText.heading(
                          size: 24,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'Help us uncover more hidden stories of Maharashtra!',
                          textAlign: TextAlign.center,
                          style: AppText.body(
                            size: 13,
                            color: AppColors.textMuted,
                            height: 1.45,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      for (var i = 0; i < _options.length; i++)
                        _OptionCard(
                          icon: _options[i].icon,
                          label: _options[i].label,
                          selected: _selected == i,
                          onTap: () => setState(() => _selected = i),
                        ),
                      const SizedBox(height: 2),
                      Text(
                        "Every story helps preserve Maharashtra's heritage.",
                        textAlign: TextAlign.center,
                        style: AppText.body(
                          size: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: _submit,
            child: const Text('Submit Contribution'),
          ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? const Color(0x0F7A1F2D) : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? AppColors.maroon : AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(icon, size: 20, color: AppColors.maroon),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(size: 14, weight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: selected ? AppColors.maroon : AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContributeIllustration extends StatelessWidget {
  const _ContributeIllustration();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: 200,
        height: 150,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 146,
              height: 120,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFF6E3DD), Color(0xFFFBEFEA)],
                ),
                borderRadius: BorderRadius.all(Radius.elliptical(73, 60)),
              ),
            ),
            Positioned(
              bottom: 15,
              child: Container(
                width: 92,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0x147A3B2E),
                  borderRadius: BorderRadius.all(Radius.elliptical(46, 4)),
                ),
              ),
            ),
            Transform.rotate(
              angle: -0.08,
              child: const Icon(
                Icons.menu_book_rounded,
                size: 86,
                color: Color(0xFF7A3B2E),
              ),
            ),
            Positioned(
              top: 4,
              right: 40,
              child: Transform.rotate(angle: 0.42, child: const _Quill()),
            ),
            const Positioned(
              top: 22,
              left: 24,
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 22,
                color: AppColors.gold,
              ),
            ),
            const Positioned(
              top: 12,
              right: 12,
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 14,
                color: AppColors.gold,
              ),
            ),
            const Positioned(
              top: 48,
              left: 14,
              child: _Dot(size: 6, color: Color(0xFFE3B7AB)),
            ),
            const Positioned(
              bottom: 20,
              right: 28,
              child: _Dot(size: 7, color: AppColors.gold),
            ),
            const Positioned(
              bottom: 18,
              left: 34,
              child: _Dot(size: 5, color: Color(0xFFD9A9A0)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Quill extends StatelessWidget {
  const _Quill();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 17,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFF2E0CD),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(3),
            ),
            border: Border.all(color: const Color(0xFF9A6A52), width: 1.5),
          ),
          child: Container(
            width: 1.4,
            height: 30,
            color: const Color(0x669A6A52),
          ),
        ),
        Container(width: 2, height: 11, color: const Color(0xFF9A6A52)),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
