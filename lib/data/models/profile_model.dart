class ProfileModel {
  String? status;
  Message? message;

  ProfileModel({this.status, this.message});

  ProfileModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message =
        json['message'] != null ? new Message.fromJson(json['message']) : null;
  }
}

class Message {
  dynamic userImage;
  String? userJoinDate;
  String? userFirstName;
  String? userLastName;
  String? userUsername;
  String? userEmail;
  String? userPhone;
  dynamic userLanguageId;
  dynamic userAddress;
  bool? userIdentityVerifyFromShow;
  String? userIdentityVerifyMsg;
  bool? userAddressVerifyFromShow;
  String? userAddressVerifyMsg;
  List<Languages>? languages;
  List<IdentityFormList>? identityFormList;

  Message(
      {this.userImage,
      this.userJoinDate,
      this.userFirstName,
      this.userLastName,
      this.userUsername,
      this.userEmail,
      this.userPhone,
      this.userLanguageId,
      this.userAddress,
      this.userIdentityVerifyFromShow,
      this.userIdentityVerifyMsg,
      this.userAddressVerifyFromShow,
      this.userAddressVerifyMsg,
      this.languages,
      this.identityFormList});

  Message.fromJson(Map<String, dynamic> json) {
    userImage = json['userImage'];
    userJoinDate = json['userJoinDate'];
    userFirstName = json['userFirstName'];
    userLastName = json['userLastName'];
    userUsername = json['userUsername'];
    userEmail = json['userEmail'];
    userPhone = json['userPhone'];
    userLanguageId = json['userLanguageId'];
    userAddress = json['userAddress'] ?? '';
    userIdentityVerifyFromShow = json['userIdentityVerifyFromShow'];
    userIdentityVerifyMsg = json['userIdentityVerifyMsg'];
    userAddressVerifyFromShow = json['userAddressVerifyFromShow'];
    userAddressVerifyMsg = json['userAddressVerifyMsg'];
    if (json['languages'] != null) {
      languages = <Languages>[];
      json['languages'].forEach((v) {
        languages!.add(new Languages.fromJson(v));
      });
    }
    if (json['identityFormList'] != null) {
      identityFormList = <IdentityFormList>[];
      json['identityFormList'].forEach((v) {
        identityFormList!.add(new IdentityFormList.fromJson(v));
      });
    }
  }
}

class Languages {
  int? id;
  String? name;
  String? shortName;
  dynamic flag;
  int? isActive;
  int? rtl;
  String? createdAt;
  String? updatedAt;

  Languages(
      {this.id,
      this.name,
      this.shortName,
      this.flag,
      this.isActive,
      this.rtl,
      this.createdAt,
      this.updatedAt});

  Languages.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    shortName = json['short_name'];
    flag = json['flag'];
    isActive = json['is_active'];
    rtl = json['rtl'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
}

class IdentityFormList {
  int? id;
  String? name;
  String? slug;
  ServicesForm? servicesForm;
  int? status;
  String? createdAt;
  String? updatedAt;

  IdentityFormList(
      {this.id,
      this.name,
      this.slug,
      this.servicesForm,
      this.status,
      this.createdAt,
      this.updatedAt});

  IdentityFormList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    slug = json['slug'];
    servicesForm = json['services_form'] != null
        ? new ServicesForm.fromJson(json['services_form'])
        : null;
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
}

class ServicesForm {
  FrontPage? frontPage;
  FrontPage? rearPage;
  FrontPage? passportNumber;
  FrontPage? address;
  FrontPage? passportImage;
  FrontPage? nidNumber;

  ServicesForm(
      {this.frontPage,
      this.rearPage,
      this.passportNumber,
      this.address,
      this.passportImage,
      this.nidNumber});

  ServicesForm.fromJson(Map<String, dynamic> json) {
    frontPage = json['FrontPage'] != null
        ? new FrontPage.fromJson(json['FrontPage'])
        : null;
    rearPage = json['RearPage'] != null
        ? new FrontPage.fromJson(json['RearPage'])
        : null;
    passportNumber = json['PassportNumber'] != null
        ? new FrontPage.fromJson(json['PassportNumber'])
        : null;
    address = json['Address'] != null
        ? new FrontPage.fromJson(json['Address'])
        : null;
    passportImage = json['PassportImage'] != null
        ? new FrontPage.fromJson(json['PassportImage'])
        : null;
    nidNumber = json['NidNumber'] != null
        ? new FrontPage.fromJson(json['NidNumber'])
        : null;
  }
}

class FrontPage {
  String? fieldName;
  String? fieldLevel;
  String? type;
  String? fieldLength;
  String? lengthType;
  String? validation;

  FrontPage(
      {this.fieldName,
      this.fieldLevel,
      this.type,
      this.fieldLength,
      this.lengthType,
      this.validation});

  FrontPage.fromJson(Map<String, dynamic> json) {
    fieldName = json['field_name'];
    fieldLevel = json['field_level'];
    type = json['type'];
    fieldLength = json['field_length'];
    lengthType = json['length_type'];
    validation = json['validation'];
  }
}
