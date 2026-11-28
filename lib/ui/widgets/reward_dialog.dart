import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import 'custom_button.dart';

/// Celebratory reward dialog presenting points earned, stars, and encouraging feedback.
class RewardDialog extends StatelessWidget {
  final int pointsEarned;
  final String title;
  final String message;
  final VoidCallback? onContinue;

  const RewardDialog({
    super.key,
    required this.pointsEarned,
    this.title = 'Super Job!',
    this.message = 'You completed a learning quest and earned points!',
    this.onContinue,
  });

  static Future<void> show(
    BuildContext context, {
    required int pointsEarned,
    String title = 'Super Job!',
    String message = 'You completed a learning quest and earned points!',
    VoidCallback? onContinue,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => RewardDialog(
        pointsEarned: pointsEarned,
        title: title,
        message: message,
        onContinue: onContinue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Celebratory Stars Avatar
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: AppConstants.sunnyGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppConstants.sunnyYellow.withAlpha(90),
                    offset: const Offset(0, 6),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: const Icon(
                Icons.star_rounded,
                color: Colors.white,
                size: 54,
              ),
            ),
            const SizedBox(height: 18),

            // Title
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppConstants.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // Message
            Text(
              message,
              style: const TextStyle(
                fontSize: 14,
                color: AppConstants.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // Points Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF9E6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppConstants.sunnyYellow.withAlpha(80),
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: AppConstants.sunnyYellow,
                    size: 28,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '+$pointsEarned Points',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD38B00),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Continue Button
            CustomButton(
              text: 'Keep Going!',
              icon: Icons.celebration_rounded,
              gradient: AppConstants.greenGradient,
              onPressed: () {
                Navigator.of(context).pop();
                onContinue?.call();
              },
            ),
          ],
        ),
      ),
    );
  }
}
