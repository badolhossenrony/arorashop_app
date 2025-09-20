class PaymentLogModel {
  Message? message;

  PaymentLogModel({this.message});

  PaymentLogModel.fromJson(Map<String, dynamic> json) {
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
  dynamic transactionId;
  dynamic gateway;
  dynamic currency;
  dynamic amount;
  dynamic charge;
  dynamic status;
  dynamic time;

  Data(
      {this.transactionId,
      this.gateway,
      this.currency,
      this.amount,
      this.charge,
      this.status,
      this.time});

  Data.fromJson(Map<String, dynamic> json) {
    transactionId = json['transactionId'];
    gateway = json['gateway'];
    currency = json['currency'];
    amount = json['amount'];
    charge = json['charge'];
    status = json['status'];
    time = json['time'];
  }
}
