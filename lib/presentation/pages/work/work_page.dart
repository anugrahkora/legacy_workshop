import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';

class WorkPage extends StatefulWidget {
  const WorkPage({super.key});

  @override
  State<WorkPage> createState() => _WorkPageState();
}

class _WorkPageState extends State<WorkPage> {
  @override
  Widget build(BuildContext context) {
   return const Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
          child: Column(
        children: [],
      )),
    );
  }
}