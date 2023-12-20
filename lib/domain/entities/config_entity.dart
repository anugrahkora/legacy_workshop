class Config {
  String? admin;
  String? defaultPrimaryDir;
  String? defaultBackupDir;
  String? defaultPrinter;

  Config({
    this.admin,
    this.defaultPrimaryDir,
    this.defaultBackupDir,
    this.defaultPrinter,
  });

  Config copyWith({
    String? admin,
    String? defaultPrimaryDir,
    String? defaultBackupDir,
    String? defaultPrinter,
  }) =>
      Config(
        admin: admin ?? this.admin,
        defaultPrimaryDir: defaultPrimaryDir ?? this.defaultPrimaryDir,
        defaultBackupDir: defaultBackupDir ?? this.defaultBackupDir,
        defaultPrinter: defaultPrinter ?? this.defaultPrinter,
      );

  factory Config.fromJson(Map<String, dynamic> json) => Config(
        admin: json["admin"],
        defaultPrimaryDir: json["defaultPrimaryDir"],
        defaultBackupDir: json["defaultBackupDir"],
        defaultPrinter: json["defaultPrinter"],
      );

  Map<String, dynamic> toJson() => {
        "admin": admin,
        "defaultPrimaryDir": defaultPrimaryDir,
        "defaultBackupDir": defaultBackupDir,
        "defaultPrinter": defaultPrinter,
      };
}
