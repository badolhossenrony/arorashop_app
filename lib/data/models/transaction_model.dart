class TransactionModel {
  Message? message;

  TransactionModel({this.message});

  TransactionModel.fromJson(Map<String, dynamic> json) {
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
  dynamic color;
  dynamic amount;
  dynamic currency;
  dynamic symbol;
  dynamic remarks;
  dynamic time;

  Data(
      {this.transactionId,
      this.color,
      this.amount,
      this.currency,
      this.symbol,
      this.remarks,
      this.time});

  Data.fromJson(Map<String, dynamic> json) {
    transactionId = json['transactionId'];
    color = json['color'];
    amount = json['amount'].toString();
    currency = json['currency'];
    symbol = json['currency_symbol'];
    remarks = json['remarks'];
    time = json['time'];
  }
}
