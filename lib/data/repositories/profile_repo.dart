import 'package:http/http.dart' as http;
import 'package:http/http.dart';

import '../../utils/app_constants.dart';
import '../source/remote/api_client.dart';

class ProfileRepo {
  static Future<http.Response> getProfile() async =>
      await ApiClient.get(ENDPOINT_URL: AppConstants.profileUrl);

  static Future<http.Response> profileUpdate(
          {required Map<String, dynamic> data}) async =>
      await ApiClient.post(
          ENDPOINT_URL: AppConstants.profileUpdateUrl, fields: data);

  static Future<http.Response> profilePassUpdate(
          {required Map<String, dynamic> data}) async =>
      await ApiClient.post(
          ENDPOINT_URL: AppConstants.profilePassUpdateUrl, fields: data);

  static Future<http.Response> deleteAccount() async =>
      await ApiClient.delete(ENDPOINT_URL: AppConstants.deleteAccountUrl);

  static Future<http.Response> profileImageUpload(
          {required MultipartFile files}) async =>
      await ApiClient.postMultipart(
          ENDPOINT_URL: AppConstants.profileImageUploadUrl, files: files);
}
