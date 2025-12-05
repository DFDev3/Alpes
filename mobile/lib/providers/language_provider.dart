import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider with ChangeNotifier {
  String _currentLanguage = 'es'; // Default to Spanish
  
  String get currentLanguage => _currentLanguage;
  
  // Language display names
  static const Map<String, String> languageNames = {
    'es': 'Español',
    'en': 'English',
    'fr': 'Français',
  };
  
  // Language flags/icons
  static const Map<String, String> languageFlags = {
    'es': '🇪🇸',
    'en': '🇬🇧',
    'fr': '🇫🇷',
  };

  LanguageProvider() {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString('language') ?? 'es';
    notifyListeners();
  }

  Future<void> setLanguage(String languageCode) async {
    if (_currentLanguage == languageCode) return;
    
    _currentLanguage = languageCode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', languageCode);
    notifyListeners();
  }

  String getTranslatedText(dynamic i18nField) {
    if (i18nField == null) return '';
    
    if (i18nField is String) return i18nField;
    
    if (i18nField is Map) {
      // Try to get the current language
      if (i18nField[_currentLanguage] != null) {
        return i18nField[_currentLanguage].toString();
      }
      // Fallback to Spanish, then English, then first available
      if (i18nField['es'] != null) return i18nField['es'].toString();
      if (i18nField['en'] != null) return i18nField['en'].toString();
      if (i18nField['fr'] != null) return i18nField['fr'].toString();
      
      // Return first non-null value
      final first = i18nField.values.firstWhere(
        (v) => v != null && v.toString().isNotEmpty,
        orElse: () => '',
      );
      return first.toString();
    }
    
    return '';
  }
}
