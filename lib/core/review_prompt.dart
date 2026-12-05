import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Asks for a store rating through the official in-app review API only.
/// Call it right after a clear success moment. It asks at most once, only
/// from the third success on, never on launch, with no incentive and no
/// sentiment gate. The Settings "rate" row is separate and user-initiated.
Future<void> maybeAskForReview() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('review_asked') ?? false) return;
    final wins = (prefs.getInt('review_wins') ?? 0) + 1;
    await prefs.setInt('review_wins', wins);
    if (wins < 3) return;
    final review = InAppReview.instance;
    if (!await review.isAvailable()) return;
    await prefs.setBool('review_asked', true);
    await Future<void>.delayed(const Duration(seconds: 2));
    await review.requestReview();
  } catch (e) {
    debugPrint('Review prompt skipped: $e');
  }
}
