import 'package:creator_shop_app/services/local_storage.dart/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>(
  (ref) => LocaleNotifier(),
);

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(const Locale('en')) {
    _loadSavedLocale();
  }

  Future<void> _loadSavedLocale() async {
    final code = StorageService.getString('app_locale') ?? "en";
    state = Locale(code);
  }

  Future<void> change(String languageCode) async {
    await StorageService.setString('app_locale', languageCode);
    state = Locale(languageCode);
  }

  String get fontFamily {
    if (state.languageCode == "km") {
      return "NotoSansKhmer";
    }
    return "Inter";
  }
}
