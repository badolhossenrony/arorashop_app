import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/controllers/card_order_controller.dart';
import 'package:get/get.dart';
import '../../../../config/app_colors.dart';
import '../../../config/dimensions.dart';
import '../../../controllers/shop_category_controller.dart';
import '../../../data/models/topup_order_model.dart' as t;
import '../../../themes/themes.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/spacing.dart';
import '../topup/topup_details_screen.dart';

class TopupOrderDetailsScreen extends StatelessWidget {
  final String? status;
  final String? price;
  final List<t.OrderDetail>? orderDetails;

  const TopupOrderDetailsScreen(
      {super.key, this.orderDetails, this.status = '', this.price = ''});

  @override
  Widget build(BuildContext context) {
    TextTheme t = Theme.of(context).textTheme;
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<CardOrderController>(builder: (giftCardOrderCtrl) {
      return Scaffold(
        backgroundColor:
            Get.isDarkMode ? AppColors.darkBgColor : Colors.grey.shade100,
        appBar: CustomAppBar(
          title: storedLanguage['Order Details'] ?? 'Order Details',
          bgColor:
              Get.isDarkMode ? AppColors.darkBgColor : Colors.grey.shade100,
        ),
        body: RefreshIndicator(
          color: AppColors.mainColor,
          triggerMode: RefreshIndicatorTriggerMode.onEdge,
          onRefresh: () async {
            giftCardOrderCtrl.resetDataAfterSearching(
                isFromOnRefreshIndicator: true);
            await giftCardOrderCtrl.getCardOrderList(
                page: 1, transaction_id: '', date: '');
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            controller: giftCardOrderCtrl.scrollController,
            child: Padding(
              padding: Dimensions.kDefaultPadding / 1.1,
              child: Column(
                children: [
                  VSpace(60.h),
                  orderDetails!.isEmpty || orderDetails == null
                      ? Helpers.notFound()
                      : ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: orderDetails!.length,
                          itemBuilder: (context, i) {
                            var data = orderDetails![i];

                            return Padding(
                              padding: EdgeInsets.only(bottom: 62.h),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16.r),
                                onTap: () {
                                  ShopCategoryController.to.getTopupDetails(
                                      slug: data.slug.toString());
                                  Get.to(() => TopupDetailsScreen());
                                },
                                child: Ink(
                                  width: double.maxFinite,
                                  height: 190.h,
                                  decoration: BoxDecoration(
                                    color: AppThemes.getDarkCardColor(),
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Positioned(
                                        top: -40.h,
                                        right: 20.w,
                                        child: Container(
                                          padding: EdgeInsets.all(12.h),
                                          decoration: BoxDecoration(
                                              color:
                                                  AppThemes.getDarkCardColor(),
                                              shape: BoxShape.circle),
                                          child: ClipOval(
                                            child: CachedNetworkImage(
                                              imageUrl: data.image ?? '',
                                              height: 80.h,
                                              width: 80.h,
                                              fit: BoxFit.fill,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.only(
                                                top: 16.h,
                                                left: 16.w,
                                                right: 16.w),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                SizedBox(
                                                  width: 260.w,
                                                  child: Text(
                                                      data.topUpName ?? '',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: t.bodyLarge),
                                                ),
                                                VSpace(8.h),
                                                Row(
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                          data.name ?? '',
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              t.displayMedium),
                                                    ),
                                                    Text('  |  ',
                                                        style: t.displayMedium),
                                                    Text(
                                                        data.currencySymbol
                                                            .toString(),
                                                        style: t.displayMedium),
                                                    Text(price.toString(),
                                                        style: t.displayMedium),
                                                    Text(
                                                        ' × ${data.qty.toString()}',
                                                        style: t.displayMedium),
                                                  ],
                                                ),
                                                VSpace(10.h),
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
                                                      itemSize: 20.h,
                                                      unratedColor: Get
                                                              .isDarkMode
                                                          ? AppColors.black60
                                                          : AppColors.black30,
                                                      itemBuilder:
                                                          (context, _) => Icon(
                                                        Icons.star,
                                                        color: AppColors
                                                            .yellowColor,
                                                        size: 20.h,
                                                      ),
                                                      onRatingUpdate: (v) {},
                                                    ),
                                                    Spacer(),
                                                    Text(
                                                        status.toString() ==
                                                                'Complete'
                                                            ? 'Completed'
                                                            : status ?? '',
                                                        style: t.bodySmall
                                                            ?.copyWith(
                                                                fontSize: 14.sp,
                                                                color: status
                                                                            .toString() ==
                                                                        'Complete'
                                                                    ? AppColors
                                                                        .greenColor
                                                                    : status.toString() ==
                                                                            'Wait Sending'
                                                                        ? AppColors
                                                                            .pendingColor
                                                                        : AppColors
                                                                            .redColor)),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          VSpace(10.h),
                                          Divider(
                                            color: Get.isDarkMode
                                                ? AppColors.darkCardColorDeep
                                                : Colors.grey.shade200,
                                          ),
                                          VSpace(4.h),
                                          Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16.w,
                                            ),
                                            child: Row(
                                              children: [
                                                SelectableText(
                                                  "#" + data.utr.toString(),
                                                  style: t.bodySmall?.copyWith(
                                                      color: Get.isDarkMode
                                                          ? AppColors.black30
                                                          : AppColors
                                                              .paragraphColor
                                                              .withOpacity(.7)),
                                                ),
                                                Spacer(),
                                                Text(
                                                  "February 4, 2025",
                                                  style: t.bodySmall?.copyWith(
                                                      color: Get.isDarkMode
                                                          ? AppColors.black30
                                                          : AppColors
                                                              .paragraphColor
                                                              .withOpacity(.7)),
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
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
