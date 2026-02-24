import 'package:flutter/material.dart';
import 'package:medical_inventory/models/customer.dart';
import 'package:medical_inventory/models/delegate.dart';
import 'package:medical_inventory/widgets/invoices/dialogs/new_invoice/select_delegate_dialog.dart';
import 'package:medical_inventory/widgets/invoices/dialogs/select_customer_dialog.dart';

class SelectActors extends StatefulWidget {
  const SelectActors({
    super.key,
    required this.onContinue,
    required this.onBack,
    this.initailCustomer,
    this.initialDelegate,
  });
  final void Function(Customer customer, Delegate delegate) onContinue;
  final Delegate? initialDelegate;
  final Customer? initailCustomer;
  final void Function() onBack;
  @override
  State<SelectActors> createState() => _SelectActorsState();
}

class _SelectActorsState extends State<SelectActors> {
  Delegate? _delegate;
  Customer? _customer;
  @override
  void initState() {
    super.initState();
    _customer = widget.initailCustomer; 
    _delegate = widget.initialDelegate;
  }
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(30),
      child: Column(
        children: [
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: _showSelectCustomerDialog,
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(color: const Color.fromARGB(255, 210, 209, 209), blurRadius: 10),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("👨🏻‍⚕️"),
                      SizedBox(width: 10),
                      Text("العميل : ${_getCustomerName()}"),
                      SizedBox(width: 10),
                      Icon(Icons.arrow_forward_ios, size: 14),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 30),
              _customer == null
                  ? SizedBox()
                  : Text(
                    "الديون المتبقية على العميل :  ${_customer!.totalLoan}",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
            ],
          ),
          SizedBox(height: 50),
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: _showSelectDelegateDialog,
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(color: const Color.fromARGB(255, 210, 209, 209), blurRadius: 10),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("👨🏻‍🔬"),
                      SizedBox(width: 10),
                      Text("المندوب : ${_delegate == null ? "اختر المندوب" : _delegate!.name}"),
                      SizedBox(width: 10),
                      Icon(Icons.arrow_forward_ios, size: 14),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 50),
          Row(
            children: [
              ElevatedButton(
                style: ButtonStyle(
                  shape: WidgetStatePropertyAll(
                    ContinuousRectangleBorder(borderRadius: BorderRadius.circular(5)),
                  ),
                  padding: WidgetStatePropertyAll(
                    EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  ),
                  shadowColor: WidgetStatePropertyAll(Colors.transparent),
                  iconColor: WidgetStateMapper({WidgetState.any: Colors.white}),
                  backgroundColor: WidgetStateMapper({WidgetState.any: Colors.transparent}),
                ),
                onPressed: widget.onBack,
                child: Text(
                  "عودة",
                  style: TextStyle(color: const Color.fromARGB(255, 114, 114, 114)),
                ),
              ),
              SizedBox(width: 10),
              ElevatedButton(
                style: ButtonStyle(
                  shape: WidgetStatePropertyAll(
                    ContinuousRectangleBorder(borderRadius: BorderRadius.circular(5)),
                  ),
                  padding: WidgetStatePropertyAll(
                    EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  ),
                  iconColor: WidgetStateMapper({WidgetState.any: Colors.white}),
                  backgroundColor: WidgetStateMapper({
                    WidgetState.disabled: Colors.grey,
                    WidgetState.hovered: Colors.blue.withAlpha(200),
                    WidgetState.any: Colors.blue,
                  }),
                ),
                onPressed:
                    _customer == null || _delegate == null
                        ? null
                        : () {
                          widget.onContinue(_customer!, _delegate!);
                        },
                child: Text("متابعة", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showSelectCustomerDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return SelectCustomerDialog(
          canSelectNull: false,
          onSelect: (customerData) {
            _customer = customerData;
            Navigator.pop(context);
            setState(() {});
          },
        );
      },
    );
  }

  String _getCustomerName() {
    String customerName = "أختر عميل";
    if (_customer != null) {
      if (_customer!.rule == 1) {
        customerName = _customer!.name!;
      } else {
        customerName = _customer!.doctorName ?? _customer!.name!;
      }
    }

    return customerName;
  }

  void _showSelectDelegateDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return SelectDelegateDialog(
          onSelect: (delegate) {
            _delegate = delegate;
            Navigator.pop(context);
            setState(() {});
          },
        );
      },
    );
  }
}
