class WithdrawLogModel {
  Message? message;

  WithdrawLogModel({this.message});

  WithdrawLogModel.fromJson(Map<String, dynamic> json) {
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
  dynamic amount;
  dynamic amountInBase;
  dynamic currency;
  dynamic symbol;
  dynamic status;
  dynamic time;
  dynamic adminFeedback;

  Data(
      {this.transactionId,
      this.gateway,
      this.amount,
      this.amountInBase,
      this.currency,
      this.symbol,
      this.status,
      this.time,
      this.adminFeedback});

  Data.fromJson(Map<String, dynamic> json) {
    transactionId = json['transactionId'];
    gateway = json['gateway'];
    amount = json['amount'];
    amountInBase = json['amountInBase'];
    currency = json['payoutCurrency'];
    symbol = json['symbol'];
    status = json['status'];
    time = json['time'];
    adminFeedback = json['adminFeedback'];
  }
}
