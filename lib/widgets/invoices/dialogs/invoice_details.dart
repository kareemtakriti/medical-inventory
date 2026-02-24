import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/database/invoices_controller.dart';
import 'package:medical_inventory/models/invoice.dart';
import 'package:medical_inventory/models/invoice_item.dart';
import 'package:medical_inventory/widgets/invoices/invoice_payments_list.dart';

class InvoiceDetails extends StatefulWidget {
  const InvoiceDetails({super.key, required this.invoiceData});
  final Invoice invoiceData;
  @override
  State<InvoiceDetails> createState() => _InvoiceDetailsState();
}

class _InvoiceDetailsState extends State<InvoiceDetails> {
  final InvoicesController _invoicesController = InvoicesController();
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.9,
        padding: EdgeInsets.all(50),
        child: SingleChildScrollView(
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
                                  "تفاصيل الفاتورة",
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                Text("المندوب : ", style: TextStyle(fontWeight: FontWeight.bold)),
                                Text(widget.invoiceData.delegate.name),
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
                        Text(
                          "تمت بتاريخ",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          DateFormat('d/M/yyyy').format(widget.invoiceData.date),
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
                      Text("المنطقة : ${widget.invoiceData.customer.addressName}"),
                      Text("الديون السابقة : ${widget.invoiceData.customer.totalLoan}"),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 75),
              Row(
                children: [
                  _tableHeader("وصف الصنف", flex: 2),
                  _tableItem("رأس مال القطعة" , flex: 1),
                  _tableHeader("العدد", flex: 1),
                  _tableHeader("سعر القطعة", flex: 1),
                  _tableHeader("المجموع", flex: 1),
                ],
              ),
              Divider(color: Colors.black),
              FutureBuilder(
                initialData: <InvoiceItem>[],
                future: _invoicesController.getInvoiceItems(widget.invoiceData.id!),
                builder: (context, snapshot) {
                  return Column(
                    children: List.generate(snapshot.data!.length, (index) {
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Row(
                              children: [
                                _tableItem(snapshot.data![index].item.name, flex: 2),
                                _tableItem("${snapshot.data![index].capitalCost}", flex: 1),
                                _tableItem("${snapshot.data![index].quantity}", flex: 1),
                                _tableItem("${snapshot.data![index].itemPrice}", flex: 1),
                                _tableItem(
                                  "${snapshot.data![index].itemPrice * snapshot.data![index].quantity}",
                                  flex: 1,
                                ),
                              ],
                            ),
                          ),
                          (index == (snapshot.data!.length - 1))
                              ? SizedBox()
                              : Divider(thickness: 0.2, color: Colors.black),
                        ],
                      );
                    }),
                  );
                },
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
                          widget.invoiceData.finalPrice.toStringAsFixed(2),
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
                                child: Text(
                                  "المجموع",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Center(
                                child: Text(
                                  (widget.invoiceData.finalPrice + widget.invoiceData.totalDiscount)
                                      .toString(),
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Divider(),
                        FutureBuilder(
                          initialData: [],
                          future: _invoicesController.getInvoiceDiscounts(widget.invoiceData.id!),
                          builder: (context, snapshot) {
                            if (snapshot.data!.isNotEmpty) {
                              return Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Center(
                                          child: Text(
                                            "الحسومات",
                                            style: TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ),
                                      Expanded(child: SizedBox()),
                                    ],
                                  ),
                                  ...List.generate(snapshot.data!.length, (index) {
                                    return _discountItem(
                                      snapshot.data![index].amount,
                                      snapshot.data![index].note,
                                      index,
                                    );
                                  }),
                                  Divider(),
                                ],
                              );
                            } else {
                              return SizedBox();
                            }
                          },
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Center(
                                child: Text(
                                  "نسبة المندوب (${widget.invoiceData.delegate.profitRatio}%)",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Center(
                                child: Text(
                                  "-${widget.invoiceData.delegateProfits.toStringAsFixed(2)}",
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
                                  "-${widget.invoiceData.totalCapital.toStringAsFixed(2)}",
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
                                  widget.invoiceData.grandProfits.toStringAsFixed(2),
                                  style: TextStyle(
                                    color:
                                        widget.invoiceData.grandProfits > 0
                                            ? Colors.teal
                                            : Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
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
              InvoicePaymentsList(data: widget.invoiceData),
            ],
          ),
        ),
      ),
    );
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

  String _getCustomerName() {
    if (widget.invoiceData.customer.rule == 1) {
      return "فاتورة للصيدلية : ${widget.invoiceData.customer.name}";
    } else {
      if (widget.invoiceData.customer.doctorName != null) {
        return "فاتورة للدكتور : ${widget.invoiceData.customer.doctorName}";
      } else {
        return "فاتورة للعيادة : ${widget.invoiceData.customer.name}";
      }
    }
  }

  Widget _discountItem(double amount, String? note, int index) {
    double dicountRatio =
        amount * 100 / (widget.invoiceData.finalPrice + widget.invoiceData.totalDiscount);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Center(
              child: Text(
                note == null || note == 'null'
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
    );
  }
}
