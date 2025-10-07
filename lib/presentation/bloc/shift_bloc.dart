import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/shift.dart';
import '../../domain/usecases/shift_usecases.dart';

abstract class ShiftEvent extends Equatable {
  const ShiftEvent();

  @override
  List<Object?> get props => [];
}

class ShiftStartRequested extends ShiftEvent {
  final String userId;

  const ShiftStartRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

class ShiftFinishRequested extends ShiftEvent {
  final String shiftId;
  final String? report;

  const ShiftFinishRequested(this.shiftId, this.report);

  @override
  List<Object?> get props => [shiftId, report];
}

class ShiftLoadRequested extends ShiftEvent {
  final String userId;

  const ShiftLoadRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

class ShiftActiveLoadRequested extends ShiftEvent {
  final String userId;

  const ShiftActiveLoadRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

abstract class ShiftState extends Equatable {
  const ShiftState();

  @override
  List<Object?> get props => [];
}

class ShiftInitial extends ShiftState {}

class ShiftLoading extends ShiftState {}

class ShiftLoaded extends ShiftState {
  final List<Shift> shifts;
  final Shift? activeShift;

  const ShiftLoaded({
    required this.shifts,
    this.activeShift,
  });

  @override
  List<Object?> get props => [shifts, activeShift];
}

class ShiftError extends ShiftState {
  final String message;

  const ShiftError(this.message);

  @override
  List<Object?> get props => [message];
}

class ShiftBloc extends Bloc<ShiftEvent, ShiftState> {
  final StartShiftUseCase _startShiftUseCase;
  final FinishShiftUseCase _finishShiftUseCase;
  final GetUserShiftsUseCase _getUserShiftsUseCase;
  final GetActiveShiftUseCase _getActiveShiftUseCase;

  ShiftBloc({
    required StartShiftUseCase startShiftUseCase,
    required FinishShiftUseCase finishShiftUseCase,
    required GetUserShiftsUseCase getUserShiftsUseCase,
    required GetActiveShiftUseCase getActiveShiftUseCase,
  })  : _startShiftUseCase = startShiftUseCase,
        _finishShiftUseCase = finishShiftUseCase,
        _getUserShiftsUseCase = getUserShiftsUseCase,
        _getActiveShiftUseCase = getActiveShiftUseCase,
        super(ShiftInitial()) {
    on<ShiftStartRequested>(_onStartRequested);
    on<ShiftFinishRequested>(_onFinishRequested);
    on<ShiftLoadRequested>(_onLoadRequested);
    on<ShiftActiveLoadRequested>(_onActiveLoadRequested);
  }

  Future<void> _onStartRequested(
    ShiftStartRequested event,
    Emitter<ShiftState> emit,
  ) async {
    emit(ShiftLoading());
    try {
      final newShift = await _startShiftUseCase(event.userId);
      final shifts = await _getUserShiftsUseCase(event.userId);
      emit(ShiftLoaded(shifts: shifts, activeShift: newShift));
    } catch (e) {
      emit(ShiftError(e.toString()));
    }
  }

  Future<void> _onFinishRequested(
    ShiftFinishRequested event,
    Emitter<ShiftState> emit,
  ) async {
    emit(ShiftLoading());
    try {
      await _finishShiftUseCase(event.shiftId, event.report);
      final shifts = await _getUserShiftsUseCase(
        (state as ShiftLoaded).activeShift?.userId ?? '',
      );
      emit(ShiftLoaded(shifts: shifts, activeShift: null));
    } catch (e) {
      emit(ShiftError(e.toString()));
    }
  }

  Future<void> _onLoadRequested(
    ShiftLoadRequested event,
    Emitter<ShiftState> emit,
  ) async {
    emit(ShiftLoading());
    try {
      final shifts = await _getUserShiftsUseCase(event.userId);
      final activeShift = await _getActiveShiftUseCase(event.userId);
      emit(ShiftLoaded(shifts: shifts, activeShift: activeShift));
    } catch (e) {
      emit(ShiftError(e.toString()));
    }
  }

  Future<void> _onActiveLoadRequested(
    ShiftActiveLoadRequested event,
    Emitter<ShiftState> emit,
  ) async {
    try {
      final activeShift = await _getActiveShiftUseCase(event.userId);
      if (state is ShiftLoaded) {
        final currentState = state as ShiftLoaded;
        emit(ShiftLoaded(
          shifts: currentState.shifts,
          activeShift: activeShift,
        ));
      }
    } catch (e) {
      emit(ShiftError(e.toString()));
    }
  }
}
