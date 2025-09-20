class CreatePostCategoryListModel {
  Message? message;

  CreatePostCategoryListModel({this.message});

  CreatePostCategoryListModel.fromJson(Map<String, dynamic> json) {
    message =
        json['message'] != null ? new Message.fromJson(json['message']) : null;
  }
}

class Message {
  List<CategoryList>? categoryList;

  Message({this.categoryList});

  Message.fromJson(Map<String, dynamic> json) {
    if (json['categoryList'] != null) {
      categoryList = <CategoryList>[];
      json['categoryList'].forEach((v) {
        categoryList!.add(new CategoryList.fromJson(v));
      });
    }
  }
}

class CategoryList {
  dynamic id;
  dynamic image;
  dynamic sellCharge;
  dynamic status;
  Details? details;

  CategoryList(
      {this.id, this.image, this.sellCharge, this.status, this.details});

  CategoryList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    image = json['image'];
    sellCharge = json['sell_charge'];
    status = json['status'];
    details =
        json['details'] != null ? new Details.fromJson(json['details']) : null;
  }
}

class Details {
  dynamic id;
  dynamic sellPostCategoryId;
  dynamic languageId;
  dynamic name;

  Details({
    this.id,
    this.sellPostCategoryId,
    this.languageId,
    this.name,
  });

  Details.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    sellPostCategoryId = json['sell_post_category_id'];
    languageId = json['language_id'];
    name = json['name'];
  }
}
