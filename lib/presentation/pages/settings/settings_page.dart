import 'dart:io';
import 'package:disks_desktop/disks_desktop.dart';
import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/presentation/widgets/primary_card.dart';
import 'package:path_provider/path_provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _adminIdTextController = TextEditingController();
  final _adminPasswordController = TextEditingController();
  Directory? downloadsDir;
  Directory? appDocumentsDir;
  final repository = DisksRepository();
  List<Disk> disks = [];
  @override
  void initState() {
    _getDirectory();
    super.initState();
  }

  Future _getDirectory() async {
    downloadsDir = await getDownloadsDirectory();
    appDocumentsDir = await getApplicationDocumentsDirectory();

    disks = await repository.query;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Expanded(
                flex: 1,
                child: CardWidget(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Avaliable Drives",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(
                        height: 16.0,
                      ),
                      Expanded(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: disks.length,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (BuildContext context, int index) {
                            List<Widget> drives = [];
                            for (var mounts in disks[index].mountpoints) {
                              drives.add(
                                GestureDetector(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        scrollable: true,
                                        title: const Text(
                                            'Change Storage Directory'),
                                        content: Form(
                                            child: Column(
                                          children: [
                                            TextFormField(
                                              controller:
                                                  _adminIdTextController,
                                              decoration: const InputDecoration(
                                                  hintText: 'Admin ID'),
                                              onChanged: (id) {},
                                            ),
                                            TextFormField(
                                              controller:
                                                  _adminPasswordController,
                                              decoration: const InputDecoration(
                                                  hintText: 'Admin Password'),
                                              onChanged: (password) {},
                                            ),
                                          ],
                                        )),
                                        actions: [
                                          TextButton(
                                              onPressed: () {},
                                              child: const Text('Save'))
                                        ],
                                      ),
                                    );
                                  },
                                  child: PrimaryCard(
                                    height: 100,
                                    width: 100,
                                    child: Stack(
                                      alignment: Alignment.bottomCenter,
                                      children: [
                                        Column(
                                          children: [
                                            Text(
                                              mounts.path,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 24.0,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Container(
                                          height: 25,
                                          width: 100,
                                          color: Colors.green,
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }
                            return Row(
                              children: drives,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(
                height: 16,
              ),
              Expanded(
                flex: 2,
                child: CardWidget(
                  child: Column(
                    children: [
                      const Text(
                        "Avaliable Drives",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Expanded(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: disks.length,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (BuildContext context, int index) {
                            List<Widget> drives = [];
                            for (var mounts in disks[index].mountpoints) {
                              drives.add(Text(mounts.path));
                            }
                            return Column(
                              children: drives,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
