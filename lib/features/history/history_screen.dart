import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 0, // Removes the title space to elevate tabs
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Хуулга'),
              Tab(text: 'Хаалт'),
              Tab(text: 'Тайлан'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            Center(child: Text('Хуулга (Statement)')),
            Center(child: Text('Хаалт (Settlement)')),
            Center(child: Text('Тайлан (Report)')),
          ],
        ),
      ),
    );
  }
}

