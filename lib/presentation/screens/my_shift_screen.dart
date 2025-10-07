import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/shift_bloc.dart';
import '../../domain/entities/shift.dart';

class MyShiftScreen extends StatefulWidget {
  const MyShiftScreen({super.key});

  @override
  State<MyShiftScreen> createState() => _MyShiftScreenState();
}

class _MyShiftScreenState extends State<MyShiftScreen> {
  final _reportController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        context.read<ShiftBloc>().add(
          ShiftActiveLoadRequested(authState.user.id),
        );
      }
    });
  }

  @override
  void dispose() {
    _reportController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState is! AuthAuthenticated) {
          return const Center(child: Text('Необходима авторизация'));
        }

        return BlocListener<ShiftBloc, ShiftState>(
          listener: (context, state) {
            if (state is ShiftError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: BlocBuilder<ShiftBloc, ShiftState>(
            builder: (context, state) {
              if (state is ShiftLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is ShiftError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red[300],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Ошибка загрузки',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red[600]),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          context.read<ShiftBloc>().add(
                            ShiftActiveLoadRequested(authState.user.id),
                          );
                        },
                        child: const Text('Повторить'),
                      ),
                    ],
                  ),
                );
              }

              final activeShift = state is ShiftLoaded ? state.activeShift : null;

              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Текущее состояние',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 16),
                            if (activeShift == null) ...[
                              const Row(
                                children: [
                                  Icon(Icons.pause_circle_outline, color: Colors.grey),
                                  SizedBox(width: 8),
                                  Text('Смена не активна'),
                                ],
                              ),
                            ] else ...[
                              Row(
                                children: [
                                  Icon(
                                    Icons.play_circle_outline,
                                    color: Colors.green[600],
                                  ),
                                  const SizedBox(width: 8),
                                  const Text('Смена активна'),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text('Начало: ${_formatDateTime(activeShift.startTime)}'),
                              Text('Длительность: ${_formatDuration(activeShift.duration)}'),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (activeShift == null) ...[
                      ElevatedButton.icon(
                        onPressed: () {
                          context.read<ShiftBloc>().add(
                            ShiftStartRequested(authState.user.id),
                          );
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Начать смену'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ] else ...[
                      ElevatedButton.icon(
                        onPressed: () {
                          _showFinishDialog(context, activeShift);
                        },
                        icon: const Icon(Icons.stop),
                        label: const Text('Завершить смену'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[600],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showFinishDialog(BuildContext context, Shift shift) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Завершить смену'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Длительность: ${_formatDuration(shift.duration)}'),
            const SizedBox(height: 16),
            TextField(
              controller: _reportController,
              decoration: const InputDecoration(
                labelText: 'Отчёт о работе (необязательно)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _reportController.clear();
            },
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<ShiftBloc>().add(
                ShiftFinishRequested(shift.id, _reportController.text.trim()),
              );
              Navigator.of(context).pop();
              _reportController.clear();
            },
            child: const Text('Завершить'),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}.${dateTime.month}.${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    return '${hours}ч ${minutes}м';
  }
}
