class GiftCardOrderModel {
  final Message? message;

  GiftCardOrderModel({
    this.message,
  });

  factory GiftCardOrderModel.fromJson(Map<String, dynamic> json) =>
      GiftCardOrderModel(
        message:
            json["message"] == null ? null : Message.fromJson(json["message"]),
      );
}

class Message {
  final List<Datum>? data;

  Message({
    this.data,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        data: json["data"] == null
            ? []
            : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
      );
}

class Datum {
  final dynamic utr;
  final dynamic price;
  final dynamic currency;
  final dynamic symbol;
  final dynamic status;
  final dynamic dateTime;
  final List<OrderDetail>? orderDetails;
  final List<ReviewUserInfo>? reviewUserInfo;

  Datum({
    this.utr,
    this.price,
    this.currency,
    this.symbol,
    this.status,
    this.dateTime,
    this.orderDetails,
    this.reviewUserInfo,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        utr: json["utr"].toString(),
        price: json["price"].toString(),
        currency: json["currency"],
        symbol: json["symbol"],
        status: json["status"],
        dateTime:
            json["dateTime"] == null ? null : DateTime.parse(json["dateTime"]),
        orderDetails: json["order_details"] == null
            ? []
            : List<OrderDetail>.from(
                json["order_details"]!.map((x) => OrderDetail.fromJson(x))),
        reviewUserInfo: json["review_user_info"] == null
            ? []
            : List<ReviewUserInfo>.from(json["review_user_info"]!
                .map((x) => ReviewUserInfo.fromJson(x))),
      );
}

class OrderDetail {
  final dynamic id;
  final dynamic utr;
  final dynamic rating;
  final dynamic image;
  final dynamic card;
  final dynamic service;
  final dynamic basePrice;
  final dynamic currency;
  final dynamic symbol;
  final dynamic discount;
  final dynamic quantity;
  final List<dynamic>? cardCodes;
  final dynamic stockShort;

  OrderDetail({
    this.id,
    this.utr,
    this.rating,
    this.image,
    this.card,
    this.service,
    this.basePrice,
    this.currency,
    this.symbol,
    this.discount,
    this.quantity,
    this.cardCodes,
    this.stockShort,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) => OrderDetail(
        id: json["id"],
        utr: json["utr"],
        rating: json["rating"],
        image: json["image"],
        card: json["card"],
        service: json["service"],
        basePrice: json["base_price"],
        currency: json["currency"],
        symbol: json["symbol"],
        discount: json["discount"],
        quantity: json["quantity"],
        cardCodes: json["card_codes"] == null
            ? []
            : List<dynamic>.from(json["card_codes"]!.map((x) => x)),
        stockShort: json["stock_short"],
      );
}

class ReviewUserInfo {
  final Review? review;

  ReviewUserInfo({
    this.review,
  });

  factory ReviewUserInfo.fromJson(Map<String, dynamic> json) => ReviewUserInfo(
        review: json["review"] == null ? null : Review.fromJson(json["review"]),
      );
}

class Review {
  final dynamic comment;
  final dynamic rating;
  final dynamic status;

  Review({
    this.comment,
    this.rating,
    this.status,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        comment: json["comment"] ?? "",
        rating: json["rating"] ?? "0",
        status: json["status"] ?? "",
      );
}
