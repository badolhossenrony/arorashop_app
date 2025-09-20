

class CardDetailsModel {
    final Message? message;

    CardDetailsModel({
        this.message,
    });

    factory CardDetailsModel.fromJson(Map<String, dynamic> json) => CardDetailsModel(
        message: json["message"] == null ? null : Message.fromJson(json["message"]),
    );
}

class Message {
    final ReviewStatic? reviewStatic;
    final Details? details;

    Message({
        this.reviewStatic,
        this.details,
    });

    factory Message.fromJson(Map<String, dynamic> json) => Message(
        reviewStatic: json["reviewStatic"] == null ? null : ReviewStatic.fromJson(json["reviewStatic"]),
        details: json["details"] == null ? null : Details.fromJson(json["details"]),
    );
}

class Details {
    final dynamic id;
    final dynamic categoryId;
    final dynamic name;
    final dynamic slug;
    final dynamic region;
    final dynamic note;
    final dynamic status;
    final dynamic instantDelivery;
    final dynamic description;
    final dynamic guide;
    final dynamic sortBy;
    final dynamic sellCount;
    final dynamic totalReview;
    final dynamic avgRating;
    final dynamic trending;
    final dynamic deletedAt;
    final dynamic createdAt;
    final dynamic updatedAt;
    final dynamic productImage;
    final dynamic previewImage;
    final List<Service>? services;

    Details({
        this.id,
        this.categoryId,
        this.name,
        this.slug,
        this.region,
        this.note,
        this.status,
        this.instantDelivery,
        this.description,
        this.guide,
        this.sortBy,
        this.sellCount,
        this.totalReview,
        this.avgRating,
        this.trending,
        this.deletedAt,
        this.createdAt,
        this.updatedAt,
        this.productImage,
        this.previewImage,
        this.services,
    });

    factory Details.fromJson(Map<String, dynamic> json) => Details(
        id: json["id"],
        categoryId: json["category_id"],
        name: json["name"],
        slug: json["slug"],
        region: json["region"],
        note: json["note"],
        status: json["status"],
        instantDelivery: json["instant_delivery"],
        description: json["description"],
        guide: json["guide"],
        sortBy: json["sort_by"],
        sellCount: json["sell_count"],
        totalReview: json["total_review"],
        avgRating: json["avg_rating"],
        trending: json["trending"],
        deletedAt: json["deleted_at"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        productImage: json["product_image"],
        previewImage: json["preview_image"],
        services: json["services"] == null ? [] : List<Service>.from(json["services"]!.map((x) => Service.fromJson(x))),
    );
}

class Service {
    final dynamic id;
    final dynamic cardId;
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
    final dynamic currency;
    final dynamic currencySymbol;
    final dynamic discountedAmount;
    final dynamic discountedPriceWithoutDiscount;
    final dynamic imagePath;

    Service({
        this.id,
        this.cardId,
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
        this.currency,
        this.currencySymbol,
        this.discountedAmount,
        this.discountedPriceWithoutDiscount,
        this.imagePath,
    });

    factory Service.fromJson(Map<String, dynamic> json) => Service(
        id: json["id"],
        cardId: json["card_id"],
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
        campaignData: json["campaign_data"] == null ? null : CampaignData.fromJson(json["campaign_data"]),
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        currency: json["currency"],
        currencySymbol: json["currency_symbol"],
        discountedAmount: json["discountedAmount"]?.toDouble(),
        discountedPriceWithoutDiscount: json["discountedPriceWithoutDiscount"]?.toDouble(),
        imagePath: json["image_path"],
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

class ReviewStatic {
    final List<Review>? reviews;
    final dynamic hasAlreadyOrdered;

    ReviewStatic({
        this.reviews,
        this.hasAlreadyOrdered,
    });

    factory ReviewStatic.fromJson(Map<String, dynamic> json) => ReviewStatic(
        reviews: json["reviews"] == null ? [] : List<Review>.from(json["reviews"]!.map((x) => Review.fromJson(x))),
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
        rating: json["rating"],
        comment: json["comment"],
        status: json["status"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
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
