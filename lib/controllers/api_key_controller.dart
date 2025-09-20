import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../data/repositories/api_key_repo.dart';
import '../data/source/error/check_status.dart';
import '../utils/services/helpers.dart';

class ApiKeyController extends GetxController {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  @override
  void onInit() {
    getApiKey(isGenerating: false);
    super.onInit();
  }

  @override
  void dispose() {
    super.dispose();
    _isLoading = false;
  }

  TextEditingController publicKeyCtrl = TextEditingController();
  TextEditingController secretKeyCtrl = TextEditingController();
  bool isPublicKeyShow = false;
  bool isSecretKeyShow = false;

  Future getApiKey({required bool isGenerating}) async {
    if (isGenerating != true) _isLoading = true;
    update();

    http.Response response = await ApiKeyRepo.getApiKey();
    if (isGenerating != true) _isLoading = false;
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        publicKeyCtrl.clear();
        secretKeyCtrl.clear();
        publicKeyCtrl.text = data['message']['public_key'];
        secretKeyCtrl.text = data['message']['secret_key'];
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
      }
    } else {
      Helpers.showSnackBar(msg: 'Something went wrong');
    }
  }

  bool isGenerating = false;
  Future generateApiKey({
    bool? isGenerating = false,
  }) async {
    isGenerating = true;
    update();
    http.Response response = await ApiKeyRepo.generateApiKey(fields: {});
    isGenerating = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      ApiStatus.checkStatus(data['status'], data['message']);
      if (data['status'] == 'success') {
        await getApiKey(isGenerating: isGenerating);

        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
      }
      update();
    } else {
      Helpers.showSnackBar(msg: '${data['message']}');
    }
  }

  // DOWNLOAD FILE FROM TICKET VIEW
  bool isDownloadPressed = false;
  String attachmentPath = "";
  String downloadCompleted = "";
}
