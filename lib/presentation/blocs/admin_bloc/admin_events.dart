import 'package:legacy_workshop/domain/entities/config_entity.dart';

abstract class AdminEvents {

}

class CheckConfigFileExistsEvent extends AdminEvents{

}

class CreateAdminPasswordEvent extends AdminEvents{
 final String password;

  CreateAdminPasswordEvent({required this.password}); 
}
class UpdateAdminPasswordEvent extends AdminEvents{
 final String password;

  UpdateAdminPasswordEvent({required this.password}); 
}

class GetAdminPasswordEvent extends AdminEvents{
  final String adminPassword;

  GetAdminPasswordEvent({required this.adminPassword});
}

class GetDrivesListEvent extends AdminEvents {}

class GetPrintersListEvent extends AdminEvents{}

class SetDefaultPrimaryDirectory extends AdminEvents {
  final String dir;

  SetDefaultPrimaryDirectory({required this.dir});
}
class SetDefaultBackupDirectory extends AdminEvents {
  final String dir;

  SetDefaultBackupDirectory({required this.dir});
}
class SetDefaultPrinter extends AdminEvents {
  final String printer;

  SetDefaultPrinter({required this.printer});
}

class SetConfigEvent extends AdminEvents{
  final Config config;

  SetConfigEvent({required this.config});
}

class GetDefaultPrimaryDirEvent extends AdminEvents{}
class GetDefaultBackupDirEvent extends AdminEvents{}
class GetDefaultPrinterEvent extends AdminEvents{}


class UpdatePrimaryDirectoryEvent extends AdminEvents {
  final String dir;

  UpdatePrimaryDirectoryEvent({required this.dir});
}
class UpdateBackupDirectoryEvent extends AdminEvents {
  final String dir;

  UpdateBackupDirectoryEvent({required this.dir});
}
class UpdateDefaultPrinterEvent extends AdminEvents {
  final String dir;

  UpdateDefaultPrinterEvent({required this.dir});
}
