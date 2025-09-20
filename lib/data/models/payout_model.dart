class PayoutModel {
  Message? message;

  PayoutModel({this.message});

  PayoutModel.fromJson(Map<String, dynamic> json) {
    message =
        json['message'] != null ? new Message.fromJson(json['message']) : null;
  }
}

class Message {
  List<PayoutGateways>? gateways;

  Message({this.gateways});

  Message.fromJson(Map<String, dynamic> json) {
    if (json['gateways'] != null) {
      gateways = <PayoutGateways>[];
      json['gateways'].forEach((v) {
        gateways!.add(new PayoutGateways.fromJson(v));
      });
    }
  }
}

class GatewaysModel {
  List<PayoutGateways>? gateways;

  GatewaysModel({
    this.gateways,
  });

  factory GatewaysModel.fromJson(Map<String, dynamic> json) => GatewaysModel(
        gateways: json["message"] == null
            ? []
            : List<PayoutGateways>.from(
                json["message"].map((x) => PayoutGateways.fromJson(x))),
      );
}

class PayoutGateways {
  dynamic id;
  dynamic name;
  dynamic code;
  dynamic currency;
  dynamic symbol;
  dynamic conventionRate;
  dynamic minAmount;
  dynamic maxAmount;
  dynamic percentageCharge;
  dynamic fixedCharge;
  dynamic image;

  PayoutGateways(
      {this.id,
      this.name,
      this.code,
      this.currency,
      this.symbol,
      this.conventionRate,
      this.minAmount,
      this.maxAmount,
      this.percentageCharge,
      this.fixedCharge,
      this.image});

  PayoutGateways.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    code = json['code'];
    currency = json['currency'];
    symbol = json['currencySymbol'];
    conventionRate = json['convention_rate'];
    minAmount = json['minimumAmount'];
    maxAmount = json['maximumAmount'];
    percentageCharge = json['percentage_charge'];
    fixedCharge = json['fixedCharge'];
    image = json['image'];
  }
}
