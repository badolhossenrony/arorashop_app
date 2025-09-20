import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:gamers_arena/controllers/shop_category_controller.dart';
import 'package:http/http.dart' as http;
import '../data/repositories/addFund_repo.dart';
import '../data/source/error/check_status.dart';
import '../routes/page_index.dart';
import '../utils/services/helpers.dart';

class AddFundController extends GetxController {
  static AddFundController get to => Get.find<AddFundController>();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  TextEditingController amountCtrl = TextEditingController();

  bool isUserIsFromMoneyTransferPage = true;
  Future getPaymentGateways() async {
    _isLoading = true;
    update();
    http.Response response = await DepositRepo.getPaymentGateways();
    _isLoading = false;
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        await ShopCategoryController.to.getPaymentGateway(data);
        ShopCategoryController.to.listenRazorPay();

        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
        update();
      }
    } else {
      Helpers.showSnackBar(msg: jsonDecode(response.body)['message']);
      update();
    }
  }

  bool isLoadingPaymentSheet = false;
  String trxId = "";
  Future addFundRequest({
    required Map<String, String> fields,
    required BuildContext context,
  }) async {
    isLoadingPaymentSheet = true;
    update();
    http.Response response = await DepositRepo.addFundRequest(fields: fields);
    isLoadingPaymentSheet = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      if (data['status'] == 'success') {
        trxId = data['message']['trxId'].toString();
        print(data);
        await ShopCategoryController.to.onBuyNowTapped(context);
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
      }
      update();
    } else {
      Helpers.showSnackBar(msg: '${data['message']}');
    }
  }

  @override
  void onInit() {
    super.onInit();
    getPaymentGateways();
  }
}
