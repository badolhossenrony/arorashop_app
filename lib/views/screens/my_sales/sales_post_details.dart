import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/config/dimensions.dart';
import 'package:gamers_arena/themes/themes.dart';
import 'package:gamers_arena/utils/app_constants.dart';
import 'package:gamers_arena/views/widgets/app_button.dart';
import 'package:gamers_arena/views/widgets/custom_appbar.dart';
import 'package:gamers_arena/views/widgets/mediaquery_extension.dart';
import 'package:gamers_arena/views/widgets/spacing.dart';
import 'package:gamers_arena/views/widgets/text_theme_extension.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:photo_view/photo_view.dart';
import '../../../config/app_colors.dart';
import '../../../config/styles.dart';
import '../../../controllers/edit_post_controller.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/appDialog.dart';
import '../../widgets/app_textfield.dart';
import '../../widgets/custom_textfield.dart';
import 'package:http/http.dart' as http;

class SalesPostDetailsScreen extends StatefulWidget {
  final String? id;
  const SalesPostDetailsScreen({super.key, this.id = "0"});

  @override
  State<SalesPostDetailsScreen> createState() => _SalesPostDetailsScreenState();
}

class _SalesPostDetailsScreenState extends State<SalesPostDetailsScreen> {
  bool isDetailsSelected = true;
  bool isEditSelected = false;
  var selectedVal;
  @override
  Widget build(BuildContext context) {
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<EditPostController>(builder: (editPostCtrl) {
      return Scaffold(
        appBar: CustomAppBar(
          title: storedLanguage['Sell Post Details'] ?? 'Sell Post Details',
        ),
        body: Padding(
          padding: Dimensions.kDefaultPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VSpace(20.h),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          isDetailsSelected = true;
                          isEditSelected = false;
                        });
                      },
                      borderRadius: BorderRadius.circular(32.r),
                      child: Ink(
                        height: 42.h,
                        decoration: BoxDecoration(
                          color: isDetailsSelected
                              ? AppColors.mainColor
                              : AppColors.mainColor.withOpacity(.1),
                          borderRadius: BorderRadius.circular(32.r),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.remove_red_eye_outlined,
                              color: isDetailsSelected
                                  ? AppColors.whiteColor
                                  : Get.isDarkMode
                                      ? AppColors.black20
                                      : AppColors.black50,
                              size: 18.h,
                            ),
                            HSpace(8.w),
                            Text(storedLanguage['Details'] ?? 'Details',
                                style: context.t.displayMedium?.copyWith(
                                    color: isDetailsSelected
                                        ? AppColors.whiteColor
                                        : Get.isDarkMode
                                            ? AppColors.black20
                                            : AppColors.black50)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  HSpace(20.w),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(32.r),
                      onTap: () async {
                        await editPostCtrl.formFieldfilterData();
                        await editPostCtrl.postSpecificationfilterData();
                        setState(() {
                          isDetailsSelected = false;
                          isEditSelected = true;
                        });
                      },
                      child: Ink(
                        height: 42.h,
                        decoration: BoxDecoration(
                          color: isEditSelected
                              ? AppColors.mainColor
                              : AppColors.mainColor.withOpacity(.1),
                          borderRadius: BorderRadius.circular(32.r),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              '$rootImageDir/edit.png',
                              height: 16.h,
                              width: 16.h,
                              fit: BoxFit.cover,
                              color: isEditSelected
                                  ? AppColors.whiteColor
                                  : Get.isDarkMode
                                      ? AppColors.black20
                                      : AppColors.black50,
                            ),
                            HSpace(8.w),
                            Text(storedLanguage['Edit'] ?? 'Edit',
                                style: context.t.displayMedium?.copyWith(
                                    color: isEditSelected
                                        ? AppColors.whiteColor
                                        : Get.isDarkMode
                                            ? AppColors.black20
                                            : AppColors.black50)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              VSpace(30.h),
              isDetailsSelected
                  ? detailsSection(context, storedLanguage)
                  : const SizedBox.shrink(),
              isEditSelected
                  ? editSection(context, selectedVal, storedLanguage)
                  : const SizedBox.shrink(),
            ],
          ),
        ),
      );
    });
  }

  Widget detailsSection(BuildContext context, storedLanguage) {
    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GetBuilder<EditPostController>(builder: (editPostCtrl) {
              if (editPostCtrl.isLoading) {
                return Container(
                  height: context.mQuery.height,
                  width: double.maxFinite,
                  child: Helpers.appLoader(),
                );
              } else if (editPostCtrl.editPostList.isEmpty) {
                return Center(
                  child: Text(
                    "No data found",
                    style: context.t.bodyLarge,
                  ),
                );
              }
              var data = editPostCtrl.editPostList[0].message!.sellPost;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  data!.imagePath == null || data.imagePath!.isEmpty
                      ? const SizedBox()
                      : CarouselSlider(
                          options: CarouselOptions(
                            height: 180.h,
                            autoPlay: true,
                            viewportFraction: 1,
                          ),
                          items: data.imagePath!.map((i) {
                            return Container(
                              height: 180.h,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: AppColors.imageBgColor,
                                borderRadius: BorderRadius.circular(18.r),
                              ),
                              child: ClipRRect(
                                  borderRadius: BorderRadius.circular(18.r),
                                  child: CachedNetworkImage(
                                    height: 180.h,
                                    width: double.infinity,
                                    imageUrl: i.toString(),
                                    fit: BoxFit.fitWidth,
                                  )),
                            );
                          }).toList(),
                        ),
                  VSpace(data.imagePath!.isEmpty ? 20.h : 40.h),
                  Container(
                    width: double.maxFinite,
                    padding:
                        EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
                    decoration: BoxDecoration(
                      color: AppThemes.getFillColor(),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              storedLanguage['Price'] ?? 'Price',
                              style: context.t.displayMedium?.copyWith(
                                  color: Get.isDarkMode
                                      ? AppColors.black20
                                      : AppColors.black30),
                            ),
                            Text(
                                '${HiveHelp.read(Keys.baseCurrencySymbol)}${data.price}',
                                style: context.t.displayMedium),
                          ],
                        ),
                        VSpace(15.h),
                        ListView.builder(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: editPostCtrl
                                .dynamicPostSpecificationList.length,
                            itemBuilder: (context, i) {
                              var data =
                                  editPostCtrl.dynamicPostSpecificationList[i];
                              return Padding(
                                padding: i ==
                                        (editPostCtrl
                                                .dynamicPostSpecificationList
                                                .length -
                                            1)
                                    ? EdgeInsets.zero
                                    : EdgeInsets.only(bottom: 15.h),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      data.fieldName ?? "",
                                      style: context.t.displayMedium?.copyWith(
                                          color: Get.isDarkMode
                                              ? AppColors.black20
                                              : AppColors.black30),
                                    ),
                                    Text(data.fieldValue ?? "",
                                        style: context.t.displayMedium),
                                  ],
                                ),
                              );
                            }),
                        VSpace(15.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              storedLanguage['Date'] ?? 'Date',
                              style: context.t.displayMedium?.copyWith(
                                  color: Get.isDarkMode
                                      ? AppColors.black20
                                      : AppColors.black30),
                            ),
                            Text(
                                '${DateFormat('dd MMM, yyyy hh:mm a').format(DateTime.parse(data.updatedAt.toString()))}',
                                style: context.t.displayMedium),
                          ],
                        ),
                      ],
                    ),
                  ),
            
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget editSection(BuildContext context, selectedVal, storedLanguage) {
    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GetBuilder<EditPostController>(builder: (editPostCtrl) {
              if (editPostCtrl.isLoading) {
                return Container(
                  height: context.mQuery.height,
                  width: double.maxFinite,
                  child: Helpers.appLoader(),
                );
              } else if (editPostCtrl.editPostList.isEmpty) {
                return Center(
                  child: Text(
                    "No data found",
                    style: context.t.bodyLarge,
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VSpace(20.h),

                  //----------------------------DYNAMIC FORM DATA----------------------------------
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (editPostCtrl.dynamicFormList.isNotEmpty) ...[
                        ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          itemCount: editPostCtrl.dynamicFormList.length,
                          itemBuilder: (context, index) {
                            final dynamicField =
                                editPostCtrl.dynamicFormList[index];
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
                                            dynamicField.fieldName!
                                                .toString()
                                                .toCapital(),
                                            style:
                                                context.t.bodySmall?.copyWith(
                                              color: Get.isDarkMode
                                                  ? AppColors.whiteColor
                                                  : AppColors.blackColor,
                                            ),
                                          ),
                                          dynamicField.validation == 'required'
                                              ? const SizedBox()
                                              : Text(
                                                  " (Optional)",
                                                  style: context.t.bodySmall
                                                      ?.copyWith(
                                                    color: Get.isDarkMode
                                                        ? AppColors.whiteColor
                                                        : AppColors.blackColor,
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
                                              editPostCtrl.formFieldimagePickerResults[
                                                          dynamicField
                                                              .fieldName] !=
                                                      null
                                                  ? "1 File selected"
                                                  : "No File selected",
                                              style: context.t.bodySmall?.copyWith(
                                                  color: editPostCtrl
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

                                                  await editPostCtrl
                                                      .formFieldpickFile(
                                                          dynamicField
                                                              .fieldName!);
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
                                            dynamicField.fieldName!
                                                .toString()
                                                .toCapital(),
                                            style:
                                                context.t.bodySmall?.copyWith(
                                              color: Get.isDarkMode
                                                  ? AppColors.whiteColor
                                                  : AppColors.blackColor,
                                            ),
                                          ),
                                          dynamicField.validation == 'required'
                                              ? const SizedBox()
                                              : Text(
                                                  " (Optional)",
                                                  style: context.t.bodySmall
                                                      ?.copyWith(
                                                    color: Get.isDarkMode
                                                        ? AppColors.whiteColor
                                                        : AppColors.blackColor,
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
                                            editPostCtrl
                                                .formFieldtextEditingControllerMap[
                                                    dynamicField.fieldName]!
                                                .text = v;
                                          },
                                          controller: editPostCtrl
                                                  .formFieldtextEditingControllerMap[
                                              dynamicField.fieldName],
                                          decoration: InputDecoration(
                                            hintText: dynamicField.fieldName!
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
                                                  color: AppColors.mainColor,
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
                                            dynamicField.fieldName!
                                                .toString()
                                                .toCapital(),
                                            style:
                                                context.t.bodySmall?.copyWith(
                                              color: Get.isDarkMode
                                                  ? AppColors.whiteColor
                                                  : AppColors.blackColor,
                                            ),
                                          ),
                                          dynamicField.validation == 'required'
                                              ? const SizedBox()
                                              : Text(
                                                  " (Optional)",
                                                  style: context.t.bodySmall
                                                      ?.copyWith(
                                                    color: Get.isDarkMode
                                                        ? AppColors.whiteColor
                                                        : AppColors.blackColor,
                                                  ),
                                                ),
                                        ],
                                      ),
                                      SizedBox(
                                        height: 8.h,
                                      ),
                                      TextFormField(
                                        controller: editPostCtrl
                                                .formFieldtextEditingControllerMap[
                                            dynamicField.fieldName],
                                        maxLines: 7,
                                        minLines: 5,
                                        decoration: InputDecoration(
                                          hintText: dynamicField.fieldName!
                                              .toString()
                                              .toCapital(),
                                          hintStyle: context.t.bodySmall
                                              ?.copyWith(
                                                  color: AppColors
                                                      .textFieldHintColor,
                                                  fontWeight: FontWeight.w400),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 8, horizontal: 16),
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
                      if (editPostCtrl
                          .dynamicPostSpecificationList.isNotEmpty) ...[
                        ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          itemCount:
                              editPostCtrl.dynamicPostSpecificationList.length,
                          itemBuilder: (context, index) {
                            final dynamicField = editPostCtrl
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
                                            dynamicField.fieldName!
                                                .toString()
                                                .toCapital(),
                                            style:
                                                context.t.bodySmall?.copyWith(
                                              color: Get.isDarkMode
                                                  ? AppColors.whiteColor
                                                  : AppColors.blackColor,
                                            ),
                                          ),
                                          dynamicField.validation == 'required'
                                              ? const SizedBox()
                                              : Text(
                                                  " (Optional)",
                                                  style: context.t.bodySmall
                                                      ?.copyWith(
                                                    color: Get.isDarkMode
                                                        ? AppColors.whiteColor
                                                        : AppColors.blackColor,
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
                                              editPostCtrl.postSpecificationimagePickerResults[
                                                          dynamicField
                                                              .fieldName] !=
                                                      null
                                                  ? "1 File selected"
                                                  : "No File selected",
                                              style: context.t.bodySmall?.copyWith(
                                                  color: editPostCtrl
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

                                                  await editPostCtrl
                                                      .postSpecificationpickFile(
                                                          dynamicField
                                                              .fieldName!);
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
                                            dynamicField.fieldName!
                                                .toString()
                                                .toCapital(),
                                            style:
                                                context.t.bodySmall?.copyWith(
                                              color: Get.isDarkMode
                                                  ? AppColors.whiteColor
                                                  : AppColors.blackColor,
                                            ),
                                          ),
                                          dynamicField.validation == 'required'
                                              ? const SizedBox()
                                              : Text(
                                                  " (Optional)",
                                                  style: context.t.bodySmall
                                                      ?.copyWith(
                                                    color: Get.isDarkMode
                                                        ? AppColors.whiteColor
                                                        : AppColors.blackColor,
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
                                            editPostCtrl
                                                .postSpecificationtextEditingControllerMap[
                                                    dynamicField.fieldName]!
                                                .text = v;
                                          },
                                          controller: editPostCtrl
                                                  .postSpecificationtextEditingControllerMap[
                                              dynamicField.fieldName],
                                          decoration: InputDecoration(
                                            hintText: dynamicField.fieldName!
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
                                                  color: AppColors.mainColor,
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
                                            dynamicField.fieldName!
                                                .toString()
                                                .toCapital(),
                                            style:
                                                context.t.bodySmall?.copyWith(
                                              color: Get.isDarkMode
                                                  ? AppColors.whiteColor
                                                  : AppColors.blackColor,
                                            ),
                                          ),
                                          dynamicField.validation == 'required'
                                              ? const SizedBox()
                                              : Text(
                                                  " (Optional)",
                                                  style: context.t.bodySmall
                                                      ?.copyWith(
                                                    color: Get.isDarkMode
                                                        ? AppColors.whiteColor
                                                        : AppColors.blackColor,
                                                  ),
                                                ),
                                        ],
                                      ),
                                      SizedBox(
                                        height: 8.h,
                                      ),
                                      TextFormField(
                                        controller: editPostCtrl
                                                .postSpecificationtextEditingControllerMap[
                                            dynamicField.fieldName],
                                        maxLines: 7,
                                        minLines: 5,
                                        decoration: InputDecoration(
                                          hintText: dynamicField.fieldName!
                                              .toString()
                                              .toCapital(),
                                          hintStyle: context.t.bodySmall
                                              ?.copyWith(
                                                  color: AppColors
                                                      .textFieldHintColor,
                                                  fontWeight: FontWeight.w400),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 8, horizontal: 16),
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
                    contentPadding: EdgeInsets.only(left: 15.w, right: 15.w),
                    controller: editPostCtrl.titleCtrl,
                    hintext: storedLanguage['Enter Title'] ?? "Enter Title",
                  ),
                  VSpace(10.h),
                  Row(
                    children: [
                      Text(storedLanguage['Price'] ?? 'Price',
                          style: context.t.bodySmall?.copyWith(
                            color: Get.isDarkMode
                                ? AppColors.whiteColor
                                : AppColors.blackColor,
                          )),
                      const Spacer(),
                      IconButton(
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
                              onChanged: (v) {
                                editPostCtrl.priceVal = v;
                                editPostCtrl.calculateAmount();
                                editPostCtrl.update();
                              },
                              contentPadding:
                                  EdgeInsets.only(left: 15.w, right: 15.w),
                              controller: editPostCtrl.priceCtrl,
                              hinText: 'Enter Price',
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
                    controller: editPostCtrl.descriptionCtrl,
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
                    controller: editPostCtrl.messageCtrl,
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
                    padding:
                        EdgeInsets.symmetric(horizontal: 8.w, vertical: 7.h),
                    decoration: BoxDecoration(
                      color: AppThemes.getFillColor(),
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(color: AppColors.mainColor, width: .2),
                    ),
                    child: Row(
                      children: [
                        HSpace(12.w),
                        Text(
                          editPostCtrl.selectedFilePaths.isNotEmpty
                              ? "${editPostCtrl.selectedFilePaths.length} ${editPostCtrl.selectedFilePaths.length > 1 ? "Files Chosen" : "File Chosen"}"
                              : storedLanguage['No File Chosen'] ??
                                  'No File Chosen',
                          style: context.t.bodySmall?.copyWith(
                              color: editPostCtrl.selectedFilePaths.isNotEmpty
                                  ? AppColors.greenColor
                                  : AppColors.black30),
                        ),
                        const Spacer(),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              editPostCtrl.pickFiles();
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
                  VSpace(editPostCtrl.selectedFilePaths.isEmpty
                      ? editPostCtrl.editPostList.isNotEmpty &&
                              editPostCtrl.editPostList[0].message!.sellPost!
                                      .imagePath !=
                                  null
                          ? 24.h
                          : 0.h
                      : 24.h),
                  Wrap(
                    runSpacing: 10.h,
                    children: [
                      ...List.generate(
                          editPostCtrl.selectedFilePaths.isEmpty
                              ? editPostCtrl.editPostList.isNotEmpty
                                  ? editPostCtrl.editPostList[0].message!
                                              .sellPost!.imagePath !=
                                          null
                                      ? editPostCtrl.editPostList[0].message!
                                          .sellPost!.imagePath!.length
                                      : editPostCtrl.selectedFilePaths.length
                                  : editPostCtrl.selectedFilePaths.length
                              : editPostCtrl.selectedFilePaths.length,
                          (index) => Container(
                              margin: EdgeInsets.only(right: 10.w),
                              height: 90.h,
                              width: 90.h,
                              child: Stack(
                                alignment: Alignment.topRight,
                                children: [
                                  if (editPostCtrl.selectedFilePaths.isNotEmpty)
                                    Image.file(
                                      File(editPostCtrl
                                          .selectedFilePaths[index]),
                                      fit: BoxFit.cover,
                                    ),
                                  if (editPostCtrl.editPostList.isNotEmpty &&
                                      editPostCtrl.selectedFilePaths.isEmpty)
                                    if (editPostCtrl.editPostList[0].message!
                                            .sellPost!.imagePath !=
                                        null)
                                      GestureDetector(
                                        onTap: () => Get.to(() => Scaffold(
                                            appBar:
                                                const CustomAppBar(title: ""),
                                            body: PhotoView(
                                              imageProvider: NetworkImage(
                                                  editPostCtrl
                                                      .editPostList[0]
                                                      .message!
                                                      .sellPost!
                                                      .imagePath![index]
                                                      .toString()),
                                            ))),
                                        child: Container(
                                          height: 90.h,
                                          width: 90.h,
                                          child: CachedNetworkImage(
                                            imageUrl: editPostCtrl
                                                .editPostList[0]
                                                .message!
                                                .sellPost!
                                                .imagePath![index]
                                                .toString(),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                  if (editPostCtrl.selectedFilePaths.isNotEmpty)
                                    InkWell(
                                      onTap: () async {
                                        editPostCtrl.selectedFilePaths
                                            .removeAt(index);
                                        editPostCtrl.files.removeAt(index);
                                        editPostCtrl.update();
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
                    isLoading: editPostCtrl.isPostUpdating ? true : false,
                    onTap: editPostCtrl.isPostUpdating
                        ? null
                        : () async {
                            if (editPostCtrl.titleCtrl.text.isEmpty) {
                              Helpers.showSnackBar(
                                  msg: "Title field is required");
                            } else if (editPostCtrl.priceCtrl.text.isEmpty) {
                              Helpers.showSnackBar(
                                  msg: "Price field is required");
                            } else if (editPostCtrl.messageCtrl.text.isEmpty) {
                              Helpers.showSnackBar(
                                  msg: "Comment field is required");
                            } else {
                              // render dynamic data
                              await editPostCtrl
                                  .formFieldrenderDynamicFieldData();
                              await editPostCtrl
                                  .postSpecificationrenderDynamicFieldData();

                              Map<String, String> formFieldstringMap = {};
                              editPostCtrl.formFielddynamicData
                                  .forEach((key, value) {
                                if (value is String) {
                                  formFieldstringMap[key] = value;
                                }
                              });
                              Map<String, String> postSpecificationstringMap =
                                  {};
                              editPostCtrl.postSpecificationdynamicData
                                  .forEach((key, value) {
                                if (value is String) {
                                  postSpecificationstringMap[key] = value;
                                }
                              });
                              // add static text type data
                              Map<String, String> body = {
                                "id": widget.id.toString(),
                                "price": editPostCtrl.priceCtrl.text,
                                "title": editPostCtrl.titleCtrl.text,
                                "comments": editPostCtrl.messageCtrl.text,
                                "details": editPostCtrl.messageCtrl.text,
                              };
                              body.addAll(formFieldstringMap);
                              body.addAll(postSpecificationstringMap);

                              List<http.MultipartFile> multipartList = [];
                              // add static multipart file
                              if (editPostCtrl.files.isNotEmpty) {
                                multipartList.addAll(editPostCtrl.files);
                              }

                              // add dynamic multipart files
                              multipartList.addAll(
                                editPostCtrl.formFieldfileMap.entries
                                    .map((e) => e.value),
                              );
                              multipartList.addAll(
                                editPostCtrl.postSpecificationfileMap.entries
                                    .map((e) => e.value),
                              );
                              await Future.delayed(Duration(milliseconds: 200));

                              if (multipartList.isEmpty) {
                                print("Multipart List is empty!");
                                await editPostCtrl
                                    .updatePost(fields: body, context: context)
                                    .then((value) {});
                              } else if (multipartList.isNotEmpty) {
                                print(editPostCtrl.files);
                                await editPostCtrl
                                    .updatePost(
                                        fields: body,
                                        fileList: multipartList,
                                        context: context)
                                    .then((value) {});
                              }
                            }
                          },
                    text: storedLanguage['Submit Now'] ?? 'Submit Now',
                  ),
                  VSpace(32.h),
                ],
              );
            }),
          ],
        ),
      ),
    );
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
              GetBuilder<EditPostController>(builder: (editPostCtrl) {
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
                                controller: editPostCtrl.priceCtrl,
                                onChanged: (v) {
                                  editPostCtrl.priceVal = v;
                                  editPostCtrl.calculateAmount();
                                  editPostCtrl.update();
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
                                  '${editPostCtrl.earn} ${HiveHelp.read(Keys.baseCurrency)}',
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
                                  '${editPostCtrl.sellCharge} ${HiveHelp.read(Keys.baseCurrency)}',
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
