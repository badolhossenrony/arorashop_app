import 'package:http/http.dart' as http;
import '../../utils/app_constants.dart';
import '../source/remote/api_client.dart';

class DepositRepo {
  static Future<http.Response> getPaymentGateways() async => await ApiClient.get(
        ENDPOINT_URL: AppConstants.gatewaysUrl);

          static Future<http.Response> addFundRequest(
      {required Map<String, String> fields}) async => await ApiClient.post(
        ENDPOINT_URL: AppConstants.addFund, fields: fields);
}
