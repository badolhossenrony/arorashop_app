import 'package:http/http.dart' as http;
import '../../utils/app_constants.dart';
import '../source/remote/api_client.dart';

class ShopCategoryRepo {
  static Future<http.Response> applyCouponUrl(
          {Map<String, dynamic>? fields}) async =>
      await ApiClient.post(
          ENDPOINT_URL: AppConstants.applyCouponUrl, fields: fields);
  // topup
  static Future<http.Response> getTopupCategoriesUrl() async =>
      await ApiClient.get(ENDPOINT_URL: AppConstants.topupCategoriesUrl);

  static Future<http.Response> getTopupList(
          {required int page,
          required String sortByCategory,
          required String sortBy}) async =>
      await ApiClient.get(
          ENDPOINT_URL: AppConstants.topupListUrl +
              "?page=$page&sortByCategory=$sortByCategory&sortBy=$sortBy");

  static Future<http.Response> getReviewList({
    required int page,
    required String topupId,
    required String cardId,
  }) async {
    if (topupId.isNotEmpty) {
      return await ApiClient.get(
          ENDPOINT_URL:
              AppConstants.topupReviewUrl + "?top_up_id=$topupId&page=$page");
    } else {
      return await ApiClient.get(
          ENDPOINT_URL:
              AppConstants.cardReviewUrl + "?card_id=$cardId&page=$page");
    }
  }

  static Future<http.Response> getTopupDetails({required String slug}) async =>
      await ApiClient.get(
          ENDPOINT_URL: AppConstants.topupDetailsUrl + "?slug=$slug");

  // card
  static Future<http.Response> getCardCategoriesUrl() async =>
      await ApiClient.get(ENDPOINT_URL: AppConstants.cardCategoriesUrl);

  static Future<http.Response> getCardList(
          {required int page,
          required String sortByCategory,
          required String sortBy}) async =>
      await ApiClient.get(
          ENDPOINT_URL: AppConstants.cardListUrl +
              "?page=$page&category_id=$sortByCategory&sortBy=$sortBy");

  static Future<http.Response> getCardDetails({required String id}) async =>
      await ApiClient.get(
          ENDPOINT_URL: AppConstants.cardDetailsUrl + "?card_id=$id");

  static Future<http.Response> topupReview(
          {Map<String, dynamic>? fields}) async =>
      await ApiClient.post(
          ENDPOINT_URL: AppConstants.topupReviewUrl, fields: fields);

  static Future<http.Response> topupPayment(
          {Map<String, dynamic>? fields}) async =>
      await ApiClient.post(
          ENDPOINT_URL: AppConstants.topupPayment, fields: fields);

  static Future<http.Response> topupMakeOrder(
          {Map<String, dynamic>? fields}) async =>
      await ApiClient.post(
          ENDPOINT_URL: AppConstants.topupMakeOrder, fields: fields);

  static Future<http.Response> cardOrder(
          {Map<String, dynamic>? fields}) async =>
      await ApiClient.post(
          ENDPOINT_URL: AppConstants.cardOrder, fields: fields);

  static Future<http.Response> cardOrderPayment(
          {Map<String, dynamic>? fields}) async =>
      await ApiClient.post(
          ENDPOINT_URL: AppConstants.cardPayment, fields: fields);

  static Future<http.Response> manualPayment(
          {required Iterable<http.MultipartFile>? fileList,
          required Map<String, String> fields}) async =>
      await ApiClient.postMultipart(
          ENDPOINT_URL: AppConstants.manualPaymentUrl,
          fields: fields,
          fileList: fileList);

  static Future<http.Response> otherPayment(
          {required Map<String, String> fields}) async =>
      await ApiClient.post(
          ENDPOINT_URL: AppConstants.otherPaymentUrl, fields: fields);

  static Future<http.Response> cardPayment(
          {required Map<String, String> fields}) async =>
      await ApiClient.post(
          ENDPOINT_URL: AppConstants.cardPaymentUrl, fields: fields);

  static Future<http.Response> onPaymentDone(
          {required Map<String, String> fields}) async =>
      await ApiClient.post(
          ENDPOINT_URL: AppConstants.onPaymentDoneUrl, fields: fields);
}
