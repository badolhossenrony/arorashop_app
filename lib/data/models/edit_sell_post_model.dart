

class EditSellPostModel {
    final Message? message;

    EditSellPostModel({
        this.message,
    });

    factory EditSellPostModel.fromJson(Map<String, dynamic> json) => EditSellPostModel(
        message: json["message"] == null ? null : Message.fromJson(json["message"]),
    );
}

class Message {
    final SellPost? sellPost;

    Message({
        this.sellPost,
    });

    factory Message.fromJson(Map<String, dynamic> json) => Message(
        sellPost: json["sellPost"] == null ? null : SellPost.fromJson(json["sellPost"]),
    );
}

class SellPost {
    final dynamic id;
    final dynamic userId;
    final dynamic categoryId;
    final dynamic title;
    final dynamic price;
    final dynamic details;
    final dynamic comments;
    final dynamic sellCharge;
    final dynamic imageDriver;
    final dynamic status;
    final dynamic lockFor;
    final dynamic lockAt;
    final dynamic paymentLock;
    final dynamic paymentStatus;
    final dynamic paymentUuid;
    final dynamic createdAt;
    final dynamic updatedAt;
    final List<dynamic>? imagePath;

    SellPost({
        this.id,
        this.userId,
        this.categoryId,
        this.title,
        this.price,
        this.details,
        this.comments,
        this.sellCharge,
        this.imageDriver,
        this.status,
        this.lockFor,
        this.lockAt,
        this.paymentLock,
        this.paymentStatus,
        this.paymentUuid,
        this.createdAt,
        this.updatedAt,
        this.imagePath,
    });

    factory SellPost.fromJson(Map<String, dynamic> json) => SellPost(
        id: json["id"],
        userId: json["user_id"],
        categoryId: json["category_id"],
        title: json["title"],
        price: json["price"],
        details: json["details"],
        comments: json["comments"],
        sellCharge: json["sell_charge"],
        imageDriver: json["image_driver"],
        status: json["status"],
        lockFor: json["lock_for"],
        lockAt: json["lock_at"],
        paymentLock: json["payment_lock"],
        paymentStatus: json["payment_status"],
        paymentUuid: json["payment_uuid"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        imagePath: json["imagePath"] == null ? [] : List<String>.from(json["imagePath"]!.map((x) => x)),
    );
}
