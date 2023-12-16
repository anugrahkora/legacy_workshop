import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/presentation/widgets/tile_widget.dart';
import 'package:legacy_workshop/routes/app_routes.dart';
import 'package:legacy_workshop/utils/app_icons.dart';
import 'package:legacy_workshop/utils/navigation_helper.dart';

class DashboadPage extends StatefulWidget {
  const DashboadPage({super.key});

  @override
  State<DashboadPage> createState() => _DashboadPageState();
}

class _DashboadPageState extends State<DashboadPage> {
  @override
  Widget build(BuildContext context) {
    return Container(
        padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
        color: bgColor,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TileWidget(
                  assetName: AppIcons.employeeIcon,
                  label: 'Employees',
                  onTap: () {
                    context.pushNamed(AppRoutes.employee);
                  },
                ),
                TileWidget(
                  assetName: AppIcons.partsIcon,
                  label: 'Parts',
                  onTap: () {},
                ),
                TileWidget(
                  assetName: AppIcons.stockIcon,
                  label: 'Stock',
                  onTap: () {},
                ),
                TileWidget(
                  assetName: AppIcons.workIcon,
                  label: 'Work',
                  onTap: () {},
                ),
                TileWidget(
                  assetName: AppIcons.customerIcon,
                  label: 'Customer',
                  onTap: () {},
                ),
              ],
            )
          ],
        ),
      );
  }
}