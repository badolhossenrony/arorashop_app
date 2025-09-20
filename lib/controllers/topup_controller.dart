import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../data/models/topup_category_model.dart' as category;
import '../data/models/topup_list_model.dart' as t;
import '../data/repositories/shop_category_repo.dart';
import '../data/source/error/check_status.dart';
import '../utils/services/helpers.dart';

class TopupController extends GetxController {
  static TopupController get to => Get.find<TopupController>();
  //-----------------mainCategory List--------------//
  int page = 1;
  bool isLoadMore = false;
  bool hasNextPage = true;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  PageController pageController = PageController();
  late ScrollController scrollController;
  int selectedTabIndex = 0;

  bool isSearchTapped = false;
  resetDataAfterSearching({bool? isFromOnRefreshIndicator = false}) {
    topupList.clear();
    isSearchTapped = true;
    hasNextPage = true;
    page = 1;
    sortBy = "";
    Helpers.hideKeyboard();
    update();
  }

  Future loadMore() async {
    if (_canLoadMore()) {
      isLoadMore = true;
      update();
      page += 1;
      await getTopupList(
          page: page, sortBy: '', sortByCategory: '', isLoadMoreRunning: true);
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

  String selectedCategory = "";
  String sortBy = "";
  List<t.Item> topupList = [];

  Future getTopupList(
      {required int page,
      required String sortByCategory,
      required String sortBy,
      bool? isLoadMoreRunning = false}) async {
    if (isLoadMoreRunning == false) {
      _isLoading = true;
    }
    update();
    http.Response response = await ShopCategoryRepo.getTopupList(
        page: page, sortByCategory: sortByCategory, sortBy: sortBy);
    if (isLoadMoreRunning == false) {
      _isLoading = false;
    }
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        final fetchedData = t.TopupListModel.fromJson(data).message!.items!;

        topupList = [...topupList, ...fetchedData];
        hasNextPage = fetchedData.isNotEmpty;
        if (isLoadMoreRunning == false) {
          _isLoading = false;
        }
        debugPrint("================isDataEmpty: false");
        debugPrint(
            "================shopList len: " + topupList.length.toString());
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
        topupList = [];
        update();
      }
    } else {
      Helpers.showSnackBar(msg: response.body);
      topupList = [];
      update();
    }
  }

  // topup category
  int selectedCategoryIndex = 0;

  List<category.Category> categoryList = [];
  Future getTopupCategoryList() async {
    _isLoading = true;

    update();
    http.Response response = await ShopCategoryRepo.getTopupCategoriesUrl();
    _isLoading = false;
    categoryList.clear();
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        categoryList.addAll(
            category.TopupCategoryModel.fromJson(data).message!.categories!);
        if (categoryList.isNotEmpty) {
          if (selectedCategory.isEmpty) {
            selectedCategory = categoryList[0].id.toString();
          }
        }
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
        categoryList = [];
        update();
      }
    } else {
      Helpers.showSnackBar(msg: response.body);
      categoryList = [];
      update();
    }
  }

  Future getData() async {
    await getTopupCategoryList();
    await getTopupList(
        page: page, sortByCategory: selectedCategory, sortBy: '');
  }

  @override
  void onInit() {
    super.onInit();
    getData();
    scrollController = ScrollController()..addListener(loadMore);
  }

  @override
  void dispose() {
    super.dispose();
    scrollController.dispose();
    topupList.clear();
  }

  @override
  void onClose() {
    super.dispose();
    scrollController.dispose();
    topupList.clear();
  }
}
