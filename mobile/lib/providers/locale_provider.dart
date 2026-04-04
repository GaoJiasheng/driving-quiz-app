import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_strings.dart';

const _kLocaleKey = 'app_locale';

/// 当前语言 Provider（持久化到 SharedPreferences）
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => const Locale('zh');

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_kLocaleKey) ?? 'zh';
    state = Locale(saved);
  }

  Future<void> setLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLocaleKey, locale.languageCode);
    state = locale;
  }

  Future<void> toggle() async {
    final next =
        state.languageCode == 'zh' ? const Locale('en') : const Locale('zh');
    await setLocale(next);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(() {
  return LocaleNotifier();
});

/// 当前 AppStrings（基于 localeProvider）
final appStringsProvider = Provider<AppStrings>((ref) {
  final locale = ref.watch(localeProvider);
  return AppStrings.of(locale.languageCode);
});

/// BuildContext 扩展，方便获取当前语言字符串
extension AppStringsContext on BuildContext {
  AppStrings get strings => AppStrings.of(
        Localizations.localeOf(this).languageCode,
      );
}
