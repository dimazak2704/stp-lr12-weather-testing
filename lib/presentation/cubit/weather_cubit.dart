import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/use_cases/get_week_forecast_use_case.dart';
import '../../domain/entities/day_weather.dart';
import '../../domain/entities/temperature_unit.dart';
import '../../domain/repositories/weather_repository.dart';

/// Стан завантаження прогнозу.
enum ForecastStatus { loading, ready, failed }

/// Прогноз, вибраний день і одиниці температури.
class WeatherState extends Equatable {
  final ForecastStatus status;
  final List<DayWeather> days;
  final int selectedDay; // індекс дня тижня (0..6)
  final TemperatureUnit unit;

  const WeatherState({
    this.status = ForecastStatus.loading,
    this.days = const [],
    this.selectedDay = 0,
    this.unit = TemperatureUnit.celsius,
  });

  /// Дані вибраного дня (лише коли статус ready).
  DayWeather get day => days[selectedDay];

  /// Назви днів для перемикача.
  List<String> get dayNames =>
      days.map((d) => d.day).toList();

  /// Переводить температуру з Цельсіїв у поточні одиниці.
  int displayTemp(int celsius) => unit.fromCelsius(celsius);

  WeatherState copyWith({
    ForecastStatus? status,
    List<DayWeather>? days,
    int? selectedDay,
    TemperatureUnit? unit,
  }) {
    return WeatherState(
      status: status ?? this.status,
      days: days ?? this.days,
      selectedDay: selectedDay ?? this.selectedDay,
      unit: unit ?? this.unit,
    );
  }

  @override
  List<Object?> get props => [
    status,
    days,
    selectedDay,
    unit,
  ];
}

/// Стан екрана прогнозу. Дані бере лише через use case.
class WeatherCubit extends Cubit<WeatherState> {
  final GetWeekForecastUseCase _getWeekForecast;

  WeatherCubit(
    this._getWeekForecast, {
    TemperatureUnit unit = TemperatureUnit.celsius,
  }) : super(WeatherState(unit: unit));

  /// Завантажує прогноз. Після помилки знову показує
  /// завантаження, а вибір дня скидає на перший.
  Future<void> load() async {
    if (state.status != ForecastStatus.loading) {
      emit(state.copyWith(status: ForecastStatus.loading));
    }
    try {
      final days = await _getWeekForecast();
      emit(
        state.copyWith(
          status: ForecastStatus.ready,
          days: days,
          selectedDay: 0,
        ),
      );
    } on ForecastUnavailableException {
      emit(state.copyWith(status: ForecastStatus.failed));
    }
  }

  /// Перемикає одиниці вимірювання °C <-> °F.
  void toggleUnit() {
    emit(state.copyWith(unit: state.unit.toggled));
  }

  /// Обирає день прогнозу. Індекс поза тижнем ігнорує.
  void selectDay(int index) {
    final bool outOfRange =
        index < 0 || index >= state.days.length;
    if (state.status != ForecastStatus.ready ||
        outOfRange) {
      return;
    }
    emit(state.copyWith(selectedDay: index));
  }
}
