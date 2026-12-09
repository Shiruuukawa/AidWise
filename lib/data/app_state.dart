import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  static const _kSaved = 'saved_guides';
  static const _kOnboarded = 'onboarded';
  static const _kThemeMode = 'theme_mode';
  static const _kLanguage = 'language';
  String language = 'en';
  bool get filipino => language == 'fil';
  String tr(String english, String filipinoText) =>
      filipino ? filipinoText : english;

  Future<void> setLanguage(String value) async {
    language = value == 'fil' ? 'fil' : 'en';
    notifyListeners();
    await _prefs?.setString(_kLanguage, language);
  }

  static const _kKit = 'first_aid_kit';
  final _themeChanges = ValueNotifier<ThemeMode>(ThemeMode.system);
  final _kit = ValueNotifier<Set<String>>(const <String>{});

  ValueListenable<ThemeMode> get themeChanges => _themeChanges;
  ValueListenable<Set<String>> get kitChanges => _kit;
  Set<String> get kitItems => _kit.value;

  Future<void> toggleKitItem(String id) async {
    final next = Set<String>.of(_kit.value);
    if (!next.add(id)) next.remove(id);
    _kit.value = Set<String>.unmodifiable(next);
    await _prefs?.setStringList(_kKit, next.toList());
  }

  Future<void> clearKit() async {
    _kit.value = const <String>{};
    await _prefs?.remove(_kKit);
  }

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _themeChanges.value = mode;
    notifyListeners();
    await _prefs?.setString(_kThemeMode, mode.name);
  }

  SharedPreferences? _prefs;
  List<String> _saved = [];
  bool onboarded = false;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    language = _prefs!.getString(_kLanguage) == 'fil' ? 'fil' : 'en';
    _saved = List<String>.from(_prefs!.getStringList(_kSaved) ?? const []);
    onboarded = _prefs!.getBool(_kOnboarded) ?? false;
    final storedMode = _prefs!.getString(_kThemeMode);
    _themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == storedMode,
      orElse: () => ThemeMode.system,
    );
    _themeChanges.value = _themeMode;
    _kit.value = Set<String>.unmodifiable(
      _prefs!.getStringList(_kKit) ?? const <String>[],
    );
  }

  List<String> get savedNewestFirst => _saved.reversed.toList();
  bool isSaved(String id) => _saved.contains(id);

  Future<void> toggleSaved(String id) async {
    if (_saved.contains(id)) {
      _saved.remove(id);
    } else {
      _saved.add(id);
    }
    await _prefs?.setStringList(_kSaved, _saved);
    notifyListeners();
  }

  Future<void> setOnboarded() async {
    onboarded = true;
    await _prefs?.setBool(_kOnboarded, true);
  }

  Future<void> clearSaved() async {
    _saved = [];
    await _prefs?.remove(_kSaved);
    notifyListeners();
  }
}
