import 'package:disks_desktop/disks_desktop.dart';

abstract class SettingsState{

}

class SettingsInitialState extends SettingsState
{}

class SettingsLoadingState extends SettingsState{
  final bool isLoading;

  SettingsLoadingState(this.isLoading);
}
class SettingsDriversListLoadingState extends SettingsState{
  final bool isLoading;

  SettingsDriversListLoadingState(this.isLoading);
}

class DrivesListFetchedState extends SettingsState{
  final  List<Mountpoint> drives;

  DrivesListFetchedState({required this.drives});
}

class DefaultPrimaryDirectoryFetchedState extends SettingsState{
  final String? defaultPrimaryDirectoryPath;

  DefaultPrimaryDirectoryFetchedState({required this.defaultPrimaryDirectoryPath});
}

class SettingsErrorState extends SettingsState{
  final String message;

  SettingsErrorState({required this.message});
}

class DefaultPrimaryDirectorySetState extends SettingsState{
  
}