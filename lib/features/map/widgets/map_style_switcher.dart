import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class MapStyleSwitcher extends StatelessWidget {
  const MapStyleSwitcher({
    super.key,
    required this.is3D,
    required this.onChanged,
  });

  final bool is3D;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _option(true, '3D', Icons.threed_rotation),
          _option(false, '2D', Icons.map_outlined),
        ],
      ),
    );
  }

  Widget _option(bool value, String label, IconData icon) {
    final selected = value == is3D;
    final color = selected ? Colors.white : AppColors.textMuted;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.maroon : Colors.transparent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(value),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 3),
                Text(
                  label,
                  style: AppText.body(
                    size: 11.5,
                    weight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
