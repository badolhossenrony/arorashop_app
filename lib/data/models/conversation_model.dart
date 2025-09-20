class ConversationListModel {
  Message? message;

  ConversationListModel({
    this.message,
  });

  factory ConversationListModel.fromJson(Map<String, dynamic> json) =>
      ConversationListModel(
        message: Message.fromJson(json["message"]),
      );
}

class Message {
  bool? isAuthor;
  List<SiteNotification>? siteNotifications;

  Message({
    this.isAuthor,
    this.siteNotifications,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        isAuthor: json["isAuthor"],
        siteNotifications: json["siteNotifications"] == null
            ? []
            : List<SiteNotification>.from(json["siteNotifications"]
                .map((x) => SiteNotification.fromJson(x))),
      );
}

class SiteNotification {
  dynamic id;
  dynamic sellPostId;
  dynamic offerId;
  dynamic chatableType;
  dynamic chatableId;
  dynamic description;
  dynamic isRead;
  dynamic isReadAdmin;
  dynamic createdAt;
  dynamic updatedAt;
  dynamic formattedDate;
  Chatable? chatable;

  SiteNotification({
    this.id,
    this.sellPostId,
    this.offerId,
    this.chatableType,
    this.chatableId,
    this.description,
    this.isRead,
    this.isReadAdmin,
    this.createdAt,
    this.updatedAt,
    this.formattedDate,
    this.chatable,
  });

  factory SiteNotification.fromJson(Map<String, dynamic> json) =>
      SiteNotification(
        id: json["id"],
        sellPostId: json["sell_post_id"],
        offerId: json["offer_id"],
        chatableType: json["chatable_type"],
        chatableId: json["chatable_id"],
        description: json["description"],
        isRead: json["is_read"],
        isReadAdmin: json["is_read_admin"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        formattedDate: json["formatted_date"],
        chatable: Chatable.fromJson(json["chatable"]),
      );
}

class Chatable {
  dynamic id;
  dynamic username;
  dynamic phone;
  dynamic image;
  dynamic fullname;
  dynamic mobile;
  dynamic imgPath;
  dynamic lastSeen;

  Chatable({
    this.id,
    this.username,
    this.phone,
    this.image,
    this.fullname,
    this.mobile,
    this.imgPath,
    this.lastSeen,
  });

  factory Chatable.fromJson(Map<String, dynamic> json) => Chatable(
        id: json["id"],
        username: json["username"],
        phone: json["phone"],
        image: json["image"],
        fullname: json["fullname"],
        mobile: json["mobile"],
        imgPath: json["imgPath"],
        lastSeen: json["lastSeen"],
      );
}
