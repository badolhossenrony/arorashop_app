import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/views/screens/my_orders/topup_order_details_screen.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../config/app_colors.dart';
import '../../../config/dimensions.dart';
import '../../../controllers/topup_order_controller.dart';
import '../../../themes/themes.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/spacing.dart';

class TopupOrderScreen extends StatelessWidget {
  const TopupOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    TextTheme t = Theme.of(context).textTheme;
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<TopupOrderController>(builder: (_) {
      return Scaffold(
        backgroundColor:
            Get.isDarkMode ? AppColors.darkBgColor : Colors.grey.shade100,
        appBar: buildAppbar(storedLanguage, context, _),
        body: RefreshIndicator(
          color: AppColors.mainColor,
          triggerMode: RefreshIndicatorTriggerMode.onEdge,
          onRefresh: () async {
            _.resetDataAfterSearching(isFromOnRefreshIndicator: true);
            await _.getTopupOrderList(page: 1);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            controller: _.scrollController,
            child: Padding(
              padding: Dimensions.kDefaultPadding / 1.1,
              child: Column(
                children: [
                  VSpace(60.h),
                  _.isLoading
                      ? Helpers.appLoader()
                      : _.topupOrderList.isEmpty
                          ? Helpers.notFound()
                          : ListView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: _.topupOrderList.length,
                              itemBuilder: (context, i) {
                                var data = _.topupOrderList[i];
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 24.h),
                                  child: InkWell(
                                    onTap: () {
                                      Get.to(() => TopupOrderDetailsScreen(
                                            orderDetails:
                                                data.orderDetails ?? [],
                                            price: data.amount.toString(),
                                            status: data.status ?? "",
                                          ));
                                    },
                                    borderRadius: BorderRadius.circular(16.r),
                                    child: Ink(
                                      width: double.infinity,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 16.w, vertical: 16.h),
                                      decoration: BoxDecoration(
                                        color: AppThemes.getDarkCardColor(),
                                        borderRadius:
                                            BorderRadius.circular(16.r),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                height: 58.h,
                                                width: 58.h,
                                                decoration: BoxDecoration(
                                                    color:
                                                        AppColors.imageBgColor,
                                                    borderRadius: Dimensions
                                                            .kBorderRadius /
                                                        2.2,
                                                    image: data.orderDetails !=
                                                                null &&
                                                            data.orderDetails!
                                                                .isNotEmpty
                                                        ? DecorationImage(
                                                            image:
                                                                CachedNetworkImageProvider(
                                                              data.orderDetails![0]
                                                                      .image ??
                                                                  "",
                                                            ),
                                                            fit: BoxFit.cover,
                                                          )
                                                        : DecorationImage(
                                                            image: AssetImage(
                                                                "$rootImageDir/404.png"),
                                                            fit: BoxFit.cover)),
                                              ),
                                              HSpace(15.w),
                                              Flexible(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Row(
                                                          children: [
                                                            InkWell(
                                                              onTap: () {
                                                                Clipboard.setData(
                                                                    new ClipboardData(
                                                                        text:
                                                                            "${data.orderId}"));

                                                                Helpers.showSnackBar(
                                                                    title:
                                                                        'Success',
                                                                    msg:
                                                                        'Copied successfully');
                                                              },
                                                              child: Container(
                                                                padding:
                                                                    EdgeInsets
                                                                        .all(4
                                                                            .h),
                                                                decoration: BoxDecoration(
                                                                    color: Get
                                                                            .isDarkMode
                                                                        ? AppColors
                                                                            .darkCardColorDeep
                                                                        : AppColors
                                                                            .black10,
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            6.r)),
                                                                child: Icon(
                                                                    Icons.copy,
                                                                    size: 20.h,
                                                                    color: Get
                                                                            .isDarkMode
                                                                        ? AppColors
                                                                            .black30
                                                                        : AppColors
                                                                            .black50),
                                                              ),
                                                            ),
                                                            HSpace(6.w),
                                                            Text(data.orderId,
                                                                style: t.displayMedium?.copyWith(
                                                                    color: Get
                                                                            .isDarkMode
                                                                        ? AppColors
                                                                            .black30
                                                                        : AppColors
                                                                            .black80)),
                                                          ],
                                                        ),
                                                        Expanded(
                                                          child: Align(
                                                            alignment: Alignment
                                                                .centerRight,
                                                            child: Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .end,
                                                              children: [
                                                                Text(
                                                                    data.currencySymbol
                                                                        .toString(),
                                                                    style: t
                                                                        .bodyMedium),
                                                                Text(
                                                                    Helpers.numberFormatWithAsFixed2(
                                                                        "",
                                                                        data.amount
                                                                            .toString()),
                                                                    style: t
                                                                        .bodyMedium),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    VSpace(5.h),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                            DateFormat(
                                                                    "MMM d, y")
                                                                .format(DateTime
                                                                    .parse(data
                                                                        .date
                                                                        .toString())),
                                                            style: t.displayMedium?.copyWith(
                                                                color: Get
                                                                        .isDarkMode
                                                                    ? AppColors
                                                                        .black30
                                                                    : AppColors
                                                                        .black80)),
                                                        Align(
                                                          alignment: Alignment
                                                              .centerRight,
                                                          child: Icon(
                                                              Icons
                                                                  .arrow_forward_ios,
                                                              size: 20.h,
                                                              color: Get
                                                                      .isDarkMode
                                                                  ? AppColors
                                                                      .black30
                                                                  : AppColors
                                                                      .black50),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }),
                  if (_.isLoadMore == true)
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
      TopupOrderController giftCardOrderCtrl) {
    return CustomAppBar(
      bgColor: Get.isDarkMode ? AppColors.darkBgColor : Colors.grey.shade100,
      title: storedLanguage['Topup Order'] ?? "Topup Order",
    );
  }
}
