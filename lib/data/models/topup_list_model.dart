class TopupListModel {
  final Message? message;

  TopupListModel({this.message});

  factory TopupListModel.fromJson(Map<String, dynamic> json) => TopupListModel(
        message:
            json["message"] == null ? null : Message.fromJson(json["message"]),
      );
}

class Message {
  final List<Item>? items;

  Message({this.items});

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        items: json["items"] == null
            ? []
            : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
      );
}

class Item {
  final dynamic id;
  final dynamic categoryId;
  final dynamic name;
  final dynamic slug;
  final dynamic region;
  final dynamic note;
  final dynamic status;
  final dynamic instantDelivery;
  final Image? image;
  final dynamic description;
  final dynamic guide;
  final dynamic totalReview;
  final dynamic avgRating;
  final dynamic sortBy;
  final dynamic deletedAt;
  final dynamic createdAt;
  final dynamic updatedAt;
  final dynamic previewImage;
  final dynamic topUpDetailRoute;

  Item({
    this.id,
    this.categoryId,
    this.name,
    this.slug,
    this.region,
    this.note,
    this.status,
    this.instantDelivery,
    this.image,
    this.description,
    this.guide,
    this.totalReview,
    this.avgRating,
    this.sortBy,
    this.deletedAt,
    this.createdAt,
    this.updatedAt,
    this.previewImage,
    this.topUpDetailRoute,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        id: json["id"],
        categoryId: json["category_id"],
        name: json["name"],
        slug: json["slug"],
        region: json["region"],
        note: json["note"],
        status: json["status"],
        instantDelivery: json["instant_delivery"],
        image: json["image"] == null ? null : Image.fromJson(json["image"]),
        description: json["description"],
        guide: json["guide"],
        totalReview: json["total_review"],
        avgRating: json["avg_rating"],
        sortBy: json["sort_by"],
        deletedAt: json["deleted_at"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        previewImage: json["preview_image"],
        topUpDetailRoute: json["top_up_detail_route"],
      );
}

class Image {
  final dynamic image;
  final dynamic imageDriver;
  final dynamic preview;
  final dynamic previewDriver;

  Image({
    this.image,
    this.imageDriver,
    this.preview,
    this.previewDriver,
  });

  factory Image.fromJson(Map<String, dynamic> json) => Image(
        image: json["image"],
        imageDriver: json["image_driver"],
        preview: json["preview"],
        previewDriver: json["preview_driver"],
      );
}
