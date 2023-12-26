import 'package:disks_desktop/disks_desktop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_events.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_states.dart';

import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/presentation/widgets/primary_card.dart';
import 'package:legacy_workshop/presentation/widgets/text_form_field.dart';
import 'package:legacy_workshop/routes/app_routes.dart';
import 'package:legacy_workshop/utils/navigation_helper.dart';
import 'package:legacy_workshop/utils/snackbars.dart';
import 'package:legacy_workshop/utils/svg_helper.dart';
import 'package:printing/printing.dart';
import 'package:collection/collection.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late AdminBloc _adminBloc;
  final _adminPasswordController = TextEditingController();
  bool _isLoading = false;
  // ignore: prefer_final_fields
  bool _ifAdminPassword = false;
  bool _isDriversLoading = false;
  String? _defaultPrimaryDir;
  final _formKey = GlobalKey<FormState>();
  List<Mountpoint> _dirList = [];
  List<Printer> _printersList = [];
  Mountpoint? _selectedDefaultPrimaryDir;
  Mountpoint? _selectedDefaultBackupDir;
  Printer? _selectedPrinter;
  @override
  void initState() {
    _adminBloc = BlocProvider.of<AdminBloc>(context);
    _adminBloc.add(GetDrivesListEvent());
    _adminBloc.add(GetPrintersListEvent());
    _adminBloc.add(GetDefaultBackupDirEvent());
    _adminBloc.add(GetDefaultPrimaryDirEvent());
    _adminBloc.add(GetDefaultPrinterEvent());
    super.initState();
  }

  void _adminBlocListener(BuildContext context, AdminState state) {
    if (state is AdminErrorState) {
      SnackBarHelper.showError(context, state.message);
    }
    if (state is AdminLoadingState) {
      _isLoading = state.isLoading;
    }
    if (state is DrivesListFetchedState) {
      _dirList = state.drives;
    }
    if (state is PrinterListFetchedState) {
      _printersList = state.printers;
    }
    if (state is DefaultPrimaryDirFetchedState) {
      _selectedDefaultPrimaryDir =
          _dirList.firstWhereOrNull((element) => element.path == state.dir);
    }
    if (state is DefaultBackupDirFetchedState) {
      _selectedDefaultBackupDir =
          _dirList.firstWhereOrNull((element) => element.path == state.dir);
    }
    if (state is DefaultPrinterFetchedState) {
      _selectedPrinter = _printersList
          .firstWhereOrNull((element) => element.name == state.dir);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: BlocConsumer<AdminBloc, AdminState>(
        bloc: _adminBloc,
        listener: _adminBlocListener,
        builder: (context, state) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildPrimaryDirectorySection(context),
                          const SizedBox(
                            height: 16,
                          ),
                          _buildBackupDirectorySection(context),
                          const SizedBox(
                            height: 16,
                          ),
                          _buildPrintersSection(context),
                          const SizedBox(
                            height: 16,
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: GestureDetector(
                              onTap: () {
                                context
                                    .pushNamed(AppRoutes.adminUpdatePassword);
                              },
                              child: const CardWidget(
                                child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Update Admin Password',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                      Icon(
                                        Icons.arrow_forward_ios,
                                        color: primaryColor,
                                      )
                                    ]),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }

  SizedBox _buildBackupDirectorySection(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.3,
      width: double.infinity,
      child: CardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Backup Directory",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(
              height: 16.0,
            ),
            const Wrap(children: [
              Text(
                "Selected Directory will be used for all Backup purpose.",
              ),
              SizedBox(
                width: 4,
              ),
              Icon(
                Icons.info_outline,
                color: primaryColor,
              )
            ]),
            _isDriversLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : Expanded(
                    child: ListView.builder(
                      shrinkWrap: true,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.all(8),
                      itemCount: _dirList.length,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (BuildContext context, int index) {
                        return GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                scrollable: true,
                                title: const Text('Change Backup Directory'),
                                content: Form(
                                    key: _formKey,
                                    child: Column(
                                      children: [
                                        const Text(
                                            'Enter Admin Password To Proceed'),
                                        const SizedBox(
                                          height: 8,
                                        ),
                                        textFormField(
                                            controller:
                                                _adminPasswordController,
                                            hintText: AppStrings.adminPassword,
                                            onChanged: (password) {},
                                            validator: (val) {
                                              if (!_ifAdminPassword) {
                                                return 'Wrong Password';
                                              }
                                              return null;
                                            }),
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                height:
                                    MediaQuery.of(context).size.height * 0.1,
                                width: MediaQuery.of(context).size.height * 0.1,
                                clipBehavior: Clip.hardEdge,
                                decoration: BoxDecoration(
                                  color: secondaryColor1,
                                  boxShadow: [
                                    BoxShadow(
                                      color: shadowColor.withOpacity(0.6),
                                      offset: const Offset(16, 8),
                                      blurRadius: 28,
                                      spreadRadius: 10,
                                    ),
                                  ],
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(15),
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    _dirList[index].path,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24.0,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(
                                height: 8,
                              ),
                              Icon(
                                _selectedDefaultBackupDir?.path ==
                                        _dirList[index].path
                                    ? Icons.done
                                    : Icons.circle_outlined,
                                size: 16,
                                color: _selectedDefaultBackupDir?.path ==
                                        _dirList[index].path
                                    ? secondaryColor1
                                    : primaryColorLight,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  SizedBox _buildPrintersSection(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.38,
      width: double.infinity,
      child: CardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Printers",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(
              height: 16.0,
            ),
            const Wrap(children: [
              Text(
                "Selected Printer will be used for all printing purposes.",
              ),
              SizedBox(
                width: 4,
              ),
              Icon(
                Icons.info_outline,
                color: primaryColor,
              )
            ]),
            _isDriversLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : Expanded(
                    child: ListView.builder(
                      shrinkWrap: true,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.all(8),
                      itemCount: _printersList.length,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (BuildContext context, int index) {
                        return GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                scrollable: true,
                                title: const Text('Change Printer'),
                                content: Form(
                                    key: _formKey,
                                    child: Column(
                                      children: [
                                        const Text(
                                            'Enter Admin Password To Proceed'),
                                        const SizedBox(
                                          height: 8,
                                        ),
                                        textFormField(
                                            controller:
                                                _adminPasswordController,
                                            hintText: AppStrings.adminPassword,
                                            onChanged: (password) {},
                                            validator: (val) {
                                              if (!_ifAdminPassword) {
                                                return 'Wrong Password';
                                              }
                                              return null;
                                            }),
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24.0),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                height:
                                    MediaQuery.of(context).size.height * 0.12,
                                width:
                                    MediaQuery.of(context).size.height * 0.12,
                                child: Center(
                                    child: SvgHelper.asset(
                                        'assets/icons/printer_icon.svg',
                                        color: primaryColor)),
                              ),
                              SizedBox(
                                width:
                                    MediaQuery.of(context).size.height * 0.12,
                                child: Text(
                                  _printersList[index].name,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 13.0,
                                  ),
                                ),
                              ),
                              const SizedBox(
                                height: 8,
                              ),
                              Icon(
                                _selectedPrinter?.name ==
                                        _printersList[index].name
                                    ? Icons.done
                                    : Icons.circle_outlined,
                                size: 16,
                                color: _selectedPrinter?.name ==
                                        _printersList[index].name
                                    ? secondaryColor1
                                    : primaryColorLight,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  SizedBox _buildPrimaryDirectorySection(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.3,
      width: double.infinity,
      child: CardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Primary Directory",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(
              height: 16.0,
            ),
            const Wrap(children: [
              Text(
                "Selected Directory will be used for all data storage purpose.",
              ),
              SizedBox(
                width: 4,
              ),
              Icon(
                Icons.info_outline,
                color: primaryColor,
              )
            ]),
            _isDriversLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : Expanded(
                    child: ListView.builder(
                      shrinkWrap: true,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.all(8),
                      itemCount: _dirList.length,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (BuildContext context, int index) {
                        return GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                scrollable: true,
                                title: const Text('Change Primary Directory'),
                                content: Form(
                                    key: _formKey,
                                    child: Column(
                                      children: [
                                        const Text(
                                            'Enter Admin Password To Proceed'),
                                        const SizedBox(
                                          height: 8,
                                        ),
                                        textFormField(
                                            controller:
                                                _adminPasswordController,
                                            hintText: AppStrings.adminPassword,
                                            onChanged: (password) {},
                                            validator: (val) {
                                              if (!_ifAdminPassword) {
                                                return 'Wrong Password';
                                              }
                                              return null;
                                            }),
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                height:
                                    MediaQuery.of(context).size.height * 0.1,
                                width: MediaQuery.of(context).size.height * 0.1,
                                clipBehavior: Clip.hardEdge,
                                decoration: BoxDecoration(
                                  color: primaryColor,
                                  boxShadow: [
                                    BoxShadow(
                                      color: shadowColor.withOpacity(0.6),
                                      offset: const Offset(16, 8),
                                      blurRadius: 28,
                                      spreadRadius: 10,
                                    ),
                                  ],
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(15),
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    _dirList[index].path,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24.0,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(
                                height: 8,
                              ),
                              Icon(
                                _selectedDefaultPrimaryDir?.path ==
                                        _dirList[index].path
                                    ? Icons.done
                                    : Icons.circle_outlined,
                                size: 16,
                                color: _selectedDefaultPrimaryDir?.path ==
                                        _dirList[index].path
                                    ? secondaryColor1
                                    : primaryColorLight,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
