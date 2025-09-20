import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../data/models/my_offer_details_model.dart' as detail;
import '../data/repositories/my_offer_repo.dart';
import '../utils/services/helpers.dart';
import 'shop_category_controller.dart';

class MyOfferController extends GetxController {
  TextEditingController titleEditingCtrlr = TextEditingController();
  TextEditingController dateTimeEditingCtrlr = TextEditingController();

  bool _isLoading = false;
  bool get isLoading => _isLoading;






  List<detail.MyOfferDetailsModel> myOfferDetailsList = [];
  List<DynamicCategoryField> dynamicPostSpecificationList = [];

  Future getMyOfferDetails({
    required String id,
  }) async {
    _isLoading = true;
    update();
    http.Response response = await MyOfferRepo.getBuyIdDetails(id: id);
    _isLoading = false;
    myOfferDetailsList = [];
    dynamicPostSpecificationList = [];
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        await ShopCategoryController.to.getPaymentGateway(data);
        final fetchedData = data['message']['sellPost'];
        if (fetchedData != null) {
          myOfferDetailsList
              .add(detail.MyOfferDetailsModel.fromJson(fetchedData));
          if (fetchedData['post_specification_form'] != null &&
              fetchedData['post_specification_form'] is Map) {
            Map<String, dynamic> postSpecification =
                fetchedData['post_specification_form'];
            postSpecification.forEach((key, value) {
              dynamicPostSpecificationList.add(DynamicCategoryField(
                fieldName: value['field_name'],
                fieldValue: value['field_value'],
                type: value['type'],
                validation: value['validation'],
              ));
            });
          }

          update();
        }
      } else {
        Helpers.showSnackBar(title: data['status'], msg: data['message']);
        myOfferDetailsList = [];
        update();
      }
    } else {
      Helpers.showSnackBar(msg: response.body);
      myOfferDetailsList = [];
      update();
    }
  }
}

class DynamicCategoryField {
  dynamic id;
  dynamic fieldName;
  dynamic fieldValue;
  dynamic type;
  dynamic validation;
  DynamicCategoryField(
      {this.fieldName, this.fieldValue, this.type, this.validation});
}
