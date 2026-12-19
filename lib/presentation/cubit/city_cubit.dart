import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/use_cases/change_city_use_case.dart';
import '../../application/use_cases/get_current_city_use_case.dart';
import '../../domain/entities/city_name.dart';

/// Поточне місто і помилка під полем пошуку (null — немає).
class CityState extends Equatable {
  final String city;
  final String? error;

  const CityState({required this.city, this.error});

  @override
  List<Object?> get props => [city, error];
}

/// Стан поточного міста. Працює лише через use cases.
class CityCubit extends Cubit<CityState> {
  static const String saveFailed =
      'Не вдалося зберегти місто. Спробуйте ще раз.';

  final GetCurrentCityUseCase _getCurrentCity;
  final ChangeCityUseCase _changeCity;

  CityCubit(this._getCurrentCity, this._changeCity)
    : super(const CityState(city: ''));

  /// Читає місто зі сховища під час запуску.
  Future<void> load() async {
    emit(CityState(city: await _getCurrentCity()));
  }

  /// Застосовує нову назву. Повертає true, якщо її прийнято
  /// (тоді поле пошуку можна очистити).
  Future<bool> submit(String rawName) async {
    try {
      final saved = await _changeCity(rawName);
      emit(CityState(city: saved));
      return true;
    } on InvalidCityNameException catch (e) {
      emit(
        CityState(city: state.city, error: e.error.message),
      );
    } on Exception {
      emit(CityState(city: state.city, error: saveFailed));
    }
    return false;
  }
}
