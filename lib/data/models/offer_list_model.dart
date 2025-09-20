class OfferListModel {
  Message? message;

  OfferListModel({this.message});

  OfferListModel.fromJson(Map<String, dynamic> json) {
    message =
        json['message'] != null ? new Message.fromJson(json['message']) : null;
  }
}

class Message {
  SellPostOffer? sellPostOffer;

  Message({this.sellPostOffer});

  Message.fromJson(Map<String, dynamic> json) {
    sellPostOffer = json['sellPostOffer'] != null
        ? new SellPostOffer.fromJson(json['sellPostOffer'])
        : null;
  }
}

class SellPostOffer {
  List<Data>? data;

  SellPostOffer({this.data});

  SellPostOffer.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(v));
      });
    }
  }
}

class Data {
  dynamic id;
  dynamic userId;
  dynamic authorId;
  dynamic sellPostId;
  dynamic amount;
  dynamic description;
  dynamic status;
  dynamic uuid;
  dynamic attemptAt;
  dynamic paymentStatus;
  dynamic createdAt;
  dynamic updatedAt;
  dynamic dateParse;
  User? user;
  SellPost? sellPost;

  Data(
      {this.id,
      this.userId,
      this.authorId,
      this.sellPostId,
      this.amount,
      this.description,
      this.status,
      this.uuid,
      this.attemptAt,
      this.paymentStatus,
      this.createdAt,
      this.updatedAt,
      this.dateParse,
      this.user,
      this.sellPost});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    authorId = json['author_id'];
    sellPostId = json['sell_post_id'];
    amount = json['amount'];
    description = json['description'];
    status = json['status'];
    uuid = json['uuid'];
    attemptAt = json['attempt_at'];
    paymentStatus = json['payment_status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    dateParse = json['dateParse'];
    user = json['user'] != null ? new User.fromJson(json['user']) : null;
    sellPost = json['sell_post'] != null
        ? new SellPost.fromJson(json['sell_post'])
        : null;
  }
}

class User {
  dynamic id;
  dynamic firstname;
  dynamic lastname;
  dynamic username;
  dynamic referralId;
  dynamic languageId;
  dynamic email;
  dynamic countryCode;
  dynamic phoneCode;
  dynamic phone;
  dynamic balance;
  dynamic image;
  dynamic address;
  dynamic provider;
  dynamic providerId;
  dynamic status;
  dynamic identityVerify;
  dynamic addressVerify;
  dynamic twoFa;
  dynamic twoFaVerify;
  dynamic twoFaCode;
  dynamic emailVerification;
  dynamic smsVerification;
  dynamic verifyCode;
  dynamic sentAt;
  dynamic lastLogin;
  dynamic lastSeen;
  dynamic emailVerifiedAt;
  dynamic createdAt;
  dynamic updatedAt;
  dynamic fullname;
  dynamic mobile;
  dynamic imgPath;

  User(
      {this.id,
      this.firstname,
      this.lastname,
      this.username,
      this.referralId,
      this.languageId,
      this.email,
      this.countryCode,
      this.phoneCode,
      this.phone,
      this.balance,
      this.image,
      this.address,
      this.provider,
      this.providerId,
      this.status,
      this.identityVerify,
      this.addressVerify,
      this.twoFa,
      this.twoFaVerify,
      this.twoFaCode,
      this.emailVerification,
      this.smsVerification,
      this.verifyCode,
      this.sentAt,
      this.lastLogin,
      this.lastSeen,
      this.emailVerifiedAt,
      this.createdAt,
      this.updatedAt,
      this.fullname,
      this.mobile,
      this.imgPath});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstname = json['firstname'];
    lastname = json['lastname'];
    username = json['username'];
    referralId = json['referral_id'];
    languageId = json['language_id'];
    email = json['email'];
    countryCode = json['country_code'];
    phoneCode = json['phone_code'];
    phone = json['phone'];
    balance = json['balance'];
    image = json['image'];
    address = json['address'];
    provider = json['provider'];
    providerId = json['provider_id'];
    status = json['status'];
    identityVerify = json['identity_verify'];
    addressVerify = json['address_verify'];
    twoFa = json['two_fa'];
    twoFaVerify = json['two_fa_verify'];
    twoFaCode = json['two_fa_code'];
    emailVerification = json['email_verification'];
    smsVerification = json['sms_verification'];
    verifyCode = json['verify_code'];
    sentAt = json['sent_at'];
    lastLogin = json['last_login'];
    lastSeen = json['last_seen'];
    emailVerifiedAt = json['email_verified_at'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    fullname = json['fullname'];
    mobile = json['mobile'];
    imgPath = json['imgPath'];
    lastSeen = json['lastSeen'];
  }
}

class SellPost {
  dynamic id;
  dynamic userId;
  dynamic categoryId;
  dynamic title;
  dynamic price;
  dynamic details;
  dynamic comments;
  dynamic sellCharge;
  List<dynamic>? image;
  dynamic status;
  dynamic lockFor;
  dynamic lockAt;
  dynamic paymentLock;
  dynamic paymentStatus;
  dynamic paymentUuid;
  dynamic createdAt;
  dynamic updatedAt;
  List<dynamic>? imagePath;

  SellPost(
      {this.id,
      this.userId,
      this.categoryId,
      this.title,
      this.price,
      this.details,
      this.comments,
      this.sellCharge,
      this.image,
      this.status,
      this.lockFor,
      this.lockAt,
      this.paymentLock,
      this.paymentStatus,
      this.paymentUuid,
      this.createdAt,
      this.updatedAt,
      this.imagePath});

  SellPost.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    categoryId = json['category_id'];
    title = json['title'];
    price = json['price'];
    details = json['details'];
    comments = json['comments'];
    sellCharge = json['sell_charge'];
    image = json['image'].cast<String>();
    status = json['status'];
    lockFor = json['lock_for'];
    lockAt = json['lock_at'];
    paymentLock = json['payment_lock'];
    paymentStatus = json['payment_status'];
    paymentUuid = json['payment_uuid'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    imagePath = json['imagePath'].cast<String>();
  }
}
