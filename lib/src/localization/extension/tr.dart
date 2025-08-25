import '../../dependency_injection/di.dart';
import '../localization.dart';

/// Extension that provides translation capabilities to Strings.
///
/// This extension adds:
/// - [tr] getter for simple translations
/// - [trWith] for translations with optional value interpolation
///
/// When using in a package, provide a [di] parameter to avoid conflicts with
/// the host application's DI container.
extension LocalizationExtension on String {
  /// Translates the string using the current localization.
  ///
  /// Returns the original string if:
  /// - No [Localization] instance is registered in DI
  /// - The key is not found and [Localization.errorOnMissingKey] is false
  String get tr => _tr();

  /// Internal translation method that supports DI injection and language selection.
  ///
  /// [di]: Optional DI container instance
  /// [lang]: Optional specific language to use for translation
  /// Returns the translated string in the specified or current language
  String _tr({DI? di, Enum? lang}) {
    di = di ?? DI.instance;
    if (!di.contains<Localization>()) return this;
    Localization localization = di.get<Localization>();

    return localization.get(this, lang: lang);
  }

  /// Translates the string and optionally interpolates values in a specific language.
  ///
  /// [values]: Optional map of placeholder keys to replacement values
  /// [di]: Optional DI container instance (use in packages to avoid conflicts)
  /// [lang]: Optional specific language to use for translation
  /// Returns the translated string with values interpolated if provided
  ///
  /// Interpolation syntax:
  /// - Use {key} in translation strings
  /// - Escape braces by doubling them: {{ becomes {, }} becomes }
  /// - Values containing braces will be automatically escaped
  ///
  /// Example:
  /// ```dart
  /// final greeting = 'hello'.trWith(
  ///   lang: Language.spanish,
  ///   values: {'name': 'Juan'}
  /// );
  /// ```
  String trWith<Lang extends Enum>(
      {Map<String, dynamic>? values, DI? di, Enum? lang}) {
    var result = _tr(di: di, lang: lang);

    if (values != null) {
      // Sort keys by length descending to handle longer keys first
      var sortedKeys = values.keys.toList()
        ..sort((a, b) => b.length.compareTo(a.length));

      for (var key in sortedKeys) {
        final pattern = RegExp(r'(?<!\{)\{' + RegExp.escape(key) + r'\}(?!\})');
        var replacement = values[key].toString();

        result = result.replaceAllMapped(pattern, (match) {
          if (RegExp(r'\{.*\}').hasMatch(replacement)) {
            return '{$replacement}';
          }
          return replacement;
        });
      }

      // Handle any unescaped single braces
      result = result.replaceAll(RegExp(r'(?<!\{)\{(?!\{)'), '{');
      result = result.replaceAll(RegExp(r'(?<!\})\}(?!\})'), '}');
    }

    // Normalize escaped braces
    result = result.replaceAll('{{', '{');
    result = result.replaceAll('}}', '}');

    return result;
  }
}
