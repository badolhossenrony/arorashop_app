

class TopupReviewModel {
    final Message? message;

    TopupReviewModel({
        this.message,
    });

    factory TopupReviewModel.fromJson(Map<String, dynamic> json) => TopupReviewModel(
        message: json["message"] == null ? null : Message.fromJson(json["message"]),
    );

}

class Message {
    final List<Review>? reviews;

    Message({
        this.reviews,
    });

    factory Message.fromJson(Map<String, dynamic> json) => Message(
        reviews: json["reviews"] == null ? [] : List<Review>.from(json["reviews"]!.map((x) => Review.fromJson(x))),
    );
}

class Review {
    final dynamic id;
    final dynamic rating;
    final dynamic comment;
    final dynamic status;
    final dynamic createdAt;
    final dynamic updatedAt;
    final User? user;

    Review({
        this.id,
        this.rating,
        this.comment,
        this.status,
        this.createdAt,
        this.updatedAt,
        this.user,
    });

    factory Review.fromJson(Map<String, dynamic> json) => Review(
        id: json["id"],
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
    final dynamic image;
    final dynamic imageDriver;
    final dynamic lastSeenActivity;
    final dynamic imgPath;
    final dynamic fullname;

    User({
        this.id,
        this.firstname,
        this.lastname,
        this.image,
        this.imageDriver,
        this.lastSeenActivity,
        this.imgPath,
        this.fullname,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstname: json["firstname"],
        lastname: json["lastname"],
        image: json["image"],
        imageDriver: json["image_driver"],
        lastSeenActivity: json["LastSeenActivity"],
        imgPath: json["imgPath"],
        fullname: json["fullname"],
    );
}
