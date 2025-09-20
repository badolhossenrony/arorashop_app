class SupportTicketListModel {
  Message? message;

  SupportTicketListModel({this.message});

  SupportTicketListModel.fromJson(Map<String, dynamic> json) {
    message =
        json['message'] != null ? new Message.fromJson(json['message']) : null;
  }
}

class Message {
  List<Data>? data;

  Message({this.data});

  Message.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(v));
      });
    }
  }
}

class Data {
  String? ticket;
  String? subject;
  String? status;
  String? lastReply;

  Data({this.ticket, this.subject, this.status, this.lastReply});

  Data.fromJson(Map<String, dynamic> json) {
    ticket = json['ticket'];
    subject = json['subject'];
    status = json['status'];
    lastReply = json['lastReply'];
  }
}
