import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/theme/app_theme.dart';
import 'main_screen.dart';
import 'core/services/pos_sdk_service.dart';
import 'features/settings/logic/bluetooth_cubit.dart';
import 'features/payment/logic/payment_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  await dotenv.load(fileName: ".env");
  
  // Initialize the POS SDK Service
  final posService = PosSdkService();
  await posService.init();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => BluetoothCubit()),
        BlocProvider(create: (context) => PaymentCubit()),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'M-POS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const MainScreen(),
    );
  }
}
