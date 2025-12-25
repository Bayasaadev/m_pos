import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'features/info/info_screen.dart';
import 'features/payment/payment_screen.dart';
import 'features/history/history_screen.dart';
import 'features/settings/settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 1;

  final List<Widget> _screens = const [
    InfoScreen(),
    PaymentScreen(),
    HistoryScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: [
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              'assets/icons/ic_m.svg',
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(
                _selectedIndex == 0 ? Colors.white : Colors.grey,
                BlendMode.srcIn,
              ),
            ),
            label: 'М пос',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.credit_card),
            label: 'Төлбөр',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Түүх',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Тохиргоо',
          ),
        ],
      ),
    );
  }
}

