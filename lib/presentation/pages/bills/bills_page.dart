

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_event.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_state.dart';
import 'package:legacy_workshop/presentation/pages/bills/bills_tab_view_page.dart';
import 'package:legacy_workshop/presentation/widgets/primary_card.dart';
import 'package:legacy_workshop/utils/snackbars.dart';
import 'package:uuid/uuid.dart';

class BillsPage extends StatefulWidget {
  const BillsPage({super.key});

  @override
  State<BillsPage> createState() => _BillsPageState();
}

class _BillsPageState extends State<BillsPage> {
  late BillsBloc _billsBloc;
  var uuid = const Uuid();
  List<Bill> _bills = [];
  List<Widget> _tabs = [];
  List<Widget> _tabView = [];
  bool _isSaveLoading = false;
  bool _isLoading = false;
  @override
  void initState() {
    _billsBloc = BlocProvider.of<BillsBloc>(context);
    _billsBloc.add(InitialiseBillsEvent());
    _billsBloc.add(ChangeSelectedBillIndex(index: 0));

    super.initState();
  }

  _generateTabs() {
    _tabs = List.generate(
      _bills.length,
      (index) {
        if (index == _bills.length) {
          return GestureDetector(
            onTap: () {
              _billsBloc.add(
                AddNewBillsEvent(),
              );
            },
            child: const Tab(
              child: Icon(Icons.add, color: primaryColor),
            ),
          );
        }

        return Tab(
            icon: Text(
          "Bill ${(index + 1).toString()}",
          style: const TextStyle(color: primaryColor),
        ));
      },
    );
    setState(() {});
  }

  _generateTabView() {
    _tabView = List.generate(
      _bills.length,
      (index) {
        if (index == _bills.length) {
          return TextButton(
              onPressed: () {
                _billsBloc.add(
                  AddNewBillsEvent(),
                );
              },
              child: const Text(
                'Add New Bill',
                style: TextStyle(color: primaryColor),
              ));
        }
        return BillsTabPage(
          bill: _bills[index],
        );
      },
    );
    setState(() {});
  }

  void _billsListener(BuildContext context, BillsState state) {
    if (state is NewBillAddedState) {
      _bills = state.bills;
      _generateTabs();
      _generateTabView();
    }
    if (state is BillIndexChangedState) {}
    if (state is BillsSavingLoadingState) {
      _isSaveLoading = state.isLoading;
    }

    if (state is BillsErrorState) {
      SnackBarHelper.showErrorDynamic(context, state.message, state.error);
    }
    if (state is BillClearedState) {
      _bills = _billsBloc.bills;
      _generateTabs();
      _generateTabView();
    }
    if (state is BillsInitialisedState) {
      _bills = state.bills;

      _generateTabs();
      _generateTabView();
      _isLoading = false;
    }
    if (state is BillsLoadingState) {
      _isLoading = state.isLoading;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BillsBloc, BillsState>(
      listener: _billsListener,
      bloc: _billsBloc,
      builder: (context, state) {
        return _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Row(
                children: [
                  Expanded(
                    child: DefaultTabController(
                      length: _bills.length,
                      child: Scaffold(
                        backgroundColor: secondaryColor,
                        appBar: AppBar(
                          backgroundColor: secondaryColor,
                          elevation: 0,
                          title: const Text(
                            AppStrings.bills,
                            style: TextStyle(
                              color: primaryColor,
                            ),
                          ),
                          bottom: TabBar(
                            tabs: _tabs,
                            onTap: (index) {
                              _billsBloc
                                  .add(ChangeSelectedBillIndex(index: index));
                            },
                            padding: const EdgeInsets.all(0),
                          ),
                        ),
                        body: SafeArea(
                          child: TabBarView(
                            children: _tabView,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: MediaQuery.of(context).size.width * 0.1,
                    color: secondaryColor,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () async {
                            _billsBloc.add(
                              AddNewBillsEvent(),
                            );
                          },
                          child: const PrimaryCard(
                            height: 100,
                            width: 100,
                            color: secondaryColor4,
                            child: Text(
                              'Add Bill',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        GestureDetector(
                          onTap: () {
                            showDialog<void>(
                              context: context,
                              barrierDismissible: false,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  title: Text(AppMessages.clearBillMessages[0]),
                                  content: SingleChildScrollView(
                                    child: ListBody(
                                      children: <Widget>[
                                        Text(AppMessages.clearBillMessages[1]),
                                        Text(AppMessages.clearBillMessages[2]),
                                      ],
                                    ),
                                  ),
                                  actions: <Widget>[
                                    TextButton(
                                      child: const Text(
                                        AppStrings.cancel,
                                        style:
                                            TextStyle(color: secondaryColor1),
                                      ),
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                      },
                                    ),
                                    TextButton(
                                      child: const Text(
                                        AppStrings.clear,
                                        style:
                                            TextStyle(color: secondaryColor2),
                                      ),
                                      onPressed: () {
                                        _billsBloc.add(ClearBillEvent());
                                        Navigator.of(context).pop();
                                      },
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                          child: const PrimaryCard(
                            height: 100,
                            width: 100,
                            color: secondaryColor2,
                            child: Text(
                              AppStrings.clear,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        GestureDetector(
                          onTap: () {
                            _billsBloc.add(SaveBillEvent());
                          },
                          child: PrimaryCard(
                            height: 100,
                            width: 100,
                            color: secondaryColor1,
                            child: _isSaveLoading
                                ? const Center(
                                    child: CircularProgressIndicator())
                                : const Text(
                                    'Save',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        GestureDetector(
                          onTap: () async {},
                          child: const PrimaryCard(
                            height: 100,
                            width: 100,
                            color: secondaryColor3,
                            child: Text(
                              'Print',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ],
              );
      },
    );
  }
}
