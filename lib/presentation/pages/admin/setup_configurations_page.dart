import 'dart:developer';

import 'package:disks_desktop/disks_desktop.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/config_entity.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_events.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_states.dart';
import 'package:legacy_workshop/presentation/widgets/text_form_field.dart';
import 'package:legacy_workshop/routes/app_routes.dart';
import 'package:legacy_workshop/utils/navigation_helper.dart';
import 'package:legacy_workshop/utils/snackbars.dart';
import 'package:legacy_workshop/utils/svg_helper.dart';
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
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: secondaryColor,
        title: const Text(
          'Setup Software Configurations',
          style: TextStyle(color: appGrey),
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
                          color: primaryColor,
                          size: 16,
                        ),
                        SizedBox(
                          width: 4,
                        ),
                        Text(
                            'Before Setting up the Configuration, Connect your Primary Drive, Backup Drive and Printer to your system'),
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
                        color: secondaryColor,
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
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Container(
                                color: appGrey,
                                child: Center(
                                  child: SvgHelper.asset(
                                      'assets/icons/tosi_spares.svg',
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.3),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 56),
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
            onPressed: () {
              _setConfig();
            },
            color: appGrey,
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
        fillColor: appGreyLight,
        isFilled: true,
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
        fillColor: appGreyLight,
        isFilled: true,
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
          child: Text('Printer'),
        ),
        InputDecorator(
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.all(8),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: greyLight),
              borderRadius: BorderRadius.all(Radius.circular(4.0)),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<Printer>(
              hint: const Text("Select Printer"),
              isExpanded: true,
              alignment: Alignment.center,
              value: _selectedPrinter,
              elevation: 16,
              onChanged: (value) {
                _selectedPrinter = value;
                setState(() {});
              },
              items: _printersList
                  .map((dir) => DropdownMenuItem(
                        value: dir,
                        child: Container(
                          margin: const EdgeInsets.all(10),
                          child: Text(dir.name, style: const TextStyle()),
                        ),
                      ))
                  .toList(),
            ),
          ),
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
          child: Text('Backup Directory'),
        ),
        InputDecorator(
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.all(8),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: greyLight),
              borderRadius: BorderRadius.all(Radius.circular(4.0)),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<Mountpoint>(
              hint: const Text("Select Backup Directory"),
              isExpanded: true,
              alignment: Alignment.center,
              value: _selectedDefaultBackupDir,
              elevation: 16,
              onChanged: (value) {
                _selectedDefaultBackupDir = value;
                setState(() {});
              },
              items: _dirList
                  .map((dir) => DropdownMenuItem(
                        value: dir,
                        child: Container(
                          margin: const EdgeInsets.all(10),
                          child: Text(dir.path, style: const TextStyle()),
                        ),
                      ))
                  .toList(),
            ),
          ),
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
          child: Text('Primary Directory'),
        ),
        InputDecorator(
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.all(8),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: greyLight),
              borderRadius: BorderRadius.all(Radius.circular(4.0)),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<Mountpoint>(
              hint: const Text("Select Primary Directory"),
              isExpanded: true,
              alignment: Alignment.center,
              value: _selectedDefaultPrimaryDir,
              elevation: 16,
              onChanged: (value) {
                _selectedDefaultPrimaryDir = value;
                setState(() {});
              },
              items: _dirList
                  .map((dir) => DropdownMenuItem(
                        value: dir,
                        child: Container(
                          margin: const EdgeInsets.all(10),
                          child: Text(dir.path, style: const TextStyle()),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }
}
