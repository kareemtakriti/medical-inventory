import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/close_dialog_buttom.dart';
import 'package:medical_inventory/cubit/invoices_cubit.dart';
import 'package:medical_inventory/database/items_controller.dart';
import 'package:medical_inventory/models/customer.dart';
import 'package:medical_inventory/models/delegate.dart';
import 'package:medical_inventory/models/invoice.dart';
import 'package:medical_inventory/models/invoice_discount.dart';
import 'package:medical_inventory/models/invoice_item.dart';
import 'package:medical_inventory/widgets/invoices/dialogs/new_invoice/select_actors.dart';
import 'package:medical_inventory/widgets/invoices/dialogs/new_invoice/select_invoice_items.dart';
import 'package:medical_inventory/widgets/invoices/dialogs/new_invoice/summarize_invoice.dart';

class NewInvoiceDialog extends StatefulWidget {
  const NewInvoiceDialog({
    super.key,
    this.isEdit = false,
    this.initailItems,
    this.initailInvoiceData,
    this.initialInoiceDiscount,
  });
  final bool isEdit;
  final List<InvoiceItem>? initailItems;
  final Invoice? initailInvoiceData;
  final List<InvoiceDiscount>? initialInoiceDiscount;
  @override
  State<NewInvoiceDialog> createState() => _NewInvoiceDialogState();
}

class _NewInvoiceDialogState extends State<NewInvoiceDialog> {
  int _selectedStep = 0;
  Delegate? _delegate;
  Customer? _customer;
  List<InvoiceItem> _invoiceItems = [];
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.9,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: CloseDialogButtom(),
            ),
            Center(
              child: Text(
                widget.isEdit ? "تعديل الفاتورة" : "فاتورة جديدة",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: SizedBox(
                  child: Stepper(
                    clipBehavior: Clip.none,
                    controlsBuilder: _controlsBuilder,
                    onStepTapped: (value) {
                      if (_selectedStep > value) {
                        _selectedStep = value;
                        setState(() {});
                      }
                    },
                    steps: getSteps(),
                    currentStep: _selectedStep,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Step> getSteps() {
    List<Step> steps = [];
    steps.add(
      Step(
        isActive: _selectedStep >= 0,
        title: Text(widget.isEdit ? "تعديل الاصناف" : "اختيار الاصناف"),
        content: SelectInvoiceItems(
          inititalData: widget.initailItems,
          onContinue: (invoiceItems) async {
            ItemsController itemsController = ItemsController();
            List<InvoiceItem> result = [];
            for (var element in invoiceItems) {
              result.addAll(await itemsController.getAllCapitalPrices(element));
            }
            _invoiceItems = result;
            _selectedStep++;
            setState(() {});
          },
        ),
      ),
    );

    if (!widget.isEdit) {
      steps.add(
        Step(
          isActive: _selectedStep >= 1,
          title: Text(widget.isEdit ? "تعديل الجهات" : "تحديد الجهات"),
          content: SelectActors(
            onContinue: (customer, delegate) {
              _customer = customer;
              _delegate = delegate;
              _selectedStep++;
              setState(() {});
            },
            onBack: () {
              _selectedStep--;
              setState(() {});
            },
            initailCustomer: widget.isEdit ? widget.initailInvoiceData!.customer : null,
            initialDelegate: widget.isEdit ? widget.initailInvoiceData!.delegate : null,
          ),
        ),
      );
    }
    steps.add(
      Step(
        isActive: widget.isEdit ? _selectedStep == 1 : _selectedStep == 2,
        title: Text("التاكيد و الحسومات"),
        content: SummarizeInvoice(
          initalInvoiceDiscount: widget.isEdit ? widget.initialInoiceDiscount : null,
          customerData: widget.isEdit ? widget.initailInvoiceData!.customer : _customer,
          delegateData: widget.isEdit ?  widget.initailInvoiceData!.delegate : _delegate,
          invoiceItems: _invoiceItems,
          initialDate: widget.isEdit ? widget.initailInvoiceData!.date : null,
          onConfierm: (invoiceDiscounts, note, date) async {
            if (widget.isEdit) {
              await BlocProvider.of<InvoicesCubit>(context).editInvoice(
                invoiceData: widget.initailInvoiceData!,
                invoiceItemsData: _invoiceItems,
                discountsData: invoiceDiscounts,
                date: date,
              );
            } else {
              await BlocProvider.of<InvoicesCubit>(context).addInvoice(
                invoiceData: Invoice(
                  customer: _customer!,
                  date: date,
                  delegate: _delegate!,
                  note: note,
                ),
                invoiceItemsData: _invoiceItems,
                discountsData: invoiceDiscounts,
              );
            }
            Navigator.pop(context);
          },
          onBack: () {
            _selectedStep--;
            setState(() {});
          },
        ),
      ),
    );

    return steps;
  }

  Widget _controlsBuilder(BuildContext context, ControlsDetails details) {
    return Row();
  }
}
