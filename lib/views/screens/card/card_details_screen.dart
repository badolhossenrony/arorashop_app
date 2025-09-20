import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/controllers/bindings/controller_index.dart';
import 'package:gamers_arena/routes/routes_name.dart';
import 'package:gamers_arena/utils/app_constants.dart';
import 'package:gamers_arena/views/widgets/custom_appbar.dart';
import 'package:gamers_arena/views/widgets/text_theme_extension.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:readmore/readmore.dart';
import '../../../../config/app_colors.dart';
import '../../../../config/dimensions.dart';
import '../../../../config/styles.dart';
import '../../../../themes/themes.dart';
import '../../../controllers/card_controller.dart';
import '../../../controllers/topup_review_controller.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/init_hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/app_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/spacing.dart';

class CardDetailsScreen extends StatelessWidget {
  const CardDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(CardController(), permanent: true);
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<ShopCategoryController>(builder: (shopCtrl) {
      return GetBuilder<CardController>(builder: (_) {
        if (shopCtrl.isShopDetailsLoading) {
          return Scaffold(
            appBar: const CustomAppBar(title: 'Card Details'),
            body: Center(child: Helpers.appLoader()),
          );
        } else if (shopCtrl.cardDetailsList.isEmpty) {
          return Scaffold(
            appBar: const CustomAppBar(title: 'Card Details'),
            body: Center(child: Helpers.notFound()),
          );
        }
        return DefaultTabController(
          length: shopCtrl.cardDetailsList[0].message != null &&
                  shopCtrl.cardDetailsList[0].message!.details != null &&
                  shopCtrl.cardDetailsList[0].message!.details!.services != null
              ? shopCtrl.cardDetailsList[0].message!.details!.services!.length
              : 0,
          child: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (shopCtrl.cardDetailsList[0].message != null &&
                      shopCtrl.cardDetailsList[0].message!.details != null) ...[
                    Container(
                      height: Dimensions.screenHeight * .3,
                      child: Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          ClipRRect(
                              borderRadius: BorderRadius.circular(12.r),
                              child: CachedNetworkImage(
                                imageUrl: shopCtrl.cardDetailsList[0].message!
                                    .details!.previewImage
                                    .toString(),
                                fit: BoxFit.fitWidth,
                              )),
                          VSpace(30.h),
                          SafeArea(
                            child: Align(
                              alignment: Alignment.topLeft,
                              child: Padding(
                                padding: EdgeInsets.only(top: 20.h, left: 24.w),
                                child: IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: BoxConstraints(),
                                    onPressed: () {
                                      Get.back();
                                    },
                                    icon: Container(
                                        height: 30.h,
                                        width: 30.h,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(4.r),
                                          color: AppColors.mainColor,
                                        ),
                                        child: Center(
                                          child: Padding(
                                            padding: EdgeInsets.only(left: 5.w),
                                            child: Icon(
                                              Icons.arrow_back_ios,
                                              size: 14.h,
                                              color: AppColors.whiteColor,
                                            ),
                                          ),
                                        ))),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    VSpace(10.h),
                    Padding(
                      padding: Dimensions.kDefaultPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              shopCtrl.cardDetailsList[0].message!.details!.name
                                  .toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.t.titleSmall),
                          if (shopCtrl.cardDetailsList[0].message!.details!
                                  .instantDelivery ==
                              1)
                            VSpace(10.h),
                          if (shopCtrl.cardDetailsList[0].message!.details!
                                  .instantDelivery ==
                              1)
                            Row(
                              children: [
                                Image.asset(
                                  '$rootImageDir/fast-delivery.png',
                                  height: 24.h,
                                  width: 24.h,
                                  color: AppThemes.getIconBlackColor(),
                                ),
                                HSpace(6.w),
                                Text("Instant Delivery",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.t.displayMedium),
                              ],
                            ),
                          VSpace(10.h),
                          Row(
                            children: [
                              Image.asset(
                                '$rootImageDir/globe.png',
                                height: 20.h,
                                width: 20.h,
                                color: AppThemes.getIconBlackColor(),
                              ),
                              HSpace(6.w),
                              Text(
                                  shopCtrl.cardDetailsList[0].message!.details!
                                      .region
                                      .toString(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.t.displayMedium),
                            ],
                          ),

                          VSpace(24.h),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(top: 6.h),
                                child: Image.asset(
                                  '$rootImageDir/notes.png',
                                  width: 24.h,
                                  height: 24.h,
                                  color: Get.isDarkMode
                                      ? AppColors.black20
                                      : AppColors.black50,
                                  fit: BoxFit.fitHeight,
                                ),
                              ),
                              HSpace(8.w),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Important Note:',
                                      style: context.t.bodyMedium?.copyWith(
                                          color: Get.isDarkMode
                                              ? AppColors.black20
                                              : AppColors.paragraphColor),
                                    ),
                                    Text(
                                      shopCtrl.cardDetailsList[0].message!
                                          .details!.note
                                          .toString(),
                                      style: context.t.bodySmall?.copyWith(
                                          color: Get.isDarkMode
                                              ? AppColors.black20
                                              : AppColors.paragraphColor),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          VSpace(24.h),
                          TabBar(
                            onTap: (i) async {
                              shopCtrl.selectedServiceIndex = i;
                              shopCtrl.selectedServiceId = shopCtrl
                                  .cardDetailsList[0]
                                  .message!
                                  .details!
                                  .services![i]
                                  .id
                                  .toString();
                              _.update();
                            },
                            tabs: List.generate(
                                shopCtrl.cardDetailsList[0].message!.details!
                                    .services!.length, (i) {
                              return Padding(
                                padding: EdgeInsets.only(right: 12.w),
                                child: Container(
                                  height: 70.h,
                                  padding: EdgeInsets.symmetric(
                                      vertical: 5.h, horizontal: 8.w),
                                  decoration: BoxDecoration(
                                      color: shopCtrl.selectedServiceIndex == i
                                          ? AppColors.mainColor.withOpacity(.2)
                                          : Colors.transparent,
                                      borderRadius:
                                          Dimensions.kBorderRadius / 2,
                                      border: Border.all(
                                        color: AppColors.mainColor,
                                        width:
                                            shopCtrl.selectedServiceIndex == i
                                                ? 1
                                                : .3,
                                      )),
                                  alignment: Alignment.topCenter,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 80.h,
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                Dimensions.kBorderRadius / 2,
                                            image: DecorationImage(
                                              image: CachedNetworkImageProvider(
                                                shopCtrl
                                                    .cardDetailsList[0]
                                                    .message!
                                                    .details!
                                                    .services![i]
                                                    .imagePath
                                                    .toString(),
                                              ),
                                              fit: BoxFit.cover,
                                            )),
                                      ),
                                      HSpace(10.w),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            shopCtrl.cardDetailsList[0].message!
                                                .details!.services![i].name
                                                .toString(),
                                            style: context.t.displayMedium,
                                          ),
                                          VSpace(10.h),
                                          RichText(
                                              text: TextSpan(children: [
                                            TextSpan(
                                              text: "${shopCtrl.cardDetailsList[0].message!.details!.services![i].currencySymbol.toString()}" +
                                                  Helpers.numberFormatWithAsFixed2(
                                                      '',
                                                      shopCtrl
                                                          .cardDetailsList[0]
                                                          .message!
                                                          .details!
                                                          .services![i]
                                                          .discountedPriceWithoutDiscount
                                                          .toString()),
                                              style: context.t.displayMedium,
                                            ),
                                            TextSpan(text: '   '),
                                            TextSpan(
                                              text:
                                                  "${shopCtrl.cardDetailsList[0].message!.details!.services![i].currencySymbol.toString()}" +
                                                      shopCtrl
                                                          .cardDetailsList[0]
                                                          .message!
                                                          .details!
                                                          .services![i]
                                                          .price
                                                          .toString(),
                                              style: context.t.displayMedium
                                                  ?.copyWith(
                                                      decoration: TextDecoration
                                                          .lineThrough,
                                                      color: AppColors
                                                          .paragraphColor),
                                            ),
                                          ])),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                            labelPadding: EdgeInsets.only(right: 8.w),
                            indicatorColor: Colors.transparent,
                            dividerColor: Colors.transparent,
                            overlayColor:
                                WidgetStatePropertyAll(Colors.transparent),
                            isScrollable: true,
                            tabAlignment: TabAlignment.start,
                          ),
                          VSpace(24.h),
                          if (shopCtrl.selectedServiceIndex != -1)
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                  vertical: 15.h, horizontal: 20.w),
                              decoration: BoxDecoration(
                                  color: AppThemes.getFillColor(),
                                  borderRadius: Dimensions.kBorderRadius),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text('Total price',
                                          style: context.t.displayMedium),
                                      Expanded(
                                        child: Align(
                                          alignment: Alignment.centerRight,
                                          child: Text(
                                              "${shopCtrl.cardDetailsList[0].message!.details!.services![shopCtrl.selectedServiceIndex].currencySymbol.toString()}" +
                                                  Helpers.numberFormatWithAsFixed2(
                                                      '',
                                                      shopCtrl
                                                          .cardDetailsList[0]
                                                          .message!
                                                          .details!
                                                          .services![shopCtrl
                                                              .selectedServiceIndex]
                                                          .discountedPriceWithoutDiscount
                                                          .toString()),
                                              style: context.t.bodyMedium),
                                        ),
                                      ),
                                    ],
                                  ),
                                  VSpace(24.h),
                                  Row(
                                    children: [
                                      Text('Discount',
                                          style: context.t.displayMedium),
                                      Expanded(
                                        child: Align(
                                          alignment: Alignment.centerRight,
                                          child: Text(
                                              "${shopCtrl.cardDetailsList[0].message!.details!.services![shopCtrl.selectedServiceIndex].currencySymbol.toString()}" +
                                                  Helpers.numberFormatWithAsFixed2(
                                                      '',
                                                      shopCtrl
                                                          .cardDetailsList[0]
                                                          .message!
                                                          .details!
                                                          .services![shopCtrl
                                                              .selectedServiceIndex]
                                                          .discountedAmount
                                                          .toString()),
                                              style: context.t.bodyMedium),
                                        ),
                                      ),
                                    ],
                                  ),
                                  VSpace(24.h),
                                  Row(
                                    children: [
                                      Text("Quantity",
                                          style: context.t.displayMedium),
                                      Spacer(),
                                      Container(
                                        width: 155.w,
                                        height: 40.h,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: AppColors.mainColor
                                                  .withOpacity(.5),
                                              width: .4),
                                          color: AppThemes.getDarkCardColor(),
                                          borderRadius:
                                              Dimensions.kBorderRadius / 1.3,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            InkResponse(
                                              onTap: () {
                                                if (shopCtrl.quantity > 1) {
                                                  shopCtrl.quantity -= 1;
                                                  shopCtrl.update();
                                                }
                                              },
                                              child: Padding(
                                                  padding: EdgeInsets.only(
                                                      top: 4.h,
                                                      bottom: 4.h,
                                                      right: 3.w,
                                                      left: 12.w),
                                                  child: Icon(
                                                    Icons.remove,
                                                    size: 21.h,
                                                    color: AppThemes
                                                        .getParagraphColor(),
                                                  )),
                                            ),
                                            Container(
                                              height: double.maxFinite,
                                              width: 1,
                                              color: AppThemes
                                                  .getSliderInactiveColor(),
                                            ),
                                            Text(
                                              "${shopCtrl.quantity}",
                                              style: context.t.bodyMedium,
                                            ),
                                            Container(
                                              height: double.maxFinite,
                                              width: 1,
                                              color: AppThemes
                                                  .getSliderInactiveColor(),
                                            ),
                                            InkResponse(
                                              onTap: () {
                                                shopCtrl.quantity += 1;
                                                shopCtrl.update();
                                              },
                                              child: Padding(
                                                  padding: EdgeInsets.only(
                                                      top: 4.h,
                                                      bottom: 4.h,
                                                      left: 3.w,
                                                      right: 12.w),
                                                  child: Icon(
                                                    Icons.add,
                                                    size: 21.h,
                                                    color: AppThemes
                                                        .getParagraphColor(),
                                                  )),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  VSpace(54.h),
                                  Material(
                                    color: Colors.transparent,
                                    child: AppButton(
                                      text: 'Add To Cart',
                                      bgColor:
                                          AppColors.mainColor.withOpacity(.3),
                                      onTap: () {
                                        shopCtrl.addToCart(
                                            isQuantityUpdatedInProductDetailsPage:
                                                true,
                                            rating: shopCtrl.cardDetailsList[0]
                                                .message!.details!.avgRating
                                                .toString());
                                      },
                                    ),
                                  ),
                                  VSpace(24.h),
                                  Material(
                                    color: Colors.transparent,
                                    child: AppButton(
                                      isLoading: shopCtrl.isLoadingPaymentSheet,
                                      text: 'Buy Now',
                                      onTap: () async {
                                        await shopCtrl.cardOrder(fields: {
                                          "serviceIds": [
                                            '${shopCtrl.cardDetailsList[0].message!.details!.services![shopCtrl.selectedServiceIndex].id.toString()}'
                                          ],
                                          "quantity": [
                                            '${shopCtrl.quantity.toString()}'
                                          ],
                                        }, context: context);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          VSpace(32.h),

                          Stack(
                            children: [
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 3.h,
                                        color:
                                            AppThemes.getSliderInactiveColor(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          _.selectedTabIndex = 0;
                                          _.update();
                                        },
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 9.h),
                                          child: Text(
                                              storedLanguage['Description'] ??
                                                  "Description",
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: context.t.bodyMedium
                                                  ?.copyWith(
                                                color: _.selectedTabIndex == 0
                                                    ? AppThemes
                                                        .getIconBlackColor()
                                                    : AppThemes
                                                        .getParagraphColor(),
                                              )),
                                        ),
                                      ),
                                      Container(
                                        height: 3.h,
                                        width: 100.w,
                                        color: _.selectedTabIndex == 0
                                            ? AppColors.mainColor
                                            : Colors.transparent,
                                      ),
                                    ],
                                  ),
                                  Column(
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          _.selectedTabIndex = 1;
                                          _.update();
                                        },
                                        child: Container(
                                          alignment: Alignment.centerRight,
                                          padding: EdgeInsets.symmetric(
                                              vertical: 9.h),
                                          child: Text(
                                              storedLanguage['Guide'] ??
                                                  "Guide",
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: context.t.bodyMedium
                                                  ?.copyWith(
                                                color: _.selectedTabIndex == 1
                                                    ? AppThemes
                                                        .getIconBlackColor()
                                                    : AppThemes
                                                        .getParagraphColor(),
                                              )),
                                        ),
                                      ),
                                      Container(
                                        height: 3.h,
                                        width: 75.w,
                                        color: _.selectedTabIndex == 1
                                            ? AppColors.mainColor
                                            : Colors.transparent,
                                      ),
                                    ],
                                  ),
                                  Column(
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          _.selectedTabIndex = 2;
                                          _.update();
                                        },
                                        child: Container(
                                          alignment: Alignment.centerRight,
                                          padding: EdgeInsets.symmetric(
                                              vertical: 9.h),
                                          child: Text(
                                              storedLanguage['Reviews'] ??
                                                  "Reviews",
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: context.t.bodyMedium
                                                  ?.copyWith(
                                                color: _.selectedTabIndex == 2
                                                    ? AppThemes
                                                        .getIconBlackColor()
                                                    : AppThemes
                                                        .getParagraphColor(),
                                              )),
                                        ),
                                      ),
                                      Container(
                                        height: 3.h,
                                        width: 80.w,
                                        color: _.selectedTabIndex == 2
                                            ? AppColors.mainColor
                                            : Colors.transparent,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),

                          // products description, customer reivew
                          VSpace(24.h),
                          if (_.selectedTabIndex == 0)
                            ReadMoreText(
                                shopCtrl.cardDetailsList[0].message!.details!
                                    .description
                                    .toString(),
                                trimLines: 5,
                                colorClickableText: AppColors.mainColor,
                                preDataTextStyle: context.t.bodySmall,
                                postDataTextStyle: context.t.bodySmall,
                                trimMode: TrimMode.Length,
                                trimCollapsedText: 'Show more',
                                trimExpandedText: ' Show less',
                                lessStyle: context.t.displayMedium?.copyWith(
                                    height: 1.5, color: AppColors.mainColor),
                                moreStyle: context.t.displayMedium?.copyWith(
                                    height: 1.5, color: AppColors.mainColor),
                                style: TextStyle(
                                    fontSize: 15.sp,
                                    fontFamily: Styles.appFontFamily,
                                    fontWeight: FontWeight.w400,
                                    height: 1.5,
                                    color: Get.isDarkMode
                                        ? AppColors.black30
                                        : AppColors.paragraphColor)),
                          if (_.selectedTabIndex == 1)
                            ReadMoreText(
                                shopCtrl
                                    .cardDetailsList[0].message!.details!.guide
                                    .toString(),
                                trimLines: 5,
                                colorClickableText: AppColors.mainColor,
                                preDataTextStyle: context.t.bodySmall,
                                postDataTextStyle: context.t.bodySmall,
                                trimMode: TrimMode.Length,
                                trimCollapsedText: 'Show more',
                                trimExpandedText: ' Show less',
                                lessStyle: context.t.displayMedium?.copyWith(
                                    height: 1.5, color: AppColors.mainColor),
                                moreStyle: context.t.displayMedium?.copyWith(
                                    height: 1.5, color: AppColors.mainColor),
                                style: TextStyle(
                                    fontSize: 15.sp,
                                    fontFamily: Styles.appFontFamily,
                                    fontWeight: FontWeight.w400,
                                    height: 1.5,
                                    color: Get.isDarkMode
                                        ? AppColors.black30
                                        : AppColors.paragraphColor)),
                          if (_.selectedTabIndex == 2 &&
                              shopCtrl.hasReviewButton == true)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    storedLanguage['Write a reivew'] ??
                                        "Write a review",
                                    style: context.t.bodyMedium),
                                VSpace(20.h),
                                Row(
                                  children: [
                                    Text(
                                        storedLanguage['Your Rating'] ??
                                            "Your Rating",
                                        style: context.t.displayMedium),
                                    HSpace(20.w),
                                    Container(
                                      height: 20.h,
                                      width: 1,
                                      color: AppThemes.getParagraphColor(),
                                    ),
                                    HSpace(20.w),
                                    RatingBar.builder(
                                      initialRating: 5,
                                      minRating: 1,
                                      direction: Axis.horizontal,
                                      allowHalfRating: true,
                                      itemCount: 5,
                                      itemSize: 30.h,
                                      unratedColor: Get.isDarkMode
                                          ? AppColors.black60
                                          : AppColors.black30,
                                      itemBuilder: (context, _) => Icon(
                                        Icons.star,
                                        color: AppColors.yellowColor,
                                        size: 30.h,
                                      ),
                                      onRatingUpdate: shopCtrl.onRatingUpdate,
                                    ),
                                    HSpace(15.w),
                                    shopCtrl.ratingExpression(),
                                  ],
                                ),
                                VSpace(30.h),
                                CustomTextField(
                                  height: 132.h,
                                  contentPadding: EdgeInsets.only(
                                      left: 20.w, bottom: 0.h, top: 10.h),
                                  alignment: Alignment.topLeft,
                                  minLines: 3,
                                  maxLines: 5,
                                  isBorderColor: true,
                                  isPrefixIcon: false,
                                  controller: shopCtrl.reviewEditingCtrlr,
                                  hintext: storedLanguage['Your Reviews'] ??
                                      "Your Reviews",
                                ),
                                VSpace(25.h),
                                AppButton(
                                  text: storedLanguage['Submit Review'] ??
                                      "Submit Review",
                                  fontSize: 17.sp,
                                  isLoading: shopCtrl.isReviewSubmitting,
                                  onTap: () async {
                                    await shopCtrl.onReviwSubmit(
                                        slug: shopCtrl.cardDetailsList[0]
                                            .message!.details!.slug
                                            .toString(),
                                        fields: {
                                          'topUpId': shopCtrl.cardDetailsList[0]
                                              .message!.details!.id
                                              .toString(),
                                          'rating': shopCtrl.rating.toString(),
                                          'comment':
                                              shopCtrl.reviewEditingCtrlr.text,
                                        });
                                  },
                                ),
                                VSpace(65.h),
                              ],
                            ),
                          if (_.selectedTabIndex == 2)
                            Column(
                              children: [
                                if (shopCtrl.cardDetailsList[0].message!
                                    .reviewStatic!.reviews!.isNotEmpty)
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "All review",
                                        style: context.t.displayMedium,
                                      ),
                                      IconButton(
                                          padding: EdgeInsets.zero,
                                          onPressed: () {
                                            ReviewController.to.cardId =
                                                shopCtrl.cardDetailsList[0]
                                                    .message!.details!.id
                                                    .toString();
                                            ReviewController.to.topupId = "";
                                            ReviewController.to
                                                .resetDataAfterSearching();
                                            ReviewController.to.getReviewList(
                                                page: 1,
                                                topupId: "",
                                                cardId: shopCtrl
                                                    .cardDetailsList[0]
                                                    .message!
                                                    .details!
                                                    .id
                                                    .toString());
                                            Get.toNamed(
                                                RoutesName.reviewScreen);
                                          },
                                          icon: Container(
                                            width: 34.h,
                                            height: 34.h,
                                            padding: EdgeInsets.all(10.5.h),
                                            decoration: BoxDecoration(
                                              color: Get.isDarkMode
                                                  ? AppColors.darkCardColor
                                                  : AppColors.black5,
                                              borderRadius:
                                                  BorderRadius.circular(12.r),
                                              border: Border.all(
                                                  color: AppColors.mainColor,
                                                  width: .2),
                                            ),
                                            child: Transform.rotate(
                                              angle: pi,
                                              child: Image.asset(
                                                "$rootImageDir/back.png",
                                                height: 28.h,
                                                width: 28.h,
                                                color: Get.isDarkMode
                                                    ? AppColors.whiteColor
                                                    : AppColors.blackColor,
                                                fit: BoxFit.fitHeight,
                                              ),
                                            ),
                                          )),
                                    ],
                                  ),
                                ListView.builder(
                                  itemCount: shopCtrl.cardDetailsList[0]
                                                  .message!.reviewStatic ==
                                              null ||
                                          shopCtrl.cardDetailsList[0].message!
                                                  .reviewStatic!.reviews ==
                                              null
                                      ? 0
                                      : shopCtrl.cardDetailsList[0].message!
                                          .reviewStatic!.reviews!.length,
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemBuilder: (c, index) {
                                    var data = shopCtrl.cardDetailsList[0]
                                        .message!.reviewStatic!.reviews![index];
                                    return Padding(
                                      padding: EdgeInsets.only(bottom: 20.h),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                width: 42.h,
                                                height: 42.h,
                                                decoration: data.user == null ||
                                                        data.user!.imgPath ==
                                                            null
                                                    ? BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        border: Border.all(
                                                            color: AppColors
                                                                .mainColor,
                                                            width: 1.7.h),
                                                      )
                                                    : BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        border: Border.all(
                                                            color: AppColors
                                                                .mainColor,
                                                            width: 1.7.h),
                                                        image: DecorationImage(
                                                            image: CachedNetworkImageProvider(
                                                                data.user!
                                                                    .imgPath
                                                                    .toString()),
                                                            fit: BoxFit.cover),
                                                      ),
                                                child: data.user == null ||
                                                        data.user!.imgPath ==
                                                            null
                                                    ? Text(data.user!.firstname!
                                                        .toString()
                                                        .substring(0))
                                                    : SizedBox(),
                                              ),
                                              HSpace(12.w),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      data.user!.firstname! +
                                                          " " +
                                                          data.user!.lastname
                                                              .toString(),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: context
                                                          .t.bodyMedium
                                                          ?.copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400),
                                                    ),
                                                    VSpace(5.h),
                                                    Row(
                                                      children: [
                                                        RatingBar.builder(
                                                          initialRating:
                                                              double.parse(data
                                                                  .rating
                                                                  .toString()),
                                                          minRating: 1,
                                                          direction:
                                                              Axis.horizontal,
                                                          allowHalfRating: true,
                                                          ignoreGestures: true,
                                                          itemCount: 5,
                                                          itemSize: 14.h,
                                                          unratedColor:
                                                              Get.isDarkMode
                                                                  ? AppColors
                                                                      .black60
                                                                  : AppColors
                                                                      .black30,
                                                          itemBuilder:
                                                              (context, _) =>
                                                                  Icon(
                                                            Icons.star,
                                                            color: AppColors
                                                                .yellowColor,
                                                            size: 14.h,
                                                          ),
                                                          onRatingUpdate:
                                                              (v) {},
                                                        )
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Text(
                                                "${DateFormat('MMM dd, yyyy').format(DateTime.parse(data.createdAt.toString()))}",
                                                style: context.t.bodySmall,
                                              ),
                                            ],
                                          ),
                                          VSpace(15.h),
                                          ReadMoreText(data.comment.toString(),
                                              trimLines: 5,
                                              colorClickableText:
                                                  AppColors.mainColor,
                                              preDataTextStyle:
                                                  context.t.bodySmall,
                                              postDataTextStyle:
                                                  context.t.bodySmall,
                                              trimMode: TrimMode.Length,
                                              trimCollapsedText:
                                                  storedLanguage['Show more'] ??
                                                      'Show more',
                                              trimExpandedText:
                                                  storedLanguage['Show less'] ??
                                                      ' Show less',
                                              lessStyle: context.t.displayMedium
                                                  ?.copyWith(
                                                      height: 1.5,
                                                      color:
                                                          AppColors.mainColor),
                                              moreStyle: context.t.displayMedium
                                                  ?.copyWith(
                                                      height: 1.5,
                                                      color:
                                                          AppColors.mainColor),
                                              style: TextStyle(
                                                  fontSize: 15.sp,
                                                  fontFamily:
                                                      Styles.appFontFamily,
                                                  fontWeight: FontWeight.w400,
                                                  height: 1.5,
                                                  color: Get.isDarkMode
                                                      ? AppColors.black30
                                                      : AppColors
                                                          .paragraphColor)),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),

                          if (_.selectedTabIndex == 2 &&
                              shopCtrl.cardDetailsList[0].message!.reviewStatic!
                                  .reviews!.isEmpty)
                            Center(
                              child: Text(
                                "No reviews found",
                                style: context.t.bodyMedium,
                              ),
                            ),
                        ],
                      ),
                    ),
                    VSpace(100.h),
                  ],
                ],
              ),
            ),
            floatingActionButton: SizedBox(
              width: 45.h,
              height: 45.h,
              child: FittedBox(
                child: Stack(
                  alignment: Alignment.topRight,
                  clipBehavior: Clip.none,
                  children: [
                    FloatingActionButton(
                      backgroundColor: AppColors.mainColor,
                      onPressed: () async {
                        await shopCtrl.calculateCartAmount();
                        Get.toNamed(RoutesName.myCartScreen);
                      },
                      child: Image.asset(
                        "$rootImageDir/addCart.png",
                        height: 35.h,
                        width: 35.h,
                        color: AppColors.whiteColor,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: -12.h,
                      right: -5.h,
                      child: GestureDetector(
                        onTap: () async {
                          await shopCtrl.calculateCartAmount();
                          Get.toNamed(RoutesName.myCartScreen);
                        },
                        child: Container(
                          padding: EdgeInsets.all(8.h),
                          decoration: BoxDecoration(
                            color: storedLocalCartItem == null ||
                                    storedLocalCartItem.isEmpty
                                ? Colors.transparent
                                : AppColors.redColor,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              storedLocalCartItem == null ||
                                      storedLocalCartItem.isEmpty
                                  ? "0"
                                  : "${storedLocalCartItem.length.toString()}",
                              style: context.t.bodyMedium?.copyWith(
                                  color: storedLocalCartItem == null ||
                                          storedLocalCartItem.isEmpty
                                      ? Colors.transparent
                                      : AppColors.whiteColor,
                                  fontSize: storedLocalCartItem == null ||
                                          storedLocalCartItem.isEmpty
                                      ? 0
                                      : 14.sp),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      });
    });
  }
}
