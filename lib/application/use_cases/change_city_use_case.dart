import '../../domain/entities/city_name.dart';
import '../../domain/repositories/city_repository.dart';

/// Змінює поточне місто, якщо назва відповідає правилам.
class ChangeCityUseCase {
  final CityRepository _repository;

  const ChangeCityUseCase(this._repository);

  /// Повертає збережену назву. Неправильну назву не зберігає
  /// і кидає [InvalidCityNameException].
  Future<String> call(String rawName) async {
    final name = CityName.normalize(rawName);
    await _repository.saveCity(name);
    return name;
  }
}
