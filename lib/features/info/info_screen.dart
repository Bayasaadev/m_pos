import 'package:flutter/material.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 0, // Removes the title space to elevate tabs
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Танилцуулга'),
              Tab(text: 'Заавар'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            Center(child: Text('Танилцуулга (About)')),
            Center(child: Text('Заавар (Manual)')),
          ],
        ),
      ),
    );
  }
}

