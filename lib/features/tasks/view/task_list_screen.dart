import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/app_colors.dart';
import '../../settings/settings_viewmodel.dart';
import '../domain/task.dart';
import '../domain/task_filter.dart';
import '../domain/task_sort.dart';
import '../viewmodel/tasks_viewmodel.dart';
import 'task_card.dart';

/// Listado de tareas con búsqueda, filtros y una vista para cada estado.
class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  static const String appName = 'TaskFlow';
  static const String studentName = 'Raúl Cedeño Mendoza';

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreateForm() async {
    final created = await context.push<bool>('/new');
    if (!mounted || created != true) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Tarea creada')));
  }

  Future<void> _toggle(int id) async {
    final viewModel = context.read<TasksViewModel>();
    final ok = await viewModel.toggle(id);
    if (ok || !mounted) return;
    final canRetry = viewModel.lastFailure?.canRetry ?? true;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            viewModel.errorMessage ?? TasksViewModel.updateErrorMessage,
          ),
          action: canRetry
              ? SnackBarAction(
                  label: 'Reintentar',
                  onPressed: () => _toggle(id),
                )
              : null,
        ),
      );
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});
  }

  void _clearAll() {
    _clearSearch();
    context.read<SettingsViewModel>().clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();
    final settings = context.watch<SettingsViewModel>();
    final isLoading = viewModel.status == TasksStatus.loading;

    final filter = TaskFilter(
      query: _searchController.text,
      status: settings.statusFilter,
      priority: settings.priorityFilter,
    );
    final visibleTasks = sortTasks(
      filter.apply(viewModel.tasks),
      settings.sortOrder,
    );

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateForm,
        icon: const Icon(Icons.add),
        label: const Text('Nueva tarea'),
      ),
      appBar: AppBar(
        title: const Text(TaskListScreen.appName),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Actualizar tareas',
            onPressed: isLoading
                ? null
                : () => context.read<TasksViewModel>().load(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Preferencias',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SummaryHeader(pendingCount: viewModel.pendingCount),
          Expanded(
            child: switch (viewModel.status) {
              TasksStatus.loading => const Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Cargando tareas',
                ),
              ),
              TasksStatus.empty => _MessageView(
                icon: Icons.inbox_outlined,
                message: 'No hay tareas por ahora.',
                actionLabel: 'Actualizar',
                onAction: () => context.read<TasksViewModel>().load(),
              ),
              TasksStatus.error => _MessageView(
                icon: Icons.cloud_off,
                message:
                    viewModel.errorMessage ?? TasksViewModel.loadErrorMessage,
                actionLabel: 'Reintentar',
                onAction: () => context.read<TasksViewModel>().load(),
              ),
              TasksStatus.loaded => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SearchField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    onClear: _clearSearch,
                  ),
                  _FilterBar(settings: settings),
                  _ResultsLine(
                    shown: visibleTasks.length,
                    total: viewModel.tasks.length,
                    filtered: filter.isActive,
                    onClear: _clearAll,
                  ),
                  Expanded(
                    child: visibleTasks.isEmpty
                        ? _MessageView(
                            icon: Icons.search_off,
                            message: 'Sin resultados para la búsqueda o los filtros.',
                            actionLabel: 'Limpiar filtros',
                            onAction: _clearAll,
                          )
                        : RefreshIndicator(
                            onRefresh: () =>
                                context.read<TasksViewModel>().load(),
                            child: ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              // 88 deja espacio al botón flotante; se suma la
                              // barra de navegación (Android dibuja de borde a
                              // borde y la lista pasa por debajo).
                              padding: EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                88 + MediaQuery.paddingOf(context).bottom,
                              ),
                              itemCount: visibleTasks.length,
                              itemBuilder: (context, index) {
                                final task = visibleTasks[index];
                                return TaskCard(
                                  key: ValueKey(task.id),
                                  task: task,
                                  onTap: () => context.push('/task/${task.id}'),
                                  onToggle: () => _toggle(task.id),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({required this.pendingCount});

  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // Se lee como una sola frase con el lector de pantalla.
    return MergeSemantics(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.accent, width: 2),
        ),
        child: Row(
          children: [
            Text(
              '$pendingCount',
              style: textTheme.displaySmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'tareas pendientes',
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Creador: ${TaskListScreen.studentName}',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Buscar por título',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Limpiar búsqueda',
                  onPressed: onClear,
                  icon: const Icon(Icons.close),
                ),
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

/// Chips de estado (uno a la vez) y de prioridad (se desmarca al tocarlo).
class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.settings});

  final SettingsViewModel settings;

  @override
  Widget build(BuildContext context) {
    // Wrap en lugar de scroll horizontal: todas las opciones quedan visibles.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        children: [
          for (final status in TaskStatusFilter.values)
            ChoiceChip(
              label: Text(status.label),
              selected: settings.statusFilter == status,
              onSelected: (_) => settings.setStatusFilter(status),
            ),
          for (final priority in Task.priorities)
            FilterChip(
              label: Text(priority),
              tooltip: 'Filtrar por prioridad $priority',
              selected: settings.priorityFilter == priority,
              onSelected: (selected) =>
                  settings.setPriorityFilter(selected ? priority : null),
            ),
        ],
      ),
    );
  }
}

class _ResultsLine extends StatelessWidget {
  const _ResultsLine({
    required this.shown,
    required this.total,
    required this.filtered,
    required this.onClear,
  });

  final int shown;
  final int total;
  final bool filtered;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            Expanded(
              // liveRegion: el lector anuncia el cambio al filtrar.
              child: Semantics(
                liveRegion: true,
                child: Text(
                  'Mostrando $shown de $total',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),
            if (filtered)
              TextButton(
                onPressed: onClear,
                child: const Text('Limpiar filtros'),
              ),
          ],
        ),
      ),
    );
  }
}

/// Vista para estados vacío, error y sin resultados, con una acción.
class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
