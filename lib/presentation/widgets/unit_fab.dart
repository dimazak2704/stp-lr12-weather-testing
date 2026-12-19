import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/weather_cubit.dart';

/// Кнопка перемикання одиниць. Перебудовується лише тоді,
/// коли змінюються одиниці.
class UnitFab extends StatelessWidget {
  const UnitFab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<WeatherCubit, WeatherState, String>(
      selector: (state) => state.unit.label,
      builder: (context, unit) {
        return FloatingActionButton.extended(
          onPressed: () =>
              context.read<WeatherCubit>().toggleUnit(),
          icon: const Icon(Icons.swap_horiz),
          label: Text(unit),
        );
      },
    );
  }
}
