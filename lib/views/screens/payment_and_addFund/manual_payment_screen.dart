import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/controllers/bindings/controller_index.dart';
import 'package:gamers_arena/views/widgets/custom_appbar.dart';
import 'package:gamers_arena/views/widgets/text_theme_extension.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../config/app_colors.dart';
import '../../../themes/themes.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/app_button.dart';
import '../../widgets/spacing.dart';
import 'package:http/http.dart' as http;

class ManualPaymentScreen extends StatefulWidget {
  final String title;
  ManualPaymentScreen({super.key, required this.title});

  @override
  State<ManualPaymentScreen> createState() => _ManualPaymentScreenState();
}

class _ManualPaymentScreenState extends State<ManualPaymentScreen> {
  Map<String, TextEditingController> textEditingControllerMap = {};
  List<ManualPaymentDynamicFormModel> fileType = [];
  List<ManualPaymentDynamicFormModel> requiredFile = [];
  List<String> requiredTypeFileList = [];

  Future filterData() async {
    // check if the field type is text or textArea
    var textType = await Get.find<ShopCategoryController>()
        .selectedManualPaymentList
        .where((e) => e.type != 'file')
        .toList();
    for (var field in textType) {
      textEditingControllerMap[field.fieldName] = TextEditingController();
    }
    // check if the field type is file
    fileType = await Get.find<ShopCategoryController>()
        .selectedManualPaymentList
        .where((e) => e.type == 'file')
        .toList();
    // listing the all required file
    requiredFile =
        await fileType.where((e) => e.validation == 'required').toList();
    // add the required file name in a seperate list for validation
    for (var file in requiredFile) {
      requiredTypeFileList.add(file.fieldName);
    }
  }

  @override
  void initState() {
    super.initState();
    filterData();
  }

  @override
  void dispose() {
    for (var controller in textEditingControllerMap.values) {
      controller.dispose();
    }
    imagePickerResults = {};
    requiredTypeFileList.clear();
    super.dispose();
  }

  Map<String, dynamic> dynamicData = {};
  List<String> imgPathList = [];
  Future renderDynamicFieldData() async {
    imgPathList.clear();
    textEditingControllerMap.forEach((key, controller) {
      dynamicData[key] = controller.text;
    });
    await Future.forEach(imagePickerResults.keys, (String key) async {
      String filePath = imagePickerResults[key]!.path;
      imgPathList.add(imagePickerResults[key]!.path);
      dynamicData[key] = await http.MultipartFile.fromPath("", filePath);
    });

    // if (kDebugMode) {
    //   print("Posting data: $dynamicData");
    // }
  }

  final _formKey = GlobalKey<FormState>();
  XFile? pickedFile;
  Map<String, http.MultipartFile> fileMap = {};
  Map<String, XFile?> imagePickerResults = {};
  Future<void> pickFile(String fieldName) async {
    final storageStatus = await Permission.camera.request();

    if (storageStatus.isGranted) {
      try {
        final picker = ImagePicker();
        final pickedImageFile =
            await picker.pickImage(source: ImageSource.camera);

        if (pickedImageFile != null) {
          imagePickerResults[fieldName] = pickedImageFile;
          final file = await http.MultipartFile.fromPath(
              fieldName, pickedImageFile.path);
          fileMap[fieldName] = file;

          if (requiredTypeFileList.contains(fieldName)) {
            requiredTypeFileList.remove(fieldName);
          }
          Get.find<ShopCategoryController>().update();
        }
      } catch (e) {
        Helpers.showSnackBar(msg: e.toString());
        if (kDebugMode) {
          print("Error while picking files: $e");
        }
      }
    } else {
      Helpers.showSnackBar(
          msg:
              "Please grant camera permission in app settings to use this feature.");
      await Future.delayed(Duration(seconds: 2));
      await openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<ShopCategoryController>(builder: (shopCategoryCtrl) {
      return Scaffold(
        appBar: CustomAppBar(title: "${widget.title}"),
        body: ListView(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 12.h),
                    VSpace(20.h),
                    if (shopCategoryCtrl.selectedManualPaymentList.isNotEmpty)
                      Text(
                          shopCategoryCtrl.selectedManualPaymentList[0].note
                              .toString(),
                          style: context.t.bodySmall
                              ?.copyWith(color: AppThemes.getParagraphColor())),
                    VSpace(30.h),
                    if (shopCategoryCtrl
                        .selectedManualPaymentList.isNotEmpty) ...[
                      ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount:
                            shopCategoryCtrl.selectedManualPaymentList.length,
                        itemBuilder: (context, index) {
                          final dynamicField =
                              shopCategoryCtrl.selectedManualPaymentList[index];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (dynamicField.type == "file")
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          dynamicField.fieldLevel,
                                          style: context.t.bodyLarge,
                                        ),
                                        dynamicField.validation == 'required'
                                            ? const SizedBox()
                                            : Text(
                                                " (Optional)",
                                                style: context.t.displayMedium,
                                              ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: 8.h,
                                    ),
                                    Container(
                                      height: 45.5,
                                      width: double.maxFinite,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 8.w, vertical: 10.h),
                                      decoration: BoxDecoration(
                                        color: AppThemes.getFillColor(),
                                        borderRadius:
                                            BorderRadius.circular(34.r),
                                        border: Border.all(
                                            color: AppColors.mainColor,
                                            width: .2),
                                      ),
                                      child: Row(
                                        children: [
                                          HSpace(12.w),
                                          Text(
                                            imagePickerResults[dynamicField
                                                        .fieldName] !=
                                                    null
                                                ? "1 File selected"
                                                : "No File selected",
                                            style: context.t.bodySmall?.copyWith(
                                                color: imagePickerResults[
                                                            dynamicField
                                                                .fieldName] !=
                                                        null
                                                    ? AppColors.greenColor
                                                    : AppColors.black60),
                                          ),
                                          const Spacer(),
                                          Material(
                                            color: Colors.transparent,
                                            child: InkWell(
                                              onTap: () async {
                                                Helpers.hideKeyboard();

                                                await pickFile(
                                                    dynamicField.fieldName);
                                              },
                                              borderRadius:
                                                  BorderRadius.circular(24.r),
                                              child: Ink(
                                                width: 113.w,
                                                decoration: BoxDecoration(
                                                  color: AppColors.mainColor,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          24.r),
                                                  border: Border.all(
                                                      color:
                                                          AppColors.mainColor,
                                                      width: .2),
                                                ),
                                                child: Center(
                                                    child: Text('Choose File',
                                                        style: context
                                                            .t.bodySmall
                                                            ?.copyWith(
                                                                color: AppColors
                                                                    .whiteColor))),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: 16.h,
                                    ),
                                  ],
                                ),
                              if (dynamicField.type == "text")
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          dynamicField.fieldLevel,
                                          style: context.t.displayMedium,
                                        ),
                                        dynamicField.validation == 'required'
                                            ? const SizedBox()
                                            : Text(
                                                " (Optional)",
                                                style: context.t.displayMedium,
                                              ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: 8.h,
                                    ),
                                    TextFormField(
                                      validator: (value) {
                                        // Perform validation based on the 'validation' property
                                        if (dynamicField.validation ==
                                                "required" &&
                                            value!.isEmpty) {
                                          return "Field is required";
                                        }
                                        return null;
                                      },
                                      onChanged: (v) {
                                        textEditingControllerMap[
                                                dynamicField.fieldName]!
                                            .text = v;
                                      },
                                      controller: textEditingControllerMap[
                                          dynamicField.fieldName],
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                vertical: 0, horizontal: 16),
                                        filled:
                                            true, // Fill the background with color
                                        hintStyle: TextStyle(
                                          color: AppColors.textFieldHintColor,
                                        ),
                                        fillColor: AppThemes
                                            .getFillColor(), // Background color
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: AppColors.mainColor,
                                            width: .2,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(34.r),
                                        ),

                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(34.r),
                                          borderSide: BorderSide(
                                              color: AppColors.mainColor),
                                        ),
                                      ),
                                      style: context.t.bodyMedium,
                                    ),
                                    SizedBox(
                                      height: 16.h,
                                    ),
                                  ],
                                ),
                              if (dynamicField.type == "email")
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          dynamicField.fieldLevel,
                                          style: context.t.displayMedium,
                                        ),
                                        dynamicField.validation == 'required'
                                            ? const SizedBox()
                                            : Text(
                                                " (Optional)",
                                                style: context.t.displayMedium,
                                              ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: 8.h,
                                    ),
                                    TextFormField(
                                      validator: (value) {
                                        // Perform validation based on the 'validation' property
                                        if (dynamicField.validation ==
                                                "required" &&
                                            value!.isEmpty) {
                                          return "Field is required";
                                        }
                                        return null;
                                      },
                                      onChanged: (v) {
                                        textEditingControllerMap[
                                                dynamicField.fieldName]!
                                            .text = v;
                                      },
                                      controller: textEditingControllerMap[
                                          dynamicField.fieldName],
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                vertical: 0, horizontal: 16),
                                        filled:
                                            true, // Fill the background with color
                                        hintStyle: TextStyle(
                                          color: AppColors.textFieldHintColor,
                                        ),
                                        fillColor: AppThemes
                                            .getFillColor(), // Background color
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: AppColors.mainColor,
                                            width: .2,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(34.r),
                                        ),

                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(34.r),
                                          borderSide: BorderSide(
                                              color: AppColors.mainColor),
                                        ),
                                      ),
                                      style: context.t.bodyMedium,
                                    ),
                                    SizedBox(
                                      height: 16.h,
                                    ),
                                  ],
                                ),
                              if (dynamicField.type == "number")
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          dynamicField.fieldLevel,
                                          style: context.t.displayMedium,
                                        ),
                                        dynamicField.validation == 'required'
                                            ? const SizedBox()
                                            : Text(
                                                " (Optional)",
                                                style: context.t.displayMedium,
                                              ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: 8.h,
                                    ),
                                    TextFormField(
                                      validator: (value) {
                                        // Perform validation based on the 'validation' property
                                        if (dynamicField.validation ==
                                                "required" &&
                                            value!.isEmpty) {
                                          return "Field is required";
                                        }
                                        return null;
                                      },
                                      onChanged: (v) {
                                        textEditingControllerMap[
                                                dynamicField.fieldName]!
                                            .text = v;
                                      },
                                      controller: textEditingControllerMap[
                                          dynamicField.fieldName],
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                vertical: 0, horizontal: 16),
                                        filled:
                                            true, // Fill the background with color
                                        hintStyle: TextStyle(
                                          color: AppColors.textFieldHintColor,
                                        ),
                                        fillColor: AppThemes
                                            .getFillColor(), // Background color
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: AppColors.mainColor,
                                            width: .2,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(34.r),
                                        ),

                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(34.r),
                                          borderSide: BorderSide(
                                              color: AppColors.mainColor),
                                        ),
                                      ),
                                      style: context.t.bodyMedium,
                                    ),
                                    SizedBox(
                                      height: 16.h,
                                    ),
                                  ],
                                ),
                              if (dynamicField.type == "url")
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          dynamicField.fieldLevel,
                                          style: context.t.displayMedium,
                                        ),
                                        dynamicField.validation == 'required'
                                            ? const SizedBox()
                                            : Text(
                                                " (Optional)",
                                                style: context.t.displayMedium,
                                              ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: 8.h,
                                    ),
                                    TextFormField(
                                      validator: (value) {
                                        // Perform validation based on the 'validation' property
                                        if (dynamicField.validation ==
                                                "required" &&
                                            value!.isEmpty) {
                                          return "Field is required";
                                        }
                                        return null;
                                      },
                                      onChanged: (v) {
                                        textEditingControllerMap[
                                                dynamicField.fieldName]!
                                            .text = v;
                                      },
                                      controller: textEditingControllerMap[
                                          dynamicField.fieldName],
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                vertical: 0, horizontal: 16),
                                        filled:
                                            true, // Fill the background with color
                                        hintStyle: TextStyle(
                                          color: AppColors.textFieldHintColor,
                                        ),
                                        fillColor: AppThemes
                                            .getFillColor(), // Background color
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: AppColors.mainColor,
                                            width: .2,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(34.r),
                                        ),

                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(34.r),
                                          borderSide: BorderSide(
                                              color: AppColors.mainColor),
                                        ),
                                      ),
                                      style: context.t.bodyMedium,
                                    ),
                                    SizedBox(
                                      height: 16.h,
                                    ),
                                  ],
                                ),
                              if (dynamicField.type == 'textarea')
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          dynamicField.fieldLevel,
                                          style: context.t.displayMedium,
                                        ),
                                        dynamicField.validation == 'required'
                                            ? const SizedBox()
                                            : Text(
                                                " (Optional)",
                                                style: context.t.displayMedium,
                                              ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: 8.h,
                                    ),
                                    TextFormField(
                                      validator: (value) {
                                        if (dynamicField.validation ==
                                                "required" &&
                                            value!.isEmpty) {
                                          return "Field is required";
                                        }
                                        return null;
                                      },
                                      controller: textEditingControllerMap[
                                          dynamicField.fieldName],
                                      maxLines: 7,
                                      minLines: 5,
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                vertical: 8, horizontal: 16),
                                        filled: true,
                                        hintStyle: TextStyle(
                                          color: AppColors.textFieldHintColor,
                                        ),
                                        fillColor: AppThemes
                                            .getFillColor(), // Background color
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(25.r),
                                          borderSide: BorderSide(
                                            color: AppColors.mainColor,
                                            width: .2,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(25.r),
                                          borderSide: BorderSide(
                                              color: AppColors.mainColor),
                                        ),
                                      ),
                                      style: context.t.bodyMedium,
                                    ),
                                    SizedBox(
                                      height: 16.h,
                                    ),
                                  ],
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                    SizedBox(height: 12.h),
                    AppButton(
                        isLoading: shopCategoryCtrl.isLoading ? true : false,
                        text: storedLanguage['Submit'] ?? 'Submit',
                        onTap: shopCategoryCtrl.isLoading
                            ? null
                            : () async {
                                Helpers.hideKeyboard();
                                if (_formKey.currentState!.validate() &&
                                    requiredTypeFileList.isEmpty) {
                                  await renderDynamicFieldData();
                                  Map<String, String> stringMap = {};
                                  dynamicData.forEach((key, value) {
                                    if (value is String) {
                                      stringMap[key] = value;
                                    }
                                  });

                                  await Future.delayed(
                                      Duration(milliseconds: 200));
                                  Map<String, String> body = {};

                                  if (shopCategoryCtrl.isFromShopDetails ==
                                      false) {
                                    body = {"id": AddFundController.to.trxId};
                                  } else {
                                    body = {"id": shopCategoryCtrl.trxId};
                                  }
                                  body.addAll(stringMap);

                                  await shopCategoryCtrl
                                      .manualPayment(
                                          context: context,
                                          fields: body,
                                          fileList: fileMap.entries
                                              .map((e) => e.value)
                                              .toList())
                                      .then((value) {});
                                } else {
                                  print(
                                      "required type file list===========================: $requiredTypeFileList");
                                  if (!_formKey.currentState!.validate()) {
                                    Helpers.showSnackBar(
                                        msg:
                                            "Please fill in all required fields.");
                                  } else if (requiredTypeFileList.isNotEmpty) {
                                    Helpers.showSnackBar(
                                        msg: requiredTypeFileList.join('\n') +
                                            " field is required");
                                  }
                                }
                              }),
                    SizedBox(
                      height: 10.h,
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      );
    });
  }
}
