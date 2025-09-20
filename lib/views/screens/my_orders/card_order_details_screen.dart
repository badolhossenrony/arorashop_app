import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/controllers/bindings/controller_index.dart';
import 'package:gamers_arena/views/widgets/text_theme_extension.dart';
import 'package:get/get.dart';
import '../../../../config/app_colors.dart';
import '../../../config/dimensions.dart';
import '../../../config/styles.dart';
import '../../../data/models/giftCard_order_model.dart' as card;
import '../../../themes/themes.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/appDialog.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/spacing.dart';
import '../card/card_details_screen.dart';

class CardOrderDetailsScreen extends StatelessWidget {
  final String? status;
  final List<card.OrderDetail>? orderDetails;
  final List<card.ReviewUserInfo>? reviewUserInfo;

  const CardOrderDetailsScreen(
      {super.key, this.orderDetails, this.reviewUserInfo, this.status = ''});

  @override
  Widget build(BuildContext context) {
    TextTheme t = Theme.of(context).textTheme;
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<CardOrderController>(builder: (cardOrderCtrl) {
      return Scaffold(
        backgroundColor:
            Get.isDarkMode ? AppColors.darkBgColor : Colors.grey.shade100,
        appBar: CustomAppBar(
          title: storedLanguage['Order Details'] ?? 'Order Details',
          bgColor:
              Get.isDarkMode ? AppColors.darkBgColor : Colors.grey.shade100,
        ),
        body: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          controller: cardOrderCtrl.scrollController,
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
                                ShopCategoryController.to
                                    .getCardDetails(id: data.id.toString());
                                Get.to(() => CardDetailsScreen());
                              },
                              child: Ink(
                                width: double.maxFinite,
                                height: reviewUserInfo!.isNotEmpty &&
                                        reviewUserInfo![0].review != null &&
                                        reviewUserInfo![0].review!.status ==
                                            'active'
                                    ? 210.h
                                    : 190.h,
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
                                            color: AppThemes.getDarkCardColor(),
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
                                                child: Text(data.card ?? '',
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
                                                        data.service ?? '',
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: t.displayMedium),
                                                  ),
                                                  Text('  |  ',
                                                      style: t.displayMedium),
                                                  Text(data.symbol.toString(),
                                                      style: t.displayMedium),
                                                  Text(
                                                      Helpers.numberFormatWithAsFixed2(
                                                          '',
                                                          (double.parse(data
                                                                      .basePrice
                                                                      .toString()) -
                                                                  double.parse(data
                                                                      .discount
                                                                      .toString()))
                                                              .toStringAsFixed(
                                                                  2)),
                                                      style: t.displayMedium),
                                                  Text(
                                                      ' × ${data.quantity.toString()}',
                                                      style: t.displayMedium),
                                                ],
                                              ),
                                              VSpace(10.h),
                                              Row(
                                                children: [
                                                  if (reviewUserInfo!
                                                          .isNotEmpty &&
                                                      reviewUserInfo![0]
                                                              .review !=
                                                          null &&
                                                      reviewUserInfo![0]
                                                              .review!
                                                              .status !=
                                                          'active')
                                                    TextButton(
                                                        onPressed: () {
                                                          List<bool>
                                                              voucherBoolList =
                                                              [];
                                                          voucherBoolList =
                                                              List.generate(
                                                                  data.cardCodes!
                                                                      .length,
                                                                  (index) =>
                                                                      true);
                                                          buildDialog(
                                                              context,
                                                              data,
                                                              voucherBoolList);
                                                        },
                                                        style: TextButton.styleFrom(
                                                            padding:
                                                                EdgeInsets.zero,
                                                            tapTargetSize:
                                                                MaterialTapTargetSize
                                                                    .shrinkWrap,
                                                            minimumSize: Size(
                                                                60.w, 30.h)),
                                                        child: Text(
                                                          "See Codes",
                                                          style: TextStyle(
                                                              color: AppColors
                                                                  .mainColor),
                                                        )),
                                                  if (reviewUserInfo!
                                                          .isNotEmpty &&
                                                      reviewUserInfo![0]
                                                              .review !=
                                                          null &&
                                                      reviewUserInfo![0]
                                                              .review!
                                                              .status ==
                                                          'active')
                                                    RatingBar.builder(
                                                      initialRating:
                                                          double.parse(
                                                              reviewUserInfo![0]
                                                                  .review!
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
                                                      style: t
                                                          .bodySmall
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
                                              if (reviewUserInfo!.isNotEmpty &&
                                                  reviewUserInfo![0].review !=
                                                      null &&
                                                  reviewUserInfo![0]
                                                          .review!
                                                          .status ==
                                                      'active')
                                                TextButton(
                                                    onPressed: () {
                                                      List<bool>
                                                          voucherBoolList = [];
                                                      voucherBoolList =
                                                          List.generate(
                                                              data.cardCodes!
                                                                  .length,
                                                              (index) => true);
                                                      buildDialog(context, data,
                                                          voucherBoolList);
                                                    },
                                                    style: TextButton.styleFrom(
                                                        padding:
                                                            EdgeInsets.zero,
                                                        tapTargetSize:
                                                            MaterialTapTargetSize
                                                                .shrinkWrap,
                                                        minimumSize:
                                                            Size(60.w, 40.h)),
                                                    child: Text(
                                                      "See Codes",
                                                      style: TextStyle(
                                                          color: AppColors
                                                              .mainColor),
                                                    )),
                                            ],
                                          ),
                                        ),
                                        VSpace(reviewUserInfo!.isNotEmpty &&
                                                reviewUserInfo![0].review !=
                                                    null &&
                                                reviewUserInfo![0]
                                                        .review!
                                                        .status ==
                                                    'active'
                                            ? 0
                                            : 10.h),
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
      );
    });
  }

  buildDialog(
      BuildContext context, card.OrderDetail data, List<bool> voucherBoolList) {
    appDialog(
        context: context,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Codes",
                style: Styles.bodyMedium.copyWith(
                    color: Get.isDarkMode
                        ? AppColors.whiteColor
                        : AppColors.blackColor)),
            InkResponse(
              onTap: () {
                Get.back();
              },
              child: Container(
                padding: EdgeInsets.all(7.h),
                decoration: BoxDecoration(
                  color: AppThemes.getFillColor(),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close,
                  size: 14.h,
                  color: AppThemes.getIconBlackColor(),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (data.cardCodes!.isEmpty)
              Center(
                  child:
                      Text("No Codes Available", style: context.t.bodyMedium)),
            if (data.cardCodes!.isNotEmpty)
              ...List.generate(
                  data.cardCodes!.length,
                  (index) => GetBuilder<CardOrderController>(builder: (_) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 10.h),
                          child: CustomTextField(
                            readOnly: true,
                            height: 45.h,
                            hintext: "",
                            isSuffixIcon: true,
                            isPrefixIcon: true,
                            obsCureText:
                                voucherBoolList[index] == true ? true : false,
                            prefixIcon: voucherBoolList[index] == true
                                ? 'hide'
                                : 'show',
                            suffixIcon: 'copy',
                            suffixFit: BoxFit.fitHeight,
                            suffixIconSize: 14.h,
                            preffixIconSize: 18.h,
                            controller: TextEditingController(
                                text: data.cardCodes![index].toString()),
                            onPreffixPressed: () {
                              voucherBoolList[index] = !voucherBoolList[index];
                              _.update();
                            },
                            onSuffixPressed: () {
                              ScaffoldMessenger.of(context)
                                  .removeCurrentSnackBar();
                              Clipboard.setData(new ClipboardData(
                                  text: "${data.cardCodes![index] ?? ''}"));

                              Helpers.showSnackBar(
                                  msg: "Copied Successfully",
                                  title: 'Success',
                                  bgColor: AppColors.greenColor);
                            },
                          ),
                        );
                      })),
          ],
        ));
  }
}
