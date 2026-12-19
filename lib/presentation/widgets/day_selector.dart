import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/weather_cubit.dart';

/// Горизонтальний ряд чипів вибору дня (Пн..Нд).
/// buildWhen пропускає перемикання °C/°F, тому чипи
/// перебудовуються лише при зміні дня або прогнозу.
class DaySelector extends StatelessWidget {
  const DaySelector({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WeatherCubit, WeatherState>(
      buildWhen: (before, after) =>
          before.selectedDay != after.selectedDay ||
          before.days != after.days,
      builder: (context, state) {
        final dayNames = state.dayNames;
        return SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: dayNames.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(dayNames[index]),
                  selected: index == state.selectedDay,
                  onSelected: (_) => context
                      .read<WeatherCubit>()
                      .selectDay(index),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
