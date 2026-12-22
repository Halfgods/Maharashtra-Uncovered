import 'package:flutter_svg/flutter_svg.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/features/facts/facts_explorer_screen.dart';
import 'package:material_ui/material_ui.dart';

/// The AI chatbot artwork from `docs/chatbot.svg`, bundled as an asset.
class ChatbotIcon extends StatelessWidget {
  const ChatbotIcon({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/chatbot.svg',
      width: size,
      height: size,
      semanticsLabel: 'AI guide',
    );
  }
}

/// Floating shortcut that opens the AI-backed Heritage Facts guide.
class AiFactsFab extends StatelessWidget {
  const AiFactsFab({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4D7A1F2D),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF9A2B3C),
                AppColors.maroon,
                AppColors.maroonDark,
              ],
            ),
          ),
          child: InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const FactsExplorerScreen(),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(9, 8, 16, 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFF6E6),
                      shape: BoxShape.circle,
                    ),
                    child: const ChatbotIcon(size: 26),
                  ),
                  const SizedBox(width: 9),
                  Text(
                    'Ask AI',
                    style: AppText.body(
                      size: 14,
                      weight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.2,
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
}

/// Compact AI shortcut for screen headers.
class AiFactsIconButton extends StatelessWidget {
  const AiFactsIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Heritage Facts — Ask AI',
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const FactsExplorerScreen(),
              ),
            ),
            child: const SizedBox(
              width: 42,
              height: 42,
              child: Center(child: ChatbotIcon(size: 26)),
            ),
          ),
        ),
      ),
    );
  }
}
