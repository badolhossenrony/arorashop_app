import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/config/dimensions.dart';
import 'package:gamers_arena/controllers/create_post_controller.dart';
import 'package:gamers_arena/controllers/shop_category_controller.dart';
import 'package:gamers_arena/themes/themes.dart';
import 'package:gamers_arena/views/widgets/app_textfield.dart';
import 'package:gamers_arena/views/widgets/mediaquery_extension.dart';
import 'package:gamers_arena/views/widgets/spacing.dart';
import 'package:gamers_arena/views/widgets/text_theme_extension.dart';
import '../../../config/app_colors.dart';
import '../../../controllers/buy_id_controller.dart';
import '../../../routes/page_index.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/app_button.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_textfield.dart';

class IdBuyScreen extends StatefulWidget {
  const IdBuyScreen({super.key});

  @override
  State<IdBuyScreen> createState() => _IdBuyScreenState();
}

class _IdBuyScreenState extends State<IdBuyScreen> {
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
            appBar: buildAppbar(storedLanguage, context),
            body: Padding(
              padding: Dimensions.kDefaultPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VSpace(20.h),
                  CustomTextField(
                    height: 45.h,
                    isPrefixIcon: true,
                    isSuffixBgColor: true,
                    prefixIcon: storedLanguage['search'] ?? 'search',
                    hintext: storedLanguage['Search items'] ?? 'Search items',
                    controller: buyIdCtrl.titleEditingCtrlr,
                    onChanged: (v) {
                      buyIdCtrl.querytitle(v);
                    },
                  ),
                  VSpace(20.h),
                  buyIdCtrl.isLoading
                      ? Helpers.appLoader()
                      : Expanded(
                          child: RefreshIndicator(
                              color: AppColors.mainColor,
                              triggerMode: RefreshIndicatorTriggerMode.onEdge,
                              onRefresh: () async {
                                buyIdCtrl.resetDataAfterSearching(
                                    isFromOnRefreshIndicator: true);
                                await buyIdCtrl.getBuyIdList(page: 1);
                              },
                              child: ListView.builder(
                                  itemCount: buyIdCtrl.isSearching
                                      ? buyIdCtrl.searchedbuyIdList.isEmpty
                                          ? 1
                                          : buyIdCtrl.searchedbuyIdList.length
                                      : buyIdCtrl.buyIdList.isEmpty
                                          ? 1
                                          : buyIdCtrl.buyIdList.length,
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  controller: buyIdCtrl.scrollController,
                                  itemBuilder: (context, i) {
                                    if (buyIdCtrl.isSearching == false &&
                                        buyIdCtrl.buyIdList.isEmpty) {
                                      return Helpers.notFound();
                                    } else if (buyIdCtrl.isSearching == true &&
                                        buyIdCtrl.searchedbuyIdList.isEmpty) {
                                      return Helpers.notFound();
                                    }
                                    var data = buyIdCtrl.isSearching
                                        ? buyIdCtrl.searchedbuyIdList[i]
                                        : buyIdCtrl.buyIdList[i];
                                    return Padding(
                                      padding: EdgeInsets.only(bottom: 12.h),
                                      child: InkWell(
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                        onTap: () async {
                                          ShopCategoryController
                                              .to.isFromShopDetails = true;
                                          buyIdCtrl.getBuyIdDetails(
                                              id: data.id.toString());
                                          var dList = await buyIdCtrl
                                              .dynamicPostSpecificationList
                                              .where((e) =>
                                                  e.id.toString() ==
                                                  data.id.toString())
                                              .toList();
                                          Get.to(() => IdBuyDetailsScreen(
                                              sellPostId: data.id.toString(),
                                              data: data,
                                              dynamicPostSpecificationList:
                                                  dList));
                                        },
                                        child: Ink(
                                          padding: EdgeInsets.only(
                                              top: 12.h, left: 16.w),
                                          decoration: BoxDecoration(
                                            color: AppThemes.getDarkCardColor(),
                                            borderRadius:
                                                BorderRadius.circular(12.r),
                                            border: Border.all(
                                                color: AppColors.mainColor,
                                                width: .2),
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              data.imagePath == null ||
                                                      data.imagePath!.isEmpty
                                                  ? const SizedBox()
                                                  : SizedBox(
                                                      width: 100.h,
                                                      child: CarouselSlider(
                                                        options:
                                                            CarouselOptions(
                                                          height: 110.h,
                                                          viewportFraction: 1,
                                                          autoPlay: true,
                                                        ),
                                                        items: data.imagePath!
                                                            .map((i) {
                                                          return Container(
                                                            height: 110.h,
                                                            width: 100.h,
                                                            decoration: BoxDecoration(
                                                                color: AppColors
                                                                    .imageBgColor,
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(18
                                                                            .r),
                                                                image: DecorationImage(
                                                                    image: CachedNetworkImageProvider(i
                                                                        .toString()),
                                                                    fit: BoxFit
                                                                        .fitHeight)),
                                                          );
                                                        }).toList(),
                                                      ),
                                                    ),
                                              HSpace(17.w),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Padding(
                                                      padding: EdgeInsets.only(
                                                          right: 16.w),
                                                      child: Text(
                                                          data.title.toString(),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: context
                                                              .t.bodyLarge),
                                                    ),
                                                    VSpace(1.h),
                                                    Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                                right: 16.w),
                                                        child: Text(
                                                            data.details
                                                                .toString(),
                                                            maxLines: 2,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: context
                                                                .t.bodySmall)),
                                                    VSpace(14.h),
                                                    Row(
                                                      children: [
                                                        if (buyIdCtrl.my_id !=
                                                            data.userId)
                                                          Material(
                                                            color: Colors
                                                                .transparent,
                                                            child: AppButton(
                                                              buttonWidth:
                                                                  109.w,
                                                              buttonHeight:
                                                                  32.h,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          16.r),
                                                              onTap: () {
                                                                showDialog<
                                                                    void>(
                                                                  barrierDismissible:
                                                                      true,
                                                                  context:
                                                                      context,
                                                                  builder:
                                                                      (BuildContext
                                                                          context) {
                                                                    return GetBuilder<
                                                                            BuyIdController>(
                                                                        builder:
                                                                            (buyIdCtrl) {
                                                                      return Padding(
                                                                        padding: EdgeInsets.symmetric(
                                                                            vertical:
                                                                                60.h,
                                                                            horizontal: 30.w),
                                                                        child:
                                                                            Material(
                                                                          // Wrap with Material
                                                                          elevation:
                                                                              0,
                                                                          type:
                                                                              MaterialType.transparency,
                                                                          child:
                                                                              Center(
                                                                            child:
                                                                                Column(
                                                                              mainAxisAlignment: MainAxisAlignment.center,
                                                                              children: [
                                                                                Container(
                                                                                    width: context.mQuery.width,
                                                                                    decoration: BoxDecoration(color: AppThemes.getDarkBgColor(), borderRadius: BorderRadius.circular(32.r)),
                                                                                    child: Column(
                                                                                      children: [
                                                                                        Container(
                                                                                          height: 72.h,
                                                                                          width: double.maxFinite,
                                                                                          decoration: BoxDecoration(
                                                                                            color: Get.isDarkMode ? AppColors.darkCardColorDeep : AppColors.fillColorColor,
                                                                                            borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
                                                                                          ),
                                                                                          child: Stack(
                                                                                            alignment: Alignment.center,
                                                                                            children: [
                                                                                              Padding(
                                                                                                padding: Dimensions.kDefaultPadding,
                                                                                                child: Row(
                                                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                                  children: [
                                                                                                    Text(storedLanguage['Make Offer'] ?? "Make Offer", style: context.t.bodyMedium),
                                                                                                    InkResponse(
                                                                                                      onTap: () {
                                                                                                        Get.back();
                                                                                                      },
                                                                                                      child: Container(
                                                                                                        padding: EdgeInsets.all(7.h),
                                                                                                        decoration: BoxDecoration(
                                                                                                          color: Get.isDarkMode ? AppColors.darkBgColor : AppColors.whiteColor,
                                                                                                          shape: BoxShape.circle,
                                                                                                        ),
                                                                                                        child: Icon(
                                                                                                          Icons.close,
                                                                                                          size: 18.h,
                                                                                                        ),
                                                                                                      ),
                                                                                                    ),
                                                                                                  ],
                                                                                                ),
                                                                                              ),
                                                                                            ],
                                                                                          ),
                                                                                        ),
                                                                                        VSpace(24.h),
                                                                                        Padding(
                                                                                          padding: Dimensions.kDefaultPadding,
                                                                                          child: Column(
                                                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                                                            children: [
                                                                                              Text(storedLanguage['Amount'] ?? 'Amount', style: context.t.displayMedium),
                                                                                              VSpace(8.h),
                                                                                              Row(
                                                                                                children: [
                                                                                                  Expanded(
                                                                                                    child: Container(
                                                                                                      height: 45.h,
                                                                                                      decoration: BoxDecoration(
                                                                                                        color: AppThemes.getFillColor(),
                                                                                                        borderRadius: BorderRadius.only(
                                                                                                          topLeft: Radius.circular(24.r),
                                                                                                          bottomLeft: Radius.circular(24.r),
                                                                                                        ),
                                                                                                        border: Border.all(color: AppColors.mainColor, width: .2),
                                                                                                      ),
                                                                                                      child: Center(
                                                                                                        child: AppTextField(
                                                                                                          keyboardType: TextInputType.number,
                                                                                                          inputFormatters: <TextInputFormatter>[
                                                                                                            FilteringTextInputFormatter.digitsOnly,
                                                                                                          ],
                                                                                                          contentPadding: EdgeInsets.only(left: 15.w, right: 15.w),
                                                                                                          controller: buyIdCtrl.amountCtrl,
                                                                                                          hinText: storedLanguage['Enter amount'] ?? 'Enter amount',
                                                                                                        ),
                                                                                                      ),
                                                                                                    ),
                                                                                                  ),
                                                                                                  Container(
                                                                                                    height: 45.h,
                                                                                                    width: 64.w,
                                                                                                    alignment: Alignment.center,
                                                                                                    decoration: BoxDecoration(
                                                                                                      color: Get.isDarkMode ? AppColors.darkCardColorDeep : AppColors.fillColorColor,
                                                                                                      borderRadius: BorderRadius.only(
                                                                                                        topRight: Radius.circular(24.r),
                                                                                                        bottomRight: Radius.circular(24.r),
                                                                                                      ),
                                                                                                      border: Border(bottom: BorderSide(color: AppColors.mainColor, width: .2), top: BorderSide(color: AppColors.mainColor, width: .2), right: BorderSide(color: AppColors.mainColor, width: .2)),
                                                                                                    ),
                                                                                                    child: Text('${HiveHelp.read(Keys.baseCurrency)}', style: context.t.displayMedium),
                                                                                                  ),
                                                                                                ],
                                                                                              ),
                                                                                              VSpace(16.h),
                                                                                              Text(storedLanguage['Description'] ?? 'Description', style: context.t.displayMedium),
                                                                                              VSpace(8.h),
                                                                                              CustomTextField(
                                                                                                height: 132.h,
                                                                                                contentPadding: EdgeInsets.only(left: 15.w, bottom: 0.h, top: 10.h, right: 15.w),
                                                                                                alignment: Alignment.topLeft,
                                                                                                minLines: 3,
                                                                                                maxLines: 6,
                                                                                                controller: buyIdCtrl.descriptionCtrl,
                                                                                                hintext: "",
                                                                                              ),
                                                                                              VSpace(32.h),
                                                                                              Material(
                                                                                                color: Colors.transparent,
                                                                                                child: AppButton(
                                                                                                  isLoading: buyIdCtrl.isOffering ? true : false,
                                                                                                  onTap: buyIdCtrl.isOffering
                                                                                                      ? null
                                                                                                      : () async {
                                                                                                          if (buyIdCtrl.amountCtrl.text.isEmpty) {
                                                                                                            Helpers.showSnackBar(msg: "Amount field is required");
                                                                                                          } else if (buyIdCtrl.descriptionCtrl.text.isEmpty) {
                                                                                                            Helpers.showSnackBar(msg: "Description field is required");
                                                                                                          } else {
                                                                                                            await buyIdCtrl.makeOffer(context: context, fields: {
                                                                                                              "sell_post_id": data.id.toString(),
                                                                                                              "amount": buyIdCtrl.amountCtrl.text,
                                                                                                              "description": buyIdCtrl.descriptionCtrl.text,
                                                                                                            });
                                                                                                          }
                                                                                                        },
                                                                                                  text: storedLanguage['Submit Now'] ?? 'Submit Now',
                                                                                                ),
                                                                                              ),
                                                                                              VSpace(20.h),
                                                                                            ],
                                                                                          ),
                                                                                        ),
                                                                                      ],
                                                                                    ))
                                                                              ],
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      );
                                                                    });
                                                                  },
                                                                );
                                                              },
                                                              text: storedLanguage[
                                                                      'Make Offer'] ??
                                                                  'Make Offer',
                                                              style: context
                                                                  .t.bodySmall
                                                                  ?.copyWith(
                                                                color: AppColors
                                                                    .whiteColor,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                fontSize: 14.sp,
                                                              ),
                                                            ),
                                                          ),
                                                        Expanded(
                                                          child: Container(
                                                            margin:
                                                                EdgeInsets.only(
                                                                    right:
                                                                        15.w),
                                                            alignment: Alignment
                                                                .centerRight,
                                                            child: Text(
                                                                "${HiveHelp.read(Keys.baseCurrencySymbol)}" +
                                                                    data.price
                                                                        .toString(),
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                style: context.t
                                                                    .bodyMedium),
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                    VSpace(16.h),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  })),
                        ),
                  if (buyIdCtrl.isLoadMore == true)
                    Padding(
                        padding: EdgeInsets.only(top: 10.h, bottom: 20.h),
                        child: Helpers.appLoader()),
                ],
              ),
            ),
          ),
        );
      });
    });
  }

  CustomAppBar buildAppbar(storedLanguage, BuildContext context) {
    return CustomAppBar(
      bgColor: Get.isDarkMode ? AppColors.darkBgColor : AppColors.bgColor,
      title: storedLanguage['Buy ID'] ?? "Buy ID",
      actions: [
        InkResponse(
          onTap: () {
            showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                isDismissible: true,
                shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(16))),
                builder: (context) => DraggableScrollableSheet(
                    initialChildSize: 0.8,
                    minChildSize: 0.2,
                    maxChildSize: 0.9,
                    expand: false,
                    builder: (_, controller) {
                      return GetBuilder<BuyIdController>(builder: (buyIdCtrl) {
                        return ListView(
                          controller: controller,
                          children: [
                            VSpace(48.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                  storedLanguage['Filter By Price'] ??
                                      'Filter By Price',
                                  style: context.t.displayMedium),
                            ),
                            GetBuilder<BuyIdController>(builder: (controller) {
                              return Slider(
                                min: 0,
                                max: 10000,
                                label: '${controller.val.toStringAsFixed(0)}',
                                onChanged: (values) {
                                  controller.val = values;
                                  if (values.floor() > 1) {
                                    controller.minPrice = "1";
                                    controller.maxPrice =
                                        values.floor().toString();
                                  } else if (values.floor() < 1) {
                                    controller.minPrice = null;
                                    controller.maxPrice = null;
                                  }

                                  controller.update();
                                },
                                value: controller.val,
                                divisions: 1000,
                                activeColor: AppColors.mainColor,
                                inactiveColor: Colors.grey,
                              );
                            }),
                            VSpace(20.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                  storedLanguage['Sort By'] ?? 'Sort By',
                                  style: context.t.bodyMedium),
                            ),
                            VSpace(10.h),
                            RadioListTile(
                              contentPadding: EdgeInsets.only(left: 5),
                              visualDensity: const VisualDensity(
                                  horizontal: VisualDensity.minimumDensity,
                                  vertical: VisualDensity.minimumDensity),
                              selectedTileColor: AppColors.mainColor,
                              activeColor: AppColors.mainColor,
                              title: Text(
                                'Latest',
                                style: context.t.bodyMedium,
                              ),
                              value: 1,
                              groupValue: buyIdCtrl.groupVal,
                              onChanged: (value) {
                                buyIdCtrl.groupVal = value;
                                buyIdCtrl.sortBy = "desc";
                                buyIdCtrl.minPrice = null;
                                buyIdCtrl.maxPrice = null;
                                buyIdCtrl.selectedCategoryList = [];
                                if (CreatePostController
                                    .to.categoryList.isNotEmpty) {
                                  buyIdCtrl.checkBoxValList = List.generate(
                                      CreatePostController
                                          .to.categoryList.length,
                                      (index) => false);
                                }

                                Get.back();
                                buyIdCtrl.resetDataAfterSearching();
                                buyIdCtrl.getBuyIdList(page: 1, sortBy: "desc");
                                buyIdCtrl.update();
                              },
                            ),
                            RadioListTile(
                              contentPadding: EdgeInsets.only(left: 5),
                              visualDensity: const VisualDensity(
                                  horizontal: VisualDensity.minimumDensity,
                                  vertical: VisualDensity.minimumDensity),
                              selectedTileColor: AppColors.mainColor,
                              activeColor: AppColors.mainColor,
                              title: Text(
                                'Price low to high',
                                style: context.t.bodyMedium,
                              ),
                              value: 2,
                              groupValue: buyIdCtrl.groupVal,
                              onChanged: (value) {
                                buyIdCtrl.groupVal = value;
                                buyIdCtrl.sortBy = "low_to_high";
                                Get.back();
                                buyIdCtrl.resetDataAfterSearching();
                                buyIdCtrl.getBuyIdList(
                                    page: 1, sortBy: "low_to_high");
                                buyIdCtrl.minPrice = null;
                                buyIdCtrl.maxPrice = null;
                                buyIdCtrl.selectedCategoryList = [];
                                if (CreatePostController
                                    .to.categoryList.isNotEmpty) {
                                  buyIdCtrl.checkBoxValList = List.generate(
                                      CreatePostController
                                          .to.categoryList.length,
                                      (index) => false);
                                }
                                buyIdCtrl.update();
                              },
                            ),
                            RadioListTile(
                              contentPadding: EdgeInsets.only(left: 5),
                              visualDensity: const VisualDensity(
                                  horizontal: VisualDensity.minimumDensity,
                                  vertical: VisualDensity.minimumDensity),
                              selectedTileColor: AppColors.mainColor,
                              activeColor: AppColors.mainColor,
                              title: Text(
                                'Price hight to low',
                                style: context.t.bodyMedium,
                              ),
                              value: 3,
                              groupValue: buyIdCtrl.groupVal,
                              onChanged: (value) {
                                buyIdCtrl.groupVal = value;
                                buyIdCtrl.sortBy = "high_to_low";
                                Get.back();
                                buyIdCtrl.resetDataAfterSearching();
                                buyIdCtrl.getBuyIdList(
                                    page: 1, sortBy: "high_to_low");
                                buyIdCtrl.minPrice = null;
                                buyIdCtrl.maxPrice = null;
                                buyIdCtrl.selectedCategoryList = [];
                                if (CreatePostController
                                    .to.categoryList.isNotEmpty) {
                                  buyIdCtrl.checkBoxValList = List.generate(
                                      CreatePostController
                                          .to.categoryList.length,
                                      (index) => false);
                                }
                                buyIdCtrl.update();
                              },
                            ),
                            VSpace(20.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                  storedLanguage['Categories'] ?? 'Categories',
                                  style: context.t.bodyMedium),
                            ),
                            VSpace(16.h),
                            CreatePostController.to.categoryList.isEmpty
                                ? const SizedBox()
                                : ListView.builder(
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    itemCount: CreatePostController
                                        .to.categoryList.length,
                                    itemBuilder: (context, i) {
                                      var data = CreatePostController
                                          .to.categoryList[i];
                                      return GetBuilder<BuyIdController>(
                                          builder: (controller) {
                                        return SizedBox(
                                          height: 40.h,
                                          child: InkWell(
                                            onTap: () {
                                              controller.checkBoxValList[i] =
                                                  !controller
                                                      .checkBoxValList[i];
                                              if (!controller
                                                      .selectedCategoryList
                                                      .contains(data.id) &&
                                                  controller
                                                          .checkBoxValList[i] ==
                                                      true) {
                                                controller.selectedCategoryList
                                                    .add(data.id);
                                              } else if (controller
                                                      .selectedCategoryList
                                                      .contains(data.id) &&
                                                  controller
                                                          .checkBoxValList[i] ==
                                                      false) {
                                                controller.selectedCategoryList
                                                    .remove(data.id);
                                              }
                                              controller.update();
                                            },
                                            child: Row(
                                              children: [
                                                Transform.scale(
                                                  scale: .8,
                                                  child: Checkbox(
                                                    value: controller
                                                        .checkBoxValList[i],
                                                    activeColor:
                                                        AppColors.mainColor,
                                                    checkColor:
                                                        AppColors.whiteColor,
                                                    onChanged: (v) {},
                                                  ),
                                                ),
                                                Text(
                                                  CreatePostController
                                                      .to
                                                      .categoryList[i]
                                                      .details!
                                                      .name
                                                      .toString(),
                                                  style: context.t.bodySmall
                                                      ?.copyWith(
                                                          color: Get.isDarkMode
                                                              ? AppColors
                                                                  .whiteColor
                                                              : AppColors
                                                                  .blackColor),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      });
                                    }),
                            VSpace(20.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 20),
                              child: InkWell(
                                onTap: () {
                                  Get.back();
                                  buyIdCtrl.resetDataAfterSearching();
                                  buyIdCtrl.sortBy = null;
                                  buyIdCtrl.getBuyIdList(
                                      page: 1,
                                      minPrice: buyIdCtrl.minPrice,
                                      maxPrice: buyIdCtrl.maxPrice,
                                      sortByCategory: buyIdCtrl
                                          .selectedCategoryList
                                          .join(','));
                                },
                                child: Container(
                                  height: 52.h,
                                  width: double.maxFinite,
                                  decoration: BoxDecoration(
                                    color: AppColors.mainColor,
                                    borderRadius: BorderRadius.circular(32.r),
                                  ),
                                  child: Row(
                                    children: [
                                      HSpace(24.w),
                                      Text(
                                        storedLanguage['Filter Now'] ??
                                            'Filter Now',
                                        style: context.t.bodyLarge?.copyWith(
                                            color: AppColors.whiteColor),
                                      ),
                                      const Spacer(),
                                      Container(
                                        padding: EdgeInsets.all(8.h),
                                        decoration: BoxDecoration(
                                          color: AppColors.whiteColor,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Image.asset(
                                          '$rootImageDir/filter.png',
                                          color: AppColors.blackColor,
                                          height: 18.h,
                                        ),
                                      ),
                                      HSpace(8.w),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            VSpace(10.h),
                          ],
                        );
                      });
                    }));
          },
          child: Container(
            width: 34.h,
            height: 34.h,
            padding: EdgeInsets.all(10.5.h),
            decoration: BoxDecoration(
              color: Get.isDarkMode ? AppColors.darkBgColor : AppColors.black5,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.mainColor, width: .2),
            ),
            child: Image.asset(
              "$rootImageDir/filter_3.png",
              height: 32.h,
              width: 32.h,
              color:
                  Get.isDarkMode ? AppColors.whiteColor : AppColors.blackColor,
              fit: BoxFit.fitHeight,
            ),
          ),
        ),
        HSpace(20.w),
      ],
    );
  }
}
