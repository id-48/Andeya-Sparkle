import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class AnalyticsService extends GetxService {
  static AnalyticsService get to => Get.find<AnalyticsService>();

  late final FirebaseAnalytics _analytics;
  late final NavigatorObserver observer;
  final Map<int, _PointerDownSnapshot> _activePointers = <int, _PointerDownSnapshot>{};

  Future<AnalyticsService> init() async {
    _analytics = FirebaseAnalytics.instance;
    observer = _AnalyticsRouteObserver(analytics: _analytics);
    _enableGlobalTapCapture();
    return this;
  }

  Future<void> logEvent(String name, {Map<String, Object?>? parameters}) async {
    Map<String, Object>? nonNullParams;
    if (parameters != null) {
      nonNullParams = <String, Object>{};
      parameters.forEach((key, value) {
        if (value != null) {
          nonNullParams![key] = value as Object;
        }
      });
    }
    await _analytics.logEvent(name: name, parameters: nonNullParams);
  }

  Future<void> logScreenView({required String screenName, String? screenClass}) async {
    await _analytics.logScreenView(screenName: screenName, screenClass: screenClass);
  }

  // Note: Global capture ensures taps are recorded even when child widgets handle onTap
  void _enableGlobalTapCapture() {
    GestureBinding.instance.pointerRouter.addGlobalRoute(_handlePointerEvent);
  }

  void _handlePointerEvent(PointerEvent event) {
    if (event is PointerDownEvent) {
      _activePointers[event.pointer] = _PointerDownSnapshot(
        position: event.position,
        timeStamp: event.timeStamp,
      );
    } else if (event is PointerUpEvent) {
      final snapshot = _activePointers.remove(event.pointer);
      if (snapshot != null) {
        final movedDistance = (event.position - snapshot.position).distance;
        final elapsedMs = event.timeStamp.inMilliseconds - snapshot.timeStamp.inMilliseconds;
        // Heuristics to treat as a tap: quick and little movement
        if (movedDistance < 10.0 && elapsedMs < 400) {
          logEvent('global_tap');
        }
      }
    } else if (event is PointerCancelEvent) {
      _activePointers.remove(event.pointer);
    }
  }
}

class _AnalyticsRouteObserver extends NavigatorObserver {
  _AnalyticsRouteObserver({required this.analytics});

  final FirebaseAnalytics analytics;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _logRoute(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute != null) {
      _logRoute(newRoute);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute != null) {
      _logRoute(previousRoute);
    }
  }

  void _logRoute(Route<dynamic> route) {
    final String? name = route.settings.name;
    if (name != null && name.isNotEmpty) {
      analytics.logScreenView(screenName: name);
    }
  }
}

class _PointerDownSnapshot {
  _PointerDownSnapshot({required this.position, required this.timeStamp});
  final Offset position;
  final Duration timeStamp;
}


