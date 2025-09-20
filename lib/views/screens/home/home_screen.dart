import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/controllers/bindings/controller_index.dart';
import 'package:gamers_arena/utils/services/helpers.dart';
import 'package:gamers_arena/views/screens/payment_and_addFund/transaction_screen.dart';
import 'package:gamers_arena/views/screens/profile/profile_setting_screen.dart';
import 'package:gamers_arena/views/widgets/app_button.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../config/app_colors.dart';
import '../../../config/dimensions.dart';
import '../../../routes/routes_name.dart';
import '../../../themes/themes.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/appDialog.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/spacing.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isCollapsed = false;
  var scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    TextTheme t = Theme.of(context).textTheme;
    Get.delete<WithdrawController>();
    Get.delete<AddFundController>();
    Get.delete<ShopCategoryController>();
    Get.put(ProfileController());
    Get.put(TransactionController());
    Get.put(DashboardController());
    final int hour = DateTime.now().hour;
    String greetingMessage() {
      if (hour >= 5 && hour < 12) {
        return "Good Morning,";
      } else if (hour >= 12 && hour < 17) {
        return "Good Afternoon,";
      } else if (hour >= 17 && hour < 21) {
        return "Good Evening,";
      } else {
        return "Good Night,";
      }
    }

    return GetBuilder<PushNotificationController>(builder: (nn) {
      return GetBuilder<AppController>(builder: (_) {
        var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
        return GetBuilder<TransactionController>(builder: (transactionCtrl) {
          return GetBuilder<ProfileController>(builder: (profileCtrl) {
            return GetBuilder<DashboardController>(builder: (dashboardCtrl) {
              return Scaffold(
                key: scaffoldKey,
                appBar: buildAppbar(profileCtrl),
                drawer: buildDrawer(t, storedLanguage),
                body: RefreshIndicator(
                  color: AppColors.mainColor,
                  onRefresh: () async {
                    await Future.wait([
                      _.getAppConfig(),
                      dashboardCtrl.getDashboardData(),
                      transactionCtrl.getTransactionList(
                          page: 1, transaction_id: "", remark: "", date: ""),
                    ]);
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: Dimensions.kDefaultPadding,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // SelectableText(getDeviceToken),
                              // VSpace(40),
                              Text(greetingMessage(),
                                  style: t.bodyMedium?.copyWith(
                                    fontSize: 15.sp,
                                  )),
                              Text(
                                  profileCtrl.isLoading
                                      ? ''
                                      : profileCtrl.userName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.bodyLarge?.copyWith(
                                    fontSize: 18.sp,
                                  )),
                              VSpace(15.h),
                              dashboardCtrl.isLoading ||
                                      dashboardCtrl.homeImage == ""
                                  ? Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 32.w, vertical: 20.h),
                                      width: double.maxFinite,
                                      height: 175.h,
                                      decoration: BoxDecoration(
                                          color: AppColors.imageBgColor,
                                          borderRadius:
                                              BorderRadius.circular(24.r),
                                          border: Border.all(
                                              color: AppColors.imageBgColor,
                                              width: .2)),
                                    )
                                  : Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 32.w, vertical: 20.h),
                                      width: double.maxFinite,
                                      height: 175.h,
                                      decoration: BoxDecoration(
                                          color: AppColors.imageBgColor,
                                          borderRadius:
                                              BorderRadius.circular(24.r),
                                          border: Border.all(
                                              color: AppColors.mainColor,
                                              width: .2),
                                          image: DecorationImage(
                                            image: CachedNetworkImageProvider(
                                                dashboardCtrl.homeImage),
                                            fit: BoxFit.fill,
                                          )),
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "${dashboardCtrl.heading}",
                                              style: t.bodySmall?.copyWith(
                                                fontSize: 14.sp,
                                                color: AppColors.whiteColor,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                            VSpace(3.h),
                                            Text(
                                              "${dashboardCtrl.subHeading.split(' ').first}",
                                              style: t.titleSmall?.copyWith(
                                                fontSize: 22.sp,
                                                height: 1.5.h,
                                                color: AppColors.whiteColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              "${dashboardCtrl.subHeading.split(' ').last}",
                                              style: t.titleSmall?.copyWith(
                                                fontSize: 22.sp,
                                                height: 1.5.h,
                                                letterSpacing: 2.4.h,
                                                color: AppColors.whiteColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            VSpace(12.h),
                                            Material(
                                              color: Colors.transparent,
                                              child: AppButton(
                                                onTap: HiveHelp.read(Keys
                                                                .sellPostModule) ==
                                                            null ||
                                                        HiveHelp.read(Keys
                                                                .sellPostModule) ==
                                                            'off'
                                                    ? null
                                                    : () {
                                                        ShopCategoryController
                                                                .to
                                                                .selectedCategory =
                                                            'card';
                                                        ShopCategoryController
                                                            .to
                                                            .selectedCategoryType();
                                                        ShopCategoryController
                                                                .to
                                                                .isFromShopDetails =
                                                            true;
                                                        Get.toNamed(RoutesName
                                                            .cardScreen);
                                                      },
                                                text:
                                                    "${dashboardCtrl.buttonName}",
                                                buttonHeight: 28.h,
                                                buttonWidth: 95.w,
                                                style: t.bodySmall?.copyWith(
                                                    fontSize: 14.sp,
                                                    color:
                                                        AppColors.whiteColor),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                            ],
                          ),
                        ),
                        VSpace(32.h),
                        Row(
                          mainAxisAlignment:
                              HiveHelp.read(Keys.isAllModuleOn) != null &&
                                      HiveHelp.read(Keys.isAllModuleOn) == true
                                  ? MainAxisAlignment.spaceBetween
                                  : MainAxisAlignment.start,
                          children: [
                            ...List.generate(
                                ShopCategoryController.to.categoryList.length,
                                (i) => Container(
                                      padding: EdgeInsets.only(
                                          right: 20.w, left: i == 0 ? 24.w : 0),
                                      child: GestureDetector(
                                        onTap: () async {
                                          if (ShopCategoryController
                                                  .to.categoryList[i].text
                                                  .toLowerCase() ==
                                              'top up') {
                                            ShopCategoryController
                                                .to.selectedCategory = 'topUp';

                                            ShopCategoryController.to
                                                .selectedCategoryType();
                                            ShopCategoryController
                                                .to.isFromShopDetails = true;
                                            Get.toNamed(RoutesName.topupScreen);
                                          } else if (ShopCategoryController
                                                  .to.categoryList[i].text
                                                  .toLowerCase() ==
                                              'card') {
                                            ShopCategoryController
                                                .to.selectedCategory = 'card';
                                            ShopCategoryController.to
                                                .selectedCategoryType();
                                            ShopCategoryController
                                                .to.isFromShopDetails = true;
                                            Get.toNamed(RoutesName.cardScreen);
                                          } else if (ShopCategoryController
                                                  .to.categoryList[i].text
                                                  .toLowerCase() ==
                                              'offer list') {
                                            Get.toNamed(RoutesName
                                                .conversationListScreen);
                                          } else if (ShopCategoryController
                                                  .to.categoryList[i].text
                                                  .toLowerCase() ==
                                              'buy id') {
                                            ShopCategoryController
                                                .to.selectedCategory = 'topUp';
                                            ShopCategoryController.to
                                                .selectedCategoryType();
                                            Get.toNamed(RoutesName.idBuyScreen);
                                          }
                                        },
                                        child: Column(
                                          children: [
                                            Container(
                                              height: 48.h,
                                              width: 48.h,
                                              padding: EdgeInsets.all(
                                                  ShopCategoryController
                                                              .to
                                                              .categoryList[i]
                                                              .text
                                                              .toLowerCase() ==
                                                          'gift card'
                                                      ? 13.h
                                                      : 10.h),
                                              decoration: BoxDecoration(
                                                color: ShopCategoryController
                                                    .to.categoryList[i].color
                                                    .withOpacity(.2),
                                                borderRadius:
                                                    BorderRadius.circular(16.r),
                                                border: Border.all(
                                                    color: AppColors.mainColor,
                                                    width: .2),
                                              ),
                                              child: Image.asset(
                                                ShopCategoryController
                                                    .to.categoryList[i].icon,
                                                color: i != 1
                                                    ? ShopCategoryController.to
                                                        .categoryList[i].color
                                                    : null,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                            VSpace(8.h),
                                            Text(
                                              ShopCategoryController
                                                          .to
                                                          .categoryList[i]
                                                          .text ==
                                                      "Top Up"
                                                  ? storedLanguage['Top Up'] ??
                                                      ShopCategoryController.to
                                                          .categoryList[i].text
                                                  : ShopCategoryController
                                                              .to
                                                              .categoryList[i]
                                                              .text ==
                                                          "Gift Card"
                                                      ? storedLanguage[
                                                              'Gift Card'] ??
                                                          ShopCategoryController
                                                              .to
                                                              .categoryList[i]
                                                              .text
                                                      : ShopCategoryController
                                                                  .to
                                                                  .categoryList[
                                                                      i]
                                                                  .text ==
                                                              "Deposit"
                                                          ? storedLanguage[
                                                                  'Deposit'] ??
                                                              ShopCategoryController
                                                                  .to
                                                                  .categoryList[
                                                                      i]
                                                                  .text
                                                          : storedLanguage[
                                                                  'Withdraw'] ??
                                                              ShopCategoryController
                                                                  .to
                                                                  .categoryList[
                                                                      i]
                                                                  .text,
                                              style: t.bodySmall?.copyWith(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )),
                          ],
                        ),
                        VSpace(32.h),
                        Padding(
                          padding: Dimensions.kDefaultPadding,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 15.w, vertical: 15.h),
                                      decoration: BoxDecoration(
                                        color: AppColors.withdrawColor
                                            .withOpacity(.3),
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                        border: Border.all(
                                            color: AppColors.mainColor,
                                            width: .2),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            height: 42.h,
                                            width: 42.h,
                                            padding: EdgeInsets.all(11.h),
                                            decoration: BoxDecoration(
                                              color: AppColors.withdrawColor,
                                              borderRadius:
                                                  BorderRadius.circular(16.r),
                                            ),
                                            child: Image.asset(
                                              '$rootImageDir/wallet.png',
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                          VSpace(16.h),
                                          Text(
                                              '${dashboardCtrl.baseCurrencySymbol}${Helpers.numberFormatWithAsFixed2("", dashboardCtrl.walletBalance.toString())}',
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: t.bodyMedium?.copyWith(
                                                fontSize: 16.sp,
                                              )),
                                          Text(
                                              storedLanguage[
                                                      'Wallet Balance'] ??
                                                  'Wallet Balance',
                                              maxLines: 1,
                                              overflow: TextOverflow.fade,
                                              style: t.bodySmall?.copyWith(
                                                fontSize: 12.sp,
                                                color:
                                                    AppThemes.getBlack50Color(),
                                                fontWeight: FontWeight.w400,
                                              )),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (HiveHelp.read(Keys.topupModule) != null &&
                                      HiveHelp.read(Keys.topupModule) == 'on')
                                    HSpace(10.w),
                                  if (HiveHelp.read(Keys.topupModule) != null &&
                                      HiveHelp.read(Keys.topupModule) == 'on')
                                    Expanded(
                                      flex: 2,
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 15.w, vertical: 15.h),
                                        decoration: BoxDecoration(
                                          color: AppColors.topupColor
                                              .withOpacity(.3),
                                          borderRadius:
                                              BorderRadius.circular(12.r),
                                          border: Border.all(
                                              color: AppColors.mainColor,
                                              width: .2),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              height: 42.h,
                                              width: 42.h,
                                              padding: EdgeInsets.all(9.h),
                                              decoration: BoxDecoration(
                                                color: AppColors.topupColor,
                                                borderRadius:
                                                    BorderRadius.circular(16.r),
                                              ),
                                              child: Image.asset(
                                                '$rootImageDir/topup1.png',
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                            VSpace(16.h),
                                            Text('${dashboardCtrl.topup}',
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: t.bodyMedium?.copyWith(
                                                  fontSize: 16.sp,
                                                )),
                                            Text(
                                                storedLanguage['Topup Order'] ??
                                                    'Topup Order',
                                                maxLines: 1,
                                                overflow: TextOverflow.fade,
                                                style: t.bodySmall?.copyWith(
                                                  fontSize: 12.sp,
                                                  color: AppThemes
                                                      .getBlack50Color(),
                                                  fontWeight: FontWeight.w400,
                                                )),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              VSpace(25.h),
                              Row(
                                children: [
                                  if (HiveHelp.read(Keys.cardModule) != null &&
                                      HiveHelp.read(Keys.cardModule) == 'on')
                                    Expanded(
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 15.w, vertical: 19.h),
                                        decoration: BoxDecoration(
                                          color: AppColors.giftcardColor
                                              .withOpacity(.3),
                                          borderRadius:
                                              BorderRadius.circular(12.r),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              height: 43.h,
                                              width: 43.h,
                                              padding: EdgeInsets.all(11.h),
                                              decoration: BoxDecoration(
                                                color: AppColors.giftcardColor,
                                                borderRadius:
                                                    BorderRadius.circular(16.r),
                                                border: Border.all(
                                                    color: AppColors.mainColor,
                                                    width: .2),
                                              ),
                                              child: Image.asset(
                                                '$rootImageDir/gift1.png',
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                            HSpace(16.h),
                                            Flexible(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                      '${dashboardCtrl.giftCard}',
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: t.bodyMedium
                                                          ?.copyWith(
                                                        fontSize: 16.sp,
                                                      )),
                                                  Text(
                                                      storedLanguage[
                                                              'Card Order'] ??
                                                          'Card Order',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.fade,
                                                      style: t.bodySmall?.copyWith(
                                                          fontSize: 12.sp,
                                                          color: AppThemes
                                                              .getBlack50Color(),
                                                          fontWeight:
                                                              FontWeight.w400)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  if (HiveHelp.read(Keys.cardModule) != null &&
                                      HiveHelp.read(Keys.cardModule) == 'on')
                                    HSpace(10.w),
                                  Expanded(
                                    child: Container(
                                      padding: EdgeInsets.only(
                                          top: 19.h, bottom: 19.h, left: 15.w),
                                      decoration: BoxDecoration(
                                        color:
                                            AppColors.mainColor.withOpacity(.3),
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                        border: Border.all(
                                            color: AppColors.mainColor,
                                            width: .2),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            height: 43.h,
                                            width: 43.h,
                                            padding: EdgeInsets.all(11.h),
                                            decoration: BoxDecoration(
                                              color: AppColors.mainColor,
                                              borderRadius:
                                                  BorderRadius.circular(16.r),
                                            ),
                                            child: Image.asset(
                                              '$rootImageDir/support_ticket.png',
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                          HSpace(10.h),
                                          Flexible(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                    '${dashboardCtrl.supportTicket}',
                                                    maxLines: 2,
                                                    overflow: TextOverflow.fade,
                                                    style:
                                                        t.bodyMedium?.copyWith(
                                                      fontSize: 16.sp,
                                                    )),
                                                Text(
                                                    storedLanguage[
                                                            'Support Tickets'] ??
                                                        'Support Tickets',
                                                    maxLines: 1,
                                                    overflow: TextOverflow.fade,
                                                    style: t.bodySmall?.copyWith(
                                                        fontSize: 12.sp,
                                                        color: AppThemes
                                                            .getBlack50Color(),
                                                        fontWeight:
                                                            FontWeight.w400)),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              VSpace(25.h),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                      storedLanguage['Transaction'] ??
                                          'Transaction',
                                      style: t.bodyLarge?.copyWith(
                                        fontSize: 18.sp,
                                      )),
                                  InkWell(
                                    onTap: () {
                                      Get.to(() => TransactionScreen(
                                          isFromHomePage: true));
                                    },
                                    child: Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 10.h),
                                      child: Text(
                                          storedLanguage['See All'] ??
                                              'See All',
                                          style: t.displayMedium?.copyWith(
                                            fontSize: 16.sp,
                                            color: AppThemes.getBlack50Color(),
                                          )),
                                    ),
                                  ),
                                ],
                              ),
                              VSpace(17.h),
                              transactionCtrl.isLoading
                                  ? Helpers.appLoader()
                                  : transactionCtrl.transactionList.isEmpty
                                      ? Center(
                                          child: Container(
                                            height: 140.h,
                                            width: 140.h,
                                            child: Image.asset(
                                              Get.isDarkMode
                                                  ? "$rootImageDir/not_found_dark.png"
                                                  : "$rootImageDir/not_found.png",
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        )
                                      : ListView.builder(
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          shrinkWrap: true,
                                          itemCount: transactionCtrl
                                                      .transactionList.length >
                                                  10
                                              ? 10
                                              : transactionCtrl
                                                  .transactionList.length,
                                          itemBuilder: (context, i) {
                                            var clampedIndex = i.clamp(
                                                0,
                                                transactionCtrl
                                                    .transactionList.length);
                                            var data = transactionCtrl
                                                .transactionList[clampedIndex];
                                            return Padding(
                                              padding:
                                                  EdgeInsets.only(bottom: 12.h),
                                              child: InkWell(
                                                borderRadius:
                                                    BorderRadius.circular(16.r),
                                                onTap: () {
                                                  appDialog(
                                                      context: context,
                                                      title: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .end,
                                                        children: [
                                                          InkResponse(
                                                            onTap: () {
                                                              Get.back();
                                                            },
                                                            child: Container(
                                                              padding:
                                                                  EdgeInsets
                                                                      .all(7.h),
                                                              decoration:
                                                                  BoxDecoration(
                                                                color: AppThemes
                                                                    .getFillColor(),
                                                                shape: BoxShape
                                                                    .circle,
                                                              ),
                                                              child: Icon(
                                                                Icons.close,
                                                                size: 14.h,
                                                                color: Get
                                                                        .isDarkMode
                                                                    ? AppColors
                                                                        .whiteColor
                                                                    : AppColors
                                                                        .blackColor,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      content: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Image.asset(
                                                            "$rootImageDir/done.png",
                                                            height: 48.h,
                                                            width: 48.h,
                                                          ),
                                                          VSpace(12.h),
                                                          InkWell(
                                                            onTap: () {
                                                              ScaffoldMessenger
                                                                      .of(context)
                                                                  .removeCurrentSnackBar();
                                                              Clipboard.setData(
                                                                  new ClipboardData(
                                                                      text:
                                                                          "${data.transactionId ?? ''}"));

                                                              Helpers.showSnackBar(
                                                                  msg:
                                                                      "Copied Successfully",
                                                                  title:
                                                                      'Success',
                                                                  bgColor: AppColors
                                                                      .greenColor);
                                                            },
                                                            child: Container(
                                                              color: Colors
                                                                  .transparent,
                                                              child: Column(
                                                                children: [
                                                                  Text(
                                                                    storedLanguage[
                                                                            'Transaction ID'] ??
                                                                        "Transaction ID",
                                                                    style: t.bodyMedium?.copyWith(
                                                                        color: Get.isDarkMode
                                                                            ? AppColors.whiteColor
                                                                            : AppColors.blackColor.withOpacity(.5)),
                                                                  ),
                                                                  Center(
                                                                    child: Text(
                                                                      data.transactionId ??
                                                                          '',
                                                                      textAlign:
                                                                          TextAlign
                                                                              .center,
                                                                      style: t
                                                                          .bodySmall,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                          VSpace(12.h),
                                                          Text(
                                                            storedLanguage[
                                                                    'Amount'] ??
                                                                "Amount",
                                                            style: t.bodyMedium?.copyWith(
                                                                color: Get
                                                                        .isDarkMode
                                                                    ? AppColors
                                                                        .whiteColor
                                                                    : AppColors
                                                                        .blackColor
                                                                        .withOpacity(
                                                                            .5)),
                                                          ),
                                                          Text(
                                                            Helpers.numberFormatWithAsFixed2(
                                                                    "",
                                                                    data.amount
                                                                        .toString()) +
                                                                " ${data.currency}",
                                                            style: t.bodySmall,
                                                          ),
                                                          VSpace(12.h),
                                                          Text(
                                                            storedLanguage[
                                                                    'Remark'] ??
                                                                "Remark",
                                                            style: t.bodyMedium?.copyWith(
                                                                color: Get
                                                                        .isDarkMode
                                                                    ? AppColors
                                                                        .whiteColor
                                                                    : AppColors
                                                                        .blackColor
                                                                        .withOpacity(
                                                                            .5)),
                                                          ),
                                                          Text(
                                                            data.remarks ?? '',
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: t.bodySmall,
                                                          ),
                                                          VSpace(12.h),
                                                          Text(
                                                            storedLanguage[
                                                                    'Date and Time'] ??
                                                                "Date and Time",
                                                            style: t.bodyMedium?.copyWith(
                                                                color: Get
                                                                        .isDarkMode
                                                                    ? AppColors
                                                                        .whiteColor
                                                                    : AppColors
                                                                        .blackColor
                                                                        .withOpacity(
                                                                            .5)),
                                                          ),
                                                          Text(
                                                            DateFormat(
                                                                    'dd MMM yyyy hh:mm a')
                                                                .format(DateTime
                                                                    .parse(data
                                                                        .time)),
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: t.bodySmall,
                                                          ),
                                                          VSpace(12.h),
                                                        ],
                                                      ));
                                                },
                                                child: Container(
                                                  width: double.maxFinite,
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 16.w,
                                                      vertical: 14.h),
                                                  decoration: BoxDecoration(
                                                    color: AppThemes
                                                        .getFillColor(),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            16.r),
                                                    border: Border.all(
                                                        color:
                                                            AppColors.mainColor,
                                                        width: .2),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      Container(
                                                        width: 40.h,
                                                        height: 40.h,
                                                        padding: EdgeInsets.all(
                                                            10.h),
                                                        decoration:
                                                            BoxDecoration(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      12.r),
                                                          color: data.color ==
                                                                  'success'
                                                              ? AppColors
                                                                  .withdrawColor
                                                                  .withOpacity(
                                                                      .1)
                                                              : AppColors
                                                                  .giftcardColor
                                                                  .withOpacity(
                                                                      .1),
                                                        ),
                                                        child: Image.asset(
                                                          data.color ==
                                                                  'success'
                                                              ? "$rootImageDir/arrow_bottom.png"
                                                              : "$rootImageDir/arrow_top.png",
                                                          color: data.color ==
                                                                  'success'
                                                              ? AppColors
                                                                  .withdrawColor
                                                              : AppColors
                                                                  .giftcardColor,
                                                        ),
                                                      ),
                                                      HSpace(12.w),
                                                      Expanded(
                                                        flex: 10,
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            Text(
                                                              data.remarks,
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .fade,
                                                              style: t
                                                                  .bodyMedium
                                                                  ?.copyWith(
                                                                      fontSize:
                                                                          14.sp),
                                                            ),
                                                            VSpace(3.h),
                                                            Text(
                                                              DateFormat(
                                                                      'dd MMM yyyy hh:mm a')
                                                                  .format(DateTime
                                                                      .parse(data
                                                                          .time)),
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: t.bodySmall
                                                                  ?.copyWith(
                                                                fontSize: 14.sp,
                                                                color: AppThemes
                                                                    .getBlack50Color(),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      HSpace(3.w),
                                                      Flexible(
                                                        flex: 4,
                                                        child: Align(
                                                          alignment: Alignment
                                                              .centerRight,
                                                          child: Text(
                                                            "${data.color == 'success' ? '+' : '-'}${data.symbol}" +
                                                                Helpers.numberFormatWithAsFixed2(
                                                                    "",
                                                                    data.amount
                                                                        .toString()),
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: t.bodyMedium
                                                                ?.copyWith(
                                                              fontSize: 14.sp,
                                                              color: data.color ==
                                                                      'success'
                                                                  ? AppColors
                                                                      .withdrawColor
                                                                  : AppColors
                                                                      .giftcardColor,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            );
                                          }),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            });
          });
        });
      });
    });
  }

  Drawer buildDrawer(TextTheme t, storedLanguage) {
    return Drawer(
      child: Column(
        children: [
          GetBuilder<ProfileController>(builder: (_) {
            return SizedBox(
              width: double.maxFinite,
              height: 250.h,
              child: Column(
                children: [
                  VSpace(53.h),
                  Container(
                    height: 80.h,
                    width: 80.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.r),
                      color: AppColors.imageBgColor,
                      image: _.isLoading || _.userPhoto == ''
                          ? DecorationImage(
                              image: AssetImage(
                                "$rootImageDir/avatar.webp",
                              ),
                              fit: BoxFit.cover,
                            )
                          : DecorationImage(
                              image: CachedNetworkImageProvider(_.userPhoto),
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  VSpace(20.h),
                  Text(
                    _.isLoading ? "" : _.userName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodyLarge?.copyWith(
                      fontSize: 18.sp,
                    ),
                  ),
                  VSpace(5.h),
                  Text(
                    _.isLoading ? "" : _.userEmail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.displayMedium?.copyWith(
                        fontSize: 16.sp, color: AppThemes.getBlack50Color()),
                  )
                ],
              ),
            );
          }),
          Expanded(
            child: ListView.builder(
              itemCount: ShopCategoryController.to.drawerList.length,
              itemBuilder: (context, i) {
                if (ShopCategoryController.to.drawerList[i].text ==
                        'Sell Post' &&
                    HiveHelp.read(Keys.sellPostModule) != null &&
                    HiveHelp.read(Keys.sellPostModule) == 'on') {
                  return ExpansionTile(
                    shape: const RoundedRectangleBorder(),
                    childrenPadding: const EdgeInsets.all(0),
                    iconColor: AppThemes.getIconBlackColor(),
                    title: Row(
                      children: [
                        SizedBox(
                          width: 18.w,
                          height: 18.w,
                          child: Image.asset(
                            ShopCategoryController.to.drawerList[i].img,
                            color: AppThemes.getIconBlackColor(),
                            fit: BoxFit.cover,
                          ),
                        ),
                        HSpace(27.w),
                        Text(
                          storedLanguage['Sell Post'] ??
                              ShopCategoryController.to.drawerList[i].text,
                          style: t.bodyMedium?.copyWith(
                            fontSize: 16.sp,
                          ),
                        ),
                      ],
                    ),
                    trailing: isCollapsed
                        ? const Icon(Icons.arrow_drop_up)
                        : const Icon(Icons.arrow_drop_down),
                    onExpansionChanged: (v) {
                      Get.toNamed(RoutesName.sellsCategoryScreen);
                    },
                    // children: ShopCategoryController.to.MySalesSubCategoryList
                    //     .map(
                    //       (e) => SizedBox(
                    //         height: 40,
                    //         child: ListTile(
                    //           onTap: () {
                    //             if (e == 'Create Post') {
                    //               Get.toNamed(RoutesName.createPostScreen);
                    //             } else if (e == 'Sales List') {
                    //               Get.toNamed(RoutesName.salesListScreen);
                    //             } else if (e == 'Order List') {
                    //               Get.toNamed(RoutesName.OrderListScreen);
                    //             } else {
                    //               Get.toNamed(
                    //                   RoutesName.conversationListScreen);
                    //             }
                    //           },
                    //           contentPadding: EdgeInsets.only(left: 65.w),
                    //           title: Text(
                    //             e == "Create Post"
                    //                 ? storedLanguage['Create Post'] ?? e
                    //                 : e == "Sales List"
                    //                     ? storedLanguage['Sales List'] ?? e
                    //                     : e == "Order List"
                    //                         ? storedLanguage['Order List'] ?? e
                    //                         : storedLanguage['Offer List'] ?? e,
                    //             style: t.bodySmall?.copyWith(
                    //                 fontSize: 14.sp,
                    //                 color: Get.isDarkMode
                    //                     ? AppColors.whiteColor
                    //                     : AppColors.blackColor),
                    //           ),
                    //         ),
                    //       ),
                    //     )
                    //     .toList(),
                  );
                } else if (ShopCategoryController.to.drawerList[i].text ==
                    'My Orders') {
                  return ExpansionTile(
                    shape: const RoundedRectangleBorder(),
                    childrenPadding: const EdgeInsets.all(0),
                    iconColor: AppThemes.getIconBlackColor(),
                    title: Row(
                      children: [
                        SizedBox(
                          width: 18.w,
                          height: 18.w,
                          child: Image.asset(
                            ShopCategoryController.to.drawerList[i].img,
                            color: AppThemes.getIconBlackColor(),
                            fit: BoxFit.cover,
                          ),
                        ),
                        HSpace(27.w),
                        Text(
                          storedLanguage['My Orders'] ??
                              ShopCategoryController.to.drawerList[i].text,
                          style: t.bodyMedium?.copyWith(
                            fontSize: 16.sp,
                          ),
                        ),
                      ],
                    ),
                    trailing: isCollapsed
                        ? const Icon(Icons.arrow_drop_up)
                        : const Icon(Icons.arrow_drop_down),
                    onExpansionChanged: (v) {
                      setState(() {
                        isCollapsed = v;
                      });
                    },
                    children: ShopCategoryController.to.MyOrdersSubCategoryList
                        .map(
                          (e) => SizedBox(
                            height: 40,
                            child: ListTile(
                              onTap: () {
                                if (e == 'Topup Order') {
                                  Get.toNamed(RoutesName.topupOrderScreen);
                                } else if (e == 'Card Order') {
                                  Get.toNamed(RoutesName.cardOrderScreen);
                                }
                              },
                              contentPadding: EdgeInsets.only(left: 65.w),
                              title: Text(
                                e == "Topup Order"
                                    ? storedLanguage['Topup Order'] ?? e
                                    : e == "Card Order"
                                        ? storedLanguage['Card Order'] ?? e
                                        : storedLanguage['My Offer'] ?? e,
                                style: t.bodySmall?.copyWith(
                                    fontSize: 16.sp,
                                    color: Get.isDarkMode
                                        ? AppColors.whiteColor
                                        : AppColors.blackColor),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  );
                } else {
                  return ListTile(
                    onTap: () {
                      if (ShopCategoryController.to.drawerList[i].text ==
                          'Buy ID') {
                        Navigator.pop(context);
                        Get.toNamed(RoutesName.idBuyScreen);
                      } else if (ShopCategoryController.to.drawerList[i].text ==
                          'Payment Log') {
                        Navigator.pop(context);
                        Get.toNamed(RoutesName.paymenmtLogScreen);
                      } else if (ShopCategoryController.to.drawerList[i].text ==
                          'Withdraw Log') {
                        Navigator.pop(context);
                        Get.toNamed(RoutesName.withdrawLogScreen);
                      } else if (ShopCategoryController.to.drawerList[i].text ==
                          'Support Ticket') {
                        Navigator.pop(context);
                        Get.toNamed(RoutesName.supportTicketListScreen);
                      } else if (ShopCategoryController.to.drawerList[i].text ==
                          'Api Key') {
                        Navigator.pop(context);
                        Get.toNamed(RoutesName.apiKeyScreen);
                      }
                    },
                    leading: SizedBox(
                      width: 18.w,
                      height: 18.w,
                      child: Image.asset(
                        ShopCategoryController.to.drawerList[i].img,
                        color: AppThemes.getIconBlackColor(),
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(
                      ShopCategoryController.to.drawerList[i].text == "Buy ID"
                          ? storedLanguage['Buy ID'] ??
                              ShopCategoryController.to.drawerList[i].text
                          : ShopCategoryController.to.drawerList[i].text ==
                                  "Payment Log"
                              ? storedLanguage['Payment Log'] ??
                                  ShopCategoryController.to.drawerList[i].text
                              : ShopCategoryController.to.drawerList[i].text ==
                                      "Withdraw Log"
                                  ? storedLanguage['Withdraw Log'] ??
                                      ShopCategoryController
                                          .to.drawerList[i].text
                                  : storedLanguage['Support Ticket'] ??
                                      ShopCategoryController
                                          .to.drawerList[i].text,
                      style: t.bodyMedium?.copyWith(
                        fontSize: 16.sp,
                      ),
                    ),
                  );
                }
              },
            ),
          )
        ],
      ),
    );
  }

  CustomAppBar buildAppbar(ProfileController profileCtrl) {
    return CustomAppBar(
      toolberHeight: 100.h,
      prefferSized: 100.h,
      isTitleMarginTop: true,
      leading: IconButton(
          padding: EdgeInsets.only(top: Platform.isIOS ? 40.h : 20.h),
          onPressed: () {
            scaffoldKey.currentState?.openDrawer();
          },
          icon: Image.asset(
            "$rootImageDir/menu.png",
            height: 26.h,
            width: 26.h,
            color: AppThemes.getIconBlackColor(),
            fit: BoxFit.fitHeight,
          )),
      title: "",
      actions: [
        InkResponse(
          onTap: () {
            Get.to(() => ProfileSettingScreen(isFromHomePage: true));
          },
          child: Container(
            height: 38.h,
            width: 38.h,
            margin: EdgeInsets.only(top: Platform.isIOS ? 40.h : 20.h),
            decoration: BoxDecoration(
              color: AppColors.imageBgColor,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.mainColor, width: .2),
              image: profileCtrl.isLoading || profileCtrl.userPhoto == ''
                  ? DecorationImage(
                      image: AssetImage(
                        "$rootImageDir/avatar.webp",
                      ),
                      fit: BoxFit.cover,
                    )
                  : DecorationImage(
                      image: CachedNetworkImageProvider(profileCtrl.userPhoto),
                      fit: BoxFit.cover,
                    ),
            ),
          ),
        ),
        HSpace(10.w),
        Stack(
          children: [
            IconButton(
                onPressed: () {
                  Get.put(PushNotificationController()).isNotiSeen();
                },
                padding: EdgeInsets.only(top: Platform.isIOS ? 40.h : 20.h),
                icon: Image.asset(
                  "$rootImageDir/notification.png",
                  height: 28.h,
                  width: 28.h,
                  color: AppThemes.getIconBlackColor(),
                  fit: BoxFit.fitHeight,
                )),
            Obx(() => Positioned(
                top: Platform.isIOS ? 39.h : 23.h,
                right: 17.w,
                child: CircleAvatar(
                  radius: 6.r,
                  backgroundColor:
                      Get.put(PushNotificationController()).isSeen.value ==
                              false
                          ? AppColors.redColor
                          : Colors.transparent,
                ))),
          ],
        ),
        HSpace(20.w),
      ],
    );
  }
}
