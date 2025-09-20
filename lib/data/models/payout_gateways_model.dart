class PayoutModel {
  Message? message;

  PayoutModel({this.message});

  PayoutModel.fromJson(Map<String, dynamic> json) {
    message =
        json['message'] != null ? new Message.fromJson(json['message']) : null;
  }
}

class Message {
  List<Gateways>? gateways;

  Message({this.gateways});

  Message.fromJson(Map<String, dynamic> json) {
    if (json['gateways'] != null) {
      gateways = <Gateways>[];
      json['gateways'].forEach((v) {
        gateways!.add(new Gateways.fromJson(v));
      });
    }
  }
}

class Gateways {
  dynamic id;
  dynamic code;
  dynamic name;
  dynamic logo;
  dynamic description;
  List<dynamic>? supportedCurrency;
  List<PayoutCurrencies>? payoutCurrencies;

  Gateways(
      {this.id,
      this.code,
      this.name,
      this.logo,
      this.description,
      this.supportedCurrency,
      this.payoutCurrencies});

  Gateways.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    code = json['code'];
    name = json['name'];
    logo = json['logo'];
    description = json['description'];
    supportedCurrency = json['supported_currency'].cast<String>();
    if (json['payout_currencies'] != null) {
      payoutCurrencies = <PayoutCurrencies>[];
      json['payout_currencies'].forEach((v) {
        payoutCurrencies!.add(new PayoutCurrencies.fromJson(v));
      });
    }
  }
}

class PayoutCurrencies {
  dynamic name;
  dynamic currencySymbol;
  dynamic conversionRate;
  dynamic minLimit;
  dynamic maxLimit;
  dynamic percentageCharge;
  dynamic fixedCharge;

  PayoutCurrencies(
      {this.name,
      this.currencySymbol,
      this.conversionRate,
      this.minLimit,
      this.maxLimit,
      this.percentageCharge,
      this.fixedCharge});

  PayoutCurrencies.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    currencySymbol = json['currency_symbol'];
    conversionRate = json['conversion_rate'];
    minLimit = json['min_limit'];
    maxLimit = json['max_limit'];
    percentageCharge = json['percentage_charge'];
    fixedCharge = json['fixed_charge'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['currency_symbol'] = this.currencySymbol;
    data['conversion_rate'] = this.conversionRate;
    data['min_limit'] = this.minLimit;
    data['max_limit'] = this.maxLimit;
    data['percentage_charge'] = this.percentageCharge;
    data['fixed_charge'] = this.fixedCharge;
    return data;
  }
}
