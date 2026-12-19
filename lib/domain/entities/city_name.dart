/// Чому назву міста не прийнято. Текст показуємо під полем.
enum CityNameError {
  empty('Введіть назву міста'),
  tooShort('Назва міста має містити щонайменше 2 літери'),
  tooLong('Назва міста не може бути довшою за 40 символів'),
  invalidCharacters(
    'Назва може містити лише літери, пробіл, дефіс і апостроф',
  );

  final String message;

  const CityNameError(this.message);
}

/// Назва не пройшла перевірку правил домену.
class InvalidCityNameException implements Exception {
  final CityNameError error;

  const InvalidCityNameException(this.error);

  @override
  String toString() => error.message;
}

/// Правила назви міста.
abstract final class CityName {
  static const int minLength = 2;
  static const int maxLength = 40;

  // Слова з будь-яких літер, між ними один пробіл, дефіс або
  // апостроф: «Кам'янець-Подільський», «Нью-Йорк», «Łódź».
  static final RegExp _allowed = RegExp(
    r"^\p{L}+(?:[ '’ʼ-]\p{L}+)*$",
    unicode: true,
  );

  /// Повертає назву без зайвих пробілів або кидає
  /// [InvalidCityNameException].
  static String normalize(String raw) {
    final name = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.isEmpty) {
      throw const InvalidCityNameException(
        CityNameError.empty,
      );
    }
    if (name.length < minLength) {
      throw const InvalidCityNameException(
        CityNameError.tooShort,
      );
    }
    if (name.length > maxLength) {
      throw const InvalidCityNameException(
        CityNameError.tooLong,
      );
    }
    if (!_allowed.hasMatch(name)) {
      throw const InvalidCityNameException(
        CityNameError.invalidCharacters,
      );
    }
    return name;
  }
}
