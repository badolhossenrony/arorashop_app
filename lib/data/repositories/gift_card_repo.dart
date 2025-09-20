import 'package:http/http.dart' as http;
import '../../utils/app_constants.dart';
import '../source/remote/api_client.dart';

class CardOrderRepo {
  static Future<http.Response> getCardOrder(
          {required int page,
          required String transactionId,
          required String date}) async =>
      await ApiClient.get(
          ENDPOINT_URL: AppConstants.cardOrderUrl +
              "?page=$page&transaction_id=$transactionId&datetrx=$date");
}
