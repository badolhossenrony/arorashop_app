

class ShopGatewayModel {
    Message? message;

    ShopGatewayModel({
        this.message,
    });

    factory ShopGatewayModel.fromJson(Map<String, dynamic> json) => ShopGatewayModel(
        message: json["message"] == null ? null : Message.fromJson(json["message"]),
    );

}

class Message {
    List<Gateways>? gateways;
    
    Message({
        this.gateways,
    });

    factory Message.fromJson(Map<String, dynamic> json) => Message(
        gateways: json["gateways"] == null ? [] : List<Gateways>.from(json["gateways"]!.map((x) => Gateways.fromJson(x))),
    );

}

class Gateways {
    dynamic id;
    dynamic code;
    dynamic name;
    dynamic image;
    List<dynamic>? supportedCurrency;
    List<ReceivableCurrency>? receivableCurrencies;
    dynamic description;
    dynamic currencyType;
    dynamic environment;
    dynamic note;

    Gateways({
        this.id,
        this.code,
        this.name,
        this.image,
        this.supportedCurrency,
        this.receivableCurrencies,
        this.description,
        this.currencyType,
        this.environment,
        this.note,
    });

    factory Gateways.fromJson(Map<String, dynamic> json) => Gateways(
        id: json["id"],
        code: json["code"],
        name: json["name"],
        image: json["image"],
        supportedCurrency: json["supported_currency"] == null ? [] : List<String>.from(json["supported_currency"]!.map((x) => x)),
        receivableCurrencies: json["receivable_currencies"] == null ? [] : List<ReceivableCurrency>.from(json["receivable_currencies"]!.map((x) => ReceivableCurrency.fromJson(x))),
        description: json["description"],
        currencyType: json["currency_type"],
        environment: json["environment"],
        note: json["note"],
    );

}

class ReceivableCurrency {
    dynamic currency;
    dynamic name;
    dynamic currencySymbol;
    dynamic conversionRate;
    dynamic minLimit;
    dynamic maxLimit;
    dynamic percentageCharge;
    dynamic fixedCharge;

    ReceivableCurrency({
        this.currency,
        this.name,
        this.currencySymbol,
        this.conversionRate,
        this.minLimit,
        this.maxLimit,
        this.percentageCharge,
        this.fixedCharge,
    });

    factory ReceivableCurrency.fromJson(Map<String, dynamic> json) => ReceivableCurrency(
        currency: json["currency"],
        name: json["name"],
        currencySymbol: json["currency_symbol"],
        conversionRate: json["conversion_rate"],
        minLimit: json["min_limit"],
        maxLimit: json["max_limit"],
        percentageCharge: json["percentage_charge"],
        fixedCharge: json["fixed_charge"],
    );

}
