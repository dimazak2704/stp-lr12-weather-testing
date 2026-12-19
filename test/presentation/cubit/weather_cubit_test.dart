import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/application/use_cases/get_week_forecast_use_case.dart';
import 'package:weather_app/domain/entities/day_weather.dart';
import 'package:weather_app/domain/entities/hour_forecast.dart';
import 'package:weather_app/domain/entities/temperature_unit.dart';
import 'package:weather_app/domain/entities/weather_condition.dart';
import 'package:weather_app/domain/repositories/weather_repository.dart';
import 'package:weather_app/presentation/cubit/weather_cubit.dart';

class MockGetWeekForecastUseCase extends Mock
    implements GetWeekForecastUseCase {}

List<DayWeather> _buildWeekForecast() => const [
  DayWeather(
    day: 'Пн',
    description: 'Мінлива хмарність',
    condition: WeatherCondition.partlyCloudy,
    tempC: 18,
    feelsLikeC: 16,
    humidity: 62,
    windMs: 4,
    pressureMm: 751,
    hourly: [
      HourForecast('09:00', WeatherCondition.sunny, 14),
      HourForecast('00:00', WeatherCondition.night, 10),
    ],
  ),
  DayWeather(
    day: 'Вт',
    description: 'Сонячно',
    condition: WeatherCondition.sunny,
    tempC: 22,
    feelsLikeC: 21,
    humidity: 48,
    windMs: 3,
    pressureMm: 749,
    hourly: [
      HourForecast('09:00', WeatherCondition.sunny, 17),
    ],
  ),
  DayWeather(
    day: 'Ср',
    description: 'Дощ',
    condition: WeatherCondition.rain,
    tempC: 15,
    feelsLikeC: 13,
    humidity: 82,
    windMs: 6,
    pressureMm: 745,
    hourly: [
      HourForecast('09:00', WeatherCondition.drizzle, 12),
    ],
  ),
  DayWeather(
    day: 'Чт',
    description: 'Хмарно',
    condition: WeatherCondition.cloudy,
    tempC: 13,
    feelsLikeC: 11,
    humidity: 74,
    windMs: 5,
    pressureMm: 748,
    hourly: [
      HourForecast('09:00', WeatherCondition.cloudy, 10),
    ],
  ),
  DayWeather(
    day: 'Пт',
    description: 'Мінлива хмарність',
    condition: WeatherCondition.partlyCloudy,
    tempC: 17,
    feelsLikeC: 15,
    humidity: 60,
    windMs: 4,
    pressureMm: 750,
    hourly: [
      HourForecast('09:00', WeatherCondition.sunny, 13),
    ],
  ),
  DayWeather(
    day: 'Сб',
    description: 'Ясно',
    condition: WeatherCondition.sunny,
    tempC: 23,
    feelsLikeC: 23,
    humidity: 45,
    windMs: 2,
    pressureMm: 752,
    hourly: [
      HourForecast('09:00', WeatherCondition.sunny, 18),
    ],
  ),
  DayWeather(
    day: 'Нд',
    description: 'Невеликий дощ',
    condition: WeatherCondition.rain,
    tempC: 19,
    feelsLikeC: 18,
    humidity: 70,
    windMs: 3,
    pressureMm: 747,
    hourly: [
      HourForecast('09:00', WeatherCondition.cloudy, 15),
    ],
  ),
];

void main() {
  late MockGetWeekForecastUseCase getWeekForecast;
  late List<DayWeather> week;

  setUp(() {
    getWeekForecast = MockGetWeekForecastUseCase();
    week = _buildWeekForecast();
  });

  WeatherCubit buildCubit({
    TemperatureUnit unit = TemperatureUnit.celsius,
  }) => WeatherCubit(getWeekForecast, unit: unit);

  group('WeatherCubit', () {
    test('початковий стан: loading, день 0, °C', () {
      final cubit = buildCubit();
      addTearDown(cubit.close);

      expect(cubit.state, const WeatherState());
      expect(cubit.state.status, ForecastStatus.loading);
      expect(cubit.state.days, isEmpty);
      expect(cubit.state.selectedDay, 0);
      expect(cubit.state.unit, TemperatureUnit.celsius);
    });

    test('підтримує передану початкову одиницю °F', () {
      final cubit = buildCubit(
        unit: TemperatureUnit.fahrenheit,
      );
      addTearDown(cubit.close);

      expect(cubit.state.unit, TemperatureUnit.fahrenheit);
    });

    group('load — завантаження прогнозу', () {
      blocTest<WeatherCubit, WeatherState>(
        'успішно переходить у ready з першим днем (0)',
        setUp: () {
          when(
            () => getWeekForecast(),
          ).thenAnswer((_) async => week);
        },
        build: buildCubit,
        act: (cubit) => cubit.load(),
        expect: () => [
          WeatherState(
            status: ForecastStatus.ready,
            days: week,
            selectedDay: 0,
          ),
        ],
        verify: (cubit) {
          verify(() => getWeekForecast()).called(1);
          expect(cubit.state.day.day, 'Пн');
          expect(cubit.state.dayNames, [
            'Пн',
            'Вт',
            'Ср',
            'Чт',
            'Пт',
            'Сб',
            'Нд',
          ]);
        },
      );

      blocTest<WeatherCubit, WeatherState>(
        'переходить у failed при ForecastUnavailableException',
        setUp: () {
          when(() => getWeekForecast()).thenThrow(
            const ForecastUnavailableException(
              'немає файлу assets/data/forecast.json',
            ),
          );
        },
        build: buildCubit,
        act: (cubit) => cubit.load(),
        expect: () => const [
          WeatherState(status: ForecastStatus.failed),
        ],
        verify: (_) {
          verify(() => getWeekForecast()).called(1);
        },
      );

      blocTest<WeatherCubit, WeatherState>(
        'повторне завантаження після помилки показує loading, '
        'завантажує дані і скидає день на 0 зі збереженням °F',
        setUp: () {
          when(
            () => getWeekForecast(),
          ).thenAnswer((_) async => week);
        },
        build: buildCubit,
        seed: () => const WeatherState(
          status: ForecastStatus.failed,
          unit: TemperatureUnit.fahrenheit,
        ),
        act: (cubit) => cubit.load(),
        expect: () => [
          const WeatherState(
            status: ForecastStatus.loading,
            unit: TemperatureUnit.fahrenheit,
          ),
          WeatherState(
            status: ForecastStatus.ready,
            days: week,
            selectedDay: 0,
            unit: TemperatureUnit.fahrenheit,
          ),
        ],
        verify: (_) {
          verify(() => getWeekForecast()).called(1);
        },
      );

      blocTest<WeatherCubit, WeatherState>(
        'повторне завантаження після вибору останнього дня '
        'скидає selectedDay на 0',
        setUp: () {
          when(
            () => getWeekForecast(),
          ).thenAnswer((_) async => week);
        },
        build: buildCubit,
        seed: () => WeatherState(
          status: ForecastStatus.ready,
          days: week,
          selectedDay: 6,
        ),
        act: (cubit) => cubit.load(),
        expect: () => [
          WeatherState(
            status: ForecastStatus.loading,
            days: week,
            selectedDay: 6,
          ),
          WeatherState(
            status: ForecastStatus.ready,
            days: week,
            selectedDay: 0,
          ),
        ],
      );
    });

    group('toggleUnit — перемикання одиниць', () {
      blocTest<WeatherCubit, WeatherState>(
        'перемикає °C → °F і назад без втрати точності та '
        'зі збереженням вибраного дня',
        build: buildCubit,
        seed: () => WeatherState(
          status: ForecastStatus.ready,
          days: week,
          selectedDay: 0,
          unit: TemperatureUnit.celsius,
        ),
        act: (cubit) {
          cubit.toggleUnit();
          expect(cubit.state.displayTemp(18), 64);
          cubit.toggleUnit();
        },
        expect: () => [
          WeatherState(
            status: ForecastStatus.ready,
            days: week,
            selectedDay: 0,
            unit: TemperatureUnit.fahrenheit,
          ),
          WeatherState(
            status: ForecastStatus.ready,
            days: week,
            selectedDay: 0,
            unit: TemperatureUnit.celsius,
          ),
        ],
        verify: (cubit) {
          expect(cubit.state.displayTemp(18), 18);
          expect(cubit.state.selectedDay, 0);
        },
      );
    });

    group('selectDay — вибір дня та граничні індекси', () {
      blocTest<WeatherCubit, WeatherState>(
        'обирає валідний день, останній (6) та перший (0) '
        'зі збереженням одиниці вимірювання',
        build: buildCubit,
        seed: () => WeatherState(
          status: ForecastStatus.ready,
          days: week,
          selectedDay: 0,
          unit: TemperatureUnit.fahrenheit,
        ),
        act: (cubit) {
          cubit.selectDay(2);
          cubit.selectDay(6);
          cubit.selectDay(0);
        },
        expect: () => [
          WeatherState(
            status: ForecastStatus.ready,
            days: week,
            selectedDay: 2,
            unit: TemperatureUnit.fahrenheit,
          ),
          WeatherState(
            status: ForecastStatus.ready,
            days: week,
            selectedDay: 6,
            unit: TemperatureUnit.fahrenheit,
          ),
          WeatherState(
            status: ForecastStatus.ready,
            days: week,
            selectedDay: 0,
            unit: TemperatureUnit.fahrenheit,
          ),
        ],
      );

      for (final invalidIndex in [-1, 7, 100]) {
        blocTest<WeatherCubit, WeatherState>(
          'ігнорує індекс поза межами тижня ($invalidIndex)',
          build: buildCubit,
          seed: () => WeatherState(
            status: ForecastStatus.ready,
            days: week,
            selectedDay: 2,
          ),
          act: (cubit) => cubit.selectDay(invalidIndex),
          expect: () => const <WeatherState>[],
          verify: (cubit) {
            expect(cubit.state.selectedDay, 2);
            expect(cubit.state.day.day, 'Ср');
          },
        );
      }

      blocTest<WeatherCubit, WeatherState>(
        'ігнорує повторний вибір уже активного дня',
        build: buildCubit,
        seed: () => WeatherState(
          status: ForecastStatus.ready,
          days: week,
          selectedDay: 5,
        ),
        act: (cubit) => cubit.selectDay(5),
        expect: () => const <WeatherState>[],
      );

      blocTest<WeatherCubit, WeatherState>(
        'ігнорує вибір дня у стані loading',
        build: buildCubit,
        seed: () => WeatherState(
          status: ForecastStatus.loading,
          days: week,
          selectedDay: 0,
        ),
        act: (cubit) => cubit.selectDay(2),
        expect: () => const <WeatherState>[],
        verify: (cubit) => expect(cubit.state.selectedDay, 0),
      );

      blocTest<WeatherCubit, WeatherState>(
        'ігнорує вибір дня у стані failed',
        build: buildCubit,
        seed: () => WeatherState(
          status: ForecastStatus.failed,
          days: week,
          selectedDay: 0,
        ),
        act: (cubit) => cubit.selectDay(1),
        expect: () => const <WeatherState>[],
        verify: (cubit) => expect(cubit.state.selectedDay, 0),
      );
    });
  });
}
