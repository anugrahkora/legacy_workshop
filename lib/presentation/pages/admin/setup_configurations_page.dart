import 'dart:developer';

import 'package:disks_desktop/disks_desktop.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/data/config/config.dart';
import 'package:legacy_workshop/domain/entities/config_entity.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_events.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_states.dart';
import 'package:legacy_workshop/presentation/widgets/dropdown_textfield.dart';
import 'package:legacy_workshop/presentation/widgets/text_form_field.dart';
import 'package:legacy_workshop/routes/app_routes.dart';
import 'package:legacy_workshop/utils/navigation_helper.dart';
import 'package:legacy_workshop/utils/snackbars.dart';
import 'package:legacy_workshop/utils/svg_helper.dart';
import 'package:legacy_workshop/utils/utils.dart';
import 'package:printing/printing.dart';

class SetupConfiguratonsPage extends StatefulWidget {
  const SetupConfiguratonsPage({super.key});

  @override
  State<SetupConfiguratonsPage> createState() => _SetupConfiguratonsPageState();
}

class _SetupConfiguratonsPageState extends State<SetupConfiguratonsPage> {
  late AdminBloc _adminBloc;
  final TextEditingController _productCodeTextController =
      TextEditingController();

  final TextEditingController _adminNewPasswordController =
      TextEditingController();
  final TextEditingController _adminNewPasswordConfirmController =
      TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isSetupLoading = false;
  // ignore: prefer_final_fields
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

    super.initState();
  }

  void _setConfig() {
    if (_formKey.currentState!.validate() &&
        _selectedDefaultBackupDir != null &&
        _selectedDefaultPrimaryDir != null &&
        _selectedPrinter != null) {
      final config = Config(
        admin: _adminNewPasswordConfirmController.text.trim(),
        defaultBackupDir: _selectedDefaultBackupDir!.path,
        defaultPrimaryDir: _selectedDefaultPrimaryDir!.path,
        defaultPrinter: _selectedPrinter!.name,
      );

      _adminBloc.add(SetConfigEvent(config: config));
    }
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
    if (state is ConfigureLoadingState) {
      _isSetupLoading = state.isLoading;
    }
    if (state is ConfigurationSetState) {
      SnackBarHelper.showSuccess(context, 'Configuration Set SuccessFully');
      context.pushReplacementNamed(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: appBgColor,
        title: const Text(
          'Setup Configurations',
          style: TextStyle(color: Colors.white),
        ),
        // iconTheme: const IconThemeData(color: primaryColor),
        // automaticallyImplyLeading: true,
      ),
      body: BlocConsumer<AdminBloc, AdminState>(
        listener: _adminBlocListener,
        builder: (context, state) {
          return SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Wrap(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: appRed,
                          size: 16,
                        ),
                        SizedBox(
                          width: 4,
                        ),
                        Text(
                          'Before Setting up the Configuration, Connect your Primary Drive, Backup Drive and Printer to your system',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.75,
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8.0),
                      clipBehavior: Clip.hardEdge,
                      decoration: BoxDecoration(
                        color: appWhite.withOpacity(0.1),
                        // boxShadow: [
                        //   BoxShadow(
                        //     color: shadowColor.withOpacity(0.6),
                        //     offset: const Offset(16, 8),
                        //     blurRadius: 28,
                        //     spreadRadius: 10,
                        //   ),
                        // ],
                        borderRadius: const BorderRadius.all(
                          Radius.circular(15),
                        ),
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Center(
                                child: SvgHelper.asset(
                                    'assets/icons/tosi_spares.svg',
                                    height: MediaQuery.of(context).size.height *
                                        0.3),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 56, vertical: 16),
                                child: _isLoading
                                    ? const Center(
                                        child: CircularProgressIndicator(),
                                      )
                                    : Form(
                                        key: _formKey,
                                        autovalidateMode:
                                            AutovalidateMode.onUserInteraction,
                                        child: Column(
                                          children: [
                                            const Spacer(),
                                            textFormField(
                                                hintText: 'Enter Product Code',
                                                style: const TextStyle(
                                                    color: appWhite),
                                                hintStyle: const TextStyle(
                                                    color: appGreyMedium),
                                                controller:
                                                    _productCodeTextController,
                                                onChanged: (code) {},
                                                validator: (val) {
                                                  if (val == null ||
                                                      val.isEmpty) {
                                                    return 'Required Field';
                                                  } else if (val !=
                                                      productKey) {
                                                    return 'Incorrect Product Key';
                                                  }
                                                  return null;
                                                }),
                                            const Spacer(),
                                            _adminPassword(),
                                            const Spacer(),
                                            _confirmPassword(),
                                            const Spacer(),
                                            _primaryDir(),
                                            const Spacer(),
                                            _backupDir(),
                                            const Spacer(),
                                            _printer(),
                                            const Spacer(),
                                            _configure(),
                                            const Spacer(),
                                            const Spacer(),
                                          ],
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Row _configure() {
    return Row(
      children: [
        Expanded(
          child: MaterialButton(
            elevation: 0,
            onPressed: () {
              _setConfig();
            },
            color: appRed,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: _isSetupLoading
                  ? const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    )
                  : const Text(
                      AppStrings.configure,
                      style: TextStyle(color: Colors.white),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  TextFormField _confirmPassword() {
    return textFormField(
        hintText: 'Confirm New Admin Password',
        controller: _adminNewPasswordConfirmController,
        style: const TextStyle(color: appWhite),
        hintStyle: const TextStyle(color: appGreyMedium),
        onChanged: (password) {},
        validator: (val) {
          if (val == null || val.isEmpty) {
            return 'Required Field';
          } else if (val != _adminNewPasswordController.text) {
            return 'Passwords Doesn\'t match';
          }
          return null;
        });
  }

  TextFormField _adminPassword() {
    return textFormField(
        hintText: 'Enter New Admin Password',
        style: const TextStyle(color: appWhite),
        hintStyle: const TextStyle(color: appGreyMedium),
        controller: _adminNewPasswordController,
        onChanged: (password) {},
        validator: (val) {
          if (val == null || val.isEmpty) {
            return 'Required Field';
          }
          return null;
        });
  }

  Column _printer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(
            'Printer',
            style: TextStyle(color: appWhite),
          ),
        ),
        AppDropdownInput<Printer?>(
          hintText: 'Select Printer',
          fillColor: appWhite.withOpacity(0.1),
          iconEnabledColor: appWhite,
          labelStyle: const TextStyle(color: appWhite),
          dropdownColor: appGreyMedium,
          style: const TextStyle(color: appWhite),
          getLabel: (val) => Utils.parseString(val?.name),
          value: _selectedPrinter,
          options: _printersList,
          onChanged: (val) {
            _selectedPrinter = val;
            setState(() {});
          },
        ),
      ],
    );
  }

  Column _backupDir() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(
            'Backup Directory',
            style: TextStyle(color: appWhite),
          ),
        ),
        AppDropdownInput<Mountpoint?>(
          hintText: 'Select Backup Directory',
          fillColor: appWhite.withOpacity(0.1),
          iconEnabledColor: appWhite,
          labelStyle: const TextStyle(color: appWhite),
          dropdownColor: appGreyMedium,
          style: const TextStyle(color: appWhite),
          getLabel: (val) => Utils.parseString(val?.path),
          value: _selectedDefaultBackupDir,
          options: _dirList,
          onChanged: (val) {
            _selectedDefaultBackupDir = val;
            setState(() {});
          },
        ),
      ],
    );
  }

  Column _primaryDir() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(
            'Primary Directory',
            style: TextStyle(color: appWhite),
          ),
        ),
        AppDropdownInput<Mountpoint?>(
          hintText: 'Select Primary Directory',
          fillColor: appWhite.withOpacity(0.1),
          iconEnabledColor: appWhite,
          labelStyle: const TextStyle(color: appWhite),
          dropdownColor: appGreyMedium,
          style: const TextStyle(color: appWhite),
          getLabel: (val) => Utils.parseString(val?.path),
          value: _selectedDefaultPrimaryDir,
          options: _dirList,
          onChanged: (val) {
            _selectedDefaultPrimaryDir = val;
            setState(() {});
          },
        ),
      ],
    );
  }
}
