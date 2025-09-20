import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/config/dimensions.dart';
import 'package:gamers_arena/controllers/buy_id_controller.dart';
import 'package:gamers_arena/routes/page_index.dart';
import 'package:gamers_arena/views/widgets/custom_appbar.dart';
import 'package:gamers_arena/views/widgets/text_theme_extension.dart';
import '../../../config/app_colors.dart';
import '../../../controllers/shop_category_controller.dart';
import '../../../themes/themes.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/app_custom_dropdown.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/spacing.dart';

class IdBuyPaymentScreen extends StatefulWidget {
  final String? id;
  const IdBuyPaymentScreen({super.key, this.id = "0"});

  @override
  State<IdBuyPaymentScreen> createState() => _IdBuyPaymentScreenState();
}

class _IdBuyPaymentScreenState extends State<IdBuyPaymentScreen> {
  Future initGateways() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      ShopCategoryController.to.listenRazorPay();
    });
  }

  @override
  void initState() {
    initGateways();
    super.initState();
  }

  @override
  void dispose() {
    ShopCategoryController.to.gatewayEditingController.clear();
    ShopCategoryController.to.isGatewaySearching = false;
    ShopCategoryController.to.selectedGatewayIndex = -1;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<BuyIdController>(builder: (buyIdCtrl) {
      return GetBuilder<ShopCategoryController>(builder: (shopCategoryCtrl) {
        return DefaultTabController(
          length: shopCategoryCtrl.isGatewaySearching
              ? shopCategoryCtrl.searchedGatewayItem.length
              : shopCategoryCtrl.paymentGatewayList.length,
          child: Scaffold(
            appBar: CustomAppBar(title: storedLanguage['Payment'] ?? "Payment"),
            body: Padding(
              padding: Dimensions.kDefaultPadding,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VSpace(40.h),
                    Text(
                        storedLanguage['Select Payment Method'] ??
                            'Select Payment Method',
                        style: context.t.bodyMedium),
                    VSpace(12.h),
                    CustomTextField(
                        isPrefixIcon: true,
                        prefixIcon: 'search',
                        hintext: storedLanguage['Search gateway'] ??
                            'Search gateway',
                        onChanged: shopCategoryCtrl.queryPaymentGateway,
                        controller: shopCategoryCtrl.gatewayEditingController),
                    VSpace(25.h),
                    TabBar(
                      onTap: (i) async {
                        Helpers.hideKeyboard();
                        shopCategoryCtrl.selectedGatewayIndex = i;
                        await shopCategoryCtrl.getGatewayData(i);
                        await shopCategoryCtrl.getSelectedGatewayData(i);
                        shopCategoryCtrl.getBuyIdMakePayment();
                        shopCategoryCtrl.update();
                      },
                      tabs: List.generate(
                          shopCategoryCtrl.isGatewaySearching
                              ? shopCategoryCtrl.searchedGatewayItem.length
                              : shopCategoryCtrl.paymentGatewayList.length,
                          (index) {
                        var data = shopCategoryCtrl.isGatewaySearching
                            ? shopCategoryCtrl.searchedGatewayItem[index]
                            : shopCategoryCtrl.paymentGatewayList[index];
                        return Padding(
                          padding: EdgeInsets.only(right: 12.w),
                          child: Container(
                            height: 70.h,
                            alignment: Alignment.topCenter,
                            child: Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.bottomRight,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                        width: 4,
                                        color: shopCategoryCtrl
                                                    .selectedGatewayIndex ==
                                                index
                                            ? AppColors.mainColor
                                            : AppColors.black10),
                                  ),
                                  child: Container(
                                    height: 50.h,
                                    width: 75.w,
                                    decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(5.r),
                                        color: AppThemes.getFillColor(),
                                        image: data.image
                                                .toString()
                                                .contains("wallet")
                                            ? DecorationImage(
                                                image: AssetImage(data.image),
                                                fit: BoxFit.fill,
                                              )
                                            : DecorationImage(
                                                image:
                                                    CachedNetworkImageProvider(
                                                        data.image),
                                                fit: BoxFit.fill,
                                              )),
                                  ),
                                ),
                                Positioned(
                                    right: 15.w,
                                    bottom: -10.h,
                                    child:
                                        shopCategoryCtrl.selectedGatewayIndex ==
                                                index
                                            ? Container(
                                                padding: EdgeInsets.all(4.h),
                                                decoration: BoxDecoration(
                                                  color: AppColors.mainColor,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Icon(
                                                  Icons.done,
                                                  size: 12.h,
                                                  color: AppColors.whiteColor,
                                                ),
                                              )
                                            : const SizedBox(
                                                height: 0,
                                                width: 0,
                                              )),
                              ],
                            ),
                          ),
                        );
                      }),
                      labelPadding: EdgeInsets.only(right: 8.w),
                      indicatorColor: Colors.transparent,
                      dividerColor: Colors.transparent,
                      overlayColor: WidgetStatePropertyAll(Colors.transparent),
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                    ),
                    VSpace(48.h),
                    if (shopCategoryCtrl.selectedGatewayIndex != -1 &&
                        shopCategoryCtrl.gatewayCode != "wallet")
                      Text(
                        storedLanguage['Select Gateway Currency'] ??
                            "Select Gateway Currency",
                        style: context.t.bodyMedium,
                      ),
                    if (shopCategoryCtrl.selectedGatewayIndex != -1 &&
                        shopCategoryCtrl.gatewayCode != "wallet")
                      VSpace(12.h),
                    if (shopCategoryCtrl.selectedGatewayIndex != -1 &&
                        shopCategoryCtrl.gatewayCode != "wallet")
                      Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                          color: AppThemes.getFillColor(),
                          border:
                              Border.all(color: AppColors.mainColor, width: .2),
                          borderRadius: Dimensions.kBorderRadius,
                        ),
                        child: AppCustomDropDown(
                          height: 50.h,
                          width: double.infinity,
                          items: shopCategoryCtrl.supportedCurrencyList
                              .map((e) => e)
                              .toList(),
                          selectedValue: shopCategoryCtrl.selectedCurrency,
                          onChanged: (value) async {
                            shopCategoryCtrl.selectedCurrency = value;
                            await shopCategoryCtrl
                                .getSelectedCurrencyData(value);
                            await shopCategoryCtrl.getBuyIdMakePayment();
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
                    if (shopCategoryCtrl.selectedGatewayIndex != -1 &&
                        shopCategoryCtrl.gatewayCode != "wallet")
                      VSpace(48.h),
                    shopCategoryCtrl.selectedGatewayIndex == -1
                        ? const SizedBox()
                        : Column(
                            crossAxisAlignment: shopCategoryCtrl.isValidPurchase
                                ? CrossAxisAlignment.start
                                : CrossAxisAlignment.center,
                            children: [
                              shopCategoryCtrl.isValidPurchase == false
                                  ? Center(
                                      child: Text(
                                        "This currency is not\navailabe for this transaction.",
                                        textAlign: TextAlign.center,
                                        style: context.t.displayMedium
                                            ?.copyWith(
                                                color: AppColors.redColor),
                                      ),
                                    )
                                  : Container(
                                      height: 302.h,
                                      width: double.maxFinite,
                                      padding: EdgeInsets.all(2.h),
                                      decoration: BoxDecoration(
                                        color:
                                            AppColors.mainColor.withOpacity(.2),
                                        borderRadius:
                                            BorderRadius.circular(9.r),
                                      ),
                                      child: Stack(
                                        children: [
                                          Positioned(
                                              top: 50.h,
                                              left: 0,
                                              right: 0,
                                              child: Container(
                                                width: double.maxFinite,
                                                height: 248.h,
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 16.w,
                                                    vertical: 20.h),
                                                decoration: BoxDecoration(
                                                  color: Get.isDarkMode
                                                      ? AppColors.darkCardColor
                                                      : AppColors.whiteColor,
                                                  borderRadius:
                                                      BorderRadius.vertical(
                                                    bottom:
                                                        Radius.circular(9.r),
                                                  ),
                                                ),
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                            storedLanguage[
                                                                    'Amount:'] ??
                                                                'Amount:',
                                                            style: context
                                                                .t.bodySmall),
                                                        Text(
                                                          Helpers.numberFormatWithAsFixed2(
                                                                  "",
                                                                  shopCategoryCtrl
                                                                      .shopItemPrice) +
                                                              " ${HiveHelp.read(Keys.baseCurrency)}",
                                                          style: context
                                                              .t.bodySmall,
                                                        )
                                                      ],
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                            storedLanguage[
                                                                    'Discount:'] ??
                                                                'Discount:',
                                                            style: context
                                                                .t.bodySmall),
                                                        Text(
                                                          Helpers.numberFormatWithAsFixed2(
                                                                  "",
                                                                  shopCategoryCtrl
                                                                      .discount) +
                                                              " ${HiveHelp.read(Keys.baseCurrency)}",
                                                          style: context
                                                              .t.bodySmall,
                                                        )
                                                      ],
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                            storedLanguage[
                                                                    'Sub Total:'] ??
                                                                'Sub Total:',
                                                            style: context
                                                                .t.bodySmall),
                                                        Text(
                                                          Helpers.numberFormatWithAsFixed2(
                                                                  "",
                                                                  shopCategoryCtrl
                                                                      .subTotal) +
                                                              " ${shopCategoryCtrl.selectedCurrency}",
                                                          style: context
                                                              .t.bodySmall,
                                                        )
                                                      ],
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                            storedLanguage[
                                                                    'Gateway Charge:'] ??
                                                                'Gateway Charge:',
                                                            style: context
                                                                .t.bodySmall),
                                                        Text(
                                                          shopCategoryCtrl
                                                                  .charge +
                                                              " ${shopCategoryCtrl.selectedCurrency}",
                                                          style: context
                                                              .t.bodySmall
                                                              ?.copyWith(
                                                                  color: AppColors
                                                                      .redColor),
                                                        )
                                                      ],
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                            storedLanguage[
                                                                    'Payable'] ??
                                                                'Payable:',
                                                            style: context
                                                                .t.bodySmall),
                                                        Text(
                                                          Helpers.numberFormatWithAsFixed2(
                                                                  "",
                                                                  shopCategoryCtrl
                                                                      .payable) +
                                                              " ${shopCategoryCtrl.selectedCurrency}",
                                                          style: context
                                                              .t.bodySmall
                                                              ?.copyWith(
                                                                  color: AppColors
                                                                      .greenColor),
                                                        )
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              )),
                                          Align(
                                              alignment: Alignment.topCenter,
                                              child: Padding(
                                                padding:
                                                    EdgeInsets.only(top: 10.h),
                                                child: Text(
                                                    storedLanguage[
                                                            'Purchase'] ??
                                                        'Purchase',
                                                    style:
                                                        context.t.bodyMedium),
                                              )),
                                        ],
                                      ),
                                    ),
                              if (shopCategoryCtrl.isValidPurchase)
                                VSpace(16.h),
                              shopCategoryCtrl.totalPayByGateway == "0.00" ||
                                      shopCategoryCtrl.isValidPurchase == false
                                  ? const SizedBox.shrink()
                                  : RichText(
                                      text: TextSpan(children: [
                                      TextSpan(
                                          text: shopCategoryCtrl.gatewayName ==
                                                  "Wallet"
                                              ? 'You need to pay '
                                              : 'You need to pay ',
                                          style: context.t.bodySmall),
                                      TextSpan(
                                          text: shopCategoryCtrl.gatewayName ==
                                                  "Wallet"
                                              ? '${Helpers.numberFormatWithAsFixed2("", shopCategoryCtrl.totalPayByGateway)} ${HiveHelp.read(Keys.baseCurrency)} '
                                              : '${Helpers.numberFormatWithAsFixed2("", shopCategoryCtrl.totalPayByGateway)} ${shopCategoryCtrl.is_crypto ? "USD" : shopCategoryCtrl.selectedCurrency} ',
                                          style: context.t.bodySmall?.copyWith(
                                              fontWeight: FontWeight.w600)),
                                      TextSpan(
                                          text: shopCategoryCtrl.gatewayName ==
                                                  "Wallet"
                                              ? 'By '
                                              : ' By ',
                                          style: context.t.bodySmall),
                                      TextSpan(
                                          text:
                                              '${shopCategoryCtrl.gatewayName}',
                                          style: context.t.bodySmall?.copyWith(
                                              fontWeight: FontWeight.w600)),
                                    ])),
                              VSpace(48.h),
                            ],
                          ),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(32.r),
                        onTap: ShopCategoryController
                                    .to.isLoadingPaymentSheet ==
                                true
                            ? null
                            : () async {
                                if (ShopCategoryController
                                        .to.selectedGatewayIndex ==
                                    -1) {
                                  Helpers.showSnackBar(
                                      msg: "Please select Payment Gateway");
                                } else {
                                  buyIdCtrl.buyIdMakePayment(
                                      context: context,
                                      fields: {
                                        "sellPostId": widget.id,
                                        if (shopCategoryCtrl.gatewayCode !=
                                            "wallet")
                                          "selectedCurrency":
                                              shopCategoryCtrl.selectedCurrency,
                                        if (shopCategoryCtrl.gatewayCode !=
                                            "wallet")
                                          "gateway": shopCategoryCtrl.gatewayId,
                                      });
                                }
                              },
                        child: Ink(
                          height: 52.h,
                          width: double.maxFinite,
                          decoration: BoxDecoration(
                            color: AppColors.mainColor,
                            borderRadius: BorderRadius.circular(32.r),
                          ),
                          child: Row(
                            mainAxisAlignment:
                                ShopCategoryController.to.isLoadingPaymentSheet
                                    ? MainAxisAlignment.center
                                    : MainAxisAlignment.spaceBetween,
                            children: [
                              HSpace(24.w),
                              ShopCategoryController.to.isLoadingPaymentSheet
                                  ? Helpers.appLoader(
                                      color: AppColors.whiteColor)
                                  : Text(
                                      storedLanguage['Buy Now'] ?? 'Buy Now',
                                      style: context.t.bodyLarge?.copyWith(
                                          color: AppColors.whiteColor),
                                    ),
                              ShopCategoryController.to.isLoadingPaymentSheet
                                  ? SizedBox()
                                  : const Spacer(),
                              ShopCategoryController.to.isLoadingPaymentSheet
                                  ? const SizedBox()
                                  : Container(
                                      padding: EdgeInsets.all(8.h),
                                      decoration: BoxDecoration(
                                        color: Get.isDarkMode
                                            ? AppColors.darkCardColor
                                            : AppColors.whiteColor,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.arrow_forward_ios,
                                        size: 18.h,
                                      ),
                                    ),
                              HSpace(8.w),
                            ],
                          ),
                        ),
                      ),
                    ),
                    VSpace(40.h),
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
