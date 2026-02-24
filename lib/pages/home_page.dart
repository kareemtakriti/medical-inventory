import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/side_navigation_bar_cubit.dart';
import 'package:medical_inventory/pages/address_page.dart';
import 'package:medical_inventory/pages/box_page.dart';
import 'package:medical_inventory/pages/data_analysis_page.dart';
import 'package:medical_inventory/pages/delegates_page.dart';
import 'package:medical_inventory/pages/doctors_page.dart';
import 'package:medical_inventory/pages/invoices_page.dart';
import 'package:medical_inventory/pages/items_page.dart';
import 'package:medical_inventory/pages/pharmacies_page.dart';
import 'package:medical_inventory/pages/purchases_page.dart';
import 'package:medical_inventory/pages/suppliers_page.dart';
import 'package:medical_inventory/widgets/side_bar/side_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            SizedBox(
              width: 200,
              height: MediaQuery.of(context).size.height,
              child: Container(
                width: double.infinity,
                color: Colors.white,
                margin: EdgeInsets.only(right: 3),
                child: SideBar(),
              ),
            ),
            Expanded(
              child: BlocBuilder<SideNavigationBarCubit, SideNavigationBarState>(
                builder: (context, state) {
                  switch (state) {
                    case NewInvoiceState():
                      return Center(child: const Text(' صفحة فاتورة جديدة '),);
                    case DataAnalysisState():
                      return DataAnalysisPage();
                    case InvoicesState():
                      return InvoicesPage();
                    case DelegatesState():
                      return DelegatesPage();
                    case PharmacysState():
                      return PharmaciesPage();
                    case DoctorsState():
                      return DoctorsPage();
                    case SuppliersState():
                      return SuppliersPage();
                    case PurchasesState():
                      return PurchasesPage();
                    case ItemsState():
                      return ItemsPage();
                    case BoxState():
                      return BoxPage();
                    case LocationsState():
                      return Center(child: AddressPage(),);
                    case SettingsState():
                      return Center(child: const Text(' صفحة الاعدادات '),);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
