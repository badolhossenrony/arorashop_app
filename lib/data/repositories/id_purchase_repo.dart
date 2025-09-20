import 'package:http/http.dart' as http;
import '../../utils/app_constants.dart';
import '../source/remote/api_client.dart';

class IdPurchaseRepo {
  static Future<http.Response> getIdPurchase(
          {required int page,
          required String transactionId,
          required String date}) async =>
      await ApiClient.get(
          ENDPOINT_URL: AppConstants.orderListUrl +
              "?page=$page&transaction_id=$transactionId&datetrx=$date");
}
