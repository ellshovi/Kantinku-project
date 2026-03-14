import 'package:canteen/features/kantin/pembeli/controllers/saldo_controller.dart';
import 'package:canteen/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../../utils/constants/colors.dart';
import '../../../../../utils/helpers/helper_functions.dart';

class PembayaranBuyer extends StatelessWidget {
  const PembayaranBuyer({super.key});

  @override
  Widget build(BuildContext context) {
    final SaldoController controller = Get.put(SaldoController());
    final dark = HelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 75,
        backgroundColor:
            dark ? const Color.fromRGBO(18, 18, 18, 1) : Colors.grey[50],
        title: Text('Pembayaran',
            style: Theme.of(context)
                .textTheme
                .headlineSmall!
                .apply(color: TColors.white)),
      ),
      body: Column(
        children: [
          Column(
            children: [
              Stack(
                children: [
                  Container(
                    color: TColors.primary,
                    height: MediaQuery.of(context).size.height / 9.5,
                    width: double.infinity,
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 40, left: 20, right: 20),
                    child: Container(
                      width: MediaQuery.of(context).size.width,
                      height: 100,
                      decoration: BoxDecoration(
                        color: dark
                            ? const Color.fromRGBO(28, 28, 28, 1)
                            : TColors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(dark ? 0.3 : 0.1),
                            offset: const Offset(0.0, 1.5),
                            blurRadius: 6.0,
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(
                          top: 16,
                          bottom: 16,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 80,
                                  child: Text(
                                    'Saldo Saat Ini',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const Icon(
                              Iconsax.wallet,
                              color: Colors.blueGrey,
                              size: 40,
                            ),
                            RichText(
                              text: TextSpan(children: [
                                TextSpan(
                                    text: 'Rp',
                                    style: TextStyle(
                                      color: dark
                                          ? Colors.white.withOpacity(0.87)
                                          : TColors.black,
                                      fontSize: 16,
                                    )),
                                const TextSpan(
                                    text: '0',
                                    style: TextStyle(
                                      color: TColors.black,
                                      fontSize: 16,
                                    ))
                              ]),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      color: TColors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.grey,
                          offset: Offset(0.0, 1.0), //(x,y)
                          blurRadius: 6.0,
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(TSizes.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pilih Pembayaran',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(
                            height: TSizes.spaceBtwItems,
                          ),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: TColors.grey,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Obx(
                              () => Column(
                                children: [
                                  ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 0),
                                    title: const Text(
                                      'Saldo',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                    leading: Radio<PaymentMethod>(
                                      value: PaymentMethod.saldo,
                                      groupValue:
                                          controller.selectedMethod.value,
                                      onChanged: (PaymentMethod? value) {
                                        if (value != null) {
                                          controller.setPaymentMethod(value);
                                        }
                                      },
                                    ),
                                  ),
                                  ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 0),
                                    title: const Text(
                                      'Tunai',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                    leading: Radio<PaymentMethod>(
                                      value: PaymentMethod.tunai,
                                      groupValue:
                                          controller.selectedMethod.value,
                                      onChanged: (PaymentMethod? value) {
                                        if (value != null) {
                                          controller.setPaymentMethod(value);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: TSizes.spaceBtwSections,
                          ),
                          const Text(
                            'Detail Pesanan',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(
                            height: TSizes.spaceBtwItems,
                          ),
                          Container(
                            padding: const EdgeInsets.all(TSizes.md),
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Total Pembayaran',
                                  style: TextStyle(
                                    fontSize: 16,
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Mie Goreng',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                    RichText(
                                      text: const TextSpan(children: [
                                        TextSpan(
                                            text: 'Rp',
                                            style: TextStyle(
                                              color: TColors.black,
                                              fontSize: 16,
                                            )),
                                        TextSpan(
                                            text: '8000',
                                            style: TextStyle(
                                              color: TColors.black,
                                              fontSize: 16,
                                            ))
                                      ]),
                                    ),
                                  ],
                                ),
                                const Divider(),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Total Harga',
                                      style: TextStyle(
                                        fontSize: 16,
                                      ),
                                    ),
                                    RichText(
                                      text: const TextSpan(children: [
                                        TextSpan(
                                            text: 'Rp',
                                            style: TextStyle(
                                              color: TColors.black,
                                              fontSize: 16,
                                            )),
                                        TextSpan(
                                            text: '0',
                                            style: TextStyle(
                                              color: TColors.black,
                                              fontSize: 16,
                                            ))
                                      ]),
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ),
                          const SizedBox(
                            height: TSizes.spaceBtwSections,
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                                onPressed: () {},
                                child: const Text('Pembayaran')),
                          )
                        ],
                      ),
                    )),
              )
            ],
          ),
        ],
      ),
    );
  }
}
