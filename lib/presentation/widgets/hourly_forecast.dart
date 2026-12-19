import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/weather_cubit.dart';
import '../mappers/condition_icons.dart';

/// Заголовок прогнозу. Бере лише назву дня, тому
/// перемикання °C/°F заголовок не перебудовує.
class ForecastTitle extends StatelessWidget {
  const ForecastTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<WeatherCubit, WeatherState, String>(
      selector: (state) => state.day.day,
      builder: (context, dayName) {
        return Text(
          'Прогноз на день · $dayName',
          style: Theme.of(context).textTheme.titleLarge,
        );
      },
    );
  }
}

/// Горизонтальний список погодинного прогнозу. Друга точка,
/// де показано той самий стан WeatherCubit.
class HourlyForecast extends StatelessWidget {
  const HourlyForecast({super.key});

  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherCubit>().state;
    final hours = weather.day.hourly;

    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: hours.length,
        itemBuilder: (context, index) {
          final h = hours[index];
          return _HourCard(
            time: h.time,
            icon: iconFor(h.condition),
            tempLabel: '${weather.displayTemp(h.tempC)}°',
          );
        },
      ),
    );
  }
}

/// Картка погодинного прогнозу (час + іконка +
/// температура).
class _HourCard extends StatelessWidget {
  final String time;
  final IconData icon;
  final String tempLabel;

  const _HourCard({
    required this.time,
    required this.icon,
    required this.tempLabel,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 80,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            time,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Icon(icon, color: scheme.primary),
          Text(
            tempLabel,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
