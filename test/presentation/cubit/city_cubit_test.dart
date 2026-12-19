import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/application/use_cases/change_city_use_case.dart';
import 'package:weather_app/application/use_cases/get_current_city_use_case.dart';
import 'package:weather_app/domain/entities/city_name.dart';
import 'package:weather_app/domain/repositories/city_repository.dart';
import 'package:weather_app/presentation/cubit/city_cubit.dart';

class MockGetCurrentCityUseCase extends Mock
    implements GetCurrentCityUseCase {}

// Правка: ШІ мокав увесь ChangeCityUseCase, і правила назви
// не перевірялись. Мокаємо лише сховище, use case справжній.
class MockCityRepository extends Mock
    implements CityRepository {}

void main() {
  late MockGetCurrentCityUseCase getCurrentCity;
  late MockCityRepository repository;

  setUp(() {
    getCurrentCity = MockGetCurrentCityUseCase();
    repository = MockCityRepository();
    when(() => repository.saveCity(any()))
        .thenAnswer((_) async {});
  });

  CityCubit buildCubit() => CityCubit(
    getCurrentCity,
    ChangeCityUseCase(repository),
  );

  group('CityCubit', () {
    test(
      'початковий стан має порожню назву без помилки',
      () {
        final cubit = buildCubit();
        addTearDown(cubit.close);

        expect(cubit.state, const CityState(city: ''));
        expect(cubit.state.error, isNull);
      },
    );

    blocTest<CityCubit, CityState>(
      'load завантажує поточне місто зі сховища',
      setUp: () {
        when(() => getCurrentCity())
            .thenAnswer((_) async => 'Вінниця');
      },
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => const [CityState(city: 'Вінниця')],
      verify: (_) {
        verify(() => getCurrentCity()).called(1);
        verifyNever(() => repository.saveCity(any()));
      },
    );

    group('submit — успішна зміна міста', () {
      bool? accepted;

      setUp(() {
        accepted = null;
      });

      blocTest<CityCubit, CityState>(
        'змінює місто, очищає помилку і повертає true',
        build: buildCubit,
        seed: () => CityState(
          city: 'Вінниця',
          error: CityNameError.invalidCharacters.message,
        ),
        act: (cubit) async {
          accepted = await cubit.submit('Львів');
        },
        expect: () => const [CityState(city: 'Львів')],
        verify: (_) {
          expect(accepted, isTrue);
          verify(() => repository.saveCity('Львів'))
              .called(1);
        },
      );

      blocTest<CityCubit, CityState>(
        'зберігає й показує назву без зайвих пробілів',
        build: buildCubit,
        seed: () => const CityState(city: 'Вінниця'),
        act: (cubit) async {
          accepted = await cubit.submit('  Кривий   Ріг  ');
        },
        expect: () => const [CityState(city: 'Кривий Ріг')],
        verify: (_) {
          expect(accepted, isTrue);
          verify(() => repository.saveCity('Кривий Ріг'))
              .called(1);
        },
      );
    });

    group('submit — помилки валідації назви', () {
      final cases = <(CityNameError, String)>[
        (CityNameError.empty, '   '),
        (CityNameError.tooShort, 'А'),
        (
          CityNameError.tooLong,
          'Старий Кам\'янець-Подільський-Прибережнийа',
        ),
        (CityNameError.invalidCharacters, 'Київ1'),
      ];

      for (final (error, input) in cases) {
        bool? accepted;

        blocTest<CityCubit, CityState>(
          'показує помилку "${error.name}", зберігає поточне '
          'місто і повертає false',
          setUp: () {
            accepted = null;
          },
          build: buildCubit,
          seed: () => const CityState(city: 'Вінниця'),
          act: (cubit) async {
            accepted = await cubit.submit(input);
          },
          expect: () => [
            CityState(
              city: 'Вінниця',
              error: error.message,
            ),
          ],
          verify: (_) {
            expect(accepted, isFalse);
            // Неправильну назву не можна зберігати.
            verifyNever(() => repository.saveCity(any()));
          },
        );
      }
    });

    group('submit — помилка сховища', () {
      bool? accepted;

      setUp(() {
        accepted = null;
      });

      blocTest<CityCubit, CityState>(
        'показує saveFailed, не змінює місто, повертає false',
        setUp: () {
          when(() => repository.saveCity('Одеса'))
              .thenThrow(
                Exception('Помилка запису у сховище'),
              );
        },
        build: buildCubit,
        seed: () => const CityState(city: 'Вінниця'),
        act: (cubit) async {
          accepted = await cubit.submit('Одеса');
        },
        expect: () => const [
          CityState(
            city: 'Вінниця',
            error: CityCubit.saveFailed,
          ),
        ],
        verify: (_) {
          expect(accepted, isFalse);
          verify(() => repository.saveCity('Одеса'))
              .called(1);
        },
      );
    });
  });
}
