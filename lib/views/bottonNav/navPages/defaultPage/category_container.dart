import 'package:flutter/material.dart';
import 'package:mumtozashop/viewModel/category_view_model.dart';
import 'package:mumtozashop/views/widgets/category_btn.dart';

import '../../../../models/category_model.dart';

class CategoryContainer extends StatefulWidget {
  const CategoryContainer({super.key});

  @override
  State<CategoryContainer> createState() => _CategoryContainerState();
}

class _CategoryContainerState extends State<CategoryContainer> {
  CategoryViewModel categoryViewModel = CategoryViewModel();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: categoryViewModel.fetchCategories(),
      builder: (context, dataSnapshot) {
        if (dataSnapshot.hasData && dataSnapshot.data != null) {
          List<CategoryModel> categoriesList = CategoryModel.fromJsonList(
            dataSnapshot.data!.docs,
          );

          if (categoriesList.isEmpty) {
            return Container();
          } else {
            return SizedBox(
              height: 78,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categoriesList.length,
                separatorBuilder: (_, _) => const SizedBox(width: 4),
                itemBuilder: (context, index) => CategoryBtn(
                  imageBase64: categoriesList[index].imageCategory,
                  name: categoriesList[index].nameCategory,
                ),
              ),
            );
          }
        } else {
          return const SizedBox(height: 78);
        }
      },
    );
  }
}
