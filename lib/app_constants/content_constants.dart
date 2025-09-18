import 'package:expense_app_bloc/models/category_model.dart';

import 'image_constants.dart';

class AppConstants {
  /// to store dummy content and use all over the app

  /// default category
  static final List<CategoryModel> defaultCategory = [
    CategoryModel(
      catID: 0,
      catTitle: "Food",
      catImgPath: ImageConstants.food_img_path,
    ),
    CategoryModel(
      catID: 1,
      catTitle: "Travel",
      catImgPath: ImageConstants.travel_img_path,
    ),
    CategoryModel(
      catID: 2,
      catTitle: "Shopping",
      catImgPath: ImageConstants.shopping_img_path,
    ),
    CategoryModel(
      catID: 3,
      catTitle: "Saloon",
      catImgPath: ImageConstants.saloon_img_path,
    ),
    CategoryModel(
      catID: 4,
      catTitle: "Petrol",
      catImgPath: ImageConstants.petrol_img_path,
    ),
    CategoryModel(
      catID: 5,
      catTitle: "Coffee",
      catImgPath: ImageConstants.coffee_img_path,
    ),
    CategoryModel(
      catID: 6,
      catTitle: "Recharge",
      catImgPath: ImageConstants.recharge_img_path,
    ),
    CategoryModel(
      catID: 7,
      catTitle: "Grocery",
      catImgPath: ImageConstants.grocery_img_path,
    ),
    CategoryModel(
      catID: 8,
      catTitle: "Medicine",
      catImgPath: ImageConstants.medicine_img_path,
    ),
    CategoryModel(
      catID: 9,
      catTitle: "Movies",
      catImgPath: ImageConstants.movies_img_path,
    ),
    CategoryModel(
      catID: 10,
      catTitle: "Restaurant",
      catImgPath: ImageConstants.restaurant_img_path,
    ),
    CategoryModel(
      catID: 11,
      catTitle: "Rent",
      catImgPath: ImageConstants.rent_img_path,
    ),
  ];
}
