class TopupDetailsModel {
  final Message? message;

  TopupDetailsModel({this.message});

  factory TopupDetailsModel.fromJson(Map<String, dynamic> json) =>
      TopupDetailsModel(
        message:
            json["message"] == null ? null : Message.fromJson(json["message"]),
      );
}

class Message {
  final TopUp? topUp;
  final ReviewStatic? reviewStatic;

  Message({
    this.topUp,
    this.reviewStatic,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        topUp: json["topUp"] == null ? null : TopUp.fromJson(json["topUp"]),
        reviewStatic: json["reviewStatic"] == null
            ? null
            : ReviewStatic.fromJson(json["reviewStatic"]),
      );
}

class ReviewStatic {
  final List<Review>? reviews;
  final dynamic hasAlreadyOrdered;

  ReviewStatic({
    this.reviews,
    this.hasAlreadyOrdered,
  });

  factory ReviewStatic.fromJson(Map<String, dynamic> json) => ReviewStatic(
        reviews: json["reviews"] == null
            ? []
            : List<Review>.from(
                json["reviews"]!.map((x) => Review.fromJson(x))),
        hasAlreadyOrdered: json["hasAlreadyOrdered"],
      );
}

class Review {
  final dynamic id;
  final dynamic reviewableType;
  final dynamic reviewableId;
  final dynamic userId;
  final dynamic rating;
  final dynamic comment;
  final dynamic status;
  final dynamic createdAt;
  final dynamic updatedAt;
  final User? user;

  Review({
    this.id,
    this.reviewableType,
    this.reviewableId,
    this.userId,
    this.rating,
    this.comment,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        id: json["id"],
        reviewableType: json["reviewable_type"],
        reviewableId: json["reviewable_id"],
        userId: json["user_id"],
        rating: json["rating"] ?? "0",
        comment: json["comment"],
        status: json["status"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
      );
}

class User {
  final dynamic id;
  final dynamic firstname;
  final dynamic lastname;
  final dynamic email;
  final dynamic imageDriver;
  final dynamic image;
  final dynamic lastSeenActivity;
  final dynamic imgPath;
  final dynamic fullname;

  User({
    this.id,
    this.firstname,
    this.lastname,
    this.email,
    this.imageDriver,
    this.image,
    this.lastSeenActivity,
    this.imgPath,
    this.fullname,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstname: json["firstname"],
        lastname: json["lastname"],
        email: json["email"],
        imageDriver: json["image_driver"],
        image: json["image"],
        lastSeenActivity: json["LastSeenActivity"],
        imgPath: json["imgPath"],
        fullname: json["fullname"],
      );
}

class TopUp {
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
  final List<ActiveService>? activeServices;

  TopUp({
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
    this.activeServices,
  });

  factory TopUp.fromJson(Map<String, dynamic> json) => TopUp(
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
        activeServices: json["active_services"] == null
            ? []
            : List<ActiveService>.from(
                json["active_services"]!.map((x) => ActiveService.fromJson(x))),
      );
}

class ActiveService {
  final dynamic id;
  final dynamic topUpId;
  final dynamic name;
  final dynamic image;
  final dynamic imageDriver;
  final dynamic price;
  final dynamic discount;
  final dynamic discountType;
  final dynamic status;
  final dynamic isOffered;
  final dynamic offeredSell;
  final dynamic maxSell;
  final dynamic sortBy;
  final dynamic oldData;
  final CampaignData? campaignData;
  final dynamic createdAt;
  final dynamic updatedAt;
  final dynamic imagePath;
  final dynamic currency;
  final dynamic currency_symbol;
  final dynamic discountedAmount;
  final dynamic discountedPriceWithoutDiscount;

  ActiveService({
    this.id,
    this.topUpId,
    this.name,
    this.image,
    this.imageDriver,
    this.price,
    this.discount,
    this.discountType,
    this.status,
    this.isOffered,
    this.offeredSell,
    this.maxSell,
    this.sortBy,
    this.oldData,
    this.campaignData,
    this.createdAt,
    this.updatedAt,
    this.imagePath,
    this.currency,
    this.currency_symbol,
    this.discountedAmount,
    this.discountedPriceWithoutDiscount,
  });

  factory ActiveService.fromJson(Map<String, dynamic> json) => ActiveService(
        id: json["id"],
        topUpId: json["top_up_id"],
        name: json["name"],
        image: json["image"],
        imageDriver: json["image_driver"],
        price: json["price"],
        discount: json["discount"],
        discountType: json["discount_type"],
        status: json["status"],
        isOffered: json["is_offered"],
        offeredSell: json["offered_sell"],
        maxSell: json["max_sell"],
        sortBy: json["sort_by"],
        oldData: json["old_data"],
        campaignData: json["campaign_data"] == null
            ? null
            : CampaignData.fromJson(json["campaign_data"]),
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        imagePath: json["image_path"],
        currency: json["currency"],
        currency_symbol: json["currency_symbol"],
        discountedAmount: json["discountedAmount"],
        discountedPriceWithoutDiscount: json["discountedPriceWithoutDiscount"],
      );
}

class CampaignData {
  final dynamic price;
  final dynamic discount;
  final dynamic discountType;
  final dynamic maxSell;

  CampaignData({
    this.price,
    this.discount,
    this.discountType,
    this.maxSell,
  });

  factory CampaignData.fromJson(Map<String, dynamic> json) => CampaignData(
        price: json["price"],
        discount: json["discount"],
        discountType: json["discount_type"],
        maxSell: json["max_sell"],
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
