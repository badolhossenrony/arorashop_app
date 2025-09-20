import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/controllers/withdraw_controller.dart';
import 'package:gamers_arena/views/widgets/text_theme_extension.dart';
import 'package:get/get.dart';
import '../../../config/app_colors.dart';
import '../../../config/dimensions.dart';
import '../../../routes/routes_name.dart';
import '../../../themes/themes.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_custom_dropdown.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/spacing.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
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
    Get.put(WithdrawController());
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<WithdrawController>(builder: (_) {
      if (_.isLoading) {
        return Scaffold(
            appBar: CustomAppBar(title: storedLanguage['Payout'] ?? "Payout"),
            body: Helpers.appLoader());
      }
      if (_.paymentGatewayList.isEmpty) {
        return Scaffold(
          appBar: CustomAppBar(title: storedLanguage['Payout'] ?? "Payout"),
          body: Helpers.notFound(),
        );
      }
      return Scaffold(
        appBar: CustomAppBar(
          title: storedLanguage['Payout'] ?? "Payout",
          leading: SizedBox(),
        ),
        body: Padding(
          padding: Dimensions.kDefaultPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VSpace(32.h),
              CustomTextField(
                hintext: storedLanguage['Search Gateway'] ?? "Search Gateway",
                contentPadding: EdgeInsets.only(left: 20.w),
                isSuffixIcon: true,
                isSuffixBgColor: false,
                suffixIcon: "search",
                suffixIconSize: 15.h,
                controller: _.gatewaySearchCtrl,
                onChanged: _.queryPaymentGateway,
              ),
              VSpace(32.h),
              Expanded(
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
                    itemCount: _.isGatewaySearching
                        ? _.searchedGatewayItem.length
                        : _.paymentGatewayList.length,
                    itemBuilder: (context, i) {
                      var data = _.isGatewaySearching
                          ? _.searchedGatewayItem[i]
                          : _.paymentGatewayList[i];
                      return Padding(
                        padding: EdgeInsets.only(bottom: 20.h),
                        child: InkWell(
                          borderRadius: Dimensions.kBorderRadius / 3.5,
                          onTap: () async {
                            Helpers.hideKeyboard();
                            _.selectedGatewayIndex = i;
                            _.getSelectedGatewayData(i);
                            _.update();
                            buildDialog(context, _, storedLanguage);
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 15.h),
                            decoration: BoxDecoration(
                              border: Border(
                                  bottom: BorderSide(
                                      color: Get.isDarkMode
                                          ? AppColors.darkCardColorDeep
                                          : AppColors.black20,
                                      width: Get.isDarkMode ? 1 : .2)),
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
                                          Dimensions.kBorderRadius / 3,
                                      image: DecorationImage(
                                        image: CachedNetworkImageProvider(
                                            data.logo),
                                        fit: BoxFit.cover,
                                      )),
                                ),
                                HSpace(16.w),
                                Expanded(
                                    child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(data.name, style: t.bodyMedium),
                                    VSpace(1.h),
                                    Text(data.description,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: t.bodySmall?.copyWith(
                                            color:
                                                AppThemes.getParagraphColor())),
                                  ],
                                )),
                                Container(
                                  width: 20.h,
                                  height: 20.h,
                                  decoration: BoxDecoration(
                                    color: _.selectedGatewayIndex == i
                                        ? AppColors.mainColor
                                        : Colors.transparent,
                                    border: Border.all(
                                        color: _.selectedGatewayIndex != i
                                            ? AppThemes.getSliderInactiveColor()
                                            : Colors.transparent),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Icon(
                                      Icons.done_rounded,
                                      size: 14.h,
                                      color: _.selectedGatewayIndex == i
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
              VSpace(24.h),
            ],
          ),
        ),
      );
    });
  }

  Future<dynamic> buildDialog(
      BuildContext context, WithdrawController payoutCtrl, storedLanguage) {
    return showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return GetBuilder<WithdrawController>(builder: (payoutCtrl) {
          return Container(
              padding: Dimensions.kDefaultPadding,
              height: MediaQuery.of(context).size.height * 0.8,
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                color: AppThemes.getDarkCardColor(),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
              ),
              child: ListView(
                children: [
                  VSpace(32.h),
                  if (payoutCtrl.gatewayName != "")
                    Padding(
                      padding: Dimensions.kDefaultPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            alignment: Alignment.center,
                            child: Row(
                              children: [
                                payoutCtrl.selectedCurrency == null
                                    ? const SizedBox()
                                    : Text(
                                        "Transaction Limit: ${payoutCtrl.minAmount}-${payoutCtrl.maxAmount} ${payoutCtrl.selectedCurrency}",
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
                                              : AppColors.sliderInActiveColor),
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
                          payoutCtrl.selectedCurrency == null
                              ? const SizedBox()
                              : VSpace(12.h),
                          Text(
                            storedLanguage['Select Currency'] ??
                                "Select Currency",
                            style: context.t.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w500),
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
                                items: payoutCtrl.supportedCurrencyList
                                    .map((e) => e)
                                    .toList(),
                                selectedValue: payoutCtrl.selectedCurrency,
                                onChanged: (value) async {
                                  payoutCtrl.selectedCurrency = value;
                                  payoutCtrl.getSelectedCurrencyData(value);
                                  if (payoutCtrl.gatewayName == "Paystack") {
                                    payoutCtrl.getBankFromCurrency(
                                        currencyCode: value);
                                  }

                                  payoutCtrl.update();
                                },
                                hint: storedLanguage['Select currency'] ??
                                    "Select currency",
                                selectedStyle: context.t.displayMedium,
                                bgColor: Get.isDarkMode
                                    ? AppColors.darkBgColor
                                    : AppColors.fillColorColor,
                              )),
                          VSpace(20.h),
                          payoutCtrl.selectedCurrency == null
                              ? const SizedBox()
                              : Text(storedLanguage['Amount'] ?? 'Amount',
                                  style: context.t.bodyMedium),
                          payoutCtrl.selectedCurrency == null
                              ? const SizedBox()
                              : VSpace(12.h),
                          payoutCtrl.selectedCurrency == null
                              ? const SizedBox()
                              : CustomTextField(
                                  focusNode: node,
                                  isSuffixIcon: payoutCtrl.amountValue.isEmpty
                                      ? false
                                      : true,
                                  suffixIconColor:
                                      payoutCtrl.isFollowedTransactionLimit
                                          ? AppColors.greenColor
                                          : AppColors.redColor,
                                  suffixIcon:
                                      payoutCtrl.isFollowedTransactionLimit
                                          ? "check"
                                          : "warning",
                                  suffixIconSize:
                                      payoutCtrl.isFollowedTransactionLimit
                                          ? 20.h
                                          : 15.h,
                                  contentPadding: EdgeInsets.only(left: 20.w),
                                  hintext: storedLanguage['Enter Amount'] ??
                                      'Enter Amount',
                                  keyboardType: TextInputType.number,
                                  inputFormatters: <TextInputFormatter>[
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(
                                        payoutCtrl.maxAmount.length),
                                  ],
                                  controller: payoutCtrl.amountCtrl,
                                  onChanged: payoutCtrl.onChangedAmount,
                                ),
                          VSpace(16.h),
                          if (payoutCtrl.amountValue.isNotEmpty &&
                              payoutCtrl.selectedCurrency != null)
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                              "Amount In ${payoutCtrl.selectedCurrency}",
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
                                                "${payoutCtrl.amountValue} ${payoutCtrl.selectedCurrency}",
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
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
                                                "${payoutCtrl.charge} ${payoutCtrl.selectedCurrency}",
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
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
                                              storedLanguage['Payout Amount'] ??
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
                                                "${payoutCtrl.totalChargedAmount} ${payoutCtrl.selectedCurrency}",
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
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
                                                "${payoutCtrl.totalPayoutAmountInBaseCurrency} ${HiveHelp.read(Keys.baseCurrency)}",
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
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
                                  payoutCtrl.isPayoutSubmitting ? true : false,
                              onTap: payoutCtrl.isPayoutSubmitting
                                  ? null
                                  : () async {
                                      Helpers.hideKeyboard();
                                      if (payoutCtrl.gatewayName == "") {
                                        Helpers.showSnackBar(
                                            msg:
                                                "Please select a gateway first");
                                      } else if (payoutCtrl.selectedCurrency ==
                                          null) {
                                        Helpers.showSnackBar(
                                            msg:
                                                "Please select your currency.");
                                      } else if (payoutCtrl
                                          .amountCtrl.text.isEmpty) {
                                        Helpers.showSnackBar(
                                            msg: "Amount field is required");
                                      } else {
                                        if (double.parse(
                                                payoutCtrl.amountCtrl.text) <
                                            double.parse(
                                                payoutCtrl.minAmount)) {
                                          Helpers.showSnackBar(
                                              msg:
                                                  "minimum payment ${payoutCtrl.minAmount} and maximum payment limit ${payoutCtrl.maxAmount}");
                                        } else if (payoutCtrl
                                                .isFollowedTransactionLimit ==
                                            false) {
                                          Helpers.showSnackBar(
                                              msg:
                                                  "minimum payment ${payoutCtrl.minAmount} and maximum payment limit ${payoutCtrl.maxAmount}");
                                        } else {
                                          //------ for showing these data in the paymentSuccess page

                                          // till here for showing these data in the paymentSuccess page ------
                                          if (payoutCtrl.gatewayName ==
                                              "Flutterwave") {
                                            Navigator.pop(context);
                                            Get.toNamed(RoutesName
                                                .flutterWaveWithdrawScreen);
                                          } else if (payoutCtrl.gatewayName ==
                                              "Paystack") {
                                            Navigator.pop(context);
                                            payoutCtrl.selectedDynamicList =
                                                await payoutCtrl.dynamicList
                                                    .where((e) =>
                                                        e.name ==
                                                        payoutCtrl.gatewayName)
                                                    .toList();
                                            await payoutCtrl.filterData();

                                            Get.toNamed(RoutesName
                                                .withdrawPreviewScreen);
                                          } else {
                                            Navigator.pop(context);
                                            payoutCtrl.selectedDynamicList =
                                                await payoutCtrl.dynamicList
                                                    .where((e) =>
                                                        e.name ==
                                                        payoutCtrl.gatewayName)
                                                    .toList();
                                            await payoutCtrl.filterData();

                                            Get.toNamed(RoutesName
                                                .withdrawPreviewScreen);
                                          }
                                        }
                                      }
                                    },
                              text: storedLanguage['Next'] ??
                                  "Next",
                            ),
                          ),
                          VSpace(node.hasFocus ? 250.h : 50.h),
                        ],
                      ),
                    ),
                ],
              ));
        });
      },
    );
  }
}
