class GiftCardDetailsModel {
  GiftCardDetails? giftCardDetails;

  GiftCardDetailsModel({this.giftCardDetails});

  GiftCardDetailsModel.fromJson(Map<String, dynamic> json) {
    giftCardDetails = json['giftCardDetails'] != null
        ? new GiftCardDetails.fromJson(json['giftCardDetails'])
        : null;
  }
}

class GiftCardDetails {
  dynamic id;
  dynamic status;
  dynamic image;
  dynamic thumb;
  dynamic discountType;
  dynamic discountAmount;
  dynamic discountStatus;
  dynamic featured;
  dynamic createdAt;
  dynamic updatedAt;
  dynamic detailsRoute;
  dynamic imgPath;
  dynamic type;
  Details? details;
  List<ActiveServices>? activeServices;

  GiftCardDetails(
      {this.id,
      this.status,
      this.image,
      this.thumb,
      this.discountType,
      this.discountAmount,
      this.discountStatus,
      this.featured,
      this.createdAt,
      this.updatedAt,
      this.detailsRoute,
      this.imgPath,
      this.type,
      this.details,
      this.activeServices});

  GiftCardDetails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    status = json['status'];
    image = json['image'];
    thumb = json['thumb'];
    discountType = json['discount_type'];
    discountAmount = json['discount_amount'];
    discountStatus = json['discount_status'];
    featured = json['featured'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    detailsRoute = json['detailsRoute'];
    imgPath = json['imgPath'];
    type = json['type'];
    details =
        json['details'] != null ? new Details.fromJson(json['details']) : null;
    if (json['active_services'] != null) {
      activeServices = <ActiveServices>[];
      json['active_services'].forEach((v) {
        activeServices!.add(new ActiveServices.fromJson(v));
      });
    }
  }
}

class Details {
  dynamic giftCardsId;
  dynamic name;
  dynamic details;

  Details({this.giftCardsId, this.name, this.details});

  Details.fromJson(Map<String, dynamic> json) {
    giftCardsId = json['gift_cards_id'];
    name = json['name'];
    details = json['details'];
  }
}

class ActiveServices {
  dynamic id;
  dynamic giftCardsId;
  dynamic name;
  dynamic price;
  dynamic status;
  dynamic createdAt;
  dynamic updatedAt;
  dynamic statusMessage;
  dynamic editRoute;
  dynamic serviceInfoRoute;
  List<GiftCardActiveCodes>? giftCardActiveCodes;

  ActiveServices(
      {this.id,
      this.giftCardsId,
      this.name,
      this.price,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.statusMessage,
      this.editRoute,
      this.serviceInfoRoute,
      this.giftCardActiveCodes});

  ActiveServices.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    giftCardsId = json['gift_cards_id'];
    name = json['name'];
    price = json['price'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    statusMessage = json['statusMessage'];
    editRoute = json['editRoute'];
    serviceInfoRoute = json['serviceInfoRoute'];
    if (json['gift_card_active_codes'] != null) {
      giftCardActiveCodes = <GiftCardActiveCodes>[];
      json['gift_card_active_codes'].forEach((v) {
        giftCardActiveCodes!.add(new GiftCardActiveCodes.fromJson(v));
      });
    }
  }
}

class GiftCardActiveCodes {
  dynamic id;
  dynamic giftCardId;
  dynamic giftCardServiceId;
  dynamic code;
  dynamic status;
  dynamic createdAt;
  dynamic updatedAt;

  GiftCardActiveCodes(
      {this.id,
      this.giftCardId,
      this.giftCardServiceId,
      this.code,
      this.status,
      this.createdAt,
      this.updatedAt});

  GiftCardActiveCodes.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    giftCardId = json['gift_card_id'];
    giftCardServiceId = json['gift_card_service_id'];
    code = json['code'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
}
