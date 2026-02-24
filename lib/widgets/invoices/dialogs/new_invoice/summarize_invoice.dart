import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/models/customer.dart';
import 'package:medical_inventory/models/delegate.dart';
import 'package:medical_inventory/models/invoice_discount.dart';
import 'package:medical_inventory/models/invoice_item.dart';
import 'package:medical_inventory/widgets/invoices/dialogs/new_invoice/add_discount_dialog.dart';

class SummarizeInvoice extends StatefulWidget {
  const SummarizeInvoice({
    super.key,
    required this.delegateData,
    required this.customerData,
    required this.invoiceItems,
    required this.onConfierm,
    required this.onBack,
    this.initalInvoiceDiscount, 
    this.initialDate,
  });
  final Delegate? delegateData;
  final Customer? customerData;
  final List<InvoiceItem> invoiceItems;
  final void Function(List<InvoiceDiscount> invoiceDiscounts, String? note, DateTime date)
  onConfierm;
  final void Function() onBack;
  final List<InvoiceDiscount>? initalInvoiceDiscount;
  final DateTime? initialDate;
  @override
  State<SummarizeInvoice> createState() => _SummarizeInvoiceState();
}

class _SummarizeInvoiceState extends State<SummarizeInvoice> {
  DateTime _date = DateTime.now();
  final List<InvoiceDiscount> _invoiceDiscountslist = [];
  String? _note;
  @override
  void initState() {
    super.initState();
    if(widget.initalInvoiceDiscount != null){
      _invoiceDiscountslist.addAll(widget.initalInvoiceDiscount!);
    }

    if(widget.initialDate != null){
      _date = widget.initialDate!;
    }
  }
  @override
  Widget build(BuildContext context) {
    if (widget.customerData == null || widget.delegateData == null) {
      return SizedBox();
    }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.02),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        height: 100,
                        width: 100,
                        child: SvgPicture.asset("assets/svg/invoice-svgrepo-com.svg"),
                      ),
                      SizedBox(
                        height: 100,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "فاتورة جديدة",
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            Text("المندوب : ", style: TextStyle(fontWeight: FontWeight.bold)),
                            Text(widget.delegateData!.name),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(
                height: 100,
                child: Column(
                  children: [
                    Text("تمت بتاريخ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    TextButton(
                      onPressed: _showDateSelector,
                      child: Text(
                        DateFormat('d/M/yyyy').format(_date),
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 75),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("العميل : ", style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(_getCustomerName()),
                  Text("المنطقة : ${widget.customerData!.addressName}"),
                  Text("الديون السابقة : ${widget.customerData!.totalLoan}"),
                ],
              ),
            ],
          ),
          SizedBox(height: 75),
          Row(
            children: [
              _tableHeader("وصف الصنف", flex: 2),
              _tableHeader("سعر راس المال", flex: 1),
              _tableHeader("العدد", flex: 1),
              _tableHeader("سعر القطعة", flex: 1),
              _tableHeader("المجموع", flex: 1),
            ],
          ),
          Divider(color: Colors.black),
          Column(
            children: List.generate(widget.invoiceItems.length, (index) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Row(
                      children: [
                        _tableItem(widget.invoiceItems[index].item.name, flex: 2),
                        _tableItem("${widget.invoiceItems[index].capitalCost}", flex: 1),
                        _tableItem("${widget.invoiceItems[index].quantity}", flex: 1),
                        _tableItem("${widget.invoiceItems[index].itemPrice}", flex: 1),
                        _tableItem(
                          "${widget.invoiceItems[index].itemPrice * widget.invoiceItems[index].quantity}",
                          flex: 1,
                        ),
                      ],
                    ),
                  ),
                  (index == (widget.invoiceItems.length - 1))
                      ? SizedBox()
                      : Divider(thickness: 0.2, color: Colors.black),
                ],
              );
            }),
          ),
          SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                flex: 4,
                child: Column(
                  children: [
                    Text("المجموع النهائي", style: TextStyle(fontSize: 20)),
                    SizedBox(height: 30),
                    Text(
                      _getFinalCost().toStringAsFixed(2),
                      style: TextStyle(fontSize: 20, color: Colors.green),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Center(
                            child: Text("المجموع", style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              _getCost().toString(),
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Divider(),
                    Row(
                      children: [
                        Expanded(
                          child: Center(
                            child: Text("الحسومات", style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: TextButton(
                              onPressed: _addDiscountDialog,
                              child: Text("إضافة", style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    ...List.generate(_invoiceDiscountslist.length, (index) {
                      return _discountItem(
                        _invoiceDiscountslist[index].amount,
                        _invoiceDiscountslist[index].note,
                        index,
                      );
                    }),
                    Divider(),
                    Row(
                      children: [
                        Expanded(
                          child: Center(
                            child: Text(
                              "نسبة المندوب (${widget.delegateData!.profitRatio}%)",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              "-${_getDelegateBrofits().toStringAsFixed(2)}",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Center(
                            child: Text(
                              "تكلفة راس المال",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              "-${_getTotalCapital().toStringAsFixed(2)}",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Divider(),
                    Row(
                      children: [
                        Expanded(
                          child: Center(
                            child: Text(
                              "صافي الارباح",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              _getGrandBrofits().toStringAsFixed(2),
                              style: TextStyle(color: _getGrandBrofits() > 0 ? Colors.teal : Colors.red , fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 75),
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
                onPressed: () {
                  widget.onConfierm(_invoiceDiscountslist, _note, _date);
                },
                child: Text("تأكيد و حفظ", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getCustomerName() {
    if (widget.customerData!.rule == 1) {
      return "فاتورة للصيدلية : ${widget.customerData!.name}";
    } else {
      if (widget.customerData!.doctorName != null) {
        return "فاتورة للدكتور : ${widget.customerData!.doctorName}";
      } else {
        return "فاتورة للعيادة : ${widget.customerData!.name}";
      }
    }
  }

  void _showDateSelector() async {
    DateTime? newDate = await showDatePicker(
      context: context,
      firstDate: DateTime(2025),
      lastDate: DateTime(2100),
      initialDate: _date,
    );
    if (newDate != null) {
      _date = newDate;
      setState(() {});
    }
  }

  Widget _tableHeader(String title, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Center(
        child: Text(title, style: TextStyle(color: const Color.fromARGB(255, 96, 96, 96))),
      ),
    );
  }

  Widget _tableItem(String content, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Center(child: Text(content, style: TextStyle(color: Colors.black))),
    );
  }

  Widget _discountItem(double amount, String? note, int index) {
    double dicountRatio = amount * 100 / _getCost();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Stack(
        children: [
          Row(
            children: [
              Expanded(
                child: Center(
                  child: Text(
                    note == null
                        ? "حسم (${dicountRatio.toStringAsFixed(2)}%)"
                        : "$note (${dicountRatio.toStringAsFixed(2)}%)",
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text("-${amount.toString()}", style: TextStyle(color: Colors.red)),
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(
                height: 20,
                width: 20,
                child: FittedBox(
                  fit: BoxFit.fill,
                  child: IconButton(
                    tooltip: "إزالة الحسم",
                    onPressed: () {
                      _invoiceDiscountslist.removeAt(index);
                      setState(() {});
                    },
                    icon: Icon(Icons.close),
                    iconSize: 16,
                    style: ButtonStyle(
                      backgroundColor: WidgetStateMapper({
                        WidgetState.hovered: Colors.transparent,
                        WidgetState.any: Colors.redAccent,
                      }),
                      iconColor: WidgetStateMapper({
                        WidgetState.hovered: Colors.redAccent,
                        WidgetState.any: Colors.white,
                      }),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  double _getCost() {
    double cost = 0;

    for (var element in widget.invoiceItems) {
      cost += (element.itemPrice * element.quantity);
    }
    return cost;
  }

  double _getFinalCost() {
    double finalCost = _getCost();
    for (var element in _invoiceDiscountslist) {
      finalCost -= element.amount;
    }
    return finalCost;
  }

  void _addDiscountDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AddDiscountDialog(
          onAdd: (invoiceDiscount) {
            _invoiceDiscountslist.add(invoiceDiscount);
            Navigator.pop(context);
            setState(() {});
          },
          cost: _getCost(),
        );
      },
    );
  }

  double _getTotalCapital() {
    double totalCapital = 0;
    for (var element in widget.invoiceItems) {
      totalCapital += (element.quantity * element.capitalCost);
    }
    return totalCapital;
  }

  double _getDelegateBrofits() {
    return _getFinalCost() * widget.delegateData!.profitRatio * 0.01;
  }

  double _getGrandBrofits(){
    return _getFinalCost() - _getDelegateBrofits() - _getTotalCapital();
  }
}
