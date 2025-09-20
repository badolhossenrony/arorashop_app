import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gamers_arena/data/repositories/gift_card_repo.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../data/models/giftCard_order_model.dart' as g;
import '../data/source/error/check_status.dart';

class CardOrderController extends GetxController {
  TextEditingController transactionIdEditingCtrlr = TextEditingController();
  TextEditingController dateTimeEditingCtrlr = TextEditingController();
  late ScrollController scrollController;
  int _page = 1;
  bool isLoadMore = false;
  bool hasNextPage = true;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<g.Datum> giftCardOrderList = [];
  Future loadMore() async {
    if (_isLoading == false &&
        isLoadMore == false &&
        hasNextPage == true &&
        scrollController.position.extentAfter < 300) {
      isLoadMore = true;
      update();
      _page += 1;
      await getCardOrderList(
          page: _page,
          transaction_id: transactionIdEditingCtrlr.text,
          date: dateTimeEditingCtrlr.text,
          isLoadMoreRunning: true);
      if (kDebugMode) {
        print("====================loaded from load more: " + _page.toString());
      }
      isLoadMore = false;
      update();
    }
  }

  bool isSearchTapped = false;
  resetDataAfterSearching({bool? isFromOnRefreshIndicator = false}) {
    giftCardOrderList.clear();
    isSearchTapped = true;
    hasNextPage = true;
    _page = isFromOnRefreshIndicator == true ? 0 : 1;
    update();
  }
  
  Future getCardOrderList(
      {required int page,
      required String transaction_id,
      required String date,
      bool? isLoadMoreRunning = false}) async {
    if (isLoadMoreRunning == false) {
      _isLoading = true;
    }
    update();
    http.Response response = await CardOrderRepo.getCardOrder(
        page: page, transactionId: transaction_id, date: date);
    if (isLoadMoreRunning == false) {
      _isLoading = false;
    }
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        final fetchedData =
            g.GiftCardOrderModel.fromJson(data).message?.data ?? [];

        giftCardOrderList = [...giftCardOrderList, ...fetchedData];
        hasNextPage = fetchedData.isNotEmpty;
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
      }
    } else {
      giftCardOrderList = [];
    }
  }

  @override
  void onInit() {
    super.onInit();
    getCardOrderList(page: _page, transaction_id: '', date: '');
    scrollController = ScrollController()..addListener(loadMore);
  }

  @override
  void dispose() {
    super.dispose();
    scrollController.dispose();
    giftCardOrderList.clear();
  }
}
