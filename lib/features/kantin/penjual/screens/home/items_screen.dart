import 'package:canteen/features/kantin/pembeli/models/category_model.dart';
import 'package:canteen/utils/constants/sizes.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../../data/models/menu_model.dart';


class ItemsScreen extends StatelessWidget {
  final MenuModel? model; // UID menu di Firestore
  final CategoryModel? category;
  const ItemsScreen({
    super.key,
    this.model,
    this.category,
  });

  @override
  Widget build(BuildContext context) {
    final thumbnailUrl = model?.imageUrl ?? category?.image;

    if (model == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Detail Menu'),
          backgroundColor: Colors.orange,
        ),
        body: const Center(
          child: Text(
            'Data menu tidak tersedia',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Menu ${model!.namaMenu}',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.orange,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('penjual')
              .doc(model!.penjualId)
              .collection('menu')
              .doc(model!.id)
              .collection('items')
              .orderBy('publishedDate', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  'Belum ada item di menu ini',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              );
            }

            final items = snapshot.data!.docs;

            return ListView.builder(
              padding: const EdgeInsets.all(TSizes.md),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.orange.shade100,
                      child: const Icon(Icons.fastfood, color: Colors.orange),
                    ),
                    title: Text(item['name'] ?? 'Nama Item'),
                    subtitle: Text(
                        'Harga: Rp${item['price']?.toString() ?? '0'}\nStok: ${item['stock'] ?? '0'}'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      // Aksi ketika item diklik (misalnya buka detail item)
                    },
                  ),
                );
              },
            );
          },
      ),
    );
  }
}
