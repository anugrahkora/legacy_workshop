import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/presentation/widgets/text_form_field.dart';

class AdminPasswordSetPage extends StatefulWidget {
  const AdminPasswordSetPage({super.key});

  @override
  State<AdminPasswordSetPage> createState() => _AdminPasswordSetPageState();
}

class _AdminPasswordSetPageState extends State<AdminPasswordSetPage> {
  final TextEditingController _adminOldPasswordController =
      TextEditingController();
  final TextEditingController _adminNewPasswordController =
      TextEditingController();
  final TextEditingController _adminNewPasswordConfirmController =
      TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: secondaryColor,
        title: const Text(
          'Update Admin Password',
          style: TextStyle(color: primaryColor),
        ),
        iconTheme: const IconThemeData(color: primaryColor),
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
                        color: primaryColor,
                        child: const Center(
                            child: Text(
                          appName,
                          style: TextStyle(fontSize: 24, color: secondaryColor),
                        )),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 56, horizontal: 56),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            textFormField(
                                hintText: 'Enter Old Password',
                                controller: _adminOldPasswordController,
                                onChanged: (oldPassword) {},
                                validator: (val) {
                                  return null;
                                }),
                            textFormField(
                                hintText: 'Enter New Password',
                                controller: _adminOldPasswordController,
                                onChanged: (oldPassword) {},
                                validator: (val) {
                                  return null;
                                }),
                            textFormField(
                                hintText: 'Confirm New Password',
                                controller: _adminOldPasswordController,
                                onChanged: (oldPassword) {},
                                validator: (val) {
                                  return null;
                                }),
                            Row(
                              children: [
                                Expanded(
                                  child: MaterialButton(
                                    onPressed: () {},
                                    color: primaryColor,
                                    child: const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Text(
                                        AppStrings.update,
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Align(
                                alignment: Alignment.centerRight,
                                child: Text('Forgot Password?'))
                          ],
                        ),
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
  }
}
