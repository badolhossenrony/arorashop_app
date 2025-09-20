import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/config/dimensions.dart';
import 'package:gamers_arena/controllers/create_post_controller.dart';
import 'package:gamers_arena/data/models/create_post_category_model.dart';
import 'package:gamers_arena/utils/services/helpers.dart';
import 'package:gamers_arena/views/widgets/app_button.dart';
import 'package:gamers_arena/views/widgets/custom_appbar.dart';
import 'package:gamers_arena/views/widgets/mediaquery_extension.dart';
import 'package:gamers_arena/views/widgets/text_theme_extension.dart';
import 'package:get/get.dart';
import '../../../config/app_colors.dart';
import '../../../config/styles.dart';
import '../../../themes/themes.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/appDialog.dart';
import '../../widgets/app_custom_dropdown.dart';
import '../../widgets/app_textfield.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/spacing.dart';
import 'package:http/http.dart' as http;

// ignore: must_be_immutable
class CreatePostScreen extends StatelessWidget {
  CreatePostScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<CreatePostController>(builder: (createPostCtrl) {
      return Scaffold(
        appBar: CustomAppBar(
          title: storedLanguage['Create Post'] ?? 'Create Post',
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: Dimensions.kDefaultPadding,
            child: createPostCtrl.isLoading
                ? Container(
                    height: context.mQuery.height,
                    width: double.maxFinite,
                    child: Helpers.appLoader(),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      VSpace(20.h),
                      Text(storedLanguage['Category'] ?? 'Category',
                          style: context.t.bodySmall?.copyWith(
                            color: Get.isDarkMode
                                ? AppColors.whiteColor
                                : AppColors.blackColor,
                          )),
                      VSpace(12.h),
                      Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                          color: AppThemes.getFillColor(),
                          borderRadius: Dimensions.kBorderRadius,
                          border:
                              Border.all(color: AppColors.mainColor, width: .2),
                        ),
                        child: AppCustomDropDown(
                          height: 46.h,
                          width: double.infinity,
                          items: createPostCtrl.categoryList
                              .map((CategoryList e) => e.details!.name)
                              .toList(),
                          selectedValue: createPostCtrl.selectedVal,
                          onChanged: (value) async {
                            createPostCtrl.selectedVal = value;
                            // check which element of the list is selected
                            List<CategoryList> selectedCategoryList =
                                await createPostCtrl.categoryList
                                    .where((e) => e.details!.name == value)
                                    .toList();
                            createPostCtrl.categoryId =
                                selectedCategoryList[0].id.toString();
                            createPostCtrl.sellChargeParcentage =
                                selectedCategoryList[0].sellCharge == null
                                    ? "0.00"
                                    : double.parse(selectedCategoryList[0]
                                            .sellCharge
                                            .toString())
                                        .toString();
                            // get category by id
                            await createPostCtrl.getSellsCategoryById(
                                category_id:
                                    selectedCategoryList[0].id.toString());
                            // filter dynamic category list data
                            await createPostCtrl.formFieldfilterData();
                            await createPostCtrl.postSpecificationfilterData();
                            createPostCtrl.update();
                          },
                          hint: "Select Category",
                        ),
                      ),
                      VSpace(24.h),
                      //----------------------------DYNAMIC FORM DATA----------------------------------
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (createPostCtrl.dynamicFormList.isNotEmpty) ...[
                            ListView.builder(
                              padding: EdgeInsets.zero,
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: createPostCtrl.dynamicFormList.length,
                              itemBuilder: (context, index) {
                                final dynamicField =
                                    createPostCtrl.dynamicFormList[index];
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (dynamicField.type == "file")
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                dynamicField.fieldLevel!
                                                    .toString()
                                                    .toCapital(),
                                                style: context.t.bodySmall
                                                    ?.copyWith(
                                                  color: Get.isDarkMode
                                                      ? AppColors.whiteColor
                                                      : AppColors.blackColor,
                                                ),
                                              ),
                                              dynamicField.validation ==
                                                      'required'
                                                  ? const SizedBox()
                                                  : Text(
                                                      " (Optional)",
                                                      style: context.t.bodySmall
                                                          ?.copyWith(
                                                        color: Get.isDarkMode
                                                            ? AppColors
                                                                .whiteColor
                                                            : AppColors
                                                                .blackColor,
                                                      ),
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
                                                horizontal: 8.w,
                                                vertical: 10.h),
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
                                                  createPostCtrl.formFieldimagePickerResults[
                                                              dynamicField
                                                                  .fieldName] !=
                                                          null
                                                      ? storedLanguage[
                                                              '1 File selected'] ??
                                                          "1 File selected"
                                                      : storedLanguage[
                                                              'No File selected'] ??
                                                          "No File selected",
                                                  style: context.t.bodySmall?.copyWith(
                                                      color: createPostCtrl
                                                                      .formFieldimagePickerResults[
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

                                                      await createPostCtrl
                                                          .formFieldpickFile(
                                                              dynamicField
                                                                  .fieldName!);
                                                    },
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            24.r),
                                                    child: Ink(
                                                      width: 113.w,
                                                      decoration: BoxDecoration(
                                                        color:
                                                            AppColors.mainColor,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(24.r),
                                                        border: Border.all(
                                                            color: AppColors
                                                                .mainColor,
                                                            width: .2),
                                                      ),
                                                      child: Center(
                                                          child: Text(
                                                              storedLanguage[
                                                                      'Choose File'] ??
                                                                  'Choose File',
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
                                            height: 24.h,
                                          ),
                                        ],
                                      ),
                                    if (dynamicField.type == "text")
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                dynamicField.fieldLevel!
                                                    .toString()
                                                    .toCapital(),
                                                style: context.t.bodySmall
                                                    ?.copyWith(
                                                  color: Get.isDarkMode
                                                      ? AppColors.whiteColor
                                                      : AppColors.blackColor,
                                                ),
                                              ),
                                              dynamicField.validation ==
                                                      'required'
                                                  ? const SizedBox()
                                                  : Text(
                                                      " (Optional)",
                                                      style: context.t.bodySmall
                                                          ?.copyWith(
                                                        color: Get.isDarkMode
                                                            ? AppColors
                                                                .whiteColor
                                                            : AppColors
                                                                .blackColor,
                                                      ),
                                                    ),
                                            ],
                                          ),
                                          SizedBox(
                                            height: 8.h,
                                          ),
                                          SizedBox(
                                            height: 50.h,
                                            child: TextFormField(
                                              onChanged: (v) {
                                                createPostCtrl
                                                    .formFieldtextEditingControllerMap[
                                                        dynamicField.fieldName]!
                                                    .text = v;
                                              },
                                              controller: createPostCtrl
                                                      .formFieldtextEditingControllerMap[
                                                  dynamicField.fieldName],
                                              decoration: InputDecoration(
                                                hintText: dynamicField
                                                    .fieldLevel!
                                                    .toString()
                                                    .toCapital(),
                                                hintStyle: context.t.bodySmall
                                                    ?.copyWith(
                                                        color: AppColors
                                                            .textFieldHintColor,
                                                        fontWeight:
                                                            FontWeight.w400),
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 0,
                                                        horizontal: 16),
                                                filled:
                                                    true, // Fill the background with color

                                                fillColor: AppThemes
                                                    .getFillColor(), // Background color
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: AppColors.mainColor,
                                                    width: .2,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          34.r),
                                                ),

                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          34.r),
                                                  borderSide: BorderSide(
                                                      color:
                                                          AppColors.mainColor,
                                                      width: .2),
                                                ),
                                              ),
                                              style: context.t.bodyMedium,
                                            ),
                                          ),
                                          SizedBox(
                                            height: 24.h,
                                          ),
                                        ],
                                      ),
                                    if (dynamicField.type == 'textarea')
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                dynamicField.fieldLevel!
                                                    .toString()
                                                    .toCapital(),
                                                style: context.t.bodySmall
                                                    ?.copyWith(
                                                  color: Get.isDarkMode
                                                      ? AppColors.whiteColor
                                                      : AppColors.blackColor,
                                                ),
                                              ),
                                              dynamicField.validation ==
                                                      'required'
                                                  ? const SizedBox()
                                                  : Text(
                                                      " (Optional)",
                                                      style: context.t.bodySmall
                                                          ?.copyWith(
                                                        color: Get.isDarkMode
                                                            ? AppColors
                                                                .whiteColor
                                                            : AppColors
                                                                .blackColor,
                                                      ),
                                                    ),
                                            ],
                                          ),
                                          SizedBox(
                                            height: 8.h,
                                          ),
                                          TextFormField(
                                            controller: createPostCtrl
                                                    .formFieldtextEditingControllerMap[
                                                dynamicField.fieldName],
                                            maxLines: 7,
                                            minLines: 5,
                                            decoration: InputDecoration(
                                              hintText: dynamicField.fieldLevel!
                                                  .toString()
                                                  .toCapital(),
                                              hintStyle: context.t.bodySmall
                                                  ?.copyWith(
                                                      color: AppColors
                                                          .textFieldHintColor,
                                                      fontWeight:
                                                          FontWeight.w400),
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 8,
                                                      horizontal: 16),
                                              filled: true,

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
                                                    color: AppColors.mainColor,
                                                    width: .2),
                                              ),
                                            ),
                                            style: context.t.bodyMedium,
                                          ),
                                        ],
                                      ),
                                  ],
                                );
                              },
                            ),
                          ],
                          if (createPostCtrl
                              .dynamicPostSpecificationList.isNotEmpty) ...[
                            ListView.builder(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: createPostCtrl
                                  .dynamicPostSpecificationList.length,
                              itemBuilder: (context, index) {
                                final dynamicField = createPostCtrl
                                    .dynamicPostSpecificationList[index];
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (dynamicField.type == "file")
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                dynamicField.fieldLevel!
                                                    .toString()
                                                    .toCapital(),
                                                style: context.t.bodySmall
                                                    ?.copyWith(
                                                  color: Get.isDarkMode
                                                      ? AppColors.whiteColor
                                                      : AppColors.blackColor,
                                                ),
                                              ),
                                              dynamicField.validation ==
                                                      'required'
                                                  ? const SizedBox()
                                                  : Text(
                                                      " (Optional)",
                                                      style: context.t.bodySmall
                                                          ?.copyWith(
                                                        color: Get.isDarkMode
                                                            ? AppColors
                                                                .whiteColor
                                                            : AppColors
                                                                .blackColor,
                                                      ),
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
                                                horizontal: 8.w,
                                                vertical: 10.h),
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
                                                  createPostCtrl.postSpecificationimagePickerResults[
                                                              dynamicField
                                                                  .fieldName] !=
                                                          null
                                                      ? "1 File selected"
                                                      : "No File selected",
                                                  style: context.t.bodySmall?.copyWith(
                                                      color: createPostCtrl
                                                                      .postSpecificationimagePickerResults[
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

                                                      await createPostCtrl
                                                          .postSpecificationpickFile(
                                                              dynamicField
                                                                  .fieldName!);
                                                    },
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            24.r),
                                                    child: Ink(
                                                      width: 113.w,
                                                      decoration: BoxDecoration(
                                                        color:
                                                            AppColors.mainColor,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(24.r),
                                                        border: Border.all(
                                                            color: AppColors
                                                                .mainColor,
                                                            width: .2),
                                                      ),
                                                      child: Center(
                                                          child: Text(
                                                              'Choose File',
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
                                            height: 24.h,
                                          ),
                                        ],
                                      ),
                                    if (dynamicField.type == "text")
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                dynamicField.fieldLevel!
                                                    .toString()
                                                    .toCapital(),
                                                style: context.t.bodySmall
                                                    ?.copyWith(
                                                  color: Get.isDarkMode
                                                      ? AppColors.whiteColor
                                                      : AppColors.blackColor,
                                                ),
                                              ),
                                              dynamicField.validation ==
                                                      'required'
                                                  ? const SizedBox()
                                                  : Text(
                                                      " (Optional)",
                                                      style: context.t.bodySmall
                                                          ?.copyWith(
                                                        color: Get.isDarkMode
                                                            ? AppColors
                                                                .whiteColor
                                                            : AppColors
                                                                .blackColor,
                                                      ),
                                                    ),
                                            ],
                                          ),
                                          SizedBox(
                                            height: 8.h,
                                          ),
                                          SizedBox(
                                            height: 50.h,
                                            child: TextFormField(
                                              onChanged: (v) {
                                                createPostCtrl
                                                    .postSpecificationtextEditingControllerMap[
                                                        dynamicField.fieldName]!
                                                    .text = v;
                                              },
                                              controller: createPostCtrl
                                                      .postSpecificationtextEditingControllerMap[
                                                  dynamicField.fieldName],
                                              decoration: InputDecoration(
                                                hintText: dynamicField
                                                    .fieldLevel!
                                                    .toString()
                                                    .toCapital(),
                                                hintStyle: context.t.bodySmall
                                                    ?.copyWith(
                                                        color: AppColors
                                                            .textFieldHintColor,
                                                        fontWeight:
                                                            FontWeight.w400),
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 0,
                                                        horizontal: 16),
                                                filled:
                                                    true, // Fill the background with color

                                                fillColor: AppThemes
                                                    .getFillColor(), // Background color
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: AppColors.mainColor,
                                                    width: .2,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          34.r),
                                                ),

                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          34.r),
                                                  borderSide: BorderSide(
                                                      color:
                                                          AppColors.mainColor,
                                                      width: .2),
                                                ),
                                              ),
                                              style: context.t.bodyMedium,
                                            ),
                                          ),
                                          SizedBox(
                                            height: 24.h,
                                          ),
                                        ],
                                      ),
                                    if (dynamicField.type == 'textarea')
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                dynamicField.fieldLevel!
                                                    .toString()
                                                    .toCapital(),
                                                style: context.t.bodySmall
                                                    ?.copyWith(
                                                  color: Get.isDarkMode
                                                      ? AppColors.whiteColor
                                                      : AppColors.blackColor,
                                                ),
                                              ),
                                              dynamicField.validation ==
                                                      'required'
                                                  ? const SizedBox()
                                                  : Text(
                                                      " (Optional)",
                                                      style: context.t.bodySmall
                                                          ?.copyWith(
                                                        color: Get.isDarkMode
                                                            ? AppColors
                                                                .whiteColor
                                                            : AppColors
                                                                .blackColor,
                                                      ),
                                                    ),
                                            ],
                                          ),
                                          SizedBox(
                                            height: 8.h,
                                          ),
                                          TextFormField(
                                            controller: createPostCtrl
                                                    .postSpecificationtextEditingControllerMap[
                                                dynamicField.fieldName],
                                            maxLines: 7,
                                            minLines: 5,
                                            decoration: InputDecoration(
                                              hintText: dynamicField.fieldLevel!
                                                  .toString()
                                                  .toCapital(),
                                              hintStyle: context.t.bodySmall
                                                  ?.copyWith(
                                                      color: AppColors
                                                          .textFieldHintColor,
                                                      fontWeight:
                                                          FontWeight.w400),
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 8,
                                                      horizontal: 16),
                                              filled: true,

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
                                                    color: AppColors.mainColor,
                                                    width: .2),
                                              ),
                                            ),
                                            style: context.t.bodyMedium,
                                          ),
                                        ],
                                      ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                      //--------------------------------------------------------------
                      Text(storedLanguage['Title'] ?? 'Title',
                          style: context.t.bodySmall?.copyWith(
                            color: Get.isDarkMode
                                ? AppColors.whiteColor
                                : AppColors.blackColor,
                          )),
                      VSpace(12.h),
                      CustomTextField(
                        contentPadding:
                            EdgeInsets.only(left: 15.w, right: 15.w),
                        controller: createPostCtrl.titleCtrl,
                        hintext: storedLanguage['Enter Title'] ?? "Enter Title",
                      ),
                      VSpace(createPostCtrl.selectedVal == null ? 24.h : 10.h),
                      Row(
                        children: [
                          Text(storedLanguage['Price'] ?? 'Price',
                              style: context.t.bodySmall?.copyWith(
                                color: Get.isDarkMode
                                    ? AppColors.whiteColor
                                    : AppColors.blackColor,
                              )),
                          const Spacer(),
                          createPostCtrl.selectedVal == null
                              ? const SizedBox()
                              : IconButton(
                                  onPressed: () {
                                    openDialog(context, storedLanguage);
                                  },
                                  icon: Image.asset(
                                    '$rootImageDir/info.png',
                                    height: 16.h,
                                  ),
                                )
                        ],
                      ),
                      VSpace(createPostCtrl.selectedVal == null ? 12.h : 0),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 45.h,
                              decoration: BoxDecoration(
                                color: AppThemes.getFillColor(),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(24.r),
                                  bottomLeft: Radius.circular(24.r),
                                ),
                                border: Border.all(
                                    color: AppColors.mainColor, width: .2),
                              ),
                              child: Center(
                                child: AppTextField(
                                  keyboardType: TextInputType.number,
                                  inputFormatters: <TextInputFormatter>[
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  contentPadding:
                                      EdgeInsets.only(left: 15.w, right: 15.w),
                                  controller: createPostCtrl.priceCtrl,
                                  hinText: storedLanguage['Enter Price'] ??
                                      'Enter Price',
                                ),
                              ),
                            ),
                          ),
                          Container(
                            height: 45.h,
                            width: 64.w,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.mainColor,
                              borderRadius: BorderRadius.only(
                                topRight: Radius.circular(24.r),
                                bottomRight: Radius.circular(24.r),
                              ),
                            ),
                            child: Text('${HiveHelp.read(Keys.baseCurrency)}',
                                style: context.t.displayMedium
                                    ?.copyWith(color: AppColors.whiteColor)),
                          ),
                        ],
                      ),
                      VSpace(24.h),

                      Text(storedLanguage['Description'] ?? 'Description',
                          style: context.t.bodySmall?.copyWith(
                            color: Get.isDarkMode
                                ? AppColors.whiteColor
                                : AppColors.blackColor,
                          )),
                      VSpace(12.h),
                      CustomTextField(
                        height: 132.h,
                        contentPadding: EdgeInsets.only(
                            left: 15.w, bottom: 0.h, top: 10.h, right: 15.w),
                        alignment: Alignment.topLeft,
                        minLines: 3,
                        maxLines: 6,
                        controller: createPostCtrl.descriptionCtrl,
                        hintext: storedLanguage['Enter Text'] ?? "Enter Text",
                      ),
                      VSpace(24.h),
                      Text(
                          storedLanguage['Message To The Reviewer'] ??
                              'Message To The Reviewer',
                          style: context.t.bodySmall?.copyWith(
                            color: Get.isDarkMode
                                ? AppColors.whiteColor
                                : AppColors.blackColor,
                          )),
                      VSpace(12.h),
                      CustomTextField(
                        height: 132.h,
                        contentPadding: EdgeInsets.only(
                            left: 15.w, bottom: 0.h, top: 10.h, right: 15.w),
                        alignment: Alignment.topLeft,
                        minLines: 3,
                        maxLines: 6,
                        controller: createPostCtrl.messageCtrl,
                        hintext: storedLanguage['Comment'] ?? "Comment",
                      ),
                      VSpace(24.h),
                      Text(storedLanguage['Add Image'] ?? 'Add Image',
                          style: context.t.bodySmall?.copyWith(
                            color: Get.isDarkMode
                                ? AppColors.whiteColor
                                : AppColors.blackColor,
                          )),
                      VSpace(12.h),
                      Container(
                        height: 50.h,
                        width: double.maxFinite,
                        padding: EdgeInsets.symmetric(
                            horizontal: 8.w, vertical: 7.h),
                        decoration: BoxDecoration(
                          color: AppThemes.getFillColor(),
                          borderRadius: BorderRadius.circular(24.r),
                          border:
                              Border.all(color: AppColors.mainColor, width: .2),
                        ),
                        child: Row(
                          children: [
                            HSpace(12.w),
                            Text(
                              createPostCtrl.selectedFilePaths.isNotEmpty
                                  ? "${createPostCtrl.selectedFilePaths.length} ${createPostCtrl.selectedFilePaths.length > 1 ? "Files Chosen" : "File Chosen"}"
                                  : storedLanguage['No File Chosen'] ??
                                      'No File Chosen',
                              style: context.t.bodySmall?.copyWith(
                                  color: createPostCtrl
                                          .selectedFilePaths.isNotEmpty
                                      ? AppColors.greenColor
                                      : AppColors.black30),
                            ),
                            const Spacer(),
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  createPostCtrl.pickFiles();
                                },
                                borderRadius: BorderRadius.circular(24.r),
                                child: Ink(
                                  width: 113.w,
                                  decoration: BoxDecoration(
                                    color: AppColors.mainColor,
                                    borderRadius: BorderRadius.circular(24.r),
                                    border: Border.all(
                                        color: AppColors.mainColor, width: .2),
                                  ),
                                  child: Center(
                                      child: Text(
                                          storedLanguage['Choose File'] ??
                                              'Choose File',
                                          style: context.t.bodySmall?.copyWith(
                                              color: AppColors.whiteColor))),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      VSpace(
                          createPostCtrl.selectedFilePaths.isEmpty ? 0 : 24.h),

                      Wrap(
                        children: [
                          ...List.generate(
                              createPostCtrl.selectedFilePaths.length,
                              (index) => Container(
                                  margin: EdgeInsets.only(right: 10.w),
                                  height: 90.h,
                                  width: 90.h,
                                  child: Stack(
                                    alignment: Alignment.topRight,
                                    children: [
                                      Image.file(
                                        File(createPostCtrl
                                            .selectedFilePaths[index]),
                                        fit: BoxFit.cover,
                                      ),
                                      InkWell(
                                        onTap: () async {
                                          createPostCtrl.selectedFilePaths
                                              .removeAt(index);
                                          createPostCtrl.files.removeAt(index);
                                          createPostCtrl.update();
                                        },
                                        child: Container(
                                          padding: EdgeInsets.all(5.h),
                                          margin: EdgeInsets.only(top: 5.h),
                                          decoration: BoxDecoration(
                                            color: AppColors.redColor,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.close,
                                            color: AppColors.whiteColor,
                                            size: 15.h,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )))
                        ],
                      ),
                      VSpace(24.h),
                      AppButton(
                        isLoading: createPostCtrl.isPostCreating ? true : false,
                        onTap: createPostCtrl.isPostCreating
                            ? null
                            : () async {
                                if (createPostCtrl.titleCtrl.text.isEmpty) {
                                  Helpers.showSnackBar(
                                      msg: "Title field is required");
                                } else if (createPostCtrl
                                    .priceCtrl.text.isEmpty) {
                                  Helpers.showSnackBar(
                                      msg: "Price field is required");
                                } else if (createPostCtrl
                                    .messageCtrl.text.isEmpty) {
                                  Helpers.showSnackBar(
                                      msg: "Comment field is required");
                                } else if (createPostCtrl.files.isEmpty) {
                                  Helpers.showSnackBar(
                                      msg: "Image field is required");
                                } else {
                                  // render dynamic data
                                  await createPostCtrl
                                      .formFieldrenderDynamicFieldData();
                                  await createPostCtrl
                                      .postSpecificationrenderDynamicFieldData();

                                  Map<String, String> formFieldstringMap = {};
                                  createPostCtrl.formFielddynamicData
                                      .forEach((key, value) {
                                    if (value is String) {
                                      formFieldstringMap[key] = value;
                                    }
                                  });
                                  Map<String, String>
                                      postSpecificationstringMap = {};
                                  createPostCtrl.postSpecificationdynamicData
                                      .forEach((key, value) {
                                    if (value is String) {
                                      postSpecificationstringMap[key] = value;
                                    }
                                  });
                                  // add static text type data
                                  Map<String, String> body = {
                                    "category": createPostCtrl.categoryId,
                                    "price": createPostCtrl.priceCtrl.text,
                                    "title": createPostCtrl.titleCtrl.text,
                                    "comments": createPostCtrl.messageCtrl.text,
                                    "details": createPostCtrl.messageCtrl.text,
                                  };
                                  body.addAll(formFieldstringMap);
                                  body.addAll(postSpecificationstringMap);

                                  List<http.MultipartFile> multipartList = [];
                                  // add static multipart file
                                  multipartList.addAll(createPostCtrl.files);

                                  // add dynamic multipart files
                                  multipartList.addAll(
                                    createPostCtrl.formFieldfileMap.entries
                                        .map((e) => e.value),
                                  );
                                  multipartList.addAll(
                                    createPostCtrl
                                        .postSpecificationfileMap.entries
                                        .map((e) => e.value),
                                  );
                                  await Future.delayed(
                                      Duration(milliseconds: 200));
                                  await createPostCtrl
                                      .createPost(
                                          fields: body,
                                          fileList: multipartList,
                                          context: context)
                                      .then((value) {});
                                }
                              },
                        text: storedLanguage['Submit Now'] ?? 'Submit Now',
                      ),
                      VSpace(32.h),
                    ],
                  ),
          ),
        ),
      );
    });
  }

  openDialog(BuildContext context, storedLanguage) {
    return appDialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
        context: context,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(storedLanguage['HOW MUCH YOU EARN'] ?? "HOW MUCH YOU EARN",
                style: Styles.bodyMedium.copyWith(
                    color: Get.isDarkMode
                        ? AppColors.whiteColor
                        : AppColors.blackColor)),
            InkResponse(
              onTap: () {
                Get.back();
              },
              child: Container(
                padding: EdgeInsets.all(7.h),
                decoration: BoxDecoration(
                  color: AppThemes.getFillColor(),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close,
                  size: 14.h,
                  color: AppThemes.getIconBlackColor(),
                ),
              ),
            ),
          ],
        ),
        content: Container(
          width: context.mQuery.width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(storedLanguage['Price'] ?? 'Price',
                  style: context.t.bodySmall?.copyWith(
                    color: Get.isDarkMode
                        ? AppColors.whiteColor
                        : AppColors.blackColor,
                  )),
              VSpace(12.h),
              GetBuilder<CreatePostController>(builder: (createPostCtrl) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 45.h,
                            decoration: BoxDecoration(
                              color: AppThemes.getFillColor(),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(24.r),
                                bottomLeft: Radius.circular(24.r),
                              ),
                              border: Border.all(
                                  color: AppColors.mainColor, width: .2),
                            ),
                            child: Center(
                              child: AppTextField(
                                keyboardType: TextInputType.number,
                                inputFormatters: <TextInputFormatter>[
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                contentPadding:
                                    EdgeInsets.only(left: 15.w, right: 15.w),
                                hinText: storedLanguage['Enter Price'] ??
                                    'Enter Price',
                                controller: createPostCtrl.priceCtrl,
                                onChanged: (v) {
                                  createPostCtrl.priceVal = v;
                                  createPostCtrl.calculateAmount();
                                  createPostCtrl.update();
                                },
                              ),
                            ),
                          ),
                        ),
                        Container(
                          height: 45.h,
                          width: 64.w,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.mainColor,
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(24.r),
                              bottomRight: Radius.circular(24.r),
                            ),
                          ),
                          child: Text('${HiveHelp.read(Keys.baseCurrency)}',
                              style: context.t.displayMedium
                                  ?.copyWith(color: AppColors.whiteColor)),
                        ),
                      ],
                    ),
                    VSpace(25.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Column(
                            children: [
                              Text(
                                  storedLanguage['You will earn'] ??
                                      'You will earn',
                                  style: context.t.bodySmall?.copyWith(
                                    color: AppColors.mainColor,
                                  )),
                              VSpace(4.h),
                              Text(
                                  '${createPostCtrl.earn} ${HiveHelp.read(Keys.baseCurrency)}',
                                  style: context.t.bodySmall?.copyWith(
                                    color: Get.isDarkMode
                                        ? AppColors.whiteColor
                                        : AppColors.blackColor,
                                  )),
                            ],
                          ),
                        ),
                        Flexible(
                          child: Column(
                            children: [
                              Text(
                                  storedLanguage['Sell Charge'] ??
                                      'Sell Charge',
                                  style: context.t.bodySmall?.copyWith(
                                    color: AppColors.mainColor,
                                  )),
                              VSpace(4.h),
                              Text(
                                  '${createPostCtrl.sellCharge} ${HiveHelp.read(Keys.baseCurrency)}',
                                  style: context.t.bodySmall?.copyWith(
                                    color: Get.isDarkMode
                                        ? AppColors.whiteColor
                                        : AppColors.blackColor,
                                  )),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }),
            ],
          ),
        ));
  }
}
