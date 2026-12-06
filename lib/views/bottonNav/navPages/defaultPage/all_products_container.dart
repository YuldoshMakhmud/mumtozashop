import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../models/product_model.dart';
import '../../../../viewModel/product_view_model.dart';
import '../../../widgets/product_card.dart';

/// Home sahifadagi "Barcha mahsulotlar" to'ri. Sotuvda borlari oldinda,
/// tugaganlari oxirida.
class AllProductsContainer extends StatelessWidget {
  const AllProductsContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: ProductViewModel().fetchAllProducts(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const SizedBox();
        }
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFFDD5D79)),
            ),
          );
        }

        final products = ProductModel.fromJsonList(snapshot.data!.docs)
          ..sort((a, b) {
            final aIn = a.maxQuantityProduct > 0 ? 0 : 1;
            final bIn = b.maxQuantityProduct > 0 ? 0 : 1;
            if (aIn != bIn) return aIn - bIn;
            return a.nameProduct.toLowerCase().compareTo(
              b.nameProduct.toLowerCase(),
            );
          });

        if (products.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                "No products found.".tr(),
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
          );
        }

        return ProductGrid(products: products, scrollable: false);
      },
    );
  }
}
