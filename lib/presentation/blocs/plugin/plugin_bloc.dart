import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/domain.dart';

/// 插件 BLoC 状态
class PluginBlocState extends Equatable {
  final List<PluginManifest> plugins;
  final Map<String, PluginSettings> settings;
  final bool isLoading;
  final String? error;

  const PluginBlocState({
    this.plugins = const [],
    this.settings = const {},
    this.isLoading = false,
    this.error,
  });

  PluginBlocState copyWith({
    List<PluginManifest>? plugins,
    Map<String, PluginSettings>? settings,
    bool? isLoading,
    String? error,
  }) {
    return PluginBlocState(
      plugins: plugins ?? this.plugins,
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  @override
  List<Object?> get props => [plugins, settings, isLoading, error];
}

/// 插件事件
abstract class PluginEvent extends Equatable {
  const PluginEvent();

  @override
  List<Object?> get props => [];
}

class LoadPlugins extends PluginEvent {}

class TogglePlugin extends PluginEvent {
  final String pluginId;

  const TogglePlugin(this.pluginId);

  @override
  List<Object?> get props => [pluginId];
}

class UpdatePluginSetting extends PluginEvent {
  final String pluginId;
  final String key;
  final dynamic value;

  const UpdatePluginSetting(this.pluginId, this.key, this.value);

  @override
  List<Object?> get props => [pluginId, key, value];
}

/// 插件 BLoC
class PluginBloc extends Bloc<PluginEvent, PluginBlocState> {
  final PluginRepository _repository;

  PluginBloc(this._repository) : super(const PluginBlocState()) {
    on<LoadPlugins>(_onLoadPlugins);
    on<TogglePlugin>(_onTogglePlugin);
    on<UpdatePluginSetting>(_onUpdatePluginSetting);
  }

  void _onLoadPlugins(LoadPlugins event, Emitter<PluginBlocState> emit) {
    emit(state.copyWith(isLoading: true));

    try {
      final plugins = _repository.getPluginManifests();
      final settings = <String, PluginSettings>{};

      for (final plugin in plugins) {
        settings[plugin.id] = _repository.getPluginSettings(plugin.id);
      }

      emit(state.copyWith(
        plugins: plugins,
        settings: settings,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> _onTogglePlugin(
    TogglePlugin event,
    Emitter<PluginBlocState> emit,
  ) async {
    final currentSettings = state.settings[event.pluginId];
    if (currentSettings == null) return;

    final newSettings = currentSettings.copyWith(
      isEnabled: !currentSettings.isEnabled,
    );

    await _repository.savePluginSettings(newSettings);

    emit(state.copyWith(
      settings: {
        ...state.settings,
        event.pluginId: newSettings,
      },
    ));
  }

  Future<void> _onUpdatePluginSetting(
    UpdatePluginSetting event,
    Emitter<PluginBlocState> emit,
  ) async {
    final currentSettings = state.settings[event.pluginId];
    if (currentSettings == null) return;

    final newValues = Map<String, dynamic>.from(currentSettings.values);
    newValues[event.key] = event.value;

    final newSettings = currentSettings.copyWith(values: newValues);
    await _repository.savePluginSettings(newSettings);

    emit(state.copyWith(
      settings: {
        ...state.settings,
        event.pluginId: newSettings,
      },
    ));
  }
}
