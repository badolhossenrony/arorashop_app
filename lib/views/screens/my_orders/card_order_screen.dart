import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/controllers/card_order_controller.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../config/app_colors.dart';
import '../../../config/dimensions.dart';
import '../../../themes/themes.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/spacing.dart';
import 'card_order_details_screen.dart';

class CardOrderScreen extends StatelessWidget {
  const CardOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    TextTheme t = Theme.of(context).textTheme;
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<CardOrderController>(builder: (cardOrderCtrl) {
      return Scaffold(
        backgroundColor:
            Get.isDarkMode ? AppColors.darkBgColor : Colors.grey.shade100,
        appBar: buildAppbar(storedLanguage, context, cardOrderCtrl),
        body: RefreshIndicator(
          color: AppColors.mainColor,
          triggerMode: RefreshIndicatorTriggerMode.onEdge,
          onRefresh: () async {
            cardOrderCtrl.resetDataAfterSearching(
                isFromOnRefreshIndicator: true);
            await cardOrderCtrl.getCardOrderList(
                page: 1, transaction_id: '', date: '');
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            controller: cardOrderCtrl.scrollController,
            child: Padding(
              padding: Dimensions.kDefaultPadding / 1.1,
              child: Column(
                children: [
                  VSpace(60.h),
                  cardOrderCtrl.isLoading
                      ? Helpers.appLoader()
                      : cardOrderCtrl.giftCardOrderList.isEmpty
                          ? Helpers.notFound()
                          : ListView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount:
                                  cardOrderCtrl.giftCardOrderList.length,
                              itemBuilder: (context, i) {
                                var data =
                                    cardOrderCtrl.giftCardOrderList[i];
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 24.h),
                                  child: InkWell(
                                    onTap: () {
                                      Get.to(() => CardOrderDetailsScreen(
                                            orderDetails:
                                                data.orderDetails ?? [],
                                            reviewUserInfo:
                                                data.reviewUserInfo ?? [],
                                            status: data.status ?? '',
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
                                                width: 58.h,
                                                height: 58.h,
                                                child: CarouselSlider(
                                                  options: CarouselOptions(
                                                    height: 58.h,
                                                    viewportFraction: 1,
                                                    autoPlay: true,
                                                  ),
                                                  items: data.orderDetails!
                                                      .map((i) {
                                                    return Container(
                                                      height: 58.h,
                                                      width: 58.h,
                                                      decoration: BoxDecoration(
                                                          color: AppColors
                                                              .imageBgColor,
                                                          borderRadius: Dimensions
                                                                  .kBorderRadius /
                                                              2.2,
                                                          image: data.orderDetails !=
                                                                      null &&
                                                                  data.orderDetails!
                                                                      .isNotEmpty
                                                              ? DecorationImage(
                                                                  image: CachedNetworkImageProvider(
                                                                      i.image ??
                                                                          ""),
                                                                  fit: BoxFit
                                                                      .cover,
                                                                )
                                                              : DecorationImage(
                                                                  image: AssetImage(
                                                                      "$rootImageDir/404.png"),
                                                                  fit: BoxFit
                                                                      .cover)),
                                                    );
                                                  }).toList(),
                                                ),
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
                                                                            "${data.utr}"));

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
                                                            Text(data.utr,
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
                                                            child: Text(
                                                                data.symbol
                                                                        .toString() +
                                                                    data.price
                                                                        .toString(),
                                                                style: t
                                                                    .bodyMedium),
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
                                                                        .dateTime
                                                                        .toString())),
                                                            style: t
                                                                .displayMedium
                                                                ?.copyWith(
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
                                // return Padding(
                                //   padding: EdgeInsets.only(bottom: 62.h),
                                //   child: InkWell(
                                //     borderRadius: BorderRadius.circular(16.r),
                                //     onTap: () {},
                                //     child: Ink(
                                //       width: double.maxFinite,
                                //       height: 215.h,
                                //       decoration: BoxDecoration(
                                //         color: AppThemes.getDarkCardColor(),
                                //         borderRadius:
                                //             BorderRadius.circular(16.r),
                                //       ),
                                //       child: Stack(
                                //         clipBehavior: Clip.none,
                                //         children: [
                                //           Positioned(
                                //             top: -40.h,
                                //             right: 20.w,
                                //             child: Container(
                                //               padding: EdgeInsets.all(12.h),
                                //               decoration: BoxDecoration(
                                //                   color: AppThemes
                                //                       .getDarkCardColor(),
                                //                   shape: BoxShape.circle),
                                //               child: ClipOval(
                                //                 child: CachedNetworkImage(
                                //                   imageUrl:
                                //                       'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR_SlKJ-kTgu14dAc3rVTYkcgpVSmp3Jb0hgxcC5PRRdQON6UQGUXZI6nGHO7pTwUnB3Jyv',
                                //                   height: 80.h,
                                //                   width: 80.h,
                                //                   fit: BoxFit.fill,
                                //                 ),
                                //               ),
                                //             ),
                                //           ),
                                //           Column(
                                //             crossAxisAlignment:
                                //                 CrossAxisAlignment.start,
                                //             children: [
                                //               Padding(
                                //                 padding: EdgeInsets.only(
                                //                     top: 16.h,
                                //                     left: 16.w,
                                //                     right: 16.w),
                                //                 child: Column(
                                //                   crossAxisAlignment:
                                //                       CrossAxisAlignment.start,
                                //                   children: [
                                //                     Text('PUBG',
                                //                         style: t.bodyLarge),
                                //                     VSpace(8.h),
                                //                     Row(
                                //                       children: [
                                //                         Text('300 + 25 UC',
                                //                             style: t
                                //                                 .displayMedium),
                                //                         Text('  |  ',
                                //                             style: t
                                //                                 .displayMedium),
                                //                         Text('\$407',
                                //                             style: t
                                //                                 .displayMedium),
                                //                         Text(' × 1',
                                //                             style: t
                                //                                 .displayMedium),
                                //                       ],
                                //                     ),
                                //                     VSpace(10.h),
                                //                     Text('Total Price: \$407',
                                //                         style: t.displayMedium),
                                //                     VSpace(10.h),
                                //                     Row(
                                //                       children: [
                                //                         ...List.generate(
                                //                             5,
                                //                             (i) => Icon(
                                //                                   Icons.star,
                                //                                   color: AppColors
                                //                                       .yellowColor,
                                //                                   size: 20.sp,
                                //                                 )),
                                //                         Spacer(),
                                //                         Text(
                                //                             i.isEven
                                //                                 ? 'Completed'
                                //                                 : 'Wait Sending',
                                //                             style: t.bodySmall?.copyWith(
                                //                                 fontSize: 14.sp,
                                //                                 color: i.isEven
                                //                                     ? AppColors
                                //                                         .greenColor
                                //                                     : AppColors
                                //                                         .pendingColor)),
                                //                         HSpace(10.w),
                                //                         Icon(
                                //                           Icons
                                //                               .arrow_forward_ios_rounded,
                                //                           color: Get.isDarkMode
                                //                               ? AppColors
                                //                                   .black50
                                //                               : AppColors
                                //                                   .textFieldHintColor,
                                //                           size: 19.sp,
                                //                         ),
                                //                       ],
                                //                     ),
                                //                   ],
                                //                 ),
                                //               ),
                                //               VSpace(10.h),
                                //               Divider(
                                //                 color: Get.isDarkMode
                                //                     ? AppColors
                                //                         .darkCardColorDeep
                                //                     : Colors.grey.shade200,
                                //               ),
                                //               VSpace(4.h),
                                //               Padding(
                                //                 padding: EdgeInsets.symmetric(
                                //                   horizontal: 16.w,
                                //                 ),
                                //                 child: Row(
                                //                   children: [
                                //                     SelectableText(
                                //                       "#SMFOAY73WV1M",
                                //                       style: t.bodySmall?.copyWith(
                                //                           color: Get.isDarkMode
                                //                               ? AppColors
                                //                                   .black30
                                //                               : AppColors
                                //                                   .paragraphColor
                                //                                   .withOpacity(
                                //                                       .7)),
                                //                     ),
                                //                     Spacer(),
                                //                     Text(
                                //                       "February 4, 2025",
                                //                       style: t.bodySmall?.copyWith(
                                //                           color: Get.isDarkMode
                                //                               ? AppColors
                                //                                   .black30
                                //                               : AppColors
                                //                                   .paragraphColor
                                //                                   .withOpacity(
                                //                                       .7)),
                                //                     ),
                                //                   ],
                                //                 ),
                                //               ),
                                //             ],
                                //           ),
                                //         ],
                                //       ),
                                //     ),
                                //   ),
                                // );
                              }),
                  if (cardOrderCtrl.isLoadMore == true)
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
      CardOrderController giftCardOrderCtrl) {
    return CustomAppBar(
      bgColor: Get.isDarkMode ? AppColors.darkBgColor : Colors.grey.shade100,
      title: storedLanguage['Card Order'] ?? "Card Order",
    );
  }
}
