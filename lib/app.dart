import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'logic/cubits/category_cubit.dart';
import 'logic/cubits/reports_cubit.dart';
import 'logic/cubits/transaction_cubit.dart';
import 'presentation/screens/main/main_screen.dart';

/// Widget raíz de la aplicación.
class MisGastosApp extends StatelessWidget {
  const MisGastosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => CategoryCubit()..loadCategories(),
        ),
        BlocProvider(
          create: (_) => TransactionCubit()..loadTransactions(),
        ),
        BlocProvider(
          create: (_) => ReportsCubit()..loadReport(),
        ),
      ],
      child: MaterialApp(
        title: 'MisGastos',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const MainScreen(),
      ),
    );
  }
}
