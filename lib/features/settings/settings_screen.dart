import 'package:flutter/material.dart';
import 'widgets/connection_view.dart';
import 'widgets/device_info_view.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 0, // Removes the title space to elevate tabs
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Холболт'),
              Tab(text: 'Төхөөрөмж'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            ConnectionView(),
            DeviceInfoView(),
          ],
        ),
      ),
    );
  }
}

