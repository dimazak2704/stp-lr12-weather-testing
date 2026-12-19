// Правила назви міста з test_cases/city_search.feature.
// Тексти помилок беремо з вимог, а не з констант коду.
import 'package:flutter_test/flutter_test.dart';

import 'package:weather_app/domain/entities/city_name.dart';

Matcher rejectedWith(String message) => throwsA(
  isA<InvalidCityNameException>().having(
    (e) => e.error.message,
    'message',
    message,
  ),
);

void main() {
  const tooShort =
      'Назва міста має містити щонайменше 2 літери';
  const tooLong =
      'Назва міста не може бути довшою за 40 символів';
  const badChars =
      'Назва може містити лише літери, пробіл, дефіс і апостроф';
  const forty = "Старий Кам'янець-Подільський-Прибережний";

  test(
    'межі довжини: 1 і 41 відхилено, 2 і 40 прийнято',
    () {
      expect(forty.length, 40);
      expect(
        () => CityName.normalize('А'),
        rejectedWith(tooShort),
      );
      expect(CityName.normalize('Яр'), 'Яр');
      expect(CityName.normalize(forty), forty);
      expect(
        () => CityName.normalize('$fortyа'),
        rejectedWith(tooLong),
      );
    },
  );

  test(
    'довжину рахуємо після прибирання зайвих пробілів',
    () {
      expect(CityName.normalize('  $forty  '), forty);
      expect(
        CityName.normalize('  Кривий   Ріг  '),
        'Кривий Ріг',
      );
      expect(
        () => CityName.normalize('   А   '),
        rejectedWith(tooShort),
      );
    },
  );

  test('порожня назва', () {
    expect(
      () => CityName.normalize('   '),
      rejectedWith('Введіть назву міста'),
    );
  });

  test(
    'дефіс, три види апострофа і нелатинські літери',
    () {
      for (final name in [
        "Кам'янець-Подільський",
        'Кам’янець-Подільський',
        'Камʼянець-Подільський',
        'Нью-Йорк',
        'Łódź',
      ]) {
        expect(CityName.normalize(name), name);
      }
    },
  );

  test('цифри, знаки і роздільники не на місці', () {
    for (final name in [
      'Київ1',
      'Київ!',
      'Київ_Сіті',
      'Нью--Йорк',
      '-Київ',
      "Київ'",
    ]) {
      expect(
        () => CityName.normalize(name),
        rejectedWith(badChars),
      );
    }
  });
}
