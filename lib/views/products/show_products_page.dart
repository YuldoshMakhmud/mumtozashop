import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mumtozashop/viewModel/product_view_model.dart';

import '../../models/product_model.dart';
import '../widgets/product_card.dart';

class ShowProductsPage extends StatefulWidget {
  const ShowProductsPage({super.key});

  @override
  State<ShowProductsPage> createState() => _ShowProductsPageState();
}

class _ShowProductsPageState extends State<ShowProductsPage> {
  ProductViewModel productViewModel = ProductViewModel();

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    return Scaffold(
      appBar: AppBar(
        title: Text(args["name"], style: TextStyle(color: Colors.pinkAccent)),
      ),
      body: StreamBuilder(
        stream: productViewModel.fetchProducts(args["name"]),
        builder: (context, snapshot) {
          // Add error handling
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasData) {
            List<ProductModel> productsList = ProductModel.fromJsonList(
              snapshot.data!.docs,
            );

            if (productsList.isEmpty) {
              return Center(child: Text("No products found.").tr());
            }

            return ProductGrid(
              products: productsList,
              padding: const EdgeInsets.all(12),
            );
          }

          return Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
