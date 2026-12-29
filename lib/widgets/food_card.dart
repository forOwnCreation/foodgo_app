import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../models/food_item.dart';

class FoodCard extends StatefulWidget {
  const FoodCard({
    super.key,
    required this.item,
    required this.staggerIndex,
    required this.isFavorite,
    required this.onFavoritePressed,
    required this.onPressed,
  });

  final FoodItem item;
  final int staggerIndex;
  final bool isFavorite;
  final VoidCallback onFavoritePressed;
  final VoidCallback onPressed;

  @override
  State<FoodCard> createState() => _FoodCardState();
}

class _FoodCardState extends State<FoodCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  Timer? _entranceDelay;
  Timer? _heartReset;
  bool _reduceMotion = false;
  bool _heartBouncing = false;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    final curve = CurvedAnimation(
      parent: _entrance,
      curve: Curves.easeOutCubic,
    );
    _opacity = curve;
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(curve);
    // Delay each card by its grid position to reveal the list in reading order.
    _scheduleEntrance();
  }

  void _scheduleEntrance() {
    _entranceDelay = Timer(
      Duration(milliseconds: widget.staggerIndex * 85),
      () {
        if (mounted) {
          _entrance.forward();
        }
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _reduceMotion = true;
      _entranceDelay?.cancel();
      _entrance.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant FoodCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.staggerIndex != widget.staggerIndex &&
        _entrance.value == 0 &&
        !_reduceMotion) {
      _entranceDelay?.cancel();
      _scheduleEntrance();
    }
  }

  void _toggleFavorite() {
    widget.onFavoritePressed();
    if (_reduceMotion) {
      return;
    }

    _heartReset?.cancel();
    setState(() => _heartBouncing = true);
    _heartReset = Timer(const Duration(milliseconds: 170), () {
      if (mounted) {
        setState(() => _heartBouncing = false);
      }
    });
  }

  @override
  void dispose() {
    _entranceDelay?.cancel();
    _heartReset?.cancel();
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: _buildCard(context)),
    );
  }

  Widget _buildCard(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x12000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 2),
                        child: Hero(
                          tag: widget.item.imagePath,
                          child: Image.asset(
                            widget.item.imagePath,
                            fit: BoxFit.contain,
                            semanticLabel: widget.item.title,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Icon(
                                  Icons.lunch_dining,
                                  color: AppColors.secondaryText,
                                  size: 52,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton(
                          tooltip: widget.isFavorite
                              ? 'Remove ${widget.item.title} from favorites'
                              : 'Add ${widget.item.title} to favorites',
                          onPressed: _toggleFavorite,
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.cardBackground,
                            foregroundColor: AppColors.vibrantRed,
                            minimumSize: const Size(38, 38),
                            padding: EdgeInsets.zero,
                            shape: const CircleBorder(),
                          ),
                          icon: AnimatedScale(
                            scale: _heartBouncing ? 1.28 : 1,
                            duration: _reduceMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 180),
                            curve: Curves.elasticOut,
                            child: Icon(
                              widget.isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 21,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: AppColors.ratingStar,
                            size: 17,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            widget.item.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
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
