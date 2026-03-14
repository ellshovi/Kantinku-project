import 'package:canteen/utils/constants/colors.dart';
import 'package:canteen/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

import '../../../../../utils/helpers/helper_functions.dart';

class DepositScreenPembeli extends StatefulWidget {
  const DepositScreenPembeli({super.key});

  @override
  State<DepositScreenPembeli> createState() => _DepositScreenPembeliState();
}

class _DepositScreenPembeliState extends State<DepositScreenPembeli> {
  DateTime selectedDate = DateTime.now();
  List<String> allOrders = [
    "Pesanan 1 - 01/2023",
    "Pesanan 2 - 02/2023",
    "Pesanan 3 - 03/2023",
  ];

  List<String> filteredOrders = [];

  @override
  void initState() {
    super.initState();
    filterOrders();
  }

  void filterOrders() {
    setState(() {
      filteredOrders = allOrders.where((order) {
        DateTime orderDate = DateTime(
          int.parse(order.split('-').last.trim().split('/').last),
          int.parse(order.split('-').last.trim().split('/').first),
        );
        return orderDate.year == selectedDate.year &&
            orderDate.month == selectedDate.month;
      }).toList();
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        filterOrders();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);

    return Scaffold(
      backgroundColor: dark ? TColors.black : Colors.grey[50],
      body: Padding(
        padding: const EdgeInsets.all(TSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _selectDate(context),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                decoration: BoxDecoration(
                    color: dark
                        ? const Color.fromRGBO(28, 28, 28, 1)
                        : Colors.white,
                    border: Border.all(
                        color: dark
                            ? const Color.fromRGBO(80, 80, 80, 1)
                            : TColors.darkerGrey),
                    borderRadius: BorderRadius.circular(10.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(dark ? 0.2 : 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      )
                    ]),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pilih Bulan dan Tahun: ',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      "${selectedDate.month}/${selectedDate.year}",
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: TSizes.spaceBtwSections),
            Text(
              'Riwayat Deposit:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: TSizes.spaceBtwItems),
            Expanded(
                child: filteredOrders.isNotEmpty
                    ? ListView.builder(
                        itemCount: filteredOrders.length,
                        itemBuilder: (context, index) {
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8.0),
                            color: dark
                                ? const Color.fromRGBO(28, 28, 28, 1)
                                : Colors.white,
                            elevation: dark ? 2 : 1,
                            child: ListTile(
                              title: Text(filteredOrders[index]),
                            ),
                          );
                        },
                      )
                    : Center(
                        child: Text(
                          'Tidak ada riwayat deposit terekam.',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      )),
          ],
        ),
      ),
    );
  }
}
