import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/config/dimensions.dart';
import 'package:gamers_arena/controllers/create_post_controller.dart';
import 'package:gamers_arena/themes/themes.dart';
import 'package:gamers_arena/views/widgets/spacing.dart';
import 'package:gamers_arena/views/widgets/text_theme_extension.dart';
import '../../../config/app_colors.dart';
import '../../../controllers/buy_id_controller.dart';
import '../../../routes/page_index.dart';
import '../../../routes/routes_name.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/custom_appbar.dart';

class SellsCategoryScreen extends StatelessWidget {
  const SellsCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<BuyIdController>(builder: (buyIdCtrl) {
      return GetBuilder<CreatePostController>(builder: (createPostCtrl) {
        return GestureDetector(
          onTap: () => Helpers.hideKeyboard(),
          child: Scaffold(
            backgroundColor:
                Get.isDarkMode ? AppColors.darkBgColor : AppColors.bgColor,
            appBar: CustomAppBar(
              bgColor:
                  Get.isDarkMode ? AppColors.darkBgColor : AppColors.bgColor,
              title: storedLanguage['Sales Category'] ?? "Sales Category",
            ),
            body: Padding(
                padding: Dimensions.kDefaultPadding,
                child: Column(
                  children: [
                    VSpace(65.h),
                    Row(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                buildTile(storedLanguage, context,
                                    bgColor:
                                        AppColors.topupColor.withOpacity(.1),
                                    imgColor: AppColors.topupColor,
                                    text: storedLanguage['Create Post'] ??
                                        "Create Post",
                                    img: 'assets/images/create_post.png',
                                    onTap: () {
                                  Get.toNamed(RoutesName.createPostScreen);
                                }),
                                buildTile(storedLanguage, context,
                                    bgColor:
                                        AppColors.giftcardColor.withOpacity(.1),
                                    imgColor: AppColors.giftcardColor,
                                    text: storedLanguage['Sales List'] ??
                                        "Sales List",
                                    img: 'assets/images/sales_list.png',
                                    onTap: () {
                                  Get.toNamed(RoutesName.salesListScreen);
                                }),
                                buildTile(storedLanguage, context,
                                    bgColor:
                                        AppColors.mainColor.withOpacity(.1),
                                    imgColor: AppColors.mainColor,
                                    text: storedLanguage['Offer List'] ??
                                        "Offer List",
                                    img: 'assets/images/offer_list.png',
                                    onTap: () {
                                  Get.toNamed(
                                      RoutesName.conversationListScreen);
                                }),
                                buildTile(storedLanguage, context,
                                    bgColor:
                                        AppColors.voucherColor.withOpacity(.1),
                                    imgColor: AppColors.voucherColor,
                                    text: storedLanguage['Order List'] ??
                                        "Order List",
                                    img: 'assets/images/order_list.png',
                                    onTap: () {
                                  Get.toNamed(RoutesName.OrderListScreen);
                                }),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )),
          ),
        );
      });
    });
  }

  Padding buildTile(storedLanguage, BuildContext context,
      {required String text,
      required String img,
      void Function()? onTap,
      Color? bgColor,
      Color? imgColor}) {
    return Padding(
      padding: EdgeInsets.only(right: 12.w),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Ink(
          width: 120.h,
          height: 110.h,
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 15.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: bgColor ?? AppThemes.getFillColor(),
            border:
                Border.all(color: imgColor ?? Colors.transparent, width: .2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                text,
                style: context.t.displayMedium
                    ?.copyWith(fontSize: 14.sp, color: imgColor),
              ),
              Image.asset(
                img,
                width: 40.w,
                height: 40.h,
                color: imgColor == null
                    ? Get.isDarkMode
                        ? AppColors.black10
                        : AppColors.blackColor
                    : imgColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
