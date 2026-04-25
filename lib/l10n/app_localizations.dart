import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const _localizedValues = {
    'en': {
      'app_title': 'Garments ERP',
      'login': 'Login',
      'dashboard': 'Dashboard',
      'orders': 'Orders',
      'stock': 'Stock',
      'cutting': 'Cutting',
      'bundles': 'Bundles',
      'stitching': 'Stitching',
      'qc': 'Quality Check',
      'packing': 'Packing',
      'dispatch': 'Dispatch',
      'workers': 'Workers',
      'expenses': 'Expenses',
      'salary': 'Salary',
      'reports': 'Reports',
      'settings': 'Settings',
    },
    'ta': {
      'app_title': 'ஆடை ERP',
      'login': 'உள்நுழை',
      'dashboard': 'தகவல் பலகை',
      'orders': 'ஆர்டர்கள்',
      'stock': 'சரக்கு',
      'cutting': 'வெட்டுதல்',
      'bundles': 'கட்டுகள்',
      'stitching': 'தையல்',
      'qc': 'தர சோதனை',
      'packing': 'பேக்கிங்',
      'dispatch': 'அனுப்புதல்',
      'workers': 'தொழிலாளர்கள்',
      'expenses': 'செலவுகள்',
      'salary': 'சம்பளம்',
      'reports': 'அறிக்கைகள்',
      'settings': 'அமைப்புகள்',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ta'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
