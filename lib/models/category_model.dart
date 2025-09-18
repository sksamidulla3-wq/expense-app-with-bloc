class CategoryModel {
  int catID;
  String catTitle;
  String catImgPath;

  CategoryModel({
    required this.catID,
    required this.catTitle,
    required this.catImgPath,
  });
}

/// no need for from map to map here because not giving or getting from database as input. Its fix value.  this not need to create table in database.