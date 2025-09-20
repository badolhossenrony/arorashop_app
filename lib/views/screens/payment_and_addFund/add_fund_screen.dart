import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/controllers/shop_category_controller.dart';
import 'package:gamers_arena/views/widgets/text_theme_extension.dart';
import 'package:get/get.dart';
import '../../../config/app_colors.dart';
import '../../../config/dimensions.dart';
import '../../../controllers/addFund_controller.dart';
import '../../../themes/themes.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_custom_dropdown.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/spacing.dart';

class AddFundScreen extends StatefulWidget {
  const AddFundScreen({super.key});

  @override
  State<AddFundScreen> createState() => _AddFundScreenState();
}

class _AddFundScreenState extends State<AddFundScreen> {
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
    Get.put(AddFundController());
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<ShopCategoryController>(builder: (shopCategoryCtrl) {
      return GetBuilder<AddFundController>(builder: (addFundCtrl) {
        if (addFundCtrl.isLoading) {
          return Scaffold(
              appBar:
                  CustomAppBar(title: storedLanguage['Add Fund'] ?? "Add Fund"),
              body: Helpers.appLoader());
        }
        return Scaffold(
          appBar: CustomAppBar(title: storedLanguage['Add Fund'] ?? "Add Fund"),
          body: Padding(
            padding: Dimensions.kDefaultPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VSpace(32.h),
                CustomTextField(
                  hintext: storedLanguage['Search Gateway'] ?? "Search Gateway",
                  isSuffixIcon: true,
                  isSuffixBgColor: false,
                  suffixIcon: "search",
                  suffixIconSize: 15.h,
                  contentPadding: EdgeInsets.only(left: 20.w),
                  controller: shopCategoryCtrl.gatewayEditingController,
                  onChanged: shopCategoryCtrl.queryPaymentGateway,
                ),
                VSpace(32.h),
                addFundCtrl.isLoading
                    ? Helpers.appLoader()
                    : Expanded(
                        child: Container(
                        decoration: BoxDecoration(
                          borderRadius: Dimensions.kBorderRadius / 2,
                          border: Border.all(
                              color: Get.isDarkMode
                                  ? AppColors.darkCardColorDeep
                                  : AppColors.black20,
                              width: Get.isDarkMode ? 1 : .2),
                        ),
                        child: ListView.builder(
                            itemCount: shopCategoryCtrl.isGatewaySearching
                                ? shopCategoryCtrl.searchedGatewayItem.length
                                : shopCategoryCtrl.paymentGatewayList.length,
                            itemBuilder: (context, i) {
                              var data = shopCategoryCtrl.isGatewaySearching
                                  ? shopCategoryCtrl.searchedGatewayItem[i]
                                  : shopCategoryCtrl.paymentGatewayList[i];
                              return Padding(
                                padding: EdgeInsets.only(bottom: 10.h),
                                child: InkWell(
                                  borderRadius: Dimensions.kBorderRadius / 2,
                                  onTap: () async {
                                    Helpers.hideKeyboard();
                                    shopCategoryCtrl.selectedGatewayIndex = i;
                                    shopCategoryCtrl.getGatewayData(i);
                                    shopCategoryCtrl.getSelectedGatewayData(i);


                                    addFundCtrl.update();
                                    buildDialog(context, shopCategoryCtrl,
                                        storedLanguage);
                                  },
                                  child: Container(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 12.h),
                                    decoration: BoxDecoration(
                                      border: Border(
                                          bottom: BorderSide(
                                              color: Get.isDarkMode
                                                  ? AppColors.black80
                                                  : AppColors.black20,
                                              width: .2)),
                                    ),
                                    child: Row(
                                      children: [
                                        HSpace(12.w),
                                        Container(
                                          height: 58.h,
                                          width: 64.w,
                                          decoration: BoxDecoration(
                                              color: Get.isDarkMode
                                                  ? AppColors.darkBgColor
                                                  : AppColors.fillColorColor,
                                              borderRadius:
                                                  Dimensions.kBorderRadius / 2,
                                              image: DecorationImage(
                                                image:
                                                    CachedNetworkImageProvider(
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
                                            Text(data.name,
                                                style: t.bodyMedium),
                                            VSpace(1.h),
                                            Text(data.description,
                                                maxLines: 3,
                                                overflow: TextOverflow.ellipsis,
                                                style: t.bodySmall?.copyWith(
                                                    color: AppThemes
                                                        .getParagraphColor())),
                                          ],
                                        )),
                                        Container(
                                          width: 20.h,
                                          height: 20.h,
                                          decoration: BoxDecoration(
                                            color: shopCategoryCtrl
                                                        .selectedGatewayIndex ==
                                                    i
                                                ? AppColors.mainColor
                                                : Colors.transparent,
                                            border: Border.all(
                                                color: shopCategoryCtrl
                                                            .selectedGatewayIndex !=
                                                        i
                                                    ? AppThemes
                                                        .getSliderInactiveColor()
                                                    : Colors.transparent),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Icon(
                                              Icons.done_rounded,
                                              size: 14.h,
                                              color: shopCategoryCtrl
                                                          .selectedGatewayIndex ==
                                                      i
                                                  ? AppColors.whiteColor
                                                  : Colors.transparent,
                                            ),
                                          ),
                                        ),
                                        HSpace(12.w),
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
        );
      });
    });
  }

  Future<dynamic> buildDialog(BuildContext context,
      ShopCategoryController addFundCtrl, storedLanguage) {
    return showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return GetBuilder<AddFundController>(builder: (_) {
          return GetBuilder<ShopCategoryController>(
              builder: (shopCategoryCtrl) {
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
                    if (shopCategoryCtrl.gatewayName != "")
                      Padding(
                        padding: Dimensions.kDefaultPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Align(
                              alignment: Alignment.center,
                              child: Row(
                                children: [
                                  shopCategoryCtrl.selectedCurrency == null
                                      ? const SizedBox()
                                      : Text(
                                          "${storedLanguage['Transaction Limit:'] ?? "Transaction Limit:"} ${shopCategoryCtrl.minAmount}-${shopCategoryCtrl.maxAmount} ${shopCategoryCtrl.selectedCurrency}",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: context.t.bodySmall?.copyWith(
                                              color: AppColors.redColor),
                                        ),
                                  Spacer(),
                                  Material(
                                    color: Colors.transparent,
                                    borderRadius: BorderRadius.circular(50),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(50),
                                      onTap: () {
                                        Get.back();
                                      },
                                      child: Ink(
                                        height: 26.h,
                                        width: 26.h,
                                        padding: EdgeInsets.all(3.h),
                                        decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Get.isDarkMode
                                                ? AppColors.darkBgColor
                                                : AppColors
                                                    .sliderInActiveColor),
                                        child: Icon(
                                          Icons.close,
                                          size: 15.h,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            VSpace(20.h),
                            shopCategoryCtrl.selectedCurrency == null
                                ? const SizedBox()
                                : VSpace(12.h),
                            Text(
                              storedLanguage['Select Gateway Currency'] ??
                                  "Select Gateway Currency",
                              style: context.t.bodyMedium,
                            ),
                            VSpace(12.h),
                            Container(
                              height: 50.h,
                              decoration: BoxDecoration(
                                color: AppThemes.getFillColor(),
                                border: Border.all(
                                    color: AppColors.mainColor, width: .2),
                                borderRadius: Dimensions.kBorderRadius,
                              ),
                              child: AppCustomDropDown(
                                height: 50.h,
                                width: double.infinity,
                                items: shopCategoryCtrl.supportedCurrencyList
                                    .map((e) => e)
                                    .toList(),
                                selectedValue:
                                    shopCategoryCtrl.selectedCurrency,
                                onChanged: (value) async {
                                  shopCategoryCtrl.selectedCurrency = value;
                                  if (shopCategoryCtrl.is_crypto == false) {
                                    shopCategoryCtrl
                                        .getSelectedCurrencyData(value);
                                  }
                                  shopCategoryCtrl.update();
                                },
                                hint: storedLanguage['Select currency'] ??
                                    "Select currency",
                                selectedStyle: context.t.displayMedium,
                                bgColor: Get.isDarkMode
                                    ? AppColors.darkBgColor
                                    : AppColors.fillColorColor,
                              ),
                            ),
                            VSpace(20.h),
                            shopCategoryCtrl.selectedCurrency == null
                                ? const SizedBox()
                                : Text(storedLanguage['Amount'] ?? 'Amount',
                                    style: context.t.bodyMedium),
                            shopCategoryCtrl.selectedCurrency == null
                                ? const SizedBox()
                                : VSpace(12.h),
                            shopCategoryCtrl.selectedCurrency == null
                                ? const SizedBox()
                                : CustomTextField(
                                    focusNode: node,
                                    isSuffixIcon:
                                        shopCategoryCtrl.amountValue.isEmpty
                                            ? false
                                            : true,
                                    suffixIcon: shopCategoryCtrl
                                            .isFollowedTransactionLimit
                                        ? "check"
                                        : "warning",
                                    suffixIconSize: shopCategoryCtrl
                                            .isFollowedTransactionLimit
                                        ? 20.h
                                        : 15.h,
                                    suffixIconColor: shopCategoryCtrl
                                            .isFollowedTransactionLimit
                                        ? AppColors.greenColor
                                        : AppColors.redColor,
                                    contentPadding: EdgeInsets.only(left: 20.w),
                                    hintext: storedLanguage['Enter Amount'] ??
                                        'Enter Amount',
                                    keyboardType: TextInputType.number,
                                    inputFormatters: <TextInputFormatter>[
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(
                                          shopCategoryCtrl.maxAmount.length),
                                    ],
                                    controller: shopCategoryCtrl.amountCtrl,
                                    onChanged: shopCategoryCtrl.onChangedAmount,
                                  ),
                            VSpace(16.h),
                            if (shopCategoryCtrl.amountValue.isNotEmpty &&
                                shopCategoryCtrl.selectedCurrency != null)
                              Container(
                                height: 210.h,
                                width: double.maxFinite,
                                decoration: BoxDecoration(
                                  borderRadius: Dimensions.kBorderRadius / 2,
                                  border: Border.all(
                                      color: Get.isDarkMode
                                          ? AppColors.mainColor
                                          : AppColors.black20,
                                      width: .5),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12.h),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 16.w),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                                "Amount In ${shopCategoryCtrl.is_crypto ? "USD" : shopCategoryCtrl.selectedCurrency}",
                                                style: context.t.bodySmall
                                                    ?.copyWith(
                                                        color: Get.isDarkMode
                                                            ? AppColors
                                                                .textFieldHintColor
                                                            : AppColors
                                                                .paragraphColor)),
                                            Expanded(
                                                child: Container(
                                              alignment: Alignment.centerRight,
                                              child: Text(
                                                  "${shopCategoryCtrl.amountValue} ${shopCategoryCtrl.is_crypto ? "USD" : shopCategoryCtrl.selectedCurrency}",
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: context.t.bodySmall
                                                      ?.copyWith(
                                                          color: AppThemes
                                                              .getIconBlackColor())),
                                            )),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        height: .2,
                                        color: Get.isDarkMode
                                            ? AppColors.mainColor
                                            : AppColors.black20,
                                      ),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 16.w),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                                storedLanguage['Charge'] ??
                                                    "Charge",
                                                style: context.t.bodySmall?.copyWith(
                                                    color: Get.isDarkMode
                                                        ? AppColors
                                                            .textFieldHintColor
                                                        : AppColors
                                                            .paragraphColor)),
                                            Expanded(
                                                child: Container(
                                              alignment: Alignment.centerRight,
                                              child: Text(
                                                  "${shopCategoryCtrl.charge} ${shopCategoryCtrl.is_crypto ? "USD" : shopCategoryCtrl.selectedCurrency}",
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: context.t.bodySmall
                                                      ?.copyWith(
                                                    color: AppColors.redColor,
                                                  )),
                                            )),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        height: .2,
                                        color: Get.isDarkMode
                                            ? AppColors.mainColor
                                            : AppColors.black20,
                                      ),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 16.w),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                                storedLanguage[
                                                        'Payout Amount'] ??
                                                    "Payout Amount",
                                                style: context.t.bodySmall
                                                    ?.copyWith(
                                                        color: Get.isDarkMode
                                                            ? AppColors
                                                                .textFieldHintColor
                                                            : AppColors
                                                                .paragraphColor)),
                                            Expanded(
                                                child: Container(
                                              alignment: Alignment.centerRight,
                                              child: Text(
                                                  "${shopCategoryCtrl.totalChargedAmount} ${shopCategoryCtrl.is_crypto ? "USD" : shopCategoryCtrl.selectedCurrency}",
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: context.t.bodySmall
                                                      ?.copyWith(
                                                    color: AppColors.greenColor,
                                                  )),
                                            )),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        height: .2,
                                        color: Get.isDarkMode
                                            ? AppColors.mainColor
                                            : AppColors.black20,
                                      ),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 16.w),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                                storedLanguage[
                                                        'In Base Currency'] ??
                                                    "In Base Currency",
                                                style: context.t.bodySmall?.copyWith(
                                                    color: Get.isDarkMode
                                                        ? AppColors
                                                            .textFieldHintColor
                                                        : AppColors
                                                            .paragraphColor)),
                                            Expanded(
                                                child: Container(
                                              alignment: Alignment.centerRight,
                                              child: Text(
                                                  "${shopCategoryCtrl.totalPayoutAmountInBaseCurrency} ${HiveHelp.read(Keys.baseCurrency)}",
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: context.t.bodySmall
                                                      ?.copyWith(
                                                    color: AppColors.greenColor,
                                                  )),
                                            )),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            VSpace(32.h),
                            Material(
                              color: Colors.transparent,
                              child: AppButton(
                                isLoading:
                                    _.isLoadingPaymentSheet ? true : false,
                                onTap: _.isLoadingPaymentSheet
                                    ? null
                                    : () async {
                                        Helpers.hideKeyboard();
                                        if (shopCategoryCtrl
                                            .amountCtrl.text.isEmpty) {
                                          Helpers.showSnackBar(
                                              msg: "Amount field is required");
                                        } else {
                                          if (double.parse(shopCategoryCtrl
                                                  .amountCtrl.text) <
                                              double.parse(
                                                  shopCategoryCtrl.minAmount)) {
                                            Helpers.showSnackBar(
                                                msg:
                                                    "minimum payment ${shopCategoryCtrl.minAmount} and maximum payment limit ${shopCategoryCtrl.maxAmount}");
                                          } else if (shopCategoryCtrl
                                                  .isFollowedTransactionLimit ==
                                              false) {
                                            Helpers.showSnackBar(
                                                msg:
                                                    "minimum payment ${shopCategoryCtrl.minAmount} and maximum payment limit ${shopCategoryCtrl.maxAmount}");
                                          } else {
                                            await AddFundController.to
                                                .addFundRequest(
                                              context: context,
                                              fields: {
                                                "amount": shopCategoryCtrl
                                                    .amountCtrl.text,
                                                "gateway": shopCategoryCtrl
                                                    .gatewayId
                                                    .toString(),
                                                "selectedCurrency":
                                                    shopCategoryCtrl
                                                        .selectedCurrency,
                                              },
                                            );
                                          }
                                        }
                                      },
                                text: storedLanguage['Confirm & Next'] ??
                                    "Confirm & Next",
                              ),
                            ),
                            VSpace(node.hasFocus ? 150.h : 50.h),
                          ],
                        ),
                      ),
                    VSpace(32.h),
                  ],
                ));
          });
        });
      },
    );
  }
}
