import 'package:el_karma_ph/core/utils/app_localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class PdfLocale {
  PdfLocale._();

  static const locale = Locale('ar');

  static Future<({AppLocalizations l10n, MaterialLocalizations ml})>
  load() async {
    final l10n = await AppLocalizations.load(locale);
    final ml = await GlobalMaterialLocalizations.delegate.load(locale);
    return (l10n: l10n, ml: ml);
  }
}
