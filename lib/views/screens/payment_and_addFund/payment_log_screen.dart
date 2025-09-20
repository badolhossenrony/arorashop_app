import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/controllers/payment_log_controller.dart';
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

class PaymenmtLogScreen extends StatelessWidget {
  const PaymenmtLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    TextTheme t = Theme.of(context).textTheme;
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<PaymentLogController>(builder: (paymentLogCtrl) {
      return Scaffold(
        appBar: CustomAppBar(
          title: storedLanguage['Payment Log'] ?? "Payment Log",
          actions: [
            InkResponse(
              onTap: () {
                searchDialog(
                    context: context,
                    transaction: paymentLogCtrl.transactionIdEditingCtrlr,
                    remark: paymentLogCtrl.remarkEditingCtrlr,
                    hintext: storedLanguage['Status'] ?? 'Status',
                    date: paymentLogCtrl.dateTimeEditingCtrlr,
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
                                    foregroundColor: AppColors
                                        .mainColor, // button text color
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
                          paymentLogCtrl.dateTimeEditingCtrlr.text =
                              DateFormat('yyyy-MM-dd').format(value);
                        }
                      });
                    },
                    onRemarkChanged: (v) {
                      if (v.toLowerCase().contains('successful')) {
                        paymentLogCtrl.status = "1";
                      } else if (v.toLowerCase().contains('pending')) {
                        paymentLogCtrl.status = "2";
                      } else if (v.toLowerCase().contains('reject') ||
                          v.toLowerCase().contains('rejected')) {
                        paymentLogCtrl.status = "3";
                      } else {
                        paymentLogCtrl.status = "";
                      }

                      paymentLogCtrl.update();
                    },
                    onSearchPressed: () async {
                      paymentLogCtrl.resetDataAfterSearching();
                      Get.back();
                      await paymentLogCtrl
                          .getPaymentLogList(
                        page: 1,
                        transaction_id:
                            paymentLogCtrl.transactionIdEditingCtrlr.text,
                        status: paymentLogCtrl.status,
                        date: paymentLogCtrl.dateTimeEditingCtrlr.text,
                      )
                          .then((value) {
                        paymentLogCtrl.dateTimeEditingCtrlr.clear();
                        paymentLogCtrl.remarkEditingCtrlr.clear();
                        paymentLogCtrl.transactionIdEditingCtrlr.clear();
                      });
                    });
              },
              child: Container(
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
              ),
            ),
            HSpace(20.w),
          ],
        ),
        body: RefreshIndicator(
          color: AppColors.mainColor,
          triggerMode: RefreshIndicatorTriggerMode.onEdge,
          onRefresh: () async {
            paymentLogCtrl.resetDataAfterSearching(
                isFromOnRefreshIndicator: true);
            await paymentLogCtrl.getPaymentLogList(
                page: 1, transaction_id: '', status: '', date: '');
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            controller: paymentLogCtrl.scrollController,
            child: Padding(
              padding: Dimensions.kDefaultPadding,
              child: Column(
                children: [
                  VSpace(20.h),
                  paymentLogCtrl.isLoading
                      ? Helpers.appLoader()
                      : paymentLogCtrl.paymentLogList.isEmpty
                          ? Helpers.notFound()
                          : ListView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: paymentLogCtrl.paymentLogList.length,
                              itemBuilder: (context, i) {
                                var data = paymentLogCtrl.paymentLogList[i];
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
                                              Text(
                                                data.gateway ?? '',
                                                style: t.bodyLarge
                                                    ?.copyWith(fontSize: 22.sp),
                                              ),
                                              VSpace(22.h),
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
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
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
                                                      Text(
                                                        data.transactionId ??
                                                            '',
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: t.bodySmall,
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
                                              color: checkStatusBorderColor(
                                                      data.status)
                                                  .withOpacity(.1),
                                              border: Border.all(
                                                  color: checkStatusBorderColor(
                                                      data.status),
                                                  width: .2),
                                            ),
                                            child: Image.asset(
                                              checkStatusIcon(data.status),
                                              color:
                                                  checkStatusColor(data.status),
                                            ),
                                          ),
                                          HSpace(12.w),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  data.gateway ?? '',
                                                  maxLines: 1,
                                                  overflow: TextOverflow.fade,
                                                  style: t.bodyMedium,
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
                                                      fontSize: 13.sp,
                                                      color: AppThemes
                                                          .getBlack50Color()),
                                                ),
                                              ],
                                            ),
                                          ),
                                          HSpace(3.w),
                                          Expanded(
                                            child: Align(
                                              alignment: Alignment.centerRight,
                                              child: Text(
                                                "${Helpers.numberFormatWithAsFixed2("", data.amount.toString())} ${data.currency}",
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: t.bodyMedium?.copyWith(
                                                    fontSize: 14.sp,
                                                    color: checkStatusColor(
                                                        data.status)),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }),
                  if (paymentLogCtrl.isLoadMore == true)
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

  checkStatusColor(dynamic status) {
    if (status == "Successful") {
      return AppColors.greenColor;
    } else if (status == "Pending") {
      return AppColors.pendingColor;
    } else {
      return AppColors.redColor;
    }
  }

  checkStatusBorderColor(dynamic status) {
    if (status == "Successful") {
      return AppColors.greenColor;
    } else if (status == "Pending") {
      return AppColors.pendingColor;
    } else {
      return AppColors.redColor;
    }
  }

  checkStatusIcon(dynamic status) {
    if (status == "Successful") {
      return "$rootImageDir/approved.png";
    } else if (status == "Pending") {
      return "$rootImageDir/pending.png";
    } else {
      return "$rootImageDir/rejected.png";
    }
  }
}
