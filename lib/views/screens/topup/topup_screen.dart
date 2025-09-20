import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/config/dimensions.dart';
import 'package:gamers_arena/controllers/topup_controller.dart';
import 'package:gamers_arena/views/screens/topup/topup_details_screen.dart';
import 'package:gamers_arena/views/widgets/custom_appbar.dart';
import 'package:get/get.dart';
import '../../../config/app_colors.dart';
import '../../../controllers/shop_category_controller.dart';
import '../../../themes/themes.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/spacing.dart';

class TopupScreen extends StatelessWidget {
  const TopupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(TopupController(), permanent: true);
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    TextTheme t = Theme.of(context).textTheme;
    return GetBuilder<TopupController>(builder: (_) {
      return DefaultTabController(
          length: _.categoryList.length,
          child: Scaffold(
            appBar: CustomAppBar(
              title: storedLanguage['Topup'] ?? "Topup",
              onBackPressed: () {
                Get.back();
                Get.delete<ShopCategoryController>();
              },
              actions: [
                InkWell(
                  borderRadius: BorderRadius.circular(8.r),
                  onTap: () {},
                  child: Container(
                    width: 34.h,
                    height: 34.h,
                    padding: EdgeInsets.all(10.5.h),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.r),
                      border:
                          Border.all(color: AppThemes.getSliderInactiveColor()),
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
            body: _.isLoading
                ? Helpers.appLoader()
                : Padding(
                    padding: Dimensions.kDefaultPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        VSpace(20.h),
                        TabBar(
                          onTap: (i) async {
                            _.selectedCategoryIndex = i;
                            _.selectedCategory =
                                _.categoryList[i].id.toString();
                            _.update();
                            _.resetDataAfterSearching();
                            await _.getTopupList(
                                page: 1,
                                sortBy: "",
                                sortByCategory: _.selectedCategory,
                                isLoadMoreRunning: true);
                          },
                          tabs: List.generate(_.categoryList.length, (index) {
                            return Padding(
                              padding: EdgeInsets.only(right: 12.w),
                              child: Container(
                                height: 70.h,
                                alignment: Alignment.topCenter,
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  alignment: Alignment.bottomRight,
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                        border: Border.all(
                                            width: .5,
                                            color: AppColors.mainColor),
                                      ),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 20.w, vertical: 8.h),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(8.r),
                                          color:
                                              _.selectedCategoryIndex == index
                                                  ? AppColors.mainColor
                                                  : Colors.transparent,
                                        ),
                                        child: Text(
                                          _.categoryList[index].name,
                                          style: t.displayMedium?.copyWith(
                                              color: _.selectedCategoryIndex ==
                                                      index
                                                  ? AppColors.whiteColor
                                                  : AppThemes
                                                      .getIconBlackColor()),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                        right: 15.w,
                                        bottom: -10.h,
                                        child: _.selectedCategoryIndex == index
                                            ? Container(
                                                padding: EdgeInsets.all(4.h),
                                                decoration: BoxDecoration(
                                                  color: AppColors.mainColor,
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                      color:
                                                          AppColors.whiteColor,
                                                      width: .4.w),
                                                ),
                                                child: Icon(
                                                  Icons.done,
                                                  size: 12.h,
                                                  color: AppColors.whiteColor,
                                                ),
                                              )
                                            : const SizedBox(
                                                height: 0,
                                                width: 0,
                                              )),
                                  ],
                                ),
                              ),
                            );
                          }),
                          labelPadding: EdgeInsets.only(right: 8.w),
                          indicatorColor: Colors.transparent,
                          dividerColor: Colors.transparent,
                          overlayColor:
                              WidgetStatePropertyAll(Colors.transparent),
                          isScrollable: true,
                          tabAlignment: TabAlignment.start,
                        ),
                        VSpace(24.h),
                        Expanded(
                          child: RefreshIndicator(
                            color: AppColors.mainColor,
                            onRefresh: () async {
                              await _.getTopupCategoryList();
                              _.resetDataAfterSearching(
                                  isFromOnRefreshIndicator: true);
                              await _.getTopupList(
                                  page: 1,
                                  sortBy: "",
                                  sortByCategory: _.selectedCategory);
                            },
                            child: FutureBuilder(
                              future: Future.delayed(
                                  Duration(seconds: 1)),
                              builder: (context, snapshot) {
                                if (_.topupList.isEmpty) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return SizedBox();
                                  } else {
                                    return SingleChildScrollView(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      child: Helpers.notFound(),
                                    );
                                  }
                                }
                                return GridView.builder(
                                  padding: EdgeInsets.zero,
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  controller: _.scrollController,
                                  itemCount: _.topupList.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 20.w,
                                    mainAxisSpacing: 20.h,
                                    childAspectRatio: 3.h / 3.4.h,
                                  ),
                                  itemBuilder: (c, i) {
                                    var data = _.topupList[i];
                                    return InkWell(
                                      borderRadius: BorderRadius.circular(20.r),
                                      onTap: () {
                                        ShopCategoryController.to
                                            .getTopupDetails(
                                                slug: data.slug.toString());
                                        Get.to(() => TopupDetailsScreen());
                                      },
                                      child: Row(
                                        children: [
                                          Expanded(
                                              child: Container(
                                            padding: EdgeInsets.all(14.h),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(20.r),
                                              color: Get.isDarkMode
                                                  ? AppColors.darkCardColor
                                                  : AppColors.mainColor
                                                      .withOpacity(.1),
                                              border: Border.all(
                                                color: AppColors.mainColor,
                                                width: .02,
                                              ),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  height: 145.h,
                                                  width: double.maxFinite,
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12.r),
                                                    child: CachedNetworkImage(
                                                      imageUrl: data
                                                          .previewImage
                                                          .toString(),
                                                      height: 70.h,
                                                      width: 70.h,
                                                      fit: BoxFit.fill,
                                                    ),
                                                  ),
                                                ),
                                                VSpace(20.h),
                                                Text(
                                                  data.name.toString(),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: t.displayMedium,
                                                )
                                              ],
                                            ),
                                          )),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ),
                        if (_.isLoadMore == true)
                          Padding(
                              padding: EdgeInsets.only(top: 10.h, bottom: 20.h),
                              child: Helpers.appLoader()),
                        if (_.isLoadMore == true) VSpace(20.h),
                      ],
                    ),
                  ),
          ));
    });
  }
}
