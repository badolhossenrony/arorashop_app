class TopupCategoryModel {
  final Message? message;

  TopupCategoryModel({this.message});

  factory TopupCategoryModel.fromJson(Map<String, dynamic> json) =>
      TopupCategoryModel(
        message:
            json["message"] == null ? null : Message.fromJson(json["message"]),
      );
}

class Message {
  final List<Category>? categories;

  Message({this.categories});

factory Message.fromJson(Map<String, dynamic> json) => Message(
        categories: json["categories"] == null
            ? []
            : List<Category>.from(
                json["categories"]!.map((x) => Category.fromJson(x))),
      );
}

class Category {
  final dynamic id;
  final dynamic name;
  final dynamic icon;
  final dynamic type;
  final dynamic status;
  final dynamic sortBy;
  final dynamic activeChildren;
  final dynamic deletedAt;
  final dynamic createdAt;
  final dynamic updatedAt;

  Category({
    this.id,
    this.name,
    this.icon,
    this.type,
    this.status,
    this.sortBy,
    this.activeChildren,
    this.deletedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json["id"],
        name: json["name"],
        icon: json["icon"],
        type: json["type"],
        status: json["status"],
        sortBy: json["sort_by"],
        activeChildren: json["active_children"],
        deletedAt: json["deleted_at"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
      );
}
