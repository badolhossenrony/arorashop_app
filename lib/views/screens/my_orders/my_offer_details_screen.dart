import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart' as c;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/config/dimensions.dart';
import 'package:gamers_arena/utils/services/helpers.dart';
import 'package:gamers_arena/views/widgets/app_button.dart';
import 'package:gamers_arena/views/widgets/custom_appbar.dart';
import 'package:gamers_arena/views/widgets/custom_textfield.dart';
import 'package:gamers_arena/views/widgets/spacing.dart';
import 'package:gamers_arena/views/widgets/text_theme_extension.dart';
import 'package:get/get.dart';
import 'package:readmore/readmore.dart';
import '../../../config/app_colors.dart';
import '../../../controllers/buy_id_controller.dart';
import '../../../controllers/my_offer_controller.dart';
import '../../../controllers/shop_category_controller.dart';
import '../../../data/models/my_offer_details_model.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/app_textfield.dart';
import '../buy_id/buy_id_payment_screen.dart';

class MyOfferDetailsScreen extends StatelessWidget {
  const MyOfferDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    c.CarouselSliderController controller = c.CarouselSliderController();
    TextTheme t = Theme.of(context).textTheme;
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<MyOfferController>(builder: (myOfferCtrl) {
      if (myOfferCtrl.isLoading) {
        return Scaffold(
          body: Helpers.appLoader(),
        );
      } else if (myOfferCtrl.myOfferDetailsList.isEmpty) {
        return Scaffold(
          appBar: const CustomAppBar(),
          body: Center(
            child: Text("No data found", style: context.t.bodyLarge),
          ),
        );
      }
      var data = myOfferCtrl.myOfferDetailsList[0];
      return Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                caroselSliderSection(controller, data),
                VSpace(20.h),
                Padding(
                  padding: Dimensions.kDefaultPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                              flex: 7,
                              child: Text(
                                data.title.toString(),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: t.bodyLarge?.copyWith(fontSize: 20.sp),
                              )),
                          Expanded(
                            flex: 4,
                            child: Container(
                              alignment: Alignment.centerRight,
                              child: Text(
                                "Price: ${data.price.toString()} ${HiveHelp.read(Keys.baseCurrency)}",
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: t.bodyMedium
                                    ?.copyWith(color: AppColors.mainColor),
                              ),
                            ),
                          ),
                        ],
                      ),
                      VSpace(24.h),
                      Wrap(
                        runSpacing: 10.h,
                        spacing: 20.h,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          ...myOfferCtrl.dynamicPostSpecificationList
                              .map(
                                (e) => Container(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 3.h, horizontal: 14.w),
                                  decoration: BoxDecoration(
                                    color: Get.isDarkMode
                                        ? AppColors.darkCardColor
                                        : AppColors.bgColor,
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                  child: Text(
                                    "${e.fieldName}: ${e.fieldValue}",
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.bodySmall?.copyWith(
                                        color: Get.isDarkMode
                                            ? AppColors.black30
                                            : AppColors.black80),
                                  ),
                                ),
                              )
                              .toList(),
                        ],
                      ),
                      if (data.paymentStatus.toString() == "1")
                        Container(
                          margin: EdgeInsets.only(top: 8.h),
                          padding: EdgeInsets.symmetric(
                              vertical: 5.h, horizontal: 8.w),
                          decoration: BoxDecoration(
                            color: data.paymentStatus.toString() == "1"
                                ? AppColors.greenColor
                                : data.paymentStatus.toString() == "2"
                                    ? AppColors.redColor
                                    : AppColors.pendingColor,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            data.paymentStatus.toString() == "1"
                                ? "Payment Completed"
                                : data.paymentStatus.toString() == "2"
                                    ? "Payment Rejected"
                                    : "Pending",
                            style: context.t.bodySmall
                                ?.copyWith(color: AppColors.whiteColor),
                          ),
                        ),
                      if (data.paymentStatus.toString() != "1") VSpace(24.h),
                      if (data.paymentStatus.toString() != "1")
                        InkWell(
                          borderRadius: BorderRadius.circular(32.r),
                          onTap: () {
                            ShopCategoryController.to.shopItemPrice =
                                data.price.toString();
                            Get.to(() =>
                                IdBuyPaymentScreen(id: data.id.toString()));
                          },
                          child: Ink(
                            width: 165.w,
                            height: 48.h,
                            decoration: BoxDecoration(
                              color: AppColors.mainColor,
                              borderRadius: BorderRadius.circular(32.r),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  "$rootImageDir/buy.png",
                                  height: 20.h,
                                  width: 20.h,
                                  color: AppColors.whiteColor,
                                ),
                                HSpace(16.w),
                                Text(storedLanguage['Buy Now'] ?? "Buy Now",
                                    style: t.bodyMedium?.copyWith(
                                        color: AppColors.whiteColor)),
                              ],
                            ),
                          ),
                        ),
                      VSpace(24.h),
                      ReadMoreText(
                        '${data.details.toString()}',
                        trimLines: 5,
                        colorClickableText: AppColors.mainColor,
                        trimMode: TrimMode.Length,
                        trimCollapsedText:
                            storedLanguage['Show more'] ?? 'Show more',
                        trimExpandedText:
                            storedLanguage['Show less'] ?? ' Show less',
                        lessStyle: t.displayMedium
                            ?.copyWith(height: 1.5, color: AppColors.mainColor),
                        moreStyle: t.displayMedium
                            ?.copyWith(height: 1.5, color: AppColors.mainColor),
                        style: t.displayMedium?.copyWith(
                            height: 1.5,
                            color: Get.isDarkMode
                                ? AppColors.black30
                                : AppColors.black50),
                      ),
                      VSpace(24.h),
                      if (data.paymentStatus.toString() != "1")
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 20.w, vertical: 20.h),
                          decoration: BoxDecoration(
                            color: Get.isDarkMode
                                ? AppColors.darkCardColor
                                : AppColors.mainColor.withOpacity(.12),
                            borderRadius: BorderRadius.vertical(
                                top: Radius.circular(16.r)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  storedLanguage['Make a offer'] ??
                                      "Make a offer",
                                  style: t.bodyLarge),
                              VSpace(20.h),
                              Text(storedLanguage['Price'] ?? 'Price',
                                  style: context.t.bodySmall?.copyWith(
                                    color: Get.isDarkMode
                                        ? AppColors.whiteColor
                                        : AppColors.blackColor,
                                  )),
                              VSpace(12.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      height: 45.h,
                                      decoration: BoxDecoration(
                                        color: Get.isDarkMode
                                            ? AppColors.darkBgColor
                                            : AppColors.whiteColor,
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(24.r),
                                          bottomLeft: Radius.circular(24.r),
                                        ),
                                        border: Border.all(
                                            color: AppColors.mainColor,
                                            width: .2),
                                      ),
                                      child: Center(
                                        child: AppTextField(
                                          keyboardType: TextInputType.number,
                                          inputFormatters: <TextInputFormatter>[
                                            FilteringTextInputFormatter
                                                .digitsOnly,
                                          ],
                                          contentPadding: EdgeInsets.only(
                                              left: 15.w, right: 15.w),
                                          controller:
                                              BuyIdController.to.amountCtrl,
                                          hinText:
                                              storedLanguage['Enter Price'] ??
                                                  'Enter Price',
                                        ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    height: 45.h,
                                    width: 64.w,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: AppColors.mainColor,
                                      borderRadius: BorderRadius.only(
                                        topRight: Radius.circular(24.r),
                                        bottomRight: Radius.circular(24.r),
                                      ),
                                    ),
                                    child: Text(
                                        '${HiveHelp.read(Keys.baseCurrency)}',
                                        style: context.t.displayMedium
                                            ?.copyWith(
                                                color: AppColors.whiteColor)),
                                  ),
                                ],
                              ),
                              VSpace(24.h),
                              Text(
                                  storedLanguage['Description'] ??
                                      'Description',
                                  style: context.t.bodySmall?.copyWith(
                                    color: Get.isDarkMode
                                        ? AppColors.whiteColor
                                        : AppColors.blackColor,
                                  )),
                              VSpace(12.h),
                              CustomTextField(
                                bgColor: Get.isDarkMode
                                    ? AppColors.darkBgColor
                                    : AppColors.whiteColor,
                                height: 132.h,
                                contentPadding: EdgeInsets.only(
                                    left: 15.w,
                                    bottom: 0.h,
                                    top: 10.h,
                                    right: 15.w),
                                alignment: Alignment.topLeft,
                                minLines: 3,
                                maxLines: 6,
                                controller: BuyIdController.to.descriptionCtrl,
                                hintext: storedLanguage['Enter Text'] ??
                                    "Enter Text",
                              ),
                              VSpace(24.h),
                              GetBuilder<BuyIdController>(builder: (buyIdCtrl) {
                                return Material(
                                  color: Colors.transparent,
                                  child: AppButton(
                                    isLoading: BuyIdController.to.isOffering
                                        ? true
                                        : false,
                                    onTap: BuyIdController.to.isOffering
                                        ? null
                                        : () async {
                                            if (BuyIdController
                                                .to.amountCtrl.text.isEmpty) {
                                              Helpers.showSnackBar(
                                                  msg:
                                                      "Amount field is required");
                                            } else if (BuyIdController.to
                                                .descriptionCtrl.text.isEmpty) {
                                              Helpers.showSnackBar(
                                                  msg:
                                                      "Description field is required");
                                            } else {
                                              await BuyIdController.to
                                                  .makeOffer(
                                                      context: context,
                                                      fields: {
                                                    "sell_post_id":
                                                        data.id.toString(),
                                                    "amount": BuyIdController
                                                        .to.amountCtrl.text,
                                                    "description":
                                                        BuyIdController
                                                            .to
                                                            .descriptionCtrl
                                                            .text,
                                                  });
                                            }
                                          },
                                    text: storedLanguage['Make Offer'] ??
                                        "Make Offer",
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      );
    });
  }

  c.CarouselSlider caroselSliderSection(
      c.CarouselSliderController controller, MyOfferDetailsModel data) {
    return c.CarouselSlider(
        carouselController: controller,
        items: data.imagePath!
            .map(
              (e) => Container(
                height: Dimensions.screenHeight * .3,
                width: double.maxFinite,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: CachedNetworkImageProvider(e.toString()),
                    fit: BoxFit.contain,
                  ),
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(26.r)),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: 40.h,
                      left: 24.w,
                      child: InkResponse(
                        onTap: () {
                          Get.back();
                        },
                        child: Container(
                          padding: EdgeInsets.all(12.h),
                          decoration: BoxDecoration(
                            color: AppColors.mainColor,
                            shape: BoxShape.circle,
                          ),
                          child: Image.asset(
                            "$rootImageDir/back.png",
                            height: 20.h,
                            width: 20.h,
                            color: AppColors.whiteColor,
                            fit: BoxFit.fitHeight,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
        options: c.CarouselOptions(
          height: Dimensions.screenHeight * .3,
          viewportFraction: 1,
          initialPage: 0,
          enableInfiniteScroll: true,
          enlargeCenterPage: true,
          enlargeFactor: 0.3,
          autoPlay: false,
          scrollDirection: Axis.horizontal,
        ));
  }
}
