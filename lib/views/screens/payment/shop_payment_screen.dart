import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/controllers/shop_category_controller.dart';
import 'package:gamers_arena/views/widgets/text_theme_extension.dart';
import 'package:get/get.dart';
import '../../../config/app_colors.dart';
import '../../../config/dimensions.dart';
import '../../../themes/themes.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_custom_dropdown.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/spacing.dart';

class ShopPaymentScreen extends StatefulWidget {
  final String? packageId;
  const ShopPaymentScreen({super.key, this.packageId = ""});

  @override
  State<ShopPaymentScreen> createState() => _ShopPaymentScreenState();
}

class _ShopPaymentScreenState extends State<ShopPaymentScreen> {
  FocusNode node = FocusNode();
  @override
  void initState() {
    node.addListener(() {
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    TextTheme t = Theme.of(context).textTheme;

    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    double percentageAmount =
        ((double.parse(ShopCategoryController.to.percentageCharge) *
                double.parse(ShopCategoryController.to.total)) /
            100);
    return GetBuilder<ShopCategoryController>(builder: (_) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          _.isFromMyCartPayment = false;
          Get.back();
        },
        child: Scaffold(
          appBar: CustomAppBar(
            title: storedLanguage['Payment'] ?? "Payment",
            onBackPressed: () {
              _.isFromMyCartPayment = false;
              Get.back();
            },
          ),
          body: _.isLoading
              ? Helpers.appLoader()
              : _.paymentGatewayList.isEmpty
                  ? Helpers.notFound()
                  : Padding(
                      padding: Dimensions.kDefaultPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          VSpace(32.h),
                          CustomTextField(
                            hintext: storedLanguage['Search Gateway'] ??
                                "Search Gateway",
                            controller: _.gatewayEditingController,
                            onChanged: _.queryPaymentGateway,
                            isSuffixIcon: true,
                            isSuffixBgColor: true,
                            suffixIcon: "search",
                          ),
                          VSpace(32.h),
                          Expanded(
                              child: Container(
                            padding: EdgeInsets.symmetric(vertical: 10.h),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                    color: Get.isDarkMode
                                        ? AppColors.darkCardColorDeep
                                        : AppColors.black20,
                                    width: Get.isDarkMode ? .6 : .2)),
                            child: ListView.builder(
                                itemCount: _.isGatewaySearching
                                    ? _.searchedGatewayItem.length
                                    : _.paymentGatewayList.length,
                                itemBuilder: (context, i) {
                                  var data = _.isGatewaySearching
                                      ? _.searchedGatewayItem[i]
                                      : _.paymentGatewayList[i];
                                  return Padding(
                                    padding: EdgeInsets.only(bottom: 10.h),
                                    child: InkWell(
                                      borderRadius:
                                          Dimensions.kBorderRadius / 2,
                                      onTap: () async {
                                        Helpers.hideKeyboard();
                                        _.selectedGatewayIndex = i;
                                        _.getGatewayData(i);
                                        await _.getSelectedGatewayData(i);
                                        await _.calculateCardShopAmount();
                                        _.update();
                                        buildDialog(context, _, storedLanguage,
                                            t, percentageAmount);
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            vertical: 12.h, horizontal: 16.w),
                                        decoration: BoxDecoration(
                                          border: Border(
                                              bottom: BorderSide(
                                                  color: Get.isDarkMode
                                                      ? AppColors
                                                          .darkCardColorDeep
                                                      : AppColors.black20,
                                                  width: Get.isDarkMode
                                                      ? .6
                                                      : .2)),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              height: 64.h,
                                              width: 64.w,
                                              decoration: BoxDecoration(
                                                  color: Get.isDarkMode
                                                      ? AppColors.darkBgColor
                                                      : AppColors
                                                          .fillColorColor,
                                                  borderRadius:
                                                      Dimensions.kBorderRadius /
                                                          2,
                                                  image: DecorationImage(
                                                    image: data.image
                                                            .toString()
                                                            .contains(
                                                                'wallet_payment')
                                                        ? AssetImage(data.image
                                                            .toString())
                                                        : CachedNetworkImageProvider(
                                                            data.image),
                                                    fit: BoxFit.cover,
                                                  )),
                                            ),
                                            HSpace(16.w),
                                            Expanded(
                                                child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(data.name.toString(),
                                                    style: t.bodyMedium),
                                                VSpace(1.h),
                                                Text(
                                                    data.description.toString(),
                                                    maxLines: 3,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: t.bodySmall?.copyWith(
                                                        color: AppThemes
                                                            .getParagraphColor())),
                                              ],
                                            )),
                                            Container(
                                              width: 20.h,
                                              height: 20.h,
                                              decoration: BoxDecoration(
                                                color:
                                                    _.selectedGatewayIndex == i
                                                        ? AppColors.mainColor
                                                        : Colors.transparent,
                                                border: Border.all(
                                                    color: _.selectedGatewayIndex !=
                                                            i
                                                        ? Get.isDarkMode
                                                            ? AppColors
                                                                .darkCardColorDeep
                                                            : AppColors.black20
                                                        : Colors.transparent),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Center(
                                                child: Icon(
                                                  Icons.done_rounded,
                                                  size: 14.h,
                                                  color:
                                                      _.selectedGatewayIndex ==
                                                              i
                                                          ? AppColors.whiteColor
                                                          : Colors.transparent,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                          )),
                        ],
                      ),
                    ),
        ),
      );
    });
  }

  Future<dynamic> buildDialog(
      BuildContext context,
      ShopCategoryController pricintCtrl,
      storedLanguage,
      TextTheme t,
      double percentageAmount) {
    return showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return GetBuilder<ShopCategoryController>(builder: (_) {
          return Container(
              padding: Dimensions.kDefaultPadding,
              height: MediaQuery.of(context).size.height * 0.8,
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                color: AppThemes.getDarkCardColor(),
                borderRadius: Dimensions.kBorderRadius * 2,
              ),
              child: ListView(
                children: [
                  VSpace(32.h),
                  Container(
                    height: 460.h,
                    padding: Dimensions.kDefaultPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  CustomTextField(
                                      height: 45.h,
                                      isBorderColor: false,
                                      bgColor: Get.isDarkMode
                                          ? AppColors.darkCardColorDeep
                                          : AppColors.mainColor.withOpacity(.1),
                                      borderColor: Get.isDarkMode
                                          ? AppColors.whiteColor
                                          : AppColors.blackColor,
                                      contentPadding:
                                          EdgeInsets.only(left: 15.w),
                                      hintext: storedLanguage['Input Code'] ??
                                          "Input Code",
                                      controller: _.couponEditingCtrl),
                                  Positioned(
                                    top: 0,
                                    bottom: 0,
                                    right: 0,
                                    child: Material(
                                      color: Colors.transparent,
                                      child: AppButton(
                                        buttonHeight: 40.h,
                                        buttonWidth: 150.w,
                                        isLoading: _.onApplyingCoupon,
                                        onTap: _.onApplyingCoupon
                                            ? null
                                            : () async {
                                                await _.onApplyCoupon();
                                              },
                                        text: storedLanguage['Apply Coupon'] ??
                                            "Apply Coupon",
                                        style: t.displayMedium?.copyWith(
                                            color: AppColors.whiteColor),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                        Spacer(flex: 3),
                        Row(
                          children: [
                            Text(storedLanguage['Discount'] ?? "Discount",
                                style: t.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w400,
                                    color: Get.isDarkMode
                                        ? AppColors.black30
                                        : AppColors.paragraphColor)),
                            Expanded(
                                child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                  "${_.paymentCurrencySymbol}" +
                                      "${Helpers.numberFormatWithAsFixed2("", _.paymentDiscount)}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.bodyMedium),
                            )),
                          ],
                        ),
                        Spacer(flex: 2),
                        Row(
                          children: [
                            Text(storedLanguage['Total'] ?? "Total",
                                style: t.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w400,
                                    color: Get.isDarkMode
                                        ? AppColors.black30
                                        : AppColors.paragraphColor)),
                            Expanded(
                                child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                  "${_.paymentCurrencySymbol}" +
                                      "${Helpers.numberFormatWithAsFixed2("", _.paymentTotal)}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.bodyMedium
                                      ?.copyWith(color: AppColors.greenColor)),
                            )),
                          ],
                        ),
                        Spacer(flex: 2),
                        Container(
                          height: 50.h,
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: AppThemes.getSliderInactiveColor()),
                            borderRadius: Dimensions.kBorderRadius,
                          ),
                          child: AppCustomDropDown(
                            height: 50.h,
                            width: double.infinity,
                            items:
                                _.supportedCurrencyList.map((e) => e).toList(),
                            selectedValue: _.selectedCurrency,
                            onChanged: (value) async {
                              _.selectedCurrency = value;
                              if (_.is_crypto == false) {
                                await _.getSelectedCurrencyData(value);
                              }
                              await _.calculateCardShopAmount();
                              _.update();
                            },
                            hint: storedLanguage['Select currency'] ??
                                "Select currency",
                            selectedStyle: context.t.displayMedium,
                            bgColor: Get.isDarkMode
                                ? AppColors.darkBgColor
                                : AppColors.fillColorColor,
                          ),
                        ),
                        Spacer(flex: 2),
                        Row(
                          children: [
                            Text(
                                storedLanguage['Payment fees'] ??
                                    "Payment fees",
                                style: t.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.redColor)),
                            Expanded(
                                child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                  "${_.paymentCharge} ${_.selectedCurrency}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.bodyMedium
                                      ?.copyWith(color: AppColors.redColor)),
                            )),
                          ],
                        ),
                        Spacer(flex: 2),
                        Row(
                          children: [
                            Text(storedLanguage['Total'] ?? "Total",
                                style: t.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w400,
                                    color: Get.isDarkMode
                                        ? AppColors.black30
                                        : AppColors.paragraphColor)),
                            Expanded(
                                child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                  "${Helpers.numberFormatWithAsFixed2("", _.paymentAmountInGatewayCurrency)}" +
                                      " ${_.selectedCurrency}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.bodyMedium
                                      ?.copyWith(color: AppColors.greenColor)),
                            )),
                          ],
                        ),
                        Spacer(flex: 4),
                        Material(
                          color: Colors.transparent,
                          child: AppButton(
                            isLoading: _.isLoadingPaymentSheet,
                            onTap: () async {
                              _.totalPayByGateway =
                                  _.paymentAmountInGatewayCurrency;

                              _.isFromShopDetails = true;
                              if (_.type == 'top_up') {
                                await _.topupPayment(context: context, fields: {
                                  "gateway_id": _.gatewayId,
                                  "supported_currency": _.selectedCurrency,
                                  "utr": _.utr,
                                });
                              }
                              if (_.type == 'card') {
                                await _.cardOrderPayment(
                                    context: context,
                                    fields: {
                                      "gateway_id": _.gatewayId,
                                      "supported_currency": _.selectedCurrency,
                                      "utr": _.utr,
                                    });
                              }
                              _.update();
                            },
                            text: storedLanguage['Proceed to Checkout'] ??
                                "Proceed to Checkout",
                          ),
                        ),
                        VSpace(20.h),
                      ],
                    ),
                  ),
                  VSpace(32.h),
                ],
              ));
        });
      },
    );
  }
}
