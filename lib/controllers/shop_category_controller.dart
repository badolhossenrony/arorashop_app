import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:gamers_arena/controllers/bindings/controller_index.dart';
import 'package:gamers_arena/data/models/card_details_model.dart';
import 'package:gamers_arena/data/source/error/check_status.dart';
import 'package:gamers_arena/utils/services/helpers.dart';
import 'package:gamers_arena/views/screens/payment_and_addFund/manual_payment_screen.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../config/app_colors.dart';
import '../data/models/shop_gateway_model.dart' as payment;
import '../data/models/topup_details_model.dart';
import '../data/repositories/shop_category_repo.dart';
import '../routes/routes_name.dart';
import '../utils/app_constants.dart';
import '../utils/services/localstorage/addCart_model.dart';
import '../utils/services/localstorage/hive.dart';
import '../utils/services/localstorage/init_hive.dart';
import '../utils/services/localstorage/keys.dart';
import 'package:http/http.dart' as http;
import '../views/screens/payment_and_addFund/card_payment/card_payment_screen.dart';
import '../views/screens/payment_and_addFund/paynow_webview_screen.dart';
import '../views/screens/success/payment_success_screen.dart';
import '../views/widgets/app_payment_fail.dart';
import '../views/widgets/app_payment_success.dart';

class ShopCategoryController extends GetxController {
  static ShopCategoryController get to => Get.find<ShopCategoryController>();
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String selectedCategory = 'topUp';

  int selectedServiceIndex = -1;
  String selectedServiceId = "";
  int selectedGatewayIndex = -1;
  TextEditingController gatewayEditingController = TextEditingController();

  //----These data will be displayed in the page
  String subTotal = "0.00";
  String discount = "0.00";
  String payable = "0.00";
  // this variable is used 2 functions; 1) getBaseAmount 2) getPurchaseDetails
  String totalPayByGateway = "0.00";

  //---This data is from shop details
  String shopItemPrice = "0.0";
  //---status 1 = active; status 0 = inactive;
  // if the discount status is 0 then discount will be always 0 because it's inactive
  int discountStatus = -1;
  //---type 1 = percentage; type 0 = amount;
  int discountType = -1;
  String discountAmount = "0.00";

  //---GET SHOP DETAILS DATA
  // Future getShopData(
  //     {String? type,
  //     int? index,
  //     TopUpDetails? topUpDetails,
  //     GiftCardDetails? giftCardDetails}) async {
  //   try {
  //     if (type == 'GiftCard') {
  //       shopItemPrice = giftCardDetails!.activeServices!
  //           .where((e) =>
  //               e.giftCardActiveCodes != null &&
  //               e.giftCardActiveCodes!.isNotEmpty)
  //           .toList()[index!]
  //           .price
  //           .toString();
  //       discountStatus = int.parse(giftCardDetails.discountStatus.toString());
  //       discountType = int.parse(giftCardDetails.discountType.toString());
  //       discountAmount = giftCardDetails.discountAmount.toString();
  //       update();
  //     } else if (type == 'Topup') {
  //       shopItemPrice = topUpDetails!.activeServices![index!].price.toString();
  //       discountStatus = int.parse(topUpDetails.discountStatus.toString());
  //       discountType = int.parse(topUpDetails.discountType.toString());
  //       discountAmount = topUpDetails.discountAmount.toString();
  //       update();
  //     }
  //   } catch (e) {
  //     Helpers.showSnackBar(msg: e.toString());
  //   }
  // }

  //----GET PAYMENT GATEWAY DATA
  //---These data are from payment gateway
  String gatewayName = "";
  String gatewayCode = "";
  String gatewayId = "0";
  int selectedGatewayType = 0;
  Future getGatewayData(index) async {
    //---GATEWAY DATA
    payment.Gateways data = isGatewaySearching
        ? searchedGatewayItem[index]
        : paymentGatewayList[index];
    gatewayName = data.name;
    gatewayId = data.id.toString();
    // get the selected list and filter it
    var selectedGatewayElement =
        await paymentGatewayList.where((e) => e.name == data.name).toList();
    for (var i in selectedGatewayElement) {
      // check which type of gateway is selected
      // 1 = manual payement; 2 = other payment; 3 = card payment
      if (i.id! > 999) {
        selectedGatewayType = 1;
      } else if (i.code.toString().trim().toLowerCase() == "securionpay" ||
          i.code.toString().trim().toLowerCase() == "authorizenet") {
        selectedGatewayType = 3;
      } else {
        selectedGatewayType = 2;
      }
    }
  }

  bool isShopDetailsLoading = false;
  List<payment.Gateways> paymentGatewayList = [];
  List<ManualPaymentDynamicFormModel> manualPaymentElementList = [];

  bool is_crypto = false;
  // for filtering the wallet payment. in shop section wallet payment will active. in add fund wallet payment will be disabled
  bool isFromShopDetails = false;

  Future getPaymentGateway(data) async {
    // if the payment gateways are from add fund and gateway field is null
    if (data['message']['gateways'] is List) {
      paymentGatewayList = [];

      // add wallet payment gateway manually
      if (isFromShopDetails == true)
        paymentGatewayList.add(payment.Gateways(
          id: -1,
          name: "Wallet",
          code: "wallet",
          currencyType: 1,
          supportedCurrency: ['${HiveHelp.read(Keys.baseCurrency)}'],
          receivableCurrencies: [
            payment.ReceivableCurrency(
              name: "${HiveHelp.read(Keys.baseCurrency)}",
              currencySymbol: "${HiveHelp.read(Keys.baseCurrencySymbol)}",
              conversionRate: "1",
              minLimit: "1",
              maxLimit: "1",
              percentageCharge: "0",
              fixedCharge: "0",
            )
          ],
          note: "",
          description: "Payment from your wallet balance",
          image: "$rootImageDir/wallet_payment.png",
        ));

      paymentGatewayList
          .addAll(payment.ShopGatewayModel.fromJson(data).message!.gateways!);

      getNeededGatewayKeys(data['message']['gateways']);
      // filter manual payment list
      manualPaymentElementList = [];
      List allList = data['message']['gateways'];
      var manualList = allList.where((e) => e['id'] > 999).toList();
      // filter the dynamic field data of manual payments
      Map<String, dynamic> fieldList = {};
      for (var i in manualList) {
        if (i['parameters'] != null) {
          fieldList.addAll(i['parameters']);
        }
        fieldList.forEach((key, value) {
          manualPaymentElementList.add(ManualPaymentDynamicFormModel(
            gatewayName: i['name'],
            note: i['note'] ?? "",
            fieldName: value['field_name'] ?? "",
            fieldLevel: value['field_label'] ?? "",
            type: value['type'] ?? "",
            validation: value['validation'] ?? "",
          ));
        });
      }
      update();
    }
  }

  List<payment.Gateways> searchedGatewayItem = [];
  bool isGatewaySearching = false;
  TextEditingController gatewaySearchCtrl = TextEditingController();
  queryPaymentGateway(String v) {
    searchedGatewayItem = paymentGatewayList
        .where((e) => e.name.toString().toLowerCase().contains(v.toLowerCase()))
        .toList();
    selectedGatewayIndex = -1;
    if (v.isEmpty) {
      isGatewaySearching = false;
      searchedGatewayItem.clear();
      update();
    } else if (v.isNotEmpty) {
      isGatewaySearching = true;
      update();
    }
    update();
  }

  dynamic selectedCurrency = null;
  TextEditingController amountCtrl = TextEditingController();
  List<payment.ReceivableCurrency> receivableCurrencies = [];
  List<dynamic> supportedCurrencyList = [];
  Future getSelectedGatewayData(index) async {
    var data = isGatewaySearching == true
        ? searchedGatewayItem[index]
        : paymentGatewayList[index];
    gatewayId = data.id.toString();
    gatewayName = data.name;
    gatewayCode = data.code.toString().trim().toLowerCase();
    if (data.currencyType.toString() == "0") {
      is_crypto = true;
    }
    if (data.currencyType.toString() == "1") {
      is_crypto = false;
    }
    amountCtrl.clear();
    amountValue = "";

    // get the selected payment gateway's currency for getting the min, max, charge
    receivableCurrencies = [];
    if (data.receivableCurrencies != null) {
      receivableCurrencies = data.receivableCurrencies!;
    }
    // get the supported currencies for displaying in the payout page
    supportedCurrencyList = [];
    if (data.supportedCurrency != null) {
      supportedCurrencyList = data.supportedCurrency!;
      // this code is for moneyTransfer payment
      if (supportedCurrencyList.isNotEmpty) {
        // check the stripe gateway and fixed currency for SDK's payment
        if (gatewayCode.trim().toLowerCase() == "stripe") {
          selectedCurrency = "USD";
          supportedCurrencyList = ["USD"];
          getSelectedCurrencyData(selectedCurrency);

          update();
        }
        // if the payment gateway is other and not stripe
        else {
          selectedCurrency = supportedCurrencyList[0].toString();
          getSelectedCurrencyData(selectedCurrency);
        }
      } else {
        Helpers.showSnackBar(msg: "No supported currency found!");
      }
    }

    update();
  }

  String amountValue = "";
  bool isFollowedTransactionLimit = true;
  onChangedAmount(v) {
    amountValue = v.toString();
    if (v.toString().isNotEmpty) {
      // this function is only execute for add fund because amountValue is empty
      // not excute in shopDetails
      getBaseAmount();
      if ((double.parse(v.toString()) >= double.parse(minAmount)) &&
          (double.parse(v.toString()) <= double.parse(maxAmount))) {
        isFollowedTransactionLimit = true;
      } else {
        isFollowedTransactionLimit = false;
      }
    }
    update();
  }

  // get the selected currency data
  String minAmount = "0.00";
  String maxAmount = "0.00";
  String charge = "0.00";
  String percentageCharge = "0.00";
  String conversion_rate = "0.00";
  String percentage = "0";
  Future getSelectedCurrencyData(value) async {
    try {
      var selectedCurr = await receivableCurrencies.firstWhere((e) {
        return e.name == value ||
            e.currency == value ||
            e.currencySymbol == value;
      });
      minAmount = selectedCurr.minLimit.toString();
      maxAmount = selectedCurr.maxLimit.toString();
      charge = selectedCurr.fixedCharge.toString();
      percentageCharge = selectedCurr.percentageCharge.toString();
      conversion_rate = selectedCurr.conversionRate.toString();
      percentage = selectedCurr.percentageCharge.toString();
      // this function is only execute for add fund because amountValue is empty
      // not excute in shopDetails
      getBaseAmount();
      // only shop details page
      if (type != 'top_up' && type != 'card') {
        getPurchaseDetails();
      }
      update();
    } catch (e, trace) {
      debugPrint(e.toString() + trace.toString());
      Helpers.showSnackBar(msg: e.toString());
    }
  }

  // get the amount in base currency
  String totalChargedAmount = "0.00";
  String payoutAmountInBaseCurrency = "0.00";
  String totalPayoutAmountInBaseCurrency = "0.00";
  getBaseAmount() {
    try {
      if (amountValue.isNotEmpty && selectedCurrency != null) {
        totalChargedAmount =
            (double.parse(amountValue.toString()) + double.parse(charge))
                .toStringAsFixed(2);
        totalPayByGateway = totalChargedAmount; // for paying by payment gateway
        payoutAmountInBaseCurrency = ((double.parse(amountValue.toString())) /
                double.parse(conversion_rate))
            .toStringAsFixed(2);
        totalPayoutAmountInBaseCurrency =
            ((double.parse(amountValue.toString()) + double.parse(charge)) /
                    double.parse(conversion_rate))
                .toStringAsFixed(2);
        update();
      }
    } catch (e) {
      Helpers.showSnackBar(msg: e.toString());
    }
  }

//---CALCULATE PURHASE DETAILS
//---discountType 1 = percentage; discountType 0 = amount;
//---discountStatus 1 = active; 0 = inactive;
  bool isValidPurchase = false;
  getPurchaseDetails() {
    try {
      if (discountStatus == 1) {
        if (discountType == 1) {
          discount =
              ((double.parse(shopItemPrice) * int.parse(discountAmount)) / 100)
                  .toStringAsFixed(2);
        } else if (discountType == 0) {
          discount = double.parse(discountAmount).toStringAsFixed(2);
        }
        String calculatedDiscountPrice =
            (double.parse(shopItemPrice) - double.parse(discount))
                .toStringAsFixed(2);
        // get the subTotal in selected currency with discount
        subTotal = (double.parse(calculatedDiscountPrice) *
                double.parse(conversion_rate))
            .toStringAsFixed(2);
      } else if (discountStatus == 0) {
        discount = "0.0";
        subTotal = (double.parse(shopItemPrice) * double.parse(conversion_rate))
            .toStringAsFixed(2);
      }
      payable =
          (double.parse(subTotal) + double.parse(charge)).toStringAsFixed(2);
      totalPayByGateway = payable;

      if (totalPayByGateway.isNotEmpty &&
          minAmount.isNotEmpty &&
          maxAmount.isNotEmpty &&
          selectedServiceIndex != -1 &&
          selectedGatewayIndex != -1) {
        if (double.parse(totalPayByGateway) >= double.parse(minAmount) &&
            double.parse(totalPayByGateway) <= double.parse(maxAmount)) {
          isValidPurchase = true;
        } else {
          if (gatewayCode == "wallet" && double.parse(totalPayByGateway) > 0) {
            isValidPurchase = true;
          } else {
            isValidPurchase = false;
            Helpers.showSnackBar(
                msg: "This currency is not availabe for this transaction.");
          }
        }
      }
    } catch (e) {
      Helpers.showSnackBar(msg: e.toString());
    }
  }

  // get buy id make payment details

  getBuyIdMakePayment() {
    try {
      if (shopItemPrice.isNotEmpty && conversion_rate.isNotEmpty) {
        subTotal = (double.parse(shopItemPrice) * double.parse(conversion_rate))
            .toStringAsFixed(2);
        payable =
            (double.parse(subTotal) + double.parse(charge)).toStringAsFixed(2);
        totalPayByGateway = payable;
        if (totalPayByGateway.isNotEmpty &&
            minAmount.isNotEmpty &&
            maxAmount.isNotEmpty &&
            selectedGatewayIndex != -1) {
          if (double.parse(totalPayByGateway) >= double.parse(minAmount) &&
              double.parse(totalPayByGateway) <= double.parse(maxAmount)) {
            isValidPurchase = true;
          } else {
            if (gatewayCode == "wallet" &&
                double.parse(totalPayByGateway) > 0) {
              isValidPurchase = true;
            } else {
              isValidPurchase = false;
              Helpers.showSnackBar(
                  msg: "This currency is not availabe for this transaction.");
            }
          }
        }
        update();
      }
    } catch (e) {
      Helpers.showSnackBar(msg: e.toString());
    }
  }

  List<TopupDetailsModel> topupDetailsList = [];
  List<TopupDynamicForm> topupDynamicFormList = [];
  bool hasReviewButton = false;
  Future getTopupDetails(
      {required String slug, bool? isFromReviewSubmit = false}) async {
    if (isFromReviewSubmit == false) isShopDetailsLoading = true;
    update();
    http.Response response = await ShopCategoryRepo.getTopupDetails(slug: slug);
    topupDetailsList = [];
    topupDynamicFormList = [];
    paymentGatewayList = [];
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        hasReviewButton = data['message'] == null ||
                data['message']['reviewStatic'] == null ||
                data['message']['reviewStatic']['hasAlreadyOrdered'] == null
            ? false
            : data['message']['reviewStatic']['hasAlreadyOrdered'];
        topupDetailsList.add(TopupDetailsModel.fromJson(data));
        // filter the topup_details dynamic field data
        await getDynamicData(data);
        await filterData();
        //--------get the payment gateway list------//
        await getPaymentGateway(data);
        if (isFromReviewSubmit == false) isShopDetailsLoading = false;
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);

        topupDetailsList = [];
        if (isFromReviewSubmit == false) isShopDetailsLoading = false;
        update();
      }
    } else {
      Helpers.showSnackBar(msg: response.body);
      topupDetailsList = [];
      if (isFromReviewSubmit == false) isShopDetailsLoading = false;
      isShopDetailsLoading = false;
      update();
    }
  }

  dynamic selectedOption;
  Future getDynamicData(data) async {
    topupDynamicFormList = [];
    if (data['message']['topUp']['order_information'] != null) {
      if (data['message']['topUp']['order_information'] is List) {
        List dynamicList = data['message']['topUp']['order_information'];

        for (var i in dynamicList) {
          // dynamic field
          List<Options>? options = [];

          if (i['option'] != null && i['option'] is Map) {
            Map<String, dynamic> optionMap = i['option'];
            optionMap.forEach((optionKey, optionVal) {
              options.add(Options(name: optionKey, value: optionVal));
            });
          }

          topupDynamicFormList.add(
            TopupDynamicForm(
              field_value: i['field_value'],
              field_name: i['field_name'],
              field_placeholder: i['field_placeholder'],
              field_type: i['field_type'],
              options: options,
            ),
          );
        }

        update();
      }
    }
  }

  // card details
  List<CardDetailsModel> cardDetailsList = [];
  Future getCardDetails(
      {required String id, bool? isFromReviewSubmit = false}) async {
    if (isFromReviewSubmit == false) isShopDetailsLoading = true;
    update();
    http.Response response = await ShopCategoryRepo.getCardDetails(id: id);
    cardDetailsList = [];
    paymentGatewayList = [];
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        hasReviewButton = data['message'] == null ||
                data['message']['reviewStatic'] == null ||
                data['message']['reviewStatic']['hasAlreadyOrdered'] == null
            ? false
            : data['message']['reviewStatic']['hasAlreadyOrdered'];
        cardDetailsList.add(CardDetailsModel.fromJson(data));
        //--------get the payment gateway list------//
        await getPaymentGateway(data);
        if (isFromReviewSubmit == false) isShopDetailsLoading = false;
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);

        cardDetailsList = [];
        if (isFromReviewSubmit == false) isShopDetailsLoading = false;
        update();
      }
    } else {
      Helpers.showSnackBar(msg: response.body);
      cardDetailsList = [];
      if (isFromReviewSubmit == false) isShopDetailsLoading = false;
      isShopDetailsLoading = false;
      update();
    }
  }

  //---------------add review------------------------//
  TextEditingController reviewEditingCtrlr = TextEditingController();
  bool isReviewSubmitting = false;
  Future addRating({Map<String, dynamic>? fields, required String slug}) async {
    isReviewSubmitting = true;
    update();
    http.Response response = await ShopCategoryRepo.topupReview(fields: fields);
    isReviewSubmitting = false;
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      ApiStatus.checkStatus(data['status'], data['message']);
      if (data['status'] == "success") {
        getTopupDetails(slug: slug, isFromReviewSubmit: true);
        reviewEditingCtrlr.clear();
        update();
      }
    } else {
      if (response.statusCode == 401) {
        Helpers.showSnackBar(msg: response.body.toString());
      } else {
        Helpers.showSnackBar(msg: "Something went wrong!");
      }
    }
  }

  double rating = 5.00;
  onRatingUpdate(v) {
    rating = v;
    update();
  }

  onReviwSubmit(
      {required Map<String, dynamic> fields, required String slug}) async {
    if (rating == 0.00) {
      Helpers.showSnackBar(msg: "Please provide a rating to proceed.");
    } else if (reviewEditingCtrlr.text.isEmpty) {
      Helpers.showSnackBar(msg: "Review field is required");
    } else {
      Helpers.hideKeyboard();
      await addRating(fields: fields, slug: slug);
    }
    update();
  }

  Widget ratingExpression() {
    if (rating == 0.00) {
      return SizedBox();
    } else if (rating >= 1 && rating <= 1.5) {
      return Icon(
        Icons.sentiment_dissatisfied_sharp,
        size: 30.h,
      );
    } else if (rating >= 2 && rating <= 2.5) {
      return Icon(
        Icons.mood_bad,
        size: 30.h,
      );
    } else if (rating >= 3 && rating <= 3.5) {
      return Icon(
        Icons.sentiment_dissatisfied,
        size: 30.h,
      );
    } else if (rating >= 4 && rating <= 4.5) {
      return Icon(
        Icons.sentiment_satisfied_alt,
        size: 30.h,
      );
    } else if (rating == 5) {
      return Icon(
        Icons.mood,
        size: 30.h,
      );
    }
    update();
    return SizedBox();
  }

  //---------------Coupon Apply------------------------//
  TextEditingController couponEditingCtrl = TextEditingController();
  bool onApplyingCoupon = false;
  String couponDiscount = '';
  String couponAmountWithDiscount = '';
  Future couponApply({Map<String, dynamic>? fields}) async {
    onApplyingCoupon = true;
    update();
    http.Response response =
        await ShopCategoryRepo.applyCouponUrl(fields: fields);
    onApplyingCoupon = false;
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      couponEditingCtrl.clear();
      if (data['status'] == "success") {
        couponDiscount = data['message']['discount'].toString();
        couponAmountWithDiscount = data['message']['amount'].toString();
        await calculateCartAmount();
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
      }
    } else {
      Helpers.showSnackBar(msg: "Something went wrong!");
    }
  }

  Future onApplyCoupon() async {
    if (couponEditingCtrl.text.isEmpty) {
      Helpers.showSnackBar(msg: "Please enter a coupon code to proceed.");
    } else {
      await couponApply(
        fields: {
          "utr": utr,
          "couponCode": couponEditingCtrl.text,
        },
      );
      update();
    }
  }

  //--------------addToCart------------------------//
  int selectedIndex = -1;
  int quantity = 1;
  Future addToCart(
      {bool? isQuantityUpdatedInProductDetailsPage = false,
      String? rating}) async {
    try {
      String key =
          'key_${cardDetailsList[0].message!.details!.services![selectedServiceIndex].id.toString()}';

      // if the item is already in wishlisted then just update the quantity
      if (storedLocalCartItem.containsKey(key)) {
        AddCartModel existingCartData = storedLocalCartItem.get(key);
        int updatedQuantity = existingCartData.quantity;

        updatedQuantity += quantity;

        final updatedItem =
            existingCartData.copyWith(quantity: updatedQuantity);
        storedLocalCartItem.put(key, updatedItem);
      }
      // if the item is not added in wishlist then add to the wishlist
      else {
        var data = cardDetailsList[0]
            .message!
            .details!
            .services![selectedServiceIndex];
        var cartItem = AddCartModel(
          id: data.id,
          img: data.imagePath.toString(),
          title: data.name,
          avgRating: rating.toString(),
          currencySymbol: data.currencySymbol,
          price: data.discountedPriceWithoutDiscount.toString(),
          discount: data.discountedAmount.toString(),
          quantityUnit: '1',
          quantity: quantity,
        );
        storedLocalCartItem.put(key, cartItem);
        update();
      }
      Helpers.showToast(
        msg: "Added to the cart",
        bgColor: AppColors.whiteColor,
        textColor: AppColors.blackColor,
      );
    } catch (e) {
      Helpers.showSnackBar(msg: e.toString());
    }
  }

  Future removeFromCart(String key) async {
    try {
      storedLocalCartItem.delete(key);
      Helpers.showToast(
        msg: "Item removed from the cart",
        bgColor: AppColors.whiteColor,
        textColor: AppColors.blackColor,
      );
      update();
    } catch (e) {
      Helpers.showSnackBar(msg: e.toString());
    }
  }

  Future manageQuantity(int i, dynamic key, {bool? isDecrease = false}) async {
    try {
      selectedIndex = i;
      if (selectedIndex == i) {
        AddCartModel existingCartData = storedLocalCartItem.get(key);
        int updatedQuantity = existingCartData.quantity;
        // increase quantity
        if (isDecrease == false) {
          updatedQuantity += 1;
        }
        // decrease quantity
        else if (isDecrease == true) {
          if (existingCartData.quantity > 1) {
            updatedQuantity -= 1;
          }
        }

        final updatedData =
            existingCartData.copyWith(quantity: updatedQuantity);
        await storedLocalCartItem.put(key, updatedData);
      }
      update();
    } catch (e) {
      Helpers.showSnackBar(msg: e.toString());
    }
  }

  // calculate amount for checkout page
  String total = "0.00";
  double itemPrice = 0.00;
  double totalCartDiscount = 0.00;
  int totalQuantity = 0;
  String cartCurrencySymbol = "";
  // for checking delivery charge based on quantity in checkout page
  int storedTotalQuantity = 0;
  bool isFromMyCartPayment = false;
  Future calculateCartAmount() async {
    try {
      double totalCalculatedAmount = 0.00;
      totalCartDiscount = 0.00;
      storedTotalQuantity = 0;

      if (storedLocalCartItem != null && storedLocalCartItem.isNotEmpty) {
        for (int i = 0; i < storedLocalCartItem.length; i += 1) {
          AddCartModel data = await storedLocalCartItem.getAt(i);
          cartCurrencySymbol = data.currencySymbol;
          itemPrice = await double.parse(data.price);
          totalQuantity = await data.quantity;
          storedTotalQuantity += await data.quantity;
          totalCalculatedAmount += await (totalQuantity * itemPrice);
          // get discount
          totalCartDiscount +=
              await (totalQuantity * double.parse(data.discount));
          subTotal = (totalCalculatedAmount +
                  (totalQuantity * double.parse(data.discount)))
              .toStringAsFixed(2);

          total = totalCalculatedAmount.toStringAsFixed(2);
          update();
        }
        update();
      }
    } catch (e) {
      Helpers.showSnackBar(msg: e.toString());
    }
  }

  // calculate card shop payment amount
  String paymentDiscount = "0.00";
  String paymentTotal = "0.00";
  String paymentCharge = "0.00";
  String paymentAmountInGatewayCurrency = "0.00";
  String paymentCurrencySymbol = "";
  Future calculateCardShopAmount() async {
    // if the shop type is card
    if (type == 'card') {
      // currency symbol
      paymentCurrencySymbol = HiveHelp.read(Keys.baseCurrencySymbol);

      // discount
      if (couponDiscount.isNotEmpty) {
        paymentDiscount = couponDiscount;
      }
      if (discount != '0.00' || selectedServiceIndex.isNegative) {
        paymentDiscount = discount;
      }

      // total
      if (couponAmountWithDiscount.isNotEmpty) {
        paymentTotal = couponAmountWithDiscount;
      }
      if (total != '0.00') {
        paymentTotal = total;
      }

      // amountInGatewayCurrency
      if (couponAmountWithDiscount.isNotEmpty) {
        paymentAmountInGatewayCurrency = couponAmountWithDiscount;
      }
      if (total != '0.00') {
        double totalWithoutCharge = 0.00;
        double ChargedAmount = 0.00;
        totalWithoutCharge =
            (double.parse(total) * double.parse(conversion_rate));
        ChargedAmount =
            (totalWithoutCharge * (double.parse(percentageCharge)) / 100) +
                double.parse(charge);
        paymentCharge = ChargedAmount.toStringAsFixed(2);
        paymentAmountInGatewayCurrency =
            (totalWithoutCharge + ChargedAmount).toStringAsFixed(2);
      } else {
        // discount
        paymentDiscount = (double.parse(cardDetailsList[0]
                    .message!
                    .details!
                    .services![selectedServiceIndex]
                    .discountedAmount
                    .toString()) *
                double.parse(quantity.toString()))
            .toStringAsFixed(2);
        // total
        paymentTotal = (double.parse(cardDetailsList[0]
                    .message!
                    .details!
                    .services![selectedServiceIndex]
                    .discountedPriceWithoutDiscount
                    .toString()) *
                double.parse(quantity.toString()))
            .toStringAsFixed(2);
        // amountInGatewayCurrency
        double totalWithoutCharge = 0.00;
        double ChargedAmount = 0.00;
        totalWithoutCharge = (double.parse(cardDetailsList[0]
                .message!
                .details!
                .services![selectedServiceIndex]
                .discountedPriceWithoutDiscount
                .toString()) *
            double.parse(conversion_rate) *
            double.parse(quantity.toString()));

        ChargedAmount =
            (totalWithoutCharge * double.parse(percentageCharge) / 100) +
                double.parse(charge);
        paymentCharge = ChargedAmount.toStringAsFixed(2);
        paymentAmountInGatewayCurrency =
            (totalWithoutCharge + ChargedAmount).toString();
      }
    }

    // if the shop type is topup
    else {
      // currency symbol
      paymentCurrencySymbol = topupDetailsList[0]
          .message!
          .topUp!
          .activeServices![selectedServiceIndex]
          .currency_symbol
          .toString();

      // discount
      if (couponDiscount.isNotEmpty) {
        paymentDiscount = couponDiscount;
      }

      // total
      if (couponAmountWithDiscount.isNotEmpty) {
        paymentTotal = couponAmountWithDiscount;
      }

      // amountInGatewayCurrency
      if (couponAmountWithDiscount.isNotEmpty) {
        paymentAmountInGatewayCurrency = couponAmountWithDiscount;
      } else {
        // discount
        paymentDiscount = topupDetailsList[0]
            .message!
            .topUp!
            .activeServices![selectedServiceIndex]
            .discountedAmount
            .toString();
        // total
        paymentTotal = topupDetailsList[0]
            .message!
            .topUp!
            .activeServices![selectedServiceIndex]
            .discountedPriceWithoutDiscount
            .toString();
        // amountInGatewayCurrency
        double totalWithoutCharge = 0.00;
        double ChargedAmount = 0.00;
        totalWithoutCharge = double.parse(topupDetailsList[0]
                .message!
                .topUp!
                .activeServices![selectedServiceIndex]
                .discountedPriceWithoutDiscount
                .toString()) *
            double.parse(conversion_rate);
        ChargedAmount =
            (totalWithoutCharge * (double.parse(percentageCharge)) / 100) +
                double.parse(charge);
        paymentCharge = ChargedAmount.toStringAsFixed(2);
        paymentAmountInGatewayCurrency =
            (totalWithoutCharge + ChargedAmount).toStringAsFixed(2);
      }
    }
    update();
  }

  //----id from the API response of topup, voucher, giftCard payment API
  String trxId = "";
  String type = "";
  selectedCategoryType() {
    if (selectedCategory == "topUp") {
      type = "top_up";
    } else if (selectedCategory == "card") {
      type = "card";
    }
  }

  //--------topup payment
  String utr = "";
  Future topupMakeOrder(
      {required Map<String, dynamic>? fields,
      required BuildContext context}) async {
    isLoadingPaymentSheet = true;
    update();
    http.Response response =
        await ShopCategoryRepo.topupMakeOrder(fields: fields);
    isLoadingPaymentSheet = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      if (data['status'] == 'success') {
        utr = (data['message']['utr']).toString();

        Get.toNamed(RoutesName.shopPaymentScreen);

        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
      }
      update();
    } else {
      Helpers.showSnackBar(msg: '${data}');
    }
  }

  Future topupPayment(
      {required Map<String, dynamic>? fields,
      required BuildContext context}) async {
    isLoadingPaymentSheet = true;
    update();
    http.Response response =
        await ShopCategoryRepo.topupPayment(fields: fields);
    isLoadingPaymentSheet = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      if (data['status'] == 'success') {
        if (gatewayCode == "wallet") {
          ApiStatus.checkStatus(data['status'], data['message']);
          Get.offAll(() => PaymentSuccessScreen());
        } else {
          trxId = (data['message']['id']).toString();
          await onBuyNowTapped(context);
        }

        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
      }
      update();
    } else {
      Helpers.showSnackBar(msg: '${data}');
    }
  }

  //--------Card payment
  Future cardOrder(
      {required BuildContext context,
      required Map<String, dynamic>? fields}) async {
    isLoadingPaymentSheet = true;
    update();
    http.Response response = await ShopCategoryRepo.cardOrder(fields: fields);
    isLoadingPaymentSheet = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      if (data['status'] == 'success') {
        utr = data['message']['utr'].toString();
        Get.toNamed(RoutesName.shopPaymentScreen);

        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
      }
      update();
    } else {
      Helpers.showSnackBar(msg: '${data}');
    }
  }

  Future cardOrderPayment(
      {required BuildContext context,
      required Map<String, dynamic>? fields}) async {
    isLoadingPaymentSheet = true;
    update();
    http.Response response =
        await ShopCategoryRepo.cardOrderPayment(fields: fields);
    isLoadingPaymentSheet = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      if (data['status'] == 'success') {
        if (gatewayCode == "wallet") {
          ApiStatus.checkStatus(data['status'], data['message']);
          storedLocalCartItem.clear();
          Get.offAll(() => PaymentSuccessScreen());
        } else {
          trxId = (data['message']['id']).toString();
          await onBuyNowTapped(context);
        }
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
      }
      update();
    } else {
      Helpers.showSnackBar(msg: '${data}');
    }
  }

  //------------------let's manupulate the dynamic form data of topup details-----//
  Map<String, TextEditingController> textEditingControllerMap = {};
  List<TopupDynamicForm> fileType = [];
  List<TopupDynamicForm> requiredFile = [];
  List<String> requiredTypeFileList = [];

  Future filterData() async {
    textEditingControllerMap.clear();
    fileType.clear();
    requiredFile.clear();
    requiredTypeFileList.clear();
    // check if the field type is text or textArea
    var textType = await topupDynamicFormList
        .where((e) => e.field_type != 'file')
        .toList();

    for (var field in textType) {
      textEditingControllerMap[field.field_name!] = TextEditingController();
    }

    // check if the field type is file
    fileType = await topupDynamicFormList
        .where((e) => e.field_type == 'file')
        .toList();
    // listing the all required file
    requiredFile =
        await fileType.where((e) => e.field_type == 'required').toList();
    // add the required file name in a seperate list for validation
    for (var file in requiredFile) {
      requiredTypeFileList.add(file.field_name!);
    }
  }

  Map<String, dynamic> dynamicData = {};
  List<String> imgPathList = [];

  Future renderDynamicFieldData() async {
    imgPathList.clear();
    textEditingControllerMap.forEach((key, controller) {
      dynamicData[key] = controller.text;
    });
    await Future.forEach(imagePickerResults.keys, (String key) async {
      String filePath = imagePickerResults[key]!.path;
      imgPathList.add(imagePickerResults[key]!.path);
      dynamicData[key] = await http.MultipartFile.fromPath("", filePath);
    });
  }

  final formKey = GlobalKey<FormState>();
  XFile? pickedFile;
  Map<String, http.MultipartFile> fileMap = {};
  Map<String, XFile?> imagePickerResults = {};
  Future<void> pickFile(String fieldName) async {
    final storageStatus = await Permission.camera.request();

    if (storageStatus.isGranted) {
      try {
        final picker = ImagePicker();
        final pickedImageFile =
            await picker.pickImage(source: ImageSource.camera);

        // get the multipart with filed name and file path
        if (pickedImageFile != null) {
          imagePickerResults[fieldName] = pickedImageFile;
          final file = await http.MultipartFile.fromPath(
              fieldName, pickedImageFile.path);
          // all multipart will be added here
          fileMap[fieldName] = file;

          if (requiredTypeFileList.contains(fieldName)) {
            requiredTypeFileList.remove(fieldName);
          }
          update();
        }
      } catch (e) {
        if (kDebugMode) {
          print("Error while picking files: $e");
        }
      }
    } else {
      Helpers.showSnackBar(
          msg:
              "Please grant camera permission in app settings to use this feature.");
      await Future.delayed(Duration(seconds: 2));
      await openAppSettings();
    }
  }

  //---------------------PAYMENT GATEWAY--------------------//

  // on buy now clicked
  List<ManualPaymentDynamicFormModel> selectedManualPaymentList = [];
  bool isLoadingPaymentSheet = false;
  onBuyNowTapped(context) async {
    //----if the selected payment type is empty
    if (selectedGatewayType == 0) {
      Helpers.showSnackBar(msg: "Please select a Payment Gateway first.");
    }
    //----manual payment
    else if (selectedGatewayType == 1) {
      selectedManualPaymentList = await manualPaymentElementList
          .where((e) => e.gatewayName == gatewayName)
          .toList();
      Get.to(() => ManualPaymentScreen(title: gatewayName));
    }
    //-----other payment and sdk payment
    else if (selectedGatewayType == 2) {
      if (gatewayCode == "stripe") {
        isLoadingPaymentSheet = true;
        update();
        await stripeDepositRequest();
        isLoadingPaymentSheet = false;
        update();
      } else if (gatewayCode == "razorpay") {
        isLoadingPaymentSheet = true;
        update();
        await razorPayPaymentRequest();
        isLoadingPaymentSheet = false;
        update();
      } else {
        await otherPayment(fields: {
          "id": ShopCategoryController.to.isFromShopDetails == false
              ? AddFundController.to.trxId
              : trxId
        });
      }
    }
    //----card payment
    else if (selectedGatewayType == 3) {
      Get.to(() => CardPaymentScreen(gatewayCode: gatewayCode));
    }
    update();
  }

  //------MANUAL PAYMENT
  Future manualPayment(
      {required Map<String, String> fields,
      required Iterable<http.MultipartFile>? fileList,
      required BuildContext context}) async {
    _isLoading = true;
    update();
    http.Response response = await ShopCategoryRepo.manualPayment(
        fields: fields, fileList: fileList);
    _isLoading = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      ApiStatus.checkStatus(data['status'], data['message']);
      if (data['status'] == 'success') {
        Get.offAll(() => PaymentSuccessScreen());
        if (isFromMyCartPayment == true) {
          storedLocalCartItem.clear();
        }
        update();
      } else {
        Navigator.pop(context);
      }
      update();
    } else {
      Helpers.showSnackBar(msg: '${data}');
    }
  }

  //------OTHER PAYMENT
  Future otherPayment({required Map<String, String> fields}) async {
    _isLoading = true;
    update();
    http.Response response =
        await ShopCategoryRepo.otherPayment(fields: fields);
    _isLoading = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      if (data['status'] == 'success') {
        if (data['message']['url'] != null) {
          Get.to(() => CheckoutWebView(url: data['message']['url']));
        }
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
      }
      update();
    } else {
      Helpers.showSnackBar(msg: '${data['message']}');
    }
  }

  //------CARD PAYMENT
  Future cardPayment({required Map<String, String> fields}) async {
    _isLoading = true;
    update();
    http.Response response = await ShopCategoryRepo.cardPayment(fields: fields);
    _isLoading = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      ApiStatus.checkStatus(data['status'], data['message']);
      if (data['status'] == 'success') {
        onPaymentDone(fields: {
          "id": ShopCategoryController.to.isFromShopDetails == false
              ? AddFundController.to.trxId
              : trxId
        });
        if (isFromMyCartPayment == true) {
          storedLocalCartItem.clear();
        }

        Get.offAll(() => PaymentSuccessScreen());
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
      }
      update();
    } else {
      Helpers.showSnackBar(msg: '${data['message']}');
    }
  }

  //------ON PAYMENT DONE
  Future onPaymentDone({required Map<String, String> fields}) async {
    _isLoading = true;
    update();
    http.Response response =
        await ShopCategoryRepo.onPaymentDone(fields: fields);
    _isLoading = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      ApiStatus.checkStatus(data['status'], data['message']);
      if (data['status'] == 'success') {
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
      }
      update();
    } else {
      Helpers.showSnackBar(msg: '${data}');
    }
  }

  ///-------------------------All key of Payment Gateway--------------------
  getNeededGatewayKeys(List<dynamic> allList) {
    for (var i in allList) {
      // IF THE CREDENTIAL FILED IS NOT EXIST
      if (i['credentials'] == null && i['inputForm'] != null) {
        if (i['id'] < 999) {
          if (i['code'] == 'stripe') {
            secretKeyStripe = i['inputForm']['secret_key'];
            publishableKeyStripe = i['inputForm']['publishable_key'];
          } else if (i['code'] == 'razorpay') {
            razorPayKey = i['inputForm']['key_id'];
          } else if (i['code'] == 'paypal') {
            paypalClientId = i['inputForm']['cleint_id'];
            paypalSecretKey = i['inputForm']['secret'];
          }
        }
      }
      // IF THE CREDENTIAL FIELD IS EXIST
      else if (i['credentials'] != null) {
        if (i['code'] == 'stripe') {
          secretKeyStripe = i['credentials']['secret_key'];
          publishableKeyStripe = i['credentials']['publishable_key'];
        } else if (i['code'] == 'razorpay') {
          razorPayKey = i['credentials']['key_id'];
        } else if (i['code'] == 'paypal') {
          paypalClientId = i['credentials']['cleint_id'];
          paypalSecretKey = i['credentials']['secret'];
        }
      }
      // IF THE PARAMETERS FIELD IS EXIST
      else if (i['parameters'] != null) {
        if (i['code'] == 'stripe') {
          secretKeyStripe = i['parameters']['secret_key'];
          publishableKeyStripe = i['parameters']['publishable_key'];
        } else if (i['code'] == 'razorpay') {
          razorPayKey = i['parameters']['key_id'];
        } else if (i['code'] == 'paypal') {
          paypalClientId = i['parameters']['cleint_id'];
          paypalSecretKey = i['parameters']['secret'];
        }
      }
    }
  }

  // STRIPE
  String secretKeyStripe = "";
  String publishableKeyStripe = "pk_test_AU3G7doZ1sbdpJLj0NaozPBu";
  // RAZORPAY
  String razorPayKey = "";

  // PAYPAL
  String paypalClientId = "";
  String paypalSecretKey = "";

  ///-------------------------Stripe Payment Integration
  dynamic stripePaymentData;
  var stripe = Stripe.instance;

  Future<void> stripeDepositRequest() async {
    try {
      stripePaymentData = await stripePaymentCreate(
          calculateAmount(totalPayByGateway), selectedCurrency);
      await stripe.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: stripePaymentData['client_secret'],
          style: Get.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          merchantDisplayName: '${AppConstants.appName}',
        ),
      );

      displayPaymentSheet();
    } catch (e, s) {
      if (kDebugMode) {
        print('Payment exception: $e$s');
      }
    }
  }

  Future displayPaymentSheet() async {
    try {
      await stripe.presentPaymentSheet().then((newValue) async {
        onPaymentDone(fields: {
          "id": ShopCategoryController.to.isFromShopDetails == false
              ? AddFundController.to.trxId
              : trxId
        });
        Get.offAll(() => PaymentSuccessScreen());
        stripePaymentData = null;
      }).onError((error, stackTrace) async {
        if (kDebugMode) {
          print('OnErrorException/DISPLAYPAYMENTSHEET==> $error $stackTrace');
        }
        _isLoading = false;
        Get.dialog(
          AlertDialog(
            content: Container(
              height: 60.h,
              child: Center(
                  child: Text(
                "Payment Cancelled!",
                style: TextStyle(color: AppColors.redColor),
              )),
            ),
          ),
        );
        update();
      });
    } on StripeException catch (e, s) {
      if (kDebugMode) {
        print('StripeException/DISPLAYPAYMENTSHEET==> $s');
      }
      Get.dialog(
        AlertDialog(
          content: Container(
            height: 60.h,
            child: Center(
                child: Text(
              "Payment Cancelled!",
              style: TextStyle(color: AppColors.redColor),
            )),
          ),
        ),
      );
      await Future.delayed(Duration(seconds: 3));
      Get.back();
    } catch (e, s) {
      if (kDebugMode) {
        print('$e,$s');
      }
    }
  }

  stripePaymentCreate(
    String amount,
    String currency,
  ) async {
    try {
      Map<String, dynamic> body = {
        'amount': amount,
        'currency': currency,
      };
      var response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        body: body,
        headers: {
          'Authorization': 'Bearer ' + "${secretKeyStripe}",
          'Content-Type': 'application/x-www-form-urlencoded',
        },
      );

      return jsonDecode(response.body);
    } catch (err) {
      Helpers.showSnackBar(msg: err.toString());
      if (kDebugMode) {
        print('err charging user: ${err.toString()}');
      }
      return {};
    }
  }

  // calculate Amount
  calculateAmount(String amount) {
    final doubVal = double.parse(amount);
    final calculatedAmount = (doubVal.toInt() * 100);
    return calculatedAmount.toString();
  }

  ///----------------------Razor Payment Integration
  Razorpay? razorpay;

  listenRazorPay() {
    razorpay = Razorpay()
      ..on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess)
      ..on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError)
      ..on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    onPaymentDone(fields: {
      "id": ShopCategoryController.to.isFromShopDetails == false
          ? AddFundController.to.trxId
          : trxId
    });
    Get.offAll(() => PaymentSuccessScreen());
    Get.dialog(AppPaymentSuccess());
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    print(response.message);
    print(response.error);
    // Handle payment failure
    Get.dialog(AppPaymentFail(errorText: response.message!));
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    // Handle external wallet payment
  }

  Future razorPayPaymentRequest() async {
    final options = {
      // Replace with your actual Razorpay key
      'key': razorPayKey,
      'amount': calculateAmount('$totalPayByGateway'),
      'name': '${HiveHelp.read(Keys.userName)}',
      'description': 'Test Payment',
      'prefill': {
        'contact': '${HiveHelp.read(Keys.userPhone)}',
        'email': '${HiveHelp.read(Keys.userEmail)}'
      },
      'external': {
        'wallets': ['paytm']
      },
      'currency': '$selectedCurrency'
    };

    try {
      razorpay!.open(options);
    } catch (e, s) {
      if (kDebugMode) {
        print('Error: $e,$s');
      }
    }
  }

  List<DrawerCategory> drawerList = [
    if (HiveHelp.read(Keys.topupModule) != null &&
            HiveHelp.read(Keys.topupModule) == 'on' ||
        HiveHelp.read(Keys.cardModule) != null &&
            HiveHelp.read(Keys.cardModule) == 'on' ||
        HiveHelp.read(Keys.sellPostModule) != null &&
            HiveHelp.read(Keys.sellPostModule) == 'on')
      DrawerCategory(img: '$rootImageDir/offer.png', text: 'My Orders'),
    if (HiveHelp.read(Keys.sellPostModule) != null &&
        HiveHelp.read(Keys.sellPostModule) == 'on')
      DrawerCategory(img: '$rootImageDir/sale.png', text: 'Sell Post'),
    if (HiveHelp.read(Keys.sellPostModule) != null &&
        HiveHelp.read(Keys.sellPostModule) == 'on')
      DrawerCategory(img: '$rootImageDir/game.png', text: 'Buy ID'),
    DrawerCategory(img: '$rootImageDir/payment_log.png', text: 'Payment Log'),
    DrawerCategory(img: '$rootImageDir/payout.png', text: 'Withdraw Log'),
    DrawerCategory(
        img: '$rootImageDir/support_ticket1.png', text: 'Support Ticket'),
    DrawerCategory(img: '$rootImageDir/passkey.png', text: 'Api Key'),
  ];
  List<String> MySalesSubCategoryList = [
    "Create Post",
    "Sales List",
    "Offer List",
    "Order List",
  ];
  List<String> MyOrdersSubCategoryList = [
    if (HiveHelp.read(Keys.topupModule) != null &&
        HiveHelp.read(Keys.topupModule) == 'on')
      "Topup Order",
    if (HiveHelp.read(Keys.cardModule) != null &&
        HiveHelp.read(Keys.cardModule) == 'on')
      "Card Order",
  ];

  List<Category> categoryList = [
    if (HiveHelp.read(Keys.topupModule) != null &&
        HiveHelp.read(Keys.topupModule) == 'on')
      Category(
          text: 'Top Up',
          icon: '$rootImageDir/topup.png',
          color: AppColors.topupColor),
    if (HiveHelp.read(Keys.cardModule) != null &&
        HiveHelp.read(Keys.cardModule) == 'on')
      Category(
          text: 'Card',
          icon: '$rootImageDir/gift.png',
          color: AppColors.giftcardColor),
    if (HiveHelp.read(Keys.sellPostModule) != null &&
        HiveHelp.read(Keys.sellPostModule) == 'on')
      Category(
          text: 'Offer List',
          icon: '$rootImageDir/chat.png',
          color: AppColors.mainColor),
    if (HiveHelp.read(Keys.sellPostModule) != null &&
        HiveHelp.read(Keys.sellPostModule) == 'on')
      Category(
          text: 'Buy Id',
          icon: '$rootImageDir/game.png',
          color: AppColors.voucherColor),
  ];
}

class DrawerCategory {
  final String img;
  final String text;
  DrawerCategory({required this.img, required this.text});
}

class Category {
  final String text;
  final String icon;
  final Color color;
  Category({required this.text, required this.icon, required this.color});
}

class TopupDynamicForm {
  String? field_value;
  String? field_name;
  String? field_placeholder;
  String? field_type;
  List<Options>? options;
  TopupDynamicForm({
    this.field_value,
    this.field_name,
    this.field_placeholder,
    this.field_type,
    this.options,
  });
}

class Options {
  String? name;
  String? value;
  Options({this.name, this.value});
}

// create a model class for dynamic form list of manual payment gateway
class ManualPaymentDynamicFormModel {
  String note;
  String gatewayName;
  String fieldName;
  String fieldLevel;
  String type;
  String validation;

  ManualPaymentDynamicFormModel({
    required this.note,
    required this.gatewayName,
    required this.fieldName,
    required this.fieldLevel,
    required this.type,
    required this.validation,
  });
}
