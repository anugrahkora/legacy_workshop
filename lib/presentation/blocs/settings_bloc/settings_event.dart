import 'package:equatable/equatable.dart';

abstract class SettingsEvent extends Equatable{
  @override
  
  List<Object?> get props => [];
}

class GetDrivesListEvent extends SettingsEvent{
  
}

class GetDefaultPrimaryDirectory extends SettingsEvent{
  
}
class SetDefaultPrimaryDirectory extends SettingsEvent{
final String dir;

  SetDefaultPrimaryDirectory({required this.dir});
}