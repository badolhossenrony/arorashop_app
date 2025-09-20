

class CardListModel {
    final Message? message;

    CardListModel({
        this.message,
    });

    factory CardListModel.fromJson(Map<String, dynamic> json) => CardListModel(
        message: json["message"] == null ? null : Message.fromJson(json["message"]),
    );
}

class Message {
    final List<Card>? cards;

    Message({
        this.cards,
    });

    factory Message.fromJson(Map<String, dynamic> json) => Message(
        cards: json["cards"] == null ? [] : List<Card>.from(json["cards"]!.map((x) => Card.fromJson(x))),
    );
}

class Card {
    final dynamic id;
    final dynamic categoryId;
    final dynamic name;
    final dynamic slug;
    final dynamic status;
    final dynamic productImage;
    final dynamic previewImage;

    Card({
        this.id,
        this.categoryId,
        this.name,
        this.slug,
        this.status,
        this.productImage,
        this.previewImage,
    });

    factory Card.fromJson(Map<String, dynamic> json) => Card(
        id: json["id"],
        categoryId: json["category_id"],
        name: json["name"],
        slug: json["slug"],
        status: json["status"],
        productImage: json["product_image"],
        previewImage: json["preview_image"],
    );

}
