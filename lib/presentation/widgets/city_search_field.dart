import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/city_cubit.dart';

/// Поле пошуку міста. Контролер тексту — локальний стан
/// цього віджета, тому він лишається у State, а помилку
/// показує CityCubit.
class CitySearchField extends StatefulWidget {
  const CitySearchField({super.key});

  @override
  State<CitySearchField> createState() =>
      _CitySearchFieldState();
}

class _CitySearchFieldState extends State<CitySearchField> {
  final TextEditingController _controller =
      TextEditingController();

  @override
  void dispose() {
    // Контролер обов'язково звільняємо, інакше буде витік
    // пам'яті.
    _controller.dispose();
    super.dispose();
  }

  /// Передає назву в CityCubit. Поле очищаємо, лише коли
  /// назву прийнято, щоб після помилки її можна було
  /// виправити.
  Future<void> _submit(String value) async {
    final accepted = await context.read<CityCubit>().submit(
      value,
    );
    if (accepted && mounted) {
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = context.select(
      (CityCubit cubit) => cubit.state.error,
    );
    // identifier стає resource-id на Android: за ним
    // e2e-тест Maestro знаходить поле.
    return Semantics(
      identifier: 'city_input',
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        onSubmitted: _submit,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: 'Введіть місто та натисніть Enter',
          errorText: error,
          errorMaxLines: 2,
          border: const OutlineInputBorder(),
          suffixIcon: IconButton(
            icon: const Icon(Icons.north_east),
            tooltip: 'Застосувати',
            onPressed: () => _submit(_controller.text),
          ),
        ),
      ),
    );
  }
}
