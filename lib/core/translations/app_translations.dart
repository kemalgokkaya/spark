import 'package:get/get.dart';
import 'tr_TR.dart';
import 'en_US.dart';
import 'es_ES.dart';
import 'de_DE.dart';
import 'ru_RU.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'tr_TR': trTR,
    'en_US': enUS,
    'es_ES': esES,
    'de_DE': deDE,
    'ru_RU': ruRU,
  };
}
