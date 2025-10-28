import 'package:flutter/material.dart';
import 'package:news_app/utils/app_colors.dart';

class LoadingShimmer extends StatefulWidget {
  const LoadingShimmer({super.key});

  @override
  _LoadingShimmerState createState() => _LoadingShimmerState();
}

class _LoadingShimmerState extends State<LoadingShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Enhanced helper for creating shimmer containers with better gradients
  Widget _buildShimmerContainer({
    double? height,
    double? width,
    BorderRadius? borderRadius,
  }) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          height: height,
          width: width ?? double.infinity,
          decoration: BoxDecoration(
            borderRadius: borderRadius ?? BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                AppColors.surfaceVariant.withOpacity(0.6),
                AppColors.surfaceVariant.withOpacity(0.3),
                AppColors.surfaceVariant.withOpacity(0.8),
                AppColors.surfaceVariant.withOpacity(0.3),
                AppColors.surfaceVariant.withOpacity(0.6),
              ],
              stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
              transform: GradientRotation(_animation.value * 3.14159),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      itemCount: 5,
      itemBuilder: (context, index) {
        return TweenAnimationBuilder(
          duration: Duration(milliseconds: 400 + (index * 100)),
          tween: Tween<double>(begin: 0.0, end: 1.0),
          builder: (context, double value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: Card(
                  margin: const EdgeInsets.only(bottom: 20),
                  elevation: 6,
                  shadowColor: AppColors.cardShadow,
                  color: AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Enhanced Image shimmer with rounded corners
                      _buildShimmerContainer(
                        height: 200,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Source shimmer with pill shape
                            _buildShimmerContainer(
                              height: 16,
                              width: 120,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            const SizedBox(height: 16),

                            // Title shimmer lines
                            _buildShimmerContainer(height: 20),
                            const SizedBox(height: 8),
                            _buildShimmerContainer(
                              height: 20,
                              width: MediaQuery.of(context).size.width * 0.75,
                            ),
                            const SizedBox(height: 8),
                            _buildShimmerContainer(
                              height: 20,
                              width: MediaQuery.of(context).size.width * 0.6,
                            ),
                            const SizedBox(height: 16),

                            // Description shimmer lines
                            _buildShimmerContainer(height: 16),
                            const SizedBox(height: 8),
                            _buildShimmerContainer(
                              height: 16,
                              width: MediaQuery.of(context).size.width * 0.8,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
