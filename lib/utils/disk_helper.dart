import 'dart:io';

import 'package:disks_desktop/disks_desktop.dart';
import 'package:legacy_workshop/data/config/config.dart';
import 'package:path/path.dart' as p;

/// Safely resolves the drive/mountpoint containing the app config folder,
/// avoiding crashes when disks or mountpoints are empty and preventing
/// removable drives from breaking `config.json` discovery.
class DiskHelper {
  static Future<String?> getConfigBasePath({
    DisksRepository? repository,
  }) async {
    final repo = repository ?? DisksRepository();
    final disks = await repo.query;
    final mountpoints = <String>[];
    for (final disk in disks) {
      for (final mp in disk.mountpoints) {
        if (mp.path.isNotEmpty) {
          mountpoints.add(mp.path);
        }
      }
    }
    return resolveConfigBasePathFromMountpoints(mountpoints);
  }

  static String? resolveConfigBasePathFromMountpoints(
    List<String> mountpoints, {
    bool Function(String path)? configExists,
  }) {
    if (mountpoints.isEmpty) return null;

    final existsCheck =
        configExists ?? (String path) => File(path).existsSync();

    for (final mp in mountpoints) {
      final candidate = p.join(mp, appFolderName, configFile);
      if (existsCheck(candidate)) {
        return mp;
      }
    }

    return mountpoints.last;
  }
}
