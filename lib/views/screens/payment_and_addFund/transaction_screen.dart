import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/controllers/transaction_controller.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../config/app_colors.dart';
import '../../../config/dimensions.dart';
import '../../../themes/themes.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/appDialog.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/search_dialog.dart';
import '../../widgets/spacing.dart';

class TransactionScreen extends StatelessWidget {
  final bool? isFromHomePage;
  const TransactionScreen({super.key, this.isFromHomePage = false});

  @override
  Widget build(BuildContext context) {
    TextTheme t = Theme.of(context).textTheme;
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<TransactionController>(builder: (transactionCtrl) {
      return Scaffold(
        appBar: buildAppbar(
            storedLanguage, context, transactionCtrl, isFromHomePage),
        body: RefreshIndicator(
          triggerMode: RefreshIndicatorTriggerMode.onEdge,
          color: AppColors.mainColor,
          onRefresh: () async {
            transactionCtrl.resetDataAfterSearching(
                isFromOnRefreshIndicator: true);
            await transactionCtrl.getTransactionList(
                page: 1, transaction_id: '', remark: '', date: '');
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            controller: transactionCtrl.scrollController,
            child: Padding(
              padding: Dimensions.kDefaultPadding,
              child: Column(
                children: [
                  VSpace(20.h),
                  transactionCtrl.isLoading
                      ? Helpers.appLoader()
                      : transactionCtrl.transactionList.isEmpty
                          ? Helpers.notFound()
                          : ListView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: transactionCtrl.transactionList.length,
                              itemBuilder: (context, i) {
                                var data = transactionCtrl.transactionList[i];
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 12.h),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16.r),
                                    onTap: () {
                                      appDialog(
                                          context: context,
                                          title: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              InkResponse(
                                                onTap: () {
                                                  Get.back();
                                                },
                                                child: Container(
                                                  padding: EdgeInsets.all(7.h),
                                                  decoration: BoxDecoration(
                                                    color: AppThemes
                                                        .getFillColor(),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Icon(
                                                    Icons.close,
                                                    size: 14.h,
                                                    color: Get.isDarkMode
                                                        ? AppColors.whiteColor
                                                        : AppColors.blackColor,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          content: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Image.asset(
                                                "$rootImageDir/done.png",
                                                height: 48.h,
                                                width: 48.h,
                                              ),
                                              VSpace(12.h),
                                              InkWell(
                                                onTap: () {
                                                  ScaffoldMessenger.of(context)
                                                      .removeCurrentSnackBar();
                                                  Clipboard.setData(
                                                      new ClipboardData(
                                                          text:
                                                              "${data.transactionId ?? ''}"));

                                                  Helpers.showSnackBar(
                                                      msg:
                                                          "Copied Successfully",
                                                      title: 'Success',
                                                      bgColor:
                                                          AppColors.greenColor);
                                                },
                                                child: Container(
                                                  color: Colors.transparent,
                                                  child: Column(
                                                    children: [
                                                      Text(
                                                        storedLanguage[
                                                                'Transaction ID'] ??
                                                            "Transaction ID",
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
                                                      Center(
                                                        child: Text(
                                                          data.transactionId ??
                                                              '',
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: t.bodySmall,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              VSpace(12.h),
                                              Text(
                                                storedLanguage['Amount'] ??
                                                    "Amount",
                                                style: t.bodyMedium?.copyWith(
                                                    color: Get.isDarkMode
                                                        ? AppColors.whiteColor
                                                        : AppColors.blackColor
                                                            .withOpacity(.5)),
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
                                                storedLanguage['Remark'] ??
                                                    "Remark",
                                                style: t.bodyMedium?.copyWith(
                                                    color: Get.isDarkMode
                                                        ? AppColors.whiteColor
                                                        : AppColors.blackColor
                                                            .withOpacity(.5)),
                                              ),
                                              Text(
                                                data.remarks ?? '',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: t.bodySmall,
                                              ),
                                              VSpace(12.h),
                                              Text(
                                                storedLanguage[
                                                        'Date and Time'] ??
                                                    "Date and Time",
                                                style: t.bodyMedium?.copyWith(
                                                    color: Get.isDarkMode
                                                        ? AppColors.whiteColor
                                                        : AppColors.blackColor
                                                            .withOpacity(.5)),
                                              ),
                                              Text(
                                                DateFormat(
                                                        'dd MMM yyyy hh:mm a')
                                                    .format(DateTime.parse(
                                                        data.time)),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: t.bodySmall,
                                              ),
                                              VSpace(12.h),
                                            ],
                                          ));
                                    },
                                    child: Ink(
                                      width: double.maxFinite,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 16.w, vertical: 14.h),
                                      decoration: BoxDecoration(
                                        color: AppThemes.getFillColor(),
                                        borderRadius:
                                            BorderRadius.circular(16.r),
                                        border: Border.all(
                                            color: AppColors.mainColor,
                                            width: .2),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 40.h,
                                            height: 40.h,
                                            padding: EdgeInsets.all(10.h),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(12.r),
                                              color: data.color == 'success'
                                                  ? AppColors.withdrawColor
                                                      .withOpacity(.1)
                                                  : AppColors.giftcardColor
                                                      .withOpacity(.1),
                                            ),
                                            child: Image.asset(
                                              data.color == 'success'
                                                  ? "$rootImageDir/arrow_bottom.png"
                                                  : "$rootImageDir/arrow_top.png",
                                              color: data.color == 'success'
                                                  ? AppColors.withdrawColor
                                                  : AppColors.giftcardColor,
                                            ),
                                          ),
                                          HSpace(12.w),
                                          Expanded(
                                            flex: 10,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  data.remarks,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.fade,
                                                  style: t.bodyMedium?.copyWith(
                                                      fontSize: 14.sp),
                                                ),
                                                VSpace(3.h),
                                                Text(
                                                  DateFormat(
                                                          'dd MMM yyyy hh:mm a')
                                                      .format(DateTime.parse(
                                                          data.time)),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: t.bodySmall?.copyWith(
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
                                              alignment: Alignment.centerRight,
                                              child: Text(
                                                "${data.color == 'success' ? '+' : '-'}${data.symbol}" +
                                                    Helpers
                                                        .numberFormatWithAsFixed2(
                                                            "",
                                                            data.amount
                                                                .toString()),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: t.bodyMedium?.copyWith(
                                                  fontSize: 14.sp,
                                                  color: data.color == 'success'
                                                      ? AppColors.withdrawColor
                                                      : AppColors.giftcardColor,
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
                  if (transactionCtrl.isLoadMore == true)
                    Padding(
                        padding: EdgeInsets.only(top: 10.h, bottom: 20.h),
                        child: Helpers.appLoader()),
                  VSpace(20.h),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  CustomAppBar buildAppbar(storedLanguage, BuildContext context,
      TransactionController transactionCtrl, isFromHomePage) {
    return CustomAppBar(
      title: storedLanguage['Transaction'] ?? "Transaction",
      // toolberHeight: 100.h,
      // prefferSized: 100.h,
      leading: isFromHomePage == true
          ? IconButton(
              onPressed: () {
                Get.back();
              },
              icon: Container(
                width: 34.h,
                height: 34.h,
                padding: EdgeInsets.all(10.5.h),
                decoration: BoxDecoration(
                  color:
                      Get.isDarkMode ? AppColors.darkBgColor : AppColors.black5,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: AppColors.mainColor, width: .2),
                ),
                child: Image.asset(
                  "$rootImageDir/back.png",
                  height: 24.h,
                  color: Get.isDarkMode
                      ? AppColors.whiteColor
                      : AppColors.blackColor,
                ),
              ))
          : const SizedBox(),
      actions: [
        IconButton(
            onPressed: () {
              searchDialog(
                  context: context,
                  transaction: transactionCtrl.transactionIdEditingCtrlr,
                  remark: transactionCtrl.remarkEditingCtrlr,
                  date: transactionCtrl.dateTimeEditingCtrlr,
                  onDatePressed: () async {
                    /// SHOW DATE PICKER
                    await showDatePicker(
                      context: context,
                      builder: (context, child) {
                        return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: ColorScheme.dark(
                                surface: Get.isDarkMode
                                    ? AppColors.black80
                                    : AppColors.black60,
                                onPrimary: AppColors.whiteColor,
                              ),
                              textButtonTheme: TextButtonThemeData(
                                style: TextButton.styleFrom(
                                  foregroundColor:
                                      AppColors.mainColor, // button text color
                                ),
                              ),
                            ),
                            child: child!);
                      },
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(DateTime.now().year.toInt() + 1),
                    ).then((value) {
                      if (value != null) {
                        print(value.toUtc());
                        transactionCtrl.dateTimeEditingCtrlr.text =
                            DateFormat('yyyy-MM-dd').format(value);
                      }
                    });
                  },
                  onSearchPressed: () async {
                    transactionCtrl.resetDataAfterSearching();

                    Get.back();
                    await transactionCtrl
                        .getTransactionList(
                      page: 1,
                      transaction_id:
                          transactionCtrl.transactionIdEditingCtrlr.text,
                      remark: transactionCtrl.remarkEditingCtrlr.text,
                      date: transactionCtrl.dateTimeEditingCtrlr.text,
                    )
                        .then((value) {
                      transactionCtrl.dateTimeEditingCtrlr.clear();
                    });
                  });
            },
            icon: Container(
              width: 34.h,
              height: 34.h,
              padding: EdgeInsets.all(10.5.h),
              decoration: BoxDecoration(
                color:
                    Get.isDarkMode ? AppColors.darkBgColor : AppColors.black5,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColors.mainColor, width: .2),
              ),
              child: Image.asset(
                "$rootImageDir/filter_3.png",
                height: 32.h,
                width: 32.h,
                color: Get.isDarkMode
                    ? AppColors.whiteColor
                    : AppColors.blackColor,
                fit: BoxFit.fitHeight,
              ),
            )),
        HSpace(20.w),
      ],
    );
  }
}
