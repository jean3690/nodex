import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/domain.dart';

/// 设置状态
class SettingsState extends Equatable {
  final AppSettings settings;
  final bool isLoading;

  const SettingsState({
    required this.settings,
    this.isLoading = false,
  });

  factory SettingsState.initial() => const SettingsState(
        settings: AppSettings(),
        isLoading: true,
      );

  SettingsState copyWith({
    AppSettings? settings,
    bool? isLoading,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [settings, isLoading];
}

/// 设置事件
abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadSettings extends SettingsEvent {}

class UpdateThemeMode extends SettingsEvent {
  final ThemeMode themeMode;

  const UpdateThemeMode(this.themeMode);

  @override
  List<Object?> get props => [themeMode];
}

class UpdateFontSize extends SettingsEvent {
  final double fontSize;

  const UpdateFontSize(this.fontSize);

  @override
  List<Object?> get props => [fontSize];
}

class UpdateLineHeight extends SettingsEvent {
  final double lineHeight;

  const UpdateLineHeight(this.lineHeight);

  @override
  List<Object?> get props => [lineHeight];
}

class UpdateAutoSave extends SettingsEvent {
  final bool enabled;
  final int interval;

  const UpdateAutoSave({
    required this.enabled,
    required this.interval,
  });

  @override
  List<Object?> get props => [enabled, interval];
}

class UpdateEditorSettings extends SettingsEvent {
  final bool? showLineNumbers;
  final bool? wordWrap;
  final int? tabSize;

  const UpdateEditorSettings({
    this.showLineNumbers,
    this.wordWrap,
    this.tabSize,
  });

  @override
  List<Object?> get props => [showLineNumbers, wordWrap, tabSize];
}

class UpdateHandMode extends SettingsEvent {
  final HandMode handMode;

  const UpdateHandMode(this.handMode);

  @override
  List<Object?> get props => [handMode];
}

class UpdateSplitRatio extends SettingsEvent {
  final int splitRatio;

  const UpdateSplitRatio(this.splitRatio);

  @override
  List<Object?> get props => [splitRatio];
}

class ResetSettings extends SettingsEvent {}

/// 设置 BLoC
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository _repository;

  SettingsBloc(this._repository) : super(SettingsState.initial()) {
    on<LoadSettings>(_onLoadSettings);
    on<UpdateThemeMode>(_onUpdateThemeMode);
    on<UpdateFontSize>(_onUpdateFontSize);
    on<UpdateLineHeight>(_onUpdateLineHeight);
    on<UpdateAutoSave>(_onUpdateAutoSave);
    on<UpdateEditorSettings>(_onUpdateEditorSettings);
    on<UpdateHandMode>(_onUpdateHandMode);
    on<UpdateSplitRatio>(_onUpdateSplitRatio);
    on<ResetSettings>(_onResetSettings);
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final settings = await _repository.loadSettings();
    emit(state.copyWith(settings: settings, isLoading: false));
  }

  Future<void> _onUpdateThemeMode(
    UpdateThemeMode event,
    Emitter<SettingsState> emit,
  ) async {
    final newSettings = state.settings.copyWith(themeMode: event.themeMode);
    await _repository.saveSettings(newSettings);
    emit(state.copyWith(settings: newSettings));
  }

  Future<void> _onUpdateFontSize(
    UpdateFontSize event,
    Emitter<SettingsState> emit,
  ) async {
    final newSettings = state.settings.copyWith(fontSize: event.fontSize);
    await _repository.saveSettings(newSettings);
    emit(state.copyWith(settings: newSettings));
  }

  Future<void> _onUpdateLineHeight(
    UpdateLineHeight event,
    Emitter<SettingsState> emit,
  ) async {
    final newSettings = state.settings.copyWith(lineHeight: event.lineHeight);
    await _repository.saveSettings(newSettings);
    emit(state.copyWith(settings: newSettings));
  }

  Future<void> _onUpdateAutoSave(
    UpdateAutoSave event,
    Emitter<SettingsState> emit,
  ) async {
    final newSettings = state.settings.copyWith(
      autoSaveEnabled: event.enabled,
      autoSaveInterval: event.interval,
    );
    await _repository.saveSettings(newSettings);
    emit(state.copyWith(settings: newSettings));
  }

  Future<void> _onUpdateEditorSettings(
    UpdateEditorSettings event,
    Emitter<SettingsState> emit,
  ) async {
    final newSettings = state.settings.copyWith(
      showLineNumbers: event.showLineNumbers,
      wordWrap: event.wordWrap,
      tabSize: event.tabSize,
    );
    await _repository.saveSettings(newSettings);
    emit(state.copyWith(settings: newSettings));
  }

  Future<void> _onUpdateHandMode(
    UpdateHandMode event,
    Emitter<SettingsState> emit,
  ) async {
    final newSettings = state.settings.copyWith(handMode: event.handMode);
    await _repository.saveSettings(newSettings);
    emit(state.copyWith(settings: newSettings));
  }

  Future<void> _onUpdateSplitRatio(
    UpdateSplitRatio event,
    Emitter<SettingsState> emit,
  ) async {
    final newSettings = state.settings.copyWith(splitRatio: event.splitRatio);
    await _repository.saveSettings(newSettings);
    emit(state.copyWith(settings: newSettings));
  }

  Future<void> _onResetSettings(
    ResetSettings event,
    Emitter<SettingsState> emit,
  ) async {
    await _repository.resetSettings();
    emit(state.copyWith(settings: const AppSettings()));
  }
}
