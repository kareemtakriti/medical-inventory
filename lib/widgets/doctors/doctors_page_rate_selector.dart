import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/doctors_cubit.dart';

class DoctorsPageRateSelector extends StatefulWidget {
  const DoctorsPageRateSelector({super.key});

  @override
  State<DoctorsPageRateSelector> createState() => _DoctorsPageRateSelectorState();
}

class _DoctorsPageRateSelectorState extends State<DoctorsPageRateSelector> {
  final List<String> _rateOptions = [
    'A+',
    'A',
    'A-',
    'B+',
    'B',
    'B-',
    'C+',
    'C',
    'C-',
    'D+',
    'D',
    'D-',
    'F',
  ];
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DoctorsCubit, DoctorsState>(
      builder: (context, state) {
        Color contentColor =
            BlocProvider.of<DoctorsCubit>(context).rateFilter == null
                ? Color.fromARGB(255, 244, 244, 244)
                : const Color.fromARGB(44, 68, 137, 255);
        return Container(
          width: 200,
          padding: EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(color: contentColor, borderRadius: BorderRadius.circular(40)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(Icons.star_rate_rounded, size: 18),
              Expanded(
                child: DropdownButton<String>(
                  borderRadius: BorderRadius.circular(16),
                  isExpanded: true,
                  alignment: Alignment.center,
                  underline: SizedBox(),
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  focusColor: Colors.transparent,
                  value: BlocProvider.of<DoctorsCubit>(context).rateFilter,
                  items: [
                    DropdownMenuItem(
                      value: null, 
                      onTap: () {
                        BlocProvider.of<DoctorsCubit>(context).changeRateFilter(null);
                      },
                      child: Text('اي تقييم' , style: TextStyle(fontSize: 12),),
                    ),
                    ...List.generate(
                      _rateOptions.length,
                      (index) => DropdownMenuItem(
                        value: _rateOptions[index],
                        child: Text(_rateOptions[index]),
                        onTap: () {
                          BlocProvider.of<DoctorsCubit>(context).changeRateFilter(_rateOptions[index]);
                        },
                      ),
                    ),
                  ],
                  onChanged: (value) {},
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
