import 'package:flutter/material.dart';
import 'package:medical_inventory/close_dialog_buttom.dart';
import 'package:medical_inventory/database/warehouse_inventory_controller.dart';
import 'package:medical_inventory/widgets/warehouse_inventory/warehose_line_chart.dart';
import 'package:medical_inventory/widgets/warehouse_inventory/warehouse_container.dart';

class WarehoseInventoryDialog extends StatefulWidget {
  const WarehoseInventoryDialog({super.key, this.start, this.end});
  final DateTime? start;
  final DateTime? end;
  @override
  State<WarehoseInventoryDialog> createState() => _WarehoseInventoryDialogState();
}

class _WarehoseInventoryDialogState extends State<WarehoseInventoryDialog> {
  final WarehouseInventoryController _warehouseInventoryController = WarehouseInventoryController();
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.all(30),
          child: Column(
            children: [
              CloseDialogButtom(),
              SizedBox(height: 30),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 1740) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        WarehouseContainer(
                          title: 'مجموع الارباح',
                          future: _warehouseInventoryController.getProfits(
                            end: widget.end,
                            start: widget.start,
                          ),
                          icon: Icons.ssid_chart_sharp,
                          textColor: Colors.green,
                          iconColor: Colors.blueGrey,
                        ),
                        WarehouseContainer(
                          title: 'مجموع صافي الارباح',
                          future: _warehouseInventoryController.getGrandProfits(
                            end: widget.end,
                            start: widget.start,
                          ),
                          icon: Icons.moving_sharp,
                          textColor: Colors.teal,
                          iconColor: Colors.blueGrey,
                        ),
                        WarehouseContainer(
                          title: 'مجموع المشتريات',
                          future: _warehouseInventoryController.getTotalPurchases(
                            end: widget.end,
                            start: widget.start,
                          ),
                          icon: Icons.shopping_cart_outlined,
                          textColor: Colors.orange,
                          iconColor: Colors.blueGrey,
                        ),
                        WarehouseContainer(
                          title: 'مجموع الدفعات للموردين',
                          future: _warehouseInventoryController.getTotalSuppliersPayments(
                            end: widget.end,
                            start: widget.start,
                          ),
                          icon: Icons.shopping_cart_checkout_rounded,
                          textColor: Colors.deepOrangeAccent,
                          iconColor: Colors.blueGrey,
                        ),
                        WarehouseContainer(
                          title: 'مجموع الدفعات للمندوبين',
                          future: _warehouseInventoryController.getTotalDelegatePayments(
                            end: widget.end,
                            start: widget.start,
                          ),
                          icon: Icons.groups,
                          textColor: Colors.yellow[700]!,
                          iconColor: Colors.blueGrey,
                        ),
                        WarehouseContainer(
                          title: 'مجموع المصاريف',
                          future: _warehouseInventoryController.getTotalCostsPayments(
                            end: widget.end,
                            start: widget.start,
                          ),
                          icon: Icons.paid_rounded,
                          textColor: Colors.red,
                          iconColor: Colors.blueGrey,
                        ),
                        WarehouseContainer(
                          title: 'مجموع سحب المدير',
                          future: _warehouseInventoryController.getTotalAdminWithdraw(
                            end: widget.end,
                            start: widget.start,
                          ),
                          icon: Icons.person,
                          textColor: Colors.lightBlue,
                          iconColor: Colors.blueGrey,
                        ),
                        WarehouseContainer(
                          title: 'صافي الربح بدون المصاريف',
                          future: getGrandProfitsWithoutCosts(),
                          icon: Icons.person,
                          textColor: Colors.deepPurple,
                          iconColor: Colors.blueGrey,
                        ),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            WarehouseContainer(
                              title: 'مجموع الارباح',
                              future: _warehouseInventoryController.getProfits(
                                end: widget.end,
                                start: widget.start,
                              ),
                              icon: Icons.ssid_chart_sharp,
                              textColor: Colors.green,
                              iconColor: Colors.blueGrey,
                            ),
                            WarehouseContainer(
                              title: 'مجموع صافي الارباح',
                              future: _warehouseInventoryController.getGrandProfits(
                                end: widget.end,
                                start: widget.start,
                              ),
                              icon: Icons.moving_sharp,
                              textColor: Colors.teal,
                              iconColor: Colors.blueGrey,
                            ),
                            WarehouseContainer(
                              title: 'مجموع المشتريات',
                              future: _warehouseInventoryController.getTotalPurchases(
                                end: widget.end,
                                start: widget.start,
                              ),
                              icon: Icons.shopping_cart_outlined,
                              textColor: Colors.orange,
                              iconColor: Colors.blueGrey,
                            ),
                            WarehouseContainer(
                              title: 'مجموع الدفعات للموردين',
                              future: _warehouseInventoryController.getTotalSuppliersPayments(
                                end: widget.end,
                                start: widget.start,
                              ),
                              icon: Icons.shopping_cart_checkout_rounded,
                              textColor: Colors.deepOrangeAccent,
                              iconColor: Colors.blueGrey,
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            WarehouseContainer(
                              title: 'مجموع الدفعات للمندوبين',
                              future: _warehouseInventoryController.getTotalDelegatePayments(
                                end: widget.end,
                                start: widget.start,
                              ),
                              icon: Icons.groups,
                              textColor: Colors.yellow[700]!,
                              iconColor: Colors.blueGrey,
                            ),
                            WarehouseContainer(
                              title: 'مجموع المصاريف',
                              future: _warehouseInventoryController.getTotalCostsPayments(
                                end: widget.end,
                                start: widget.start,
                              ),
                              icon: Icons.paid_rounded,
                              textColor: Colors.red,
                              iconColor: Colors.blueGrey,
                            ),
                            WarehouseContainer(
                              title: 'مجموع سحب المدير',
                              future: _warehouseInventoryController.getTotalAdminWithdraw(
                                end: widget.end,
                                start: widget.start,
                              ),
                              icon: Icons.person,
                              textColor: Colors.lightBlue,
                              iconColor: Colors.blueGrey,
                            ),
                            WarehouseContainer(
                              title: 'صافي الربح بدون المصاريف',
                              future: getGrandProfitsWithoutCosts(),
                              icon: Icons.person,
                              textColor: Colors.deepPurple,
                              iconColor: Colors.blueGrey,
                            ),
                          ],
                        ),
                      ],
                    );
                  }
                },
              ),
              SizedBox(height: 40),
              WarehoseLineChart(
                future: _warehouseInventoryController.getProfitsAndGrandProfitsLog(
                  start: widget.start,
                  end: widget.end,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<double> getGrandProfitsWithoutCosts() async {
    return await _warehouseInventoryController.getGrandProfits(
          end: widget.end,
          start: widget.start,
        ) -
        await _warehouseInventoryController.getTotalCostsPayments(
          end: widget.end,
          start: widget.start,
        );
  }
}
