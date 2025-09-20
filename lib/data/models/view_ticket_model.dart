class ViewTicketModel {
  ViewTicketData? message;

  ViewTicketModel({this.message});

  ViewTicketModel.fromJson(Map<String, dynamic> json) {
    message = json['message'] != null
        ? new ViewTicketData.fromJson(json['message'])
        : null;
  }
}

class ViewTicketData {
  dynamic id;
  dynamic pageTitle;
  dynamic userImage;
  dynamic userUsername;
  dynamic status;
  List<Messages>? messages;

  ViewTicketData(
      {this.id,
      this.pageTitle,
      this.userImage,
      this.userUsername,
      this.status,
      this.messages});

  ViewTicketData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    pageTitle = json['page_title'];
    userImage = json['userImage'];
    userUsername = json['userUsername'];
    status = json['status'];
    if (json['messages'] != null) {
      messages = <Messages>[];
      json['messages'].forEach((v) {
        messages!.add(new Messages.fromJson(v));
      });
    }
  }
}

class Messages {
  dynamic id;
  dynamic ticketId;
  dynamic adminId;
  dynamic message;
  dynamic createdAt;
  dynamic updatedAt;
  dynamic adminImage;
  List<Attachments>? attachments;
  Admin? admin;

  Messages(
      {this.id,
      this.ticketId,
      this.adminId,
      this.message,
      this.createdAt,
      this.updatedAt,
      this.adminImage,
      this.attachments,
      this.admin});

  Messages.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    ticketId = json['ticket_id'];
    adminId = json['admin_id'];
    message = json['message'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    adminImage = json['adminImage'];
    if (json['attachments'] != null) {
      attachments = <Attachments>[];
      json['attachments'].forEach((v) {
        attachments!.add(new Attachments.fromJson(v));
      });
    }
    admin = json['admin'] != null ? new Admin.fromJson(json['admin']) : null;
  }
}

class Attachments {
  dynamic id;
  dynamic ticketMessageId;
  dynamic image;
  dynamic createdAt;
  dynamic updatedAt;
  dynamic attachmentPath;
  dynamic attachmentName;

  Attachments(
      {this.id,
      this.ticketMessageId,
      this.image,
      this.createdAt,
      this.updatedAt,
      this.attachmentPath,
      this.attachmentName});

  Attachments.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    ticketMessageId = json['ticket_message_id'];
    image = json['image'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    attachmentPath = json['attachment_path'];
    attachmentName = json['attachment_name'];
  }
}

class Admin {
  dynamic id;
  dynamic name;
  dynamic username;
  dynamic email;
  dynamic image;
  dynamic phone;
  dynamic address;
  List<dynamic>? adminAccess;
  dynamic lastLogin;
  dynamic imgPath;
  dynamic status;
  dynamic createdAt;
  dynamic updatedAt;

  Admin(
      {this.id,
      this.name,
      this.username,
      this.email,
      this.image,
      this.phone,
      this.address,
      this.adminAccess,
      this.lastLogin,
      this.imgPath,
      this.status,
      this.createdAt,
      this.updatedAt});

  Admin.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    username = json['username'];
    email = json['email'];
    image = json['image'];
    phone = json['phone'];
    address = json['address'];
    adminAccess = json['admin_access'].cast<String>();
    lastLogin = json['last_login'];
    imgPath = json['imgPath'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
}
