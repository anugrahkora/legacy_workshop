import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/domain/entities/sales_data.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_event.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_state.dart';
import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/routes/app_routes.dart';
import 'package:legacy_workshop/utils/navigation_helper.dart';
import 'package:legacy_workshop/utils/snackbars.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class DashboadPage extends StatefulWidget {
  const DashboadPage({super.key});

  @override
  State<DashboadPage> createState() => _DashboadPageState();
}

class _DashboadPageState extends State<DashboadPage> {
  late DashBoardBloc _dashBoardBloc;

  Item? _selectedItem;
  bool _isLoading = false;
  List<Item> _itemList = [];
  List<Item> _itemFilteredList = [];
  int _lowStockLimit = 10;
  int _lowStockItemCount = 0;
  double _stockValue = 0;
  double _cashInHand = 0;
  List<Bill> _transactions = [];
  final List<SalesData> chartData = [
    SalesData(35, DateTime(2010)),
    SalesData(31, DateTime(2010)),
    SalesData(53, DateTime(2010)),
    SalesData(65, DateTime(2010)),
    SalesData(12, DateTime(2010)),
  ];

  List<Color> gradientColors = [
    Colors.cyan,
    Colors.blue,
  ];

  bool showAvg = false;

  @override
  void initState() {
    _dashBoardBloc = BlocProvider.of<DashBoardBloc>(context);
    _dashBoardBloc.add(FetchPartsListEvent());
    _dashBoardBloc.add(FetchTransactionsListEvent());

    super.initState();
  }

  void _updateLowStockLimit(int val) {
    _lowStockLimit = val;
    setState(() {});
  }

  int _getLowStockItemsCount(List<Item> items) {
    int res = 0;
    for (var item in items) {
      if (item.stock == null) {
        res = res + 1;
      } else if (item.stock != null && item.stock! < _lowStockLimit) {
        res = res + 1;
      }
    }
    return res;
  }

  double _getStockValue(List<Item> items) {
    double res = 0;
    for (var item in items) {
      if (item.stock != null && item.mop != null) {
        final qty = item.stock!;
        final price = double.tryParse(item.mop!) ?? 0;

        res = res + (qty * price);
      }
    }
    return res;
  }

  double _getCashInHand(List<Bill> bills) {
    double res = 0;
    for (var bill in bills) {
      if (bill.transactionCompleted && bill.grandTotal != null) {
        final amount = double.tryParse(bill.grandTotal!) ?? 0;

        res = res + amount;
      }
    }
    return res;
  }

  void _dashBoardListener(BuildContext context, DashBoardState state) {
    if (state is PartsListFetchedState) {
      _itemList = state.parts;
      _itemFilteredList = _itemList;
      _lowStockItemCount = _getLowStockItemsCount(_itemList);
      _stockValue = _getStockValue(_itemList);
    }
    if (state is DashBoardLoadingState) {
      _isLoading = state.isLoading;
    }

    if (state is DashBoardErrorState) {
      SnackBarHelper.showError(context, state.message);
    }
    if (state is TransactionsFetchedState) {
      _transactions = state.bills;
      _cashInHand = _getCashInHand(_transactions);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text(
          'Dashboard',
          style: TextStyle(
            color: primaryColor,
          ),
        ),
      ),
      backgroundColor: bgColor,
      body: BlocConsumer<DashBoardBloc, DashBoardState>(
        listener: _dashBoardListener,
        builder: (context, state) {
          return SafeArea(
              child: Visibility(
            visible: !_isLoading,
            replacement: const CircularProgressIndicator(),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildItemQuantity(),
                      _buildLowStockItem(),
                      _buildStockValue(),
                      _buildCashInHand(),
                    ],
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  // CardWidget(
                  //     child: SfCartesianChart(
                  //         primaryXAxis:  DateTimeAxis(),
                  //         series: <CartesianSeries>[

                  //       LineSeries<DateTime, DateTime>(
                  //           dataSource: chartData,
                  //           xValueMapper: (SalesData sales, _) => sales.year,
                  //           yValueMapper: (SalesData sales, _) => sales.sales)
                  //     ]))
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.6,
                    child: CardWidget(
                      child: Stack(
                        children: <Widget>[
                          AspectRatio(
                            aspectRatio: 16 / 9,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                right: 18,
                                left: 12,
                                top: 24,
                                bottom: 12,
                              ),
                              child: LineChart(
                                showAvg ? avgData() : mainData(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        showAvg = !showAvg;
                      });
                    },
                    child: const Text(
                      'Show Average',
                      style: TextStyle(
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ));
        },
      ),
    );
  }

  Widget bottomTitleWidgets(double value, TitleMeta meta) {
    const style = TextStyle(
      fontSize: 16,
    );
    Widget text;
    switch (value.toInt()) {
      case 2:
        text = const Text('MAR', style: style);
        break;
      case 5:
        text = const Text('JUN', style: style);
        break;
      case 8:
        text = const Text('SEP', style: style);
        break;
      default:
        text = const Text('', style: style);
        break;
    }

    return SideTitleWidget(
      axisSide: meta.axisSide,
      child: text,
    );
  }

  Widget leftTitleWidgets(double value, TitleMeta meta) {
    const style = TextStyle(
      fontSize: 15,
    );
    String text;
    switch (value.toInt()) {
      case 1:
        text = '10K';
        break;
      case 3:
        text = '30k';
        break;
      case 5:
        text = '50k';
        break;
      default:
        return Container();
    }

    return Text(text, style: style, textAlign: TextAlign.left);
  }

  LineChartData mainData() {
    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: true,
        horizontalInterval: 1,
        verticalInterval: 1,
        getDrawingHorizontalLine: (value) {
          return const FlLine(
            color: Colors.white10,
            strokeWidth: 1,
          );
        },
        getDrawingVerticalLine: (value) {
          return const FlLine(
            color: Colors.white10,
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: 1,
            getTitlesWidget: bottomTitleWidgets,
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            getTitlesWidget: leftTitleWidgets,
            reservedSize: 42,
          ),
        ),
      ),
      borderData: FlBorderData(
        show: false,
        border: Border.all(color: const Color(0xff37434d)),
      ),
      minX: 0,
      maxX: 11,
      minY: 0,
      maxY: 6,
      lineBarsData: [
        LineChartBarData(
          spots: const [
            FlSpot(0, 3),
            FlSpot(2.6, 2),
            FlSpot(4.9, 5),
            FlSpot(6.8, 3.1),
            FlSpot(8, 4),
            FlSpot(9.5, 3),
            FlSpot(11, 4),
          ],
          isCurved: true,
          gradient: LinearGradient(
            colors: gradientColors,
          ),
          barWidth: 5,
          isStrokeCapRound: true,
          dotData: const FlDotData(
            show: false,
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: gradientColors
                  .map((color) => color.withOpacity(0.3))
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }

  LineChartData avgData() {
    return LineChartData(
      lineTouchData: const LineTouchData(enabled: false),
      gridData: FlGridData(
        show: true,
        drawHorizontalLine: true,
        verticalInterval: 1,
        horizontalInterval: 1,
        getDrawingVerticalLine: (value) {
          return const FlLine(
            color: Color(0xff37434d),
            strokeWidth: 1,
          );
        },
        getDrawingHorizontalLine: (value) {
          return const FlLine(
            color: Color(0xff37434d),
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            getTitlesWidget: bottomTitleWidgets,
            interval: 1,
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: leftTitleWidgets,
            reservedSize: 42,
            interval: 1,
          ),
        ),
        topTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(color: const Color(0xff37434d)),
      ),
      minX: 0,
      maxX: 11,
      minY: 0,
      maxY: 6,
      lineBarsData: [
        LineChartBarData(
          spots: const [
            FlSpot(0, 3.44),
            FlSpot(2.6, 3.44),
            FlSpot(4.9, 3.44),
            FlSpot(6.8, 3.44),
            FlSpot(8, 3.44),
            FlSpot(9.5, 3.44),
            FlSpot(11, 3.44),
          ],
          isCurved: true,
          gradient: LinearGradient(
            colors: [
              ColorTween(begin: gradientColors[0], end: gradientColors[1])
                  .lerp(0.2)!,
              ColorTween(begin: gradientColors[0], end: gradientColors[1])
                  .lerp(0.2)!,
            ],
          ),
          barWidth: 5,
          isStrokeCapRound: true,
          dotData: const FlDotData(
            show: false,
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                ColorTween(begin: gradientColors[0], end: gradientColors[1])
                    .lerp(0.2)!
                    .withOpacity(0.1),
                ColorTween(begin: gradientColors[0], end: gradientColors[1])
                    .lerp(0.2)!
                    .withOpacity(0.1),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCashInHand() {
    return GestureDetector(
      onTap: () {
        context.pushNamed(AppRoutes.cashCounter);
      },
      child: CardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cash In Hand'),
            Row(
              children: [
                Text(
                  "$currency${_cashInHand.toStringAsFixed(2)}",
                  style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: secondaryColor1),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: greyDark,
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  CardWidget _buildStockValue() {
    return CardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Stock Value'),
          Text(
            "$currency${_stockValue.toStringAsFixed(2)}",
            style: const TextStyle(
                fontSize: 21, fontWeight: FontWeight.bold, color: primaryColor),
          ),
        ],
      ),
    );
  }

  CardWidget _buildLowStockItem() {
    return CardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Text('Items in Low Stock'),
          Text(
            _lowStockItemCount.toString(),
            style: const TextStyle(
                fontSize: 21, fontWeight: FontWeight.bold, color: Colors.red),
          ),
        ],
      ),
    );
  }

  CardWidget _buildItemQuantity() {
    return CardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Text('Total No of items'),
          Text(
            _itemList.length.toString(),
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
