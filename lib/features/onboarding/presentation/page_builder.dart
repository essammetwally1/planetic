import 'package:flutter/material.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/features/onboarding/data/onboarding_model.dart';
import 'package:planetic/features/onboarding/presentation/fade_animation.dart';

class PageBuilder extends StatelessWidget {
  final int index;
  final bool isActive;
  final int total;

  const PageBuilder({
    super.key,
    required this.index,
    required this.isActive,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final m = OnboardingModel.onboardingPages[index];
    final textTheme = Theme.of(context).textTheme;

    // pick shorter base delay if not active (no need to animate)
    final double baseDelay = isActive ? 0.6 : 0.1;

    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(m.imageAsset),
          fit: BoxFit.fill,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomRight,
            end: Alignment.topLeft,
            stops: const [0.3, 0.9],
            colors: [
              Colors.black.withValues(alpha: 0.85),
              Colors.black.withValues(alpha: 0.2),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // counter
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    FadeAnimation(
                      baseDelay,
                      Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      '/$total',
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                    ),
                  ],
                ),

                const Spacer(),

                // content card
                AnimatedOpacity(
                  opacity: isActive ? 1 : 0,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  child: AnimatedSlide(
                    offset: isActive ? Offset.zero : const Offset(0, 0.06),
                    duration: const Duration(milliseconds: 250),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FadeAnimation(
                            baseDelay + 0.2, // 👈 title after counter
                            Text(
                              m.title,
                              textAlign: TextAlign.center,
                              style: textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          FadeAnimation(
                            baseDelay + 0.8, // 👈 description after title
                            Text(
                              m.description,
                              textAlign: TextAlign.center,
                              style: textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                SizedBox(height: MediaQuery.of(context).size.height * 0.10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
