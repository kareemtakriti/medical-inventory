import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:medical_inventory/cubit/address_cubit.dart';
import 'package:medical_inventory/cubit/box_cubit.dart';
import 'package:medical_inventory/cubit/delegates_cubit.dart';
import 'package:medical_inventory/cubit/doctors_cubit.dart';
import 'package:medical_inventory/cubit/invoices_cubit.dart';
import 'package:medical_inventory/cubit/items_cubit.dart';
import 'package:medical_inventory/cubit/new_invoice_cubit.dart';
import 'package:medical_inventory/cubit/new_purchase_cubit.dart';
import 'package:medical_inventory/cubit/pharmacies_cubit.dart';
import 'package:medical_inventory/cubit/purchases_cubit.dart';
import 'package:medical_inventory/cubit/side_navigation_bar_cubit.dart';
import 'package:medical_inventory/cubit/suppliers_cubit.dart';
import 'package:medical_inventory/pages/home_page.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:window_manager/window_manager.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  if (Platform.isWindows) {
    WindowManager.instance.setMinimumSize(const Size(1200, 600));
  }
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => SideNavigationBarCubit()),
        BlocProvider(create: (context) => AddressCubit()),
        BlocProvider(create: (context) => PharmaciesCubit()),
        BlocProvider(create: (context) => DoctorsCubit()),
        BlocProvider(create: (context) => SuppliersCubit()),
        BlocProvider(create: (context) => ItemsCubit()),
        BlocProvider(create: (context) => PurchasesCubit()),
        BlocProvider(create: (context) => NewPurchaseCubit()),
        BlocProvider(create: (context) => DelegatesCubit()),
        BlocProvider(create: (context) => InvoicesCubit()),
        BlocProvider(create: (context) => NewInvoiceCubit()),
        BlocProvider(create: (context) => BoxCubit(),)
      ],
      child: MaterialApp(
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: [Locale('ar'), Locale('en')],
        locale: Locale('ar'),
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          switchTheme: SwitchThemeData(
            trackColor: WidgetStateMapper({
              WidgetState.selected: Colors.blue,
              WidgetState.any: Colors.white,
            }),
          ),
          dropdownMenuTheme: DropdownMenuThemeData(
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: const Color.fromARGB(42, 33, 149, 243)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: const Color.fromARGB(174, 33, 149, 243)),
              ),
            ),
          ),
          //scaffoldBackgroundColor: const Color.fromARGB(255, 245, 245, 245),
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
          textTheme: GoogleFonts.notoKufiArabicTextTheme(const TextTheme()),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: const Color.fromARGB(42, 33, 149, 243)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: const Color.fromARGB(174, 33, 149, 243)),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.orange),
            ),
          ),
        ),
        home: const HomePage(),
      ),
    );
  }
}
