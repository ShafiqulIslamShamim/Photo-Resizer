/// Central, failure-safe access to Firebase Analytics.
///
/// Every analytics call goes through here so that an analytics failure can
/// never break the app UI.
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';

class AppAnalytics {
  AppAnalytics._();

  static FirebaseAnalytics? get _analytics =>
      Firebase.apps.isEmpty ? null : FirebaseAnalytics.instance;

  /// Attach this to `MaterialApp.navigatorObservers` when Firebase is initialized
  /// to get automatic `screen_view` events for every named route.
  static NavigatorObserver? get observerOrNull {
    final analytics = _analytics;
    if (analytics == null) return null;
    return FirebaseAnalyticsObserver(analytics: analytics);
  }

  static FirebaseAnalyticsObserver get observer =>
      FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance);

  static Future<void> logEvent(
    String name, [
    Map<String, Object> parameters = const <String, Object>{},
  ]) async {
    final analytics = _analytics;
    if (analytics == null) return;
    try {
      await analytics.logEvent(name: name, parameters: parameters);
    } catch (_) {
      // Analytics must never surface errors to the user.
    }
  }
}
