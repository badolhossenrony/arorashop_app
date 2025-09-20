import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gamers_arena/data/repositories/shop_category_repo.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../data/models/topup_review_model.dart' as t;
import '../data/source/error/check_status.dart';

class ReviewController extends GetxController {
  static ReviewController get to => Get.find<ReviewController>();

  late ScrollController scrollController;
  int _page = 1;
  bool isLoadMore = false;
  bool hasNextPage = true;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String topupId = "";
  String cardId = "";

  List<t.Review> reviewList = [];
  Future loadMore() async {
    if (_isLoading == false &&
        isLoadMore == false &&
        hasNextPage == true &&
        scrollController.position.extentAfter < 300) {
      isLoadMore = true;
      update();
      _page += 1;
      await getReviewList(page: _page, isLoadMoreRunning: true,topupId: this.topupId,cardId: this.cardId);
      if (kDebugMode) {
        print("====================loaded from load more: " + _page.toString());
      }
      isLoadMore = false;
      update();
    }
  }

  bool isSearchTapped = false;
  resetDataAfterSearching({bool? isFromOnRefreshIndicator = false}) {
    reviewList.clear();
    isSearchTapped = true;
    hasNextPage = true;
    _page = isFromOnRefreshIndicator == true ? 0 : 1;
    update();
  }

  Future getReviewList({
    required int page,
    bool? isLoadMoreRunning = false,
    required String topupId,
    required String cardId,
  }) async {
    if (isLoadMoreRunning == false) {
      _isLoading = true;
    }
    update();
    http.Response response = await ShopCategoryRepo.getReviewList(
        page: page, topupId: topupId, cardId: cardId);
    if (isLoadMoreRunning == false) {
      _isLoading = false;
    }
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        final fetchedData = data['message']['reviews'];
        if (fetchedData.isNotEmpty) {
          reviewList = [
            ...reviewList,
            ...t.TopupReviewModel.fromJson(data).message!.reviews!
          ];
          if (isLoadMoreRunning == false) {
            _isLoading = false;
          }
          update();
        } else {
          reviewList = [
            ...reviewList,
            ...t.TopupReviewModel.fromJson(data).message!.reviews!
          ];
          hasNextPage = false;
          if (isLoadMoreRunning == false) {
            _isLoading = false;
          }
          if (kDebugMode) {
            print("================isDataEmpty: true");
          }

          update();
        }
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
      }
    } else {
      reviewList = [];
    }
  }

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController()..addListener(loadMore);
  }

  @override
  void dispose() {
    super.dispose();
    scrollController.dispose();
    reviewList.clear();
  }
}
