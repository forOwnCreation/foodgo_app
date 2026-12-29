import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

class SpicySliderWidget extends StatelessWidget {
  const SpicySliderWidget({
    super.key,
    required this.value,
    required this.onChanged,
    this.title = 'Spicy level',
  });

  final double value;
  final ValueChanged<double> onChanged;
  final String title;

  @override
  Widget build(BuildContext context) {
    final spiceLabel = value < 0.34
        ? 'Mild'
        : value < 0.67
        ? 'Medium'
        : 'Hot';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(
              Icons.local_fire_department_outlined,
              color: AppColors.spiceMild,
              size: 19,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              spiceLabel,
              style: TextStyle(
                color: value < 0.34
                    ? AppColors.spiceMild
                    : AppColors.vibrantRed,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Semantics(
          label: 'Spice level',
          value: spiceLabel,
          child: SizedBox(
            height: 36,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: 18,
                  right: 18,
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.spiceMild, AppColors.vibrantRed],
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 6,
                    activeTrackColor: Colors.transparent,
                    inactiveTrackColor: Colors.transparent,
                    thumbColor: AppColors.vibrantRed,
                    overlayColor: AppColors.vibrantRed.withAlpha(28),
                  ),
                  child: Slider(
                    min: 0,
                    max: 1,
                    value: value,
                    onChanged: onChanged,
                    semanticFormatterCallback: (value) => value < 0.34
                        ? 'Mild'
                        : value < 0.67
                        ? 'Medium'
                        : 'Hot',
                  ),
                ),
              ],
            ),
          ),
        ),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Mild',
              style: TextStyle(
                color: AppColors.spiceMild,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Hot',
              style: TextStyle(
                color: AppColors.vibrantRed,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
