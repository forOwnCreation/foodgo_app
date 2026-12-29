import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

@immutable
class FoodFilterSelection {
  const FoodFilterSelection({
    required this.topRatedOnly,
    required this.maximumPrice,
  });

  final bool topRatedOnly;
  final double maximumPrice;
}

class FoodFilterSheet extends StatefulWidget {
  const FoodFilterSheet({
    super.key,
    required this.initialTopRatedOnly,
    required this.initialMaximumPrice,
  });

  final bool initialTopRatedOnly;
  final double initialMaximumPrice;

  @override
  State<FoodFilterSheet> createState() => _FoodFilterSheetState();
}

class _FoodFilterSheetState extends State<FoodFilterSheet> {
  late bool _topRatedOnly = widget.initialTopRatedOnly;
  late double _maximumPrice = widget.initialMaximumPrice;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Filter burgers',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Top rated only'),
            subtitle: const Text('Rating 4.8 and higher'),
            activeTrackColor: AppColors.vibrantRed,
            value: _topRatedOnly,
            onChanged: (value) => setState(() => _topRatedOnly = value),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Maximum price',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                _maximumPrice >= 20
                    ? 'Any price'
                    : 'Up to \$${_maximumPrice.toStringAsFixed(0)}',
                style: const TextStyle(color: AppColors.secondaryText),
              ),
            ],
          ),
          Slider(
            min: 8,
            max: 20,
            divisions: 12,
            value: _maximumPrice.clamp(8, 20),
            activeColor: AppColors.vibrantRed,
            onChanged: (value) => setState(() => _maximumPrice = value),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              TextButton(
                onPressed: () {
                  setState(() {
                    _topRatedOnly = false;
                    _maximumPrice = 20;
                  });
                },
                child: const Text('RESET'),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(
                  FoodFilterSelection(
                    topRatedOnly: _topRatedOnly,
                    maximumPrice: _maximumPrice,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.vibrantRed,
                  foregroundColor: Colors.white,
                ),
                child: const Text('APPLY FILTERS'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
