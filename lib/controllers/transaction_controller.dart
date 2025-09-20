import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../data/models/transaction_model.dart' as t;
import '../data/repositories/transaction_repo.dart';
import '../data/source/error/check_status.dart';

class TransactionController extends GetxController {
  TextEditingController transactionIdEditingCtrlr = TextEditingController();
  TextEditingController remarkEditingCtrlr = TextEditingController();
  TextEditingController dateTimeEditingCtrlr = TextEditingController();
  late ScrollController scrollController;
  int page = 1;
  bool isLoadMore = false;
  bool hasNextPage = true;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<t.Data> transactionList = [];
  Future loadMore() async {
    if (_canLoadMore()) {
      isLoadMore = true;
      update();
      page += 1;
      await getTransactionList(
          page: page,
          transaction_id: transactionIdEditingCtrlr.text,
          remark: remarkEditingCtrlr.text,
          date: dateTimeEditingCtrlr.text,
          isLoadMoreRunning: true);
      if (kDebugMode) {
        print("====================loaded from load more: " + page.toString());
      }
      isLoadMore = false;
      update();
    }
  }

  bool _canLoadMore() {
    return !_isLoading &&
        !isLoadMore &&
        hasNextPage &&
        scrollController.position.extentAfter < 300;
  }

  bool isSearchTapped = false;
  resetDataAfterSearching({bool? isFromOnRefreshIndicator = false}) {
    transactionList.clear();
    isSearchTapped = true;
    hasNextPage = true;
    page = isFromOnRefreshIndicator == true ? 0 : 1;
    update();
  }

  Future getTransactionList(
      {required int page,
      required String transaction_id,
      required String remark,
      required String date,
      bool? isLoadMoreRunning = false}) async {
    if (isLoadMoreRunning == false) {
      _isLoading = true;
    }
    update();
    http.Response response = await TransactionRepo.getTransactionList(
        page: page, transaction_id: transaction_id, remark: remark, date: date);
    if (isLoadMoreRunning == false) {
      _isLoading = false;
    }
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        final fetchedData =
            t.TransactionModel.fromJson(data).message?.data ?? [];
        transactionList = [...transactionList, ...fetchedData];
        hasNextPage = fetchedData.isNotEmpty;
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
      }
    } else {
      transactionList = [];
    }
  }

  @override
  void onInit() {
    super.onInit();
    getTransactionList(page: page, transaction_id: '', remark: '', date: '');
    scrollController = ScrollController()..addListener(loadMore);
  }

  @override
  void dispose() {
    super.dispose();
    scrollController.dispose();
    transactionList.clear();
  }

  @override
  void onClose() {
    super.dispose();
    scrollController.dispose();
    transactionList.clear();
  }
}
