import 'package:http/http.dart' as http;
import '../../utils/app_constants.dart';
import '../source/remote/api_client.dart';

class MyOfferRepo {

  static Future<http.Response> getBuyIdDetails({required String id}) async =>
      await ApiClient.get(
          ENDPOINT_URL: AppConstants.myBuyIdDetailsUrl + "?id=$id");
}
