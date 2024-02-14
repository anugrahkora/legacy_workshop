import 'package:disks_desktop/disks_desktop.dart';
import 'package:printing/printing.dart';

abstract class AdminState{

}
class AdminInitialState extends AdminState{}

class AdminPasswordUpdatedState extends AdminState{

}

class AdminPasswordCreatedState extends AdminState{}

class AdminPasswordFetchState extends AdminState{
  final String adminPassword;

  AdminPasswordFetchState({required this.adminPassword});
}
class AdminErrorState extends AdminState{
  final String message;

  AdminErrorState( this.message);
}

class AdminLoadingState extends AdminState{
  final bool isLoading;

  AdminLoadingState(this.isLoading);
}
class FetchDrivesLoadingState extends AdminState{
  final bool isLoading;

  FetchDrivesLoadingState(this.isLoading);
}
class GetDrivesListLoadingState extends AdminState{
  final bool isLoading;

  GetDrivesListLoadingState(this.isLoading);
}
class GetPrintersListLoadingState extends AdminState{
  final bool isLoading;

  GetPrintersListLoadingState(this.isLoading);
}
class SetPrimaryDirLoadingState extends AdminState{
  final bool isLoading;

  SetPrimaryDirLoadingState(this.isLoading);
}
class SetBackupDirLoadingState extends AdminState{
  final bool isLoading;

  SetBackupDirLoadingState(this.isLoading);
}
class SetPrinterLoadingState extends AdminState{
  final bool isLoading;

  SetPrinterLoadingState(this.isLoading);
}
class ConfigureLoadingState extends AdminState{
  final bool isLoading;

  ConfigureLoadingState(this.isLoading);
}

class ConfigFileExitsState extends AdminState{
  
}
class ConfigFileNotExitsState extends AdminState{

}

class DrivesListFetchedState extends AdminState {
  final List<Mountpoint> drives;

  DrivesListFetchedState({required this.drives});
}
class PrinterListFetchedState extends AdminState {
  final List<Printer> printers;

  PrinterListFetchedState({required this.printers});
}




class DefaultPrimaryDirectorySetState extends AdminState {
  final String dir;

  DefaultPrimaryDirectorySetState({required this.dir});
}
class DefaultBackupDirectorySetState extends AdminState {
  final String dir;

  DefaultBackupDirectorySetState({required this.dir});
}
class DefaultPrinterSetState extends AdminState {
  final String printer;

  DefaultPrinterSetState({required this.printer});
}

class ConfigurationSetState extends AdminState{
  
}

class DefaultPrimaryDirFetchedState extends AdminState{
  final String dir;

  DefaultPrimaryDirFetchedState({required this.dir});
}
class DefaultBackupDirFetchedState extends AdminState{
  final String dir;

  DefaultBackupDirFetchedState({required this.dir});
}
class DefaultPrinterFetchedState extends AdminState{
  final String dir;

  DefaultPrinterFetchedState({required this.dir});
}

class AdminPasswordUpdateLoadingState extends AdminState {
  final bool isLoading;

  AdminPasswordUpdateLoadingState(this.isLoading);
}

class PrimaryDirUpdatedState extends AdminState{
  
}
class BackupDirUpdatedState extends AdminState{

}
class DefaultPrinterUpdatedState extends AdminState{

}

class AdminPasswordState extends AdminState {
  final bool isValid;

  AdminPasswordState({required this.isValid});
}
