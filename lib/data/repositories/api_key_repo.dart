import 'package:http/http.dart' as http;
import '../../utils/app_constants.dart';
import '../source/remote/api_client.dart';

class ApiKeyRepo {

  static Future<http.Response> getApiKey(
   ) async => await ApiClient.get(
        ENDPOINT_URL: AppConstants.apiKeyUrl);

  static Future<http.Response> generateApiKey(
      {Map<String, String>? fields,
      Iterable<http.MultipartFile>? fileList}) async => await ApiClient.post(
        ENDPOINT_URL: AppConstants.apiKeyUrl,
        fields: fields,
     
    );
}
