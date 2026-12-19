import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/application/use_cases/change_city_use_case.dart';
import 'package:weather_app/application/use_cases/get_current_city_use_case.dart';
import 'package:weather_app/domain/entities/city_name.dart';
import 'package:weather_app/presentation/cubit/city_cubit.dart';

class MockGetCurrentCityUseCase extends Mock
    implements GetCurrentCityUseCase {}

class MockChangeCityUseCase extends Mock
    implements ChangeCityUseCase {}

void main() {
  late MockGetCurrentCityUseCase getCurrentCity;
  late MockChangeCityUseCase changeCity;

  setUp(() {
    getCurrentCity = MockGetCurrentCityUseCase();
    changeCity = MockChangeCityUseCase();
  });

  CityCubit buildCubit() =>
      CityCubit(getCurrentCity, changeCity);

  group('CityCubit', () {
    test('початковий стан має порожню назву без помилки', () {
      final cubit = buildCubit();
      addTearDown(cubit.close);

      expect(cubit.state, const CityState(city: ''));
      expect(cubit.state.error, isNull);
    });

    blocTest<CityCubit, CityState>(
      'load завантажує поточне місто зі сховища',
      setUp: () {
        when(
          () => getCurrentCity(),
        ).thenAnswer((_) async => 'Вінниця');
      },
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => const [CityState(city: 'Вінниця')],
      verify: (_) {
        verify(() => getCurrentCity()).called(1);
        verifyNever(() => changeCity(any()));
      },
    );

    group('submit — успішна зміна міста', () {
      bool? accepted;

      setUp(() {
        accepted = null;
      });

      blocTest<CityCubit, CityState>(
        'змінює місто, очищає помилку і повертає true',
        setUp: () {
          when(
            () => changeCity('Львів'),
          ).thenAnswer((_) async => 'Львів');
        },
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
          verify(() => changeCity('Львів')).called(1);
        },
      );

      blocTest<CityCubit, CityState>(
        'емітить нормалізовану назву, яку повернув use case',
        setUp: () {
          when(
            () => changeCity('  Кривий   Ріг  '),
          ).thenAnswer((_) async => 'Кривий Ріг');
        },
        build: buildCubit,
        seed: () => const CityState(city: 'Вінниця'),
        act: (cubit) async {
          accepted = await cubit.submit('  Кривий   Ріг  ');
        },
        expect: () => const [CityState(city: 'Кривий Ріг')],
        verify: (_) {
          expect(accepted, isTrue);
          verify(
            () => changeCity('  Кривий   Ріг  '),
          ).called(1);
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
            when(
              () => changeCity(input),
            ).thenThrow(InvalidCityNameException(error));
          },
          build: buildCubit,
          seed: () => const CityState(city: 'Вінниця'),
          act: (cubit) async {
            accepted = await cubit.submit(input);
          },
          expect: () => [
            CityState(city: 'Вінниця', error: error.message),
          ],
          verify: (_) {
            expect(accepted, isFalse);
            verify(() => changeCity(input)).called(1);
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
        'показує saveFailed, не змінює місто і повертає false',
        setUp: () {
          when(
            () => changeCity('Одеса'),
          ).thenThrow(Exception('Помилка запису у сховище'));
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
          verify(() => changeCity('Одеса')).called(1);
        },
      );
    });
  });
}
