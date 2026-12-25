import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local storage for the reduced-motion preference.
class MotionRepository {
  static const String motionKey = 'colorsense.motion.v1';
  static const Duration _timeout = Duration(milliseconds: 400);

  Future<SharedPreferences> _prefs() async {
    if (WidgetsBinding.instance.runtimeType.toString() ==
        'AutomatedTestWidgetsFlutterBinding') {
      throw StateError('SharedPreferences is unavailable in widget tests');
    }
    return SharedPreferences.getInstance().timeout(_timeout);
  }

  Future<bool?> loadReducedMotion() async {
    final prefs = await _prefs();
    return prefs.getBool(motionKey);
  }

  Future<void> saveReducedMotion(bool value) async {
    final prefs = await _prefs();
    await prefs.setBool(motionKey, value).timeout(_timeout);
  }
}

/// Controls reduced-motion behaviour across the app (Prompt 22).
class MotionController extends ChangeNotifier {
  MotionController({MotionRepository? repository, bool? reducedMotion})
    : _repository = repository ?? MotionRepository(),
      _reducedMotion = reducedMotion ?? false;

  final MotionRepository _repository;
  bool _reducedMotion;

  bool get reducedMotion => _reducedMotion;

  static MotionController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<MotionScope>();
    assert(scope != null, 'No MotionScope found in widget tree');
    return scope!.notifier!;
  }

  /// Loads the saved preference, or follows the platform setting when unset.
  Future<void> load({bool platformReducedMotion = false}) async {
    try {
      final saved = await _repository.loadReducedMotion();
      _reducedMotion = saved ?? platformReducedMotion;
    } catch (_) {
      _reducedMotion = platformReducedMotion;
    }
    notifyListeners();
  }

  Future<void> setReducedMotion(bool value) async {
    if (_reducedMotion == value) return;
    _reducedMotion = value;
    notifyListeners();
    try {
      await _repository.saveReducedMotion(value);
    } catch (_) {
      // Keep the in-memory preference if storage is unavailable.
    }
  }
}

/// InheritedNotifier exposing [MotionController] to all screens.
class MotionScope extends InheritedNotifier<MotionController> {
  const MotionScope({
    super.key,
    required MotionController controller,
    required super.child,
  }) : super(notifier: controller);
}
