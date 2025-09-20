class TopupOrderModel {
  final Message? message;

  TopupOrderModel({
    this.message,
  });

  factory TopupOrderModel.fromJson(Map<String, dynamic> json) =>
      TopupOrderModel(
        message:
            json["message"] == null ? null : Message.fromJson(json["message"]),
      );
}

class Message {
  final List<Order>? orders;

  Message({
    this.orders,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        orders: json["data"] == null
            ? []
            : List<Order>.from(json["data"]!.map((x) => Order.fromJson(x))),
      );
}

class Order {
  final dynamic orderId;
  final dynamic amount;
  final dynamic currency;
  final dynamic currencySymbol;
  final dynamic status;
  final dynamic date;
  final List<OrderDetail>? orderDetails;

  Order({
    this.orderId,
    this.amount,
    this.currency,
    this.currencySymbol,
    this.status,
    this.date,
    this.orderDetails,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        orderId: json["utr"],
        amount: json["price"].toString(),
        currency: json["currency"],
        currencySymbol: json["symbol"],
        status: json["status"],
        date:
            json["dateTime"] == null ? null : DateTime.parse(json["dateTime"]),
        orderDetails: json["order_details"] == null
            ? []
            : List<OrderDetail>.from(
                json["order_details"]!.map((x) => OrderDetail.fromJson(x))),
      );
}

class OrderDetail {
  final dynamic utr;
  final dynamic name;
  final dynamic image;
  final dynamic currency;
  final dynamic currencySymbol;
  final dynamic price;
  final dynamic qty;
  final dynamic topUpName;
  final dynamic rating;
  final dynamic slug;

  OrderDetail({
    this.utr,
    this.name,
    this.image,
    this.currency,
    this.currencySymbol,
    this.price,
    this.qty,
    this.topUpName,
    this.rating,
    this.slug,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) => OrderDetail(
        utr: json["utr"],
        name: json["name"],
        image: json["image"],
        currency: json["currency"],
        currencySymbol: json["symbol"],
        price: json["price"],
        qty: json["quantity"],
        topUpName: json["name"],
        rating: json["rating"],
        slug: json["slug"],
      );
}
