import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/config/dimensions.dart';
import 'package:gamers_arena/themes/themes.dart';
import 'package:gamers_arena/utils/app_constants.dart';
import 'package:gamers_arena/views/widgets/custom_appbar.dart';
import 'package:gamers_arena/views/widgets/text_theme_extension.dart';
import 'package:intl/intl.dart';
import '../../../config/app_colors.dart';
import '../../../controllers/edit_post_controller.dart';
import '../../../controllers/sellPost_list_controller.dart';
import '../../../routes/page_index.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/search_dialog.dart';
import '../../widgets/spacing.dart';

class SalesListScreen extends StatelessWidget {
  const SalesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<SellPostListController>(builder: (sellPostCtrl) {
      return GestureDetector(
        onTap: () => Helpers.hideKeyboard(),
        child: Scaffold(
          appBar: CustomAppBar(
            title: storedLanguage['Sell Post'] ?? 'Sell Post',
          ),
          body: Padding(
            padding: Dimensions.kDefaultPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VSpace(20.h),
                CustomTextField(
                    height: 45.h,
                    isPrefixIcon: true,
                    isSuffixIcon: true,
                    isSuffixBgColor: true,
                    prefixIcon: 'search',
                    suffixIcon: 'filter',
                    onSuffixPressed: () {
                      searchDialog(
                          context: context,
                          isTransactionField: false,
                          isRemarkField: false,
                          date: sellPostCtrl.dateTimeEditingCtrlr,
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
                              lastDate:
                                  DateTime(DateTime.now().year.toInt() + 1),
                            ).then((value) {
                              if (value != null) {
                                print(value.toUtc());
                                sellPostCtrl.dateTimeEditingCtrlr.text =
                                    DateFormat('yyyy-MM-dd').format(value);
                              }
                            });
                          },
                          onSearchPressed: () async {
                            sellPostCtrl.resetDataAfterSearching();
                            Get.back();
                            await sellPostCtrl
                                .getIdPurchaseList(
                              page: 1,
                              date: sellPostCtrl.dateTimeEditingCtrlr.text,
                            )
                                .then((value) {
                              sellPostCtrl.dateTimeEditingCtrlr.clear();
                            });
                          });
                    },
                    hintext:
                        storedLanguage['Search articles'] ?? 'Search articles',
                    onChanged: (v) {
                      sellPostCtrl.querytitle(v);
                    },
                    controller: sellPostCtrl.titleEditingCtrlr),
                VSpace(26.h),
                sellPostCtrl.isLoading
                    ? Helpers.appLoader()
                    : Expanded(
                        child: RefreshIndicator(
                        triggerMode: RefreshIndicatorTriggerMode.onEdge,
                        onRefresh: () async {
                          sellPostCtrl.resetDataAfterSearching(
                              isFromOnRefreshIndicator: true);
                          await sellPostCtrl.getIdPurchaseList(
                              page: 1, date: '');
                        },
                        child: ListView.builder(
                            itemCount: sellPostCtrl.isSearching
                                ? sellPostCtrl.searchedSellPostList.isEmpty
                                    ? 1
                                    : sellPostCtrl.searchedSellPostList.length
                                : sellPostCtrl.sellPostList.isEmpty
                                    ? 1
                                    : sellPostCtrl.sellPostList.length,
                            physics: const AlwaysScrollableScrollPhysics(),
                            controller: sellPostCtrl.scrollController,
                            itemBuilder: (context, i) {
                              if (sellPostCtrl.isSearching == false &&
                                  sellPostCtrl.sellPostList.isEmpty) {
                                return Helpers.notFound();
                              } else if (sellPostCtrl.isSearching == true &&
                                  sellPostCtrl.searchedSellPostList.isEmpty) {
                                return Helpers.notFound();
                              }
                              var data = sellPostCtrl.isSearching
                                  ? sellPostCtrl.searchedSellPostList[i]
                                  : sellPostCtrl.sellPostList[i];
                              return Material(
                                color: Colors.transparent,
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: 12.h),
                                  child: InkWell(
                                    onTap: () {
                                      EditPostController.to
                                          .getEditPost(id: data.id.toString());
                                      Get.to(() => SalesPostDetailsScreen(
                                          id: data.id.toString()));
                                    },
                                    borderRadius: BorderRadius.circular(18.r),
                                    child: Ink(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 18.h, horizontal: 16.w),
                                      decoration: BoxDecoration(
                                        color: AppThemes.getFillColor(),
                                        borderRadius:
                                            BorderRadius.circular(18.r),
                                        border: Border.all(
                                            color: AppColors.mainColor,
                                            width: .1),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 50.h,
                                            height: 50.h,
                                            padding: EdgeInsets.all(12.h),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(12.r),
                                              color:
                                                  checkStatusColor(data.status)
                                                      .withOpacity(.1),
                                              border: Border.all(
                                                  color: checkStatusColor(
                                                      data.status),
                                                  width: .2),
                                            ),
                                            child: Image.asset(
                                              checkStatusIcon(data.status),
                                              color:
                                                  checkStatusColor(data.status),
                                            ),
                                          ),
                                          HSpace(16.w),
                                          Flexible(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Flexible(
                                                      child: Text(data.title,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: context
                                                              .t.bodyLarge),
                                                    ),
                                                    HSpace(5.w),
                                                    data.paymentStatus ==
                                                            "unsold"
                                                        ? const SizedBox()
                                                        : Container(
                                                            padding: EdgeInsets
                                                                .symmetric(
                                                                    vertical:
                                                                        2.h,
                                                                    horizontal:
                                                                        8.w),
                                                            decoration:
                                                                BoxDecoration(
                                                              color: AppColors
                                                                  .topupColor,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          6.r),
                                                            ),
                                                            child: Text(
                                                              'Sold',
                                                              style: context
                                                                  .t.bodySmall
                                                                  ?.copyWith(
                                                                      color: AppColors
                                                                          .whiteColor),
                                                            ),
                                                          ),
                                                  ],
                                                ),
                                                VSpace(3.h),
                                                Row(
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                          data.category
                                                              .toString(),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: context
                                                              .t.bodySmall
                                                              ?.copyWith(
                                                                  color: Get
                                                                          .isDarkMode
                                                                      ? AppColors
                                                                          .black20
                                                                      : AppColors
                                                                          .black80)),
                                                    ),
                                                    Text('  •  ',
                                                        style: context
                                                            .t.bodySmall),
                                                    Text(
                                                        '${data.symbol}${Helpers.numberFormatWithAsFixed2("", data.price.toString())}',
                                                        style: context
                                                            .t.bodyLarge),
                                                  ],
                                                ),
                                                VSpace(5.h),
                                                Row(
                                                  children: [
                                                    Text(
                                                        DateFormat(
                                                                'dd MMM yyyy hh:mm a')
                                                            .format(DateTime
                                                                .parse(data
                                                                    .dateTime)),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: context
                                                            .t.bodySmall
                                                            ?.copyWith(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w300,
                                                                color: Get
                                                                        .isDarkMode
                                                                    ? AppColors
                                                                        .black20
                                                                    : AppColors
                                                                        .black50)),
                                                    HSpace(8.w),
                                                    if (data.status !=
                                                        "Approved")
                                                      Container(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical: 2.h,
                                                                horizontal:
                                                                    4.w),
                                                        decoration:
                                                            BoxDecoration(
                                                          color:
                                                              checkStatusColor(
                                                                  data.status),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      6.r),
                                                        ),
                                                        child: Text(
                                                          data.status ==
                                                                  "Re Submission"
                                                              ? "Re-submit"
                                                              : data.status
                                                                  .toString(),
                                                          style: context
                                                              .t.bodySmall
                                                              ?.copyWith(
                                                                  fontSize:
                                                                      12.sp,
                                                                  color: AppColors
                                                                      .whiteColor),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          PopupMenuButton<int>(
                                            onSelected: (int value) {
                                              sellPostCtrl.deleteSellPostList(
                                                  id: data.id.toString());
                                            },
                                            itemBuilder:
                                                (BuildContext context) =>
                                                    <PopupMenuEntry<int>>[
                                              PopupMenuItem<int>(
                                                value: 1,
                                                child: Text('Delete',
                                                    style: context
                                                        .t.displayMedium),
                                              ),

                                              // Add more PopupMenuItems if needed
                                            ],
                                            child: Icon(Icons.more_vert,
                                                size: 24.h),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                      )),
                if (sellPostCtrl.isLoadMore == true)
                  Padding(
                      padding: EdgeInsets.only(top: 10.h, bottom: 20.h),
                      child: Helpers.appLoader()),
              ],
            ),
          ),
        ),
      );
    });
  }

  checkStatusIcon(dynamic status) {
    if (status == "Approved") {
      return "$rootImageDir/approved.png";
    } else if (status == "Pending") {
      return "$rootImageDir/pending.png";
    } else if (status == "Soft Rejected") {
      return "$rootImageDir/rejected.png";
    } else if (status == "Hard Rejected" || status == "Hard Rejected") {
      return "$rootImageDir/hard_rejected.png";
    } else if (status == "Hold" || status == "Hold") {
      return "$rootImageDir/hold.png";
    } else {
      return "$rootImageDir/resubmit.png";
    }
  }

  checkStatusColor(dynamic status) {
    if (status == "Approved") {
      return AppColors.greenColor;
    } else if (status == "Pending") {
      return AppColors.pendingColor;
    } else if (status == "Soft Rejected" || status == "Hard Rejected") {
      return AppColors.redColor;
    } else if (status == "Hold" || status == "Hold") {
      return AppColors.giftcardColor;
    } else {
      return AppColors.mainColor;
    }
  }
}
