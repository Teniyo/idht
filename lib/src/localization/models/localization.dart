import '../../dependency_injection/di.dart';
import '../../event/event.dart';

/// A localization system that manages translations for multiple languages.
///
/// The [Localization] class provides:
/// - Multi-language support with [Enum] language types
/// - Two data loading formats ([byLanguage] and [byKey])
/// - Language switching with events
/// - Configurable error handling and fallback behavior
///
/// Type parameter [Lang] must be an [Enum] representing available languages.
///
/// When using in a package, provide a [DI] instance to avoid conflicts with
/// the host application's DI container.
///
/// Example:
/// ```dart
/// enum AppLanguage { en, es, fr }
///
/// final localization = Localization<AppLanguage>(
///   langs: AppLanguage.values,
///   errorOnMissingKey: true,
///   enableLanguageFallback: true,
/// );
///
/// // Load translations
/// localization.byLanguage({
///   AppLanguage.en: {
///     'hello': 'Hello',
///     'greeting': 'Hello {name}',
///     'welcome': 'Welcome',
///   },
///   AppLanguage.es: {
///     'hello': 'Hola',
///     'greeting': 'Hola {name}',
///     'welcome': 'Bienvenido',
///   },
///   AppLanguage.fr: {
///     'hello': 'Bonjour',
///     'greeting': 'Bonjour {name}',
///     'welcome': 'Bienvenue',
///   },
/// });
///
/// // Basic translation usage
/// print('hello'.tr); // Uses current language
///
/// // Translation with interpolation
/// print('greeting'.trWith(values: {'name': 'John'}));
///
/// // Change language and see translations update
/// localization.changeLanguage(AppLanguage.es);
/// print('welcome'.tr); // Prints 'Bienvenido'
/// print('greeting'.trWith(values: {'name': 'Juan'})); // Prints 'Hola Juan'
/// ```
class Localization<Lang extends Enum> {
  static int _currentLanguage = 0;

  /// Creates a Localization instance.
  ///
  /// [langs]: List of available languages (must match the [Lang] type)
  /// [errorOnMissingKey]: Whether to throw when a translation key is missing
  /// [enableLanguageFallback]: Whether to fallback to first translation if current language missing
  /// [requireFullTranslation]: Whether to enforce all keys have all translations
  /// [event]: Optional event for language change notifications
  /// [defaultLanguage]: Initial language (defaults to first in [langs] or [event]'s value)
  /// [di]: Optional DI container instance (use in packages to avoid conflicts)
  Localization(
      {required this.langs,
      this.errorOnMissingKey = true,
      this.enableLanguageFallback = true,
      this.requireFullTranslation = false,
      this.event,
      Lang? defaultLanguage,
      DI? di}) {
    di = di ?? DI.instance;
    di.registerSingleton<Localization>(this);
    if (defaultLanguage != null) {
      _currentLanguage = defaultLanguage.index;
    } else if (event != null) {
      _currentLanguage = event!.value.index;

      event!.addListener((lang) {
        if (_currentLanguage != lang.index) changeLanguage(lang);
      });
    }
  }

  /// List of available languages.
  final List<Lang> langs;

  /// Whether to throw exceptions when a translation key is missing.
  final bool errorOnMissingKey;

  /// Whether to fallback to first available translation if current language is missing.
  final bool enableLanguageFallback;

  /// Whether to require all keys to have translations for all languages.
  final bool requireFullTranslation;

  /// Optional event for language change notifications.
  final Event<Lang>? event;

  /// Internal storage for translation data (key -> language index -> translation).
  final Map<String, Map<int, String>> _data = {};

  /// Returns the currently selected language.
  Lang get currentLanguage => langs[_currentLanguage];

  /// Loads translations organized by language.
  ///
  /// [data]: Map where each language maps to its key-value translations
  ///
  /// Throws if [requireFullTranslation] is true and:
  /// - Not all languages have translations
  /// - Keys are not consistent across languages
  ///
  /// Example:
  /// ```dart
  /// localization.byLanguage({
  ///   AppLanguage.en: {
  ///     'welcome': 'Welcome',
  ///     'greeting': 'Hello {name}',
  ///   },
  ///   AppLanguage.es: {
  ///     'welcome': 'Bienvenido',
  ///     'greeting': 'Hola {name}',
  ///   },
  /// });
  /// ```
  void byLanguage(Map<Lang, Map<String, String>> data) {
    Map<String, Map<int, String>> newData = {};

    if (requireFullTranslation && data.length != langs.length) {
      throw "[requireFullTranslation] not all languages have a translation for all keys.";
    }

    for (var lang in data.keys) {
      if (requireFullTranslation &&
          lang != data.keys.first &&
          data[lang]!
              .keys
              .toSet()
              .difference(data[data.keys.first]!.keys.toSet())
              .isNotEmpty) {
        throw "[requireFullTranslation] not all keys have a translation for language '$lang'.";
      }

      for (var key in data[lang]!.keys) {
        if (newData[key] == null) newData[key] = {};
        newData[key]![lang.index] = data[lang]![key]!;
      }
    }

    _data.addAll(newData);
  }

  /// Loads translations organized by key.
  ///
  /// [data]: Map where each key maps to language-translation pairs
  ///
  /// Throws if [requireFullTranslation] is true and:
  /// - Not all languages have translations for each key
  ///
  /// Example:
  /// ```dart
  /// localization.byKey({
  ///   'welcome': {
  ///     AppLanguage.en: 'Welcome',
  ///     AppLanguage.es: 'Bienvenido',
  ///   },
  ///   'greeting': {
  ///     AppLanguage.en: 'Hello {name}',
  ///     AppLanguage.es: 'Hola {name}',
  ///   },
  /// });
  /// ```
  void byKey(Map<String, Map<Lang, String>> data) {
    if (requireFullTranslation) {
      for (var key in data.keys) {
        if (data[key]!.length != langs.length) {
          throw "[requireFullTranslation] not all languages have a translation for key '$key'.";
        }
      }
    }

    _data.addAll(data.map((key, value) =>
        MapEntry(key, value.map((lang, data) => MapEntry(lang.index, data)))));
  }

  /// Changes the current language and notifies listeners.
  ///
  /// [language]: The new language to switch to
  void changeLanguage(Lang language) {
    _currentLanguage = language.index;
    event?.send(language);
  }

  /// Gets the translation for a key in the specified or current language.
  ///
  /// [key]: The translation key to look up
  /// [lang]: Optional specific language to use (defaults to current language)
  /// Returns the translated string or the key itself if not found (depending on configuration)
  ///
  /// Throws if [errorOnMissingKey] is true and the key is not found.
  ///
  /// Example:
  /// ```dart
  /// final translation = localization.get('hello', lang: Language.english);
  /// ```
  String get(String key, {Lang? lang}) {
    int langIndex = lang?.index ?? _currentLanguage;
    if (errorOnMissingKey && !_data.containsKey(key)) {
      throw "Key $key not found in localization data for language '${langs[langIndex]}'.";
    }

    var keydata = _data[key];
    if (keydata != null && keydata.containsKey(lang?.index ?? langIndex)) {
      return keydata[langIndex]!;
    } else if (keydata != null &&
        enableLanguageFallback &&
        keydata.isNotEmpty) {
      return keydata.values.first;
    }

    return key;
  }
}
