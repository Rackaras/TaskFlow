import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../tasks/domain/task_sort.dart';
import 'settings_viewmodel.dart';

/// Pantalla de preferencias; cada cambio se guarda al instante.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsViewModel>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Preferencias')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Ordenar tareas por',
            style: textTheme.titleMedium?.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<TaskSortOrder>(
            segments: [
              for (final order in TaskSortOrder.values)
                ButtonSegment(value: order, label: Text(order.label)),
            ],
            selected: {settings.sortOrder},
            // Sin la marca de selección el texto cabe en pantallas angostas;
            // el segmento elegido ya se distingue por el color.
            showSelectedIcon: false,
            onSelectionChanged: (selection) =>
                settings.setSortOrder(selection.first),
          ),
          const SizedBox(height: 24),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Confirmar antes de eliminar'),
            subtitle: const Text('Muestra un diálogo antes de borrar'),
            value: settings.confirmDelete,
            onChanged: settings.setConfirmDelete,
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () async {
              await settings.reset();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(content: Text('Preferencias restablecidas')),
                );
            },
            icon: const Icon(Icons.restart_alt),
            label: const Text('Restablecer preferencias'),
          ),
          const SizedBox(height: 16),
          Text(
            'Las preferencias se guardan en este dispositivo.',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
