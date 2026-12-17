import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/date_format.dart';
import '../domain/task.dart';
import '../viewmodel/tasks_viewmodel.dart';

/// Formulario para crear una tarea o, con [taskId], editar una existente.
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.taskId});

  final String? taskId;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _priority;
  DateTime? _dueDate;
  Task? _editingTask;
  bool _initialized = false;

  bool get _isEditing => widget.taskId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized || !_isEditing) return;
    _initialized = true;
    final id = int.tryParse(widget.taskId!);
    final task = id == null
        ? null
        : context.read<TasksViewModel>().taskById(id);
    if (task == null) return;
    _editingTask = task;
    _titleController.text = task.title;
    _descriptionController.text = task.description;
    _priority = Task.priorities.contains(task.priority) ? task.priority : null;
    _dueDate = task.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  static String? validateTitle(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'El título es obligatorio';
    if (text.length < 3) return 'Mínimo 3 caracteres';
    if (text.length > 80) return 'Máximo 80 caracteres';
    return null;
  }

  static String? validateDescription(String? value) {
    if ((value?.trim().length ?? 0) > 200) return 'Máximo 200 caracteres';
    return null;
  }

  static String? validatePriority(String? value) {
    return value == null ? 'Elige una prioridad' : null;
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final viewModel = context.read<TasksViewModel>();
    final editing = _editingTask;
    final saved = editing == null
        ? await viewModel.addTask(
            title: _titleController.text,
            description: _descriptionController.text,
            priority: _priority!,
            dueDate: _dueDate,
          )
        : await viewModel.updateTask(
            editing.copyWith(
              title: _titleController.text.trim(),
              description: _descriptionController.text.trim(),
              priority: _priority,
              dueDate: _dueDate,
            ),
          );

    if (!mounted) return;
    if (saved) {
      context.pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(viewModel.errorMessage ?? 'No se pudo guardar')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _isEditing ? 'Editar tarea' : 'Nueva tarea';
    final saving = context.watch<TasksViewModel>().isSaving;

    if (_isEditing && _editingTask == null) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Tarea no encontrada'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/'),
                child: const Text('Volver al listado'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Título',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              validator: validateTitle,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              validator: validateDescription,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _priority,
              decoration: const InputDecoration(
                labelText: 'Prioridad',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final priority in Task.priorities)
                  DropdownMenuItem(value: priority, child: Text(priority)),
              ],
              onChanged: (value) => setState(() => _priority = value),
              validator: validatePriority,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _pickDueDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(
                _dueDate == null
                    ? 'Fecha límite (opcional)'
                    : 'Fecha límite: ${formatDate(_dueDate!)}',
              ),
            ),
            const SizedBox(height: 24),
            // Deshabilitado mientras se envía para no crear duplicados.
            FilledButton(
              onPressed: saving ? null : _submit,
              child: saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Guardar'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: saving ? null : () => context.pop(false),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
  }
}
