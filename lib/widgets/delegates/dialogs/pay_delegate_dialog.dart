import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/cubit/delegates_cubit.dart';
import 'package:medical_inventory/database/delegates_controller.dart';
import 'package:medical_inventory/database/money_log_contoller.dart';
import 'package:medical_inventory/models/delegate.dart';
import 'package:medical_inventory/models/money_transaction.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';

class PayDelegateDialog extends StatefulWidget {
  const PayDelegateDialog({super.key, required this.delegate});
  final Delegate delegate;
  @override
  State<PayDelegateDialog> createState() => _PayDelegateDialogState();
}

class _PayDelegateDialogState extends State<PayDelegateDialog> {
  Set<int> _isFromBebefits = {1};
  final MoneyLogContoller _moneyLogContoller = MoneyLogContoller();
  final DelegatesController _delegatesController = DelegatesController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String? _error;
  double _loan = 0;
  double _min = 0;
  DateTime? _selectedDate;
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SingleChildScrollView(
        child: Container(
          width: 400,
          padding: EdgeInsets.all(30),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    "اضافة دفعة للمندوب ${widget.delegate.name}",
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("تمت بتاريخ"),
                  TextButton(
                    onPressed: () async {
                      _selectedDate = await showDatePicker(
                        context: context,
                        firstDate: DateTime(200),
                        lastDate: DateTime(2100),
                        initialDate: _selectedDate
                      );
                      if (_selectedDate != null) {
                        setState(() {});
                      }
                    },
                    child: Text(DateFormat('d/M/yyyy').format(_selectedDate ?? DateTime.now())),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  FutureBuilder(
                    future: _delegatesController.get(widget.delegate.id!),
                    initialData: widget.delegate,
                    builder: (context, snapshot) {
                      _loan = snapshot.data!.loan;
                      return Text(
                        "الدين الباقي : ${snapshot.data!.loan}",
                        style: TextStyle(fontSize: 12),
                      );
                    },
                  ),
                ],
              ),
              SizedBox(height: 20),
              SegmentedButton<int>(
                style: ButtonStyle(
                  backgroundColor: WidgetStateMapper({
                    WidgetState.selected: Colors.blueAccent.withAlpha(200),
                    WidgetState.any: Colors.white,
                  }),
                ),
                showSelectedIcon: false,
                onSelectionChanged: (p0) async {
                  setState(() {
                    _isFromBebefits = p0;
                    _error = null;
                    setState(() {});
                  });
                  await _cheackAmount();
                },
                segments: [
                  ButtonSegment(
                    value: 1,
                    label: Text(
                      'من الصندوق',
                      style: TextStyle(
                        color: _isFromBebefits.first == 1 ? Colors.white : Colors.blueGrey,
                      ),
                    ),
                  ),
                  ButtonSegment(
                    value: 0,
                    label: Text(
                      'من راس المال الكاش',
                      style: TextStyle(
                        color: _isFromBebefits.first == 0 ? Colors.white : Colors.blueGrey,
                      ),
                    ),
                  ),
                ],
                multiSelectionEnabled: false,
                selected: _isFromBebefits,
              ),
              SizedBox(height: 30),
              FutureBuilder(
                future: _moneyLogContoller.getLast(),
                initialData: MoneyTransaction(
                  amount: 0,
                  currentBenefits: 0,
                  currentCaputal: 0,
                  date: DateTime.now(),
                  isFromBenfits: true,
                  transactionType: 0,
                ),
                builder: (context, snapshot) {
                  return TextField(
                    controller: _amountController,
                    decoration: InputDecoration(
                      errorText: _error,
                      labelText: "المبلغ",
                      helperText:
                          _isFromBebefits.first == 0
                              ? "راس المال الحالي : ${snapshot.data!.currentCaputal}"
                              : "الارباح الحالية : ${snapshot.data!.currentBenefits}",
                    ),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,3}'))],
                    onChanged: (value) {
                      if (_isFromBebefits.first == 0) {
                        _min = snapshot.data!.currentCaputal;
                      } else {
                        _min = snapshot.data!.currentBenefits;
                      }

                      if (double.parse(
                            _amountController.text.isEmpty ? '0' : _amountController.text,
                          ) >
                          _min) {
                        _amountController.text = _min.toStringAsFixed(3);
                      }
                    },
                  );
                },
              ),
              SizedBox(height: 20),
              TextField(
                controller: _noteController,
                decoration: InputDecoration(labelText: 'ملاحظة'),
              ),
              SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomButtom(
                    bottomColor: Colors.transparent,
                    hoverColor: const Color.fromARGB(30, 33, 149, 243),
                    title: "إلغاء",
                    onTap: () {
                      Navigator.pop(context);
                    },
                    contentColor: Colors.blue,
                    contentHoverColor: Colors.blue,
                  ),
                  SizedBox(width: 10),
                  CustomButtom(
                    bottomColor: Colors.blue,
                    hoverColor: const Color.fromARGB(255, 84, 172, 243),
                    onTap: _addPayment,
                    title: "إضافة دفعة",
                    contentColor: Colors.white,
                    contentHoverColor: Colors.white,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addPayment() async {
    Delegate? purchaseData = await _delegatesController.get(widget.delegate.id!);
    double loan = purchaseData!.loan;
    if (_amountController.text.isEmpty) {
      _error = "ادخل المبلغ";
      setState(() {});
      return;
    }

    if (double.parse(_amountController.text) > loan) {
      _error = "لا يمكن دفع اكثر من الدين الباقي";
      setState(() {});
      return;
    }

    if (double.parse(_amountController.text) == 0) {
      _error = "لا يمكن ادخال دفعة بقيمة 0";
      setState(() {});
      return;
    }

    await BlocProvider.of<DelegatesCubit>(context).payDelegate(
      delegate: widget.delegate,
      amount: double.parse(_amountController.text),
      isFromBenefits: _isFromBebefits.first == 1,
      note: _noteController.text.isEmpty ? null : _noteController.text,
      date: _selectedDate ?? DateTime.now(),
    );

    Navigator.pop(context);
  }

  Future<void> _cheackAmount() async {
    MoneyTransaction data = await _moneyLogContoller.getLast();
    if (_isFromBebefits.first == 0) {
      double currentCaputal = data.currentCaputal;
      _min = _loan > currentCaputal ? currentCaputal : _loan;
    } else {
      double currentBenefits = data.currentBenefits;
      _min = _loan > currentBenefits ? currentBenefits : _loan;
    }

    if (double.parse(_amountController.text.isEmpty ? '0' : _amountController.text) > _min) {
      _amountController.text = _min.toStringAsFixed(3);
    }
  }
}
