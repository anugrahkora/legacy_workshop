import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/data/config/config.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_events.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_states.dart';
import 'package:legacy_workshop/presentation/widgets/text_form_field.dart';
import 'package:legacy_workshop/utils/snackbars.dart';
import 'package:legacy_workshop/utils/svg_helper.dart';

class AdminPasswordSetPage extends StatefulWidget {
  const AdminPasswordSetPage({super.key});

  @override
  State<AdminPasswordSetPage> createState() => _AdminPasswordSetPageState();
}

class _AdminPasswordSetPageState extends State<AdminPasswordSetPage> {
  late AdminBloc _adminBloc;
  final _formKey = GlobalKey<FormState>();
  final _forgotPasswordFormKey = GlobalKey<FormState>();
  final TextEditingController _adminOldPasswordController =
      TextEditingController();
  final TextEditingController _adminNewPasswordController =
      TextEditingController();
  final TextEditingController _adminNewPasswordConfirmController =
      TextEditingController();
  final TextEditingController _productKeyController = TextEditingController();
  bool _isLoading = false;
  bool _isUpdateLoading = false;
  String? _adminSavedPassword;

  final _pageController = PageController(
    initialPage: 0,
  );
  @override
  void initState() {
    _adminBloc = BlocProvider.of<AdminBloc>(context);

    super.initState();
  }

  void _adminListener(BuildContext context, AdminState state) {
    if (state is AdminLoadingState) {
      _isLoading = state.isLoading;
    }
    if (state is AdminErrorState) {
      SnackBarHelper.showError(context, state.message);
    }
    if (state is AdminPasswordState) {
      if (state.isValid) {
        _adminBloc.add(UpdateAdminPasswordEvent(
            password: _adminNewPasswordConfirmController.text.trim()));
      } else {
        SnackBarHelper.showWarning(context, 'Wrong Admin Password');
      }
    }
    if (state is AdminPasswordUpdatedState) {
      _adminNewPasswordConfirmController.clear();
      _adminNewPasswordController.clear();
      _adminOldPasswordController.clear();
      _productKeyController.clear();
      SnackBarHelper.showSuccess(context, 'Password Has Been Updated');
    }
    if (state is AdminPasswordUpdateLoadingState) {
      _isUpdateLoading = state.isLoading;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminBloc, AdminState>(
      listener: _adminListener,
      builder: (context, state) {
        return Scaffold(
          backgroundColor: appBgColor,
          appBar: AppBar(
            elevation: 0,
            backgroundColor: appBgColor,
            title: const Text(
              'Update Admin Password',
              style: TextStyle(color: appWhite),
            ),
            iconTheme: const IconThemeData(color: appWhite),
            automaticallyImplyLeading: true,
          ),
          body: SafeArea(
            child: Center(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.6,
                width: MediaQuery.of(context).size.width * 0.6,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8.0),
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    color: appWhite.withOpacity(0.1),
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
                                height:
                                    MediaQuery.of(context).size.height * 0.3),
                          ),
                        ),
                        Expanded(
                          child: PageView(
                            controller: _pageController,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 56, horizontal: 56),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      textFormField(
                                          hintText: 'Enter Old Password',
                                          controller:
                                              _adminOldPasswordController,
                                          style:
                                              const TextStyle(color: appWhite),
                                          hintStyle: const TextStyle(
                                              color: appGreyMedium),
                                          minLines: 1,
                                          maxLines: 1,
                                          onChanged: (oldPassword) {},
                                          validator: (val) {
                                            if (val == null || val.isEmpty) {
                                              return ErrorMessages
                                                  .requiredField;
                                            }
                                            return null;
                                          }),
                                      _buildNewPassword(),
                                      _buildConfirmPassword(),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: MaterialButton(
                                              elevation: 0,
                                              onPressed: () {
                                                if (_formKey.currentState!
                                                    .validate()) {
                                                  _adminBloc.add(
                                                      GetAdminPasswordEvent(
                                                          adminPassword:
                                                              _adminOldPasswordController
                                                                  .text
                                                                  .trim()));
                                                }
                                              },
                                              color: appRed,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: _isUpdateLoading
                                                    ? const SizedBox(
                                                        height: 24,
                                                        width: 24,
                                                        child:
                                                            CircularProgressIndicator(
                                                          color: Colors.white,
                                                          strokeWidth: 2,
                                                        ),
                                                      )
                                                    : const Text(
                                                        AppStrings.update,
                                                        style: TextStyle(
                                                            color:
                                                                Colors.white),
                                                      ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      InkWell(
                                        onTap: () {
                                          _pageController.animateToPage(
                                            1,
                                            duration: const Duration(
                                                milliseconds: 350),
                                            curve: Curves.decelerate,
                                          );
                                        },
                                        child: const Align(
                                            alignment: Alignment.centerRight,
                                            child: Text(
                                              'Forgot Password?',
                                              style: TextStyle(color: appRed),
                                            )),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 56, horizontal: 56),
                                child: Form(
                                  key: _forgotPasswordFormKey,
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      textFormField(
                                          hintText: 'Enter Product Key',
                                          controller: _productKeyController,
                                          minLines: 1,
                                          maxLines: 1,
                                          style:
                                              const TextStyle(color: appWhite),
                                          hintStyle: const TextStyle(
                                              color: appGreyMedium),
                                          // autovalidateMode: AutovalidateMode
                                          //     .onUserInteraction,
                                          onChanged: (oldPassword) {},
                                          validator: (val) {
                                            if (val == null || val.isEmpty) {
                                              return ErrorMessages
                                                  .requiredField;
                                            } else if (val != productKey) {
                                              return 'Product Key Doesn\'t Match';
                                            }
                                            return null;
                                          }),
                                      _buildNewPassword(),
                                      _buildConfirmPassword(),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: MaterialButton(
                                              elevation: 0,
                                              onPressed: () {
                                                if (_forgotPasswordFormKey
                                                    .currentState!
                                                    .validate()) {
                                                  _adminBloc.add(
                                                      UpdateAdminPasswordEvent(
                                                          password:
                                                              _adminNewPasswordConfirmController
                                                                  .text
                                                                  .trim()));
                                                }
                                              },
                                              color: appRed,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: _isUpdateLoading
                                                    ? const SizedBox(
                                                        height: 24,
                                                        width: 24,
                                                        child:
                                                            CircularProgressIndicator(
                                                          color: Colors.white,
                                                          strokeWidth: 2,
                                                        ),
                                                      )
                                                    : const Text(
                                                        AppStrings.update,
                                                        style: TextStyle(
                                                            color:
                                                                Colors.white),
                                                      ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      InkWell(
                                        onTap: () {
                                          _pageController.animateToPage(
                                            0,
                                            duration: const Duration(
                                                milliseconds: 300),
                                            curve: Curves.decelerate,
                                          );
                                        },
                                        child: const Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              'Go Back',
                                              style: TextStyle(color: greyDark),
                                            )),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  TextFormField _buildConfirmPassword() {
    return textFormField(
        // autovalidateMode: AutovalidateMode.onUserInteraction,
        hintText: 'Confirm New Password',
        controller: _adminNewPasswordConfirmController,
        style: const TextStyle(color: appWhite),
        hintStyle: const TextStyle(color: appGreyMedium),
        onChanged: (oldPassword) {},
        validator: (val) {
          if (val == null || val.isEmpty) {
            return ErrorMessages.requiredField;
          } else if (_adminNewPasswordConfirmController.text.trim() !=
              _adminNewPasswordController.text.trim()) {
            return ErrorMessages.passwordsDontMatch;
          }
          return null;
        });
  }

  TextFormField _buildNewPassword() {
    return textFormField(
        hintText: 'Enter New Password',
        controller: _adminNewPasswordController,
        style: const TextStyle(color: appWhite),
        hintStyle: const TextStyle(color: appGreyMedium),
        onChanged: (oldPassword) {},
        validator: (val) {
          if (val == null || val.isEmpty) {
            return ErrorMessages.requiredField;
          }
          return null;
        });
  }
}
