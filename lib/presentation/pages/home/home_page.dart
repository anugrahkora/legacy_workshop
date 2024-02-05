import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_events.dart';
import 'package:legacy_workshop/presentation/blocs/admin_bloc/admin_states.dart';
import 'package:legacy_workshop/presentation/pages/bills/bills_page.dart';
import 'package:legacy_workshop/presentation/pages/cash_counter/cash_counter.dart';
import 'package:legacy_workshop/presentation/pages/dashboard/dashboard_page.dart';
import 'package:legacy_workshop/presentation/pages/employee/employee_page.dart';
import 'package:legacy_workshop/presentation/pages/parts/parts_page.dart';
import 'package:legacy_workshop/presentation/pages/returns/returns_page.dart';
import 'package:legacy_workshop/presentation/pages/settings/settings_page.dart';
import 'package:legacy_workshop/presentation/pages/stock/stock_page.dart';
import 'package:legacy_workshop/presentation/pages/transactions/transactions_page.dart';
import 'package:legacy_workshop/routes/app_routes.dart';
import 'package:legacy_workshop/utils/navigation_helper.dart';
import 'package:legacy_workshop/utils/svg_helper.dart';
import 'package:side_navigation/side_navigation.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late AdminBloc _adminBloc;
  List<Widget> views = const [
    Center(child: BillsPage()),
    Center(child: DashboadPage()),

    // Center(child: StockPage()),
    Center(child: PartsPage()),
    // Center(child: CashCounter()),
    Center(child: TransactionsPage()),
    Center(child: ReturnsPage()),
    Center(child: SettingsPage()),
  ];
  int selectedIndex = 0;
  bool _configFileExists = false;
  bool _isLoading = false;
  @override
  void initState() {
    _adminBloc = BlocProvider.of<AdminBloc>(context);

    _adminBloc.add(CheckConfigFileExistsEvent());
    super.initState();
  }

  void _adminBlocListener(BuildContext context, AdminState state) {
    if (state is AdminLoadingState) {
      _isLoading = state.isLoading;
    }
    if (state is ConfigFileExitsState) {
      _configFileExists = true;
    }
    if (state is ConfigFileNotExitsState) {
      _configFileExists = false;
      context.pushReplacementNamed(AppRoutes.adminSetupConfigs);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminBloc, AdminState>(
      listener: _adminBlocListener,
      builder: (context, state) {
        return Scaffold(
          body: SafeArea(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : Row(
                      children: [
                        SideNavigationBar(
                          initiallyExpanded: false,
                          header: SideNavigationBarHeader(
                              image: SvgHelper.asset(
                                  'assets/icons/LOGO_WITHOUT_BG.svg',
                                  height: 32),
                              title: SvgHelper.asset(
                                  'assets/icons/tosi_spares_text_white.svg',
                                  height: 32),
                              subtitle: const SizedBox()),
                          selectedIndex: selectedIndex,
                          items: const [
                            SideNavigationBarItem(
                              icon: Icons.receipt,
                              label: 'Bills',
                            ),
                            SideNavigationBarItem(
                              icon: Icons.dashboard_rounded,
                              label: 'Dash Board',
                            ),

                            // SideNavigationBarItem(
                            //   icon: Icons.home,
                            //   label: 'Stock',
                            // ),
                            SideNavigationBarItem(
                              icon: Icons.build,
                              label: 'Parts',
                            ),
                            // SideNavigationBarItem(
                            //   icon: Icons.monetization_on,
                            //   label: 'Cash Counter',
                            // ),
                            SideNavigationBarItem(
                              icon: Icons.receipt_long,
                              label: 'Transactions',
                            ),
                            SideNavigationBarItem(
                              icon: Icons.replay,
                              label: 'Returns',
                            ),
                            SideNavigationBarItem(
                              icon: Icons.settings,
                              label: 'Settings',
                            ),
                          ],
                          onTap: (index) {
                            setState(() {
                              selectedIndex = index;
                            });
                          },
                          theme: SideNavigationBarTheme(
                            backgroundColor: appBgColor,
                            togglerTheme: const SideNavigationBarTogglerTheme(
                                expandIconColor: appRed,
                                shrinkIconColor: appWhite),
                            itemTheme: SideNavigationBarItemTheme(
                                selectedItemColor: appRed),
                            dividerTheme: const SideNavigationBarDividerTheme(
                                showHeaderDivider: true,
                                showMainDivider: false,
                                showFooterDivider: false),
                          ),
                        ),
                        Expanded(
                          child: views.elementAt(selectedIndex),
                        ),
                      ],
                    )),
        );
      },
    );
  }
}
