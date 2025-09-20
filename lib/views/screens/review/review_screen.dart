import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/controllers/topup_review_controller.dart';
import 'package:gamers_arena/views/widgets/text_theme_extension.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:readmore/readmore.dart';
import '../../../../config/app_colors.dart';
import '../../../config/dimensions.dart';
import '../../../config/styles.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/spacing.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<ReviewController>(builder: (_) {
      return Scaffold(
        appBar: CustomAppBar(title: storedLanguage['Review'] ?? "Review"),
        body: RefreshIndicator(
          color: AppColors.mainColor,
          triggerMode: RefreshIndicatorTriggerMode.onEdge,
          onRefresh: () async {
            _.resetDataAfterSearching(isFromOnRefreshIndicator: true);
            await _.getReviewList(
                page: 1, topupId: _.topupId, cardId: _.cardId);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            controller: _.scrollController,
            child: Padding(
              padding: Dimensions.kDefaultPadding,
              child: Column(
                children: [
                  VSpace(60.h),
                  _.isLoading
                      ? Helpers.appLoader()
                      : _.reviewList.isEmpty
                          ? Helpers.notFound()
                          : ListView.builder(
                              itemCount: _.reviewList.length,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemBuilder: (c, index) {
                                var data = _.reviewList[index];
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 40.h),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 42.h,
                                            height: 42.h,
                                            decoration: data.user == null ||
                                                    data.user!.imgPath == null
                                                ? BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    border: Border.all(
                                                        color:
                                                            AppColors.mainColor,
                                                        width: 1.7.h),
                                                  )
                                                : BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    border: Border.all(
                                                        color:
                                                            AppColors.mainColor,
                                                        width: 1.7.h),
                                                    image: DecorationImage(
                                                        image:
                                                            CachedNetworkImageProvider(
                                                                data.user!
                                                                    .imgPath
                                                                    .toString()),
                                                        fit: BoxFit.cover),
                                                  ),
                                            child: data.user == null ||
                                                    data.user!.imgPath == null
                                                ? Text(data.user!.firstname!
                                                    .toString()
                                                    .substring(0))
                                                : SizedBox(),
                                          ),
                                          HSpace(12.w),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  data.user?.firstname +
                                                      " " +
                                                      data.user?.lastname
                                                          .toString(),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: context.t.bodyMedium
                                                      ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w400),
                                                ),
                                                VSpace(5.h),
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
                                                      itemSize: 14.h,
                                                      unratedColor: Get
                                                              .isDarkMode
                                                          ? AppColors.black60
                                                          : AppColors.black30,
                                                      itemBuilder:
                                                          (context, _) => Icon(
                                                        Icons.star,
                                                        color: AppColors
                                                            .yellowColor,
                                                        size: 14.h,
                                                      ),
                                                      onRatingUpdate: (v) {},
                                                    )
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          Text(
                                            "${DateFormat('MMM dd, yyyy').format(DateTime.parse(data.createdAt.toString()))}",
                                            style: context.t.bodySmall,
                                          ),
                                        ],
                                      ),
                                      VSpace(15.h),
                                      ReadMoreText(data.comment.toString(),
                                          trimLines: 5,
                                          colorClickableText:
                                              AppColors.mainColor,
                                          preDataTextStyle: context.t.bodySmall,
                                          postDataTextStyle:
                                              context.t.bodySmall,
                                          trimMode: TrimMode.Length,
                                          trimCollapsedText:
                                              storedLanguage['Show more'] ??
                                                  'Show more',
                                          trimExpandedText:
                                              storedLanguage['Show less'] ??
                                                  ' Show less',
                                          lessStyle: context.t.displayMedium
                                              ?.copyWith(
                                                  height: 1.5,
                                                  color: AppColors.mainColor),
                                          moreStyle: context.t.displayMedium
                                              ?.copyWith(
                                                  height: 1.5,
                                                  color: AppColors.mainColor),
                                          style: TextStyle(
                                              fontSize: 15.sp,
                                              fontFamily: Styles.appFontFamily,
                                              fontWeight: FontWeight.w400,
                                              height: 1.5,
                                              color: Get.isDarkMode
                                                  ? AppColors.black30
                                                  : AppColors.paragraphColor)),
                                    ],
                                  ),
                                );
                              },
                            ),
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
}
