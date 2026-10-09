import 'package:car_manager/legal/legal_info.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Ajoute à la page « Licences » de Flutter (qui liste déjà les licences de toutes les dépendances) ce qui est propre
/// à l'application : la licence de son code source et l'avertissement sur l'icône.
void registerAppLicenses({AssetBundle? bundle}) {
  LicenseRegistry.addLicense(() async* {
    final text = await (bundle ?? rootBundle).loadString('LICENSE');
    yield LicenseEntryWithLineBreaks(['${LegalInfo.appName} (code source)'], text);
    yield LicenseEntryWithLineBreaks(
      ['${LegalInfo.appName} (icône)'],
      'L\'icône de l\'application a été générée à l\'aide d\'une intelligence artificielle. '
      'Elle n\'est pas couverte par la licence du code source.',
    );
  });
}
