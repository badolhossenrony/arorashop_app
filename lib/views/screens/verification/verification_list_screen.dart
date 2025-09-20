import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../config/app_colors.dart';
import '../../../config/dimensions.dart';
import '../../../controllers/verification_controller.dart';
import '../../../themes/themes.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/spacing.dart';
import 'identity_verification_screen.dart';

class VerificationListScreen extends StatelessWidget {
  final bool? isFromCheckStatus;
  const VerificationListScreen({super.key, this.isFromCheckStatus = false});

  @override
  Widget build(BuildContext context) {
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    TextTheme t = Theme.of(context).textTheme;
    return GetBuilder<VerificationController>(builder: (verifyCtrl) {
      return Scaffold(
        appBar: CustomAppBar(
          title: storedLanguage['KYC information'] ?? 'KYC information',
        ),
        body: RefreshIndicator(
          color: AppColors.mainColor,
          onRefresh: () async {
            await verifyCtrl.getVerificationList();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: Dimensions.kDefaultPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VSpace(20.h),
                  if (verifyCtrl.isLoading == false &&
                      verifyCtrl.categoryNameList.isNotEmpty) ...[
                    for (var j in verifyCtrl.categoryNameList)
                      if (!verifyCtrl.userVerifiedKycList.contains(j.id))
                        Column(
                          children: [
                            Container(
                              width: double.infinity,
                              margin: EdgeInsets.only(bottom: 10.h),
                              padding: EdgeInsets.symmetric(
                                  vertical: 8.h, horizontal: 12.w),
                              decoration: BoxDecoration(
                                border: Border(
                                    bottom: BorderSide(
                                        color: AppColors.redColor, width: .2),
                                    right: BorderSide(
                                        color: AppColors.redColor, width: .2),
                                    top: BorderSide(
                                        color: AppColors.redColor, width: .2),
                                    left: BorderSide(
                                        color: AppColors.redColor,
                                        width: 10.w)),
                                borderRadius: Dimensions.kBorderRadius / 3,
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.info,
                                      color:
                                          AppColors.redColor.withOpacity(.8)),
                                  HSpace(8.w),
                                  Text(
                                    j.categoryName + " is Required",
                                    style: t.bodySmall
                                        ?.copyWith(color: AppColors.redColor),
                                  ),
                                ],
                              ),
                            ),
                            VSpace(20.h),
                            Container(
                              width: double.infinity,
                              height: 1,
                              color: AppThemes.getSliderInactiveColor(),
                            ),
                            VSpace(20.h),
                          ],
                        ),
                  ],
                  verifyCtrl.isLoading
                      ? Helpers.appLoader()
                      : verifyCtrl.categoryNameList.isEmpty
                          ? Helpers.notFound()
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: verifyCtrl.categoryNameList.length,
                              itemBuilder: (context, i) {
                                var data = verifyCtrl.categoryNameList[i];
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 10.h),
                                  child: ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          Dimensions.kBorderRadius / 2,
                                    ),
                                    onTap: () async {
                                      verifyCtrl.selectedCategoryName =
                                          data.categoryName;
                                      verifyCtrl.update();
                                      await verifyCtrl.filterData();
                                      Get.to(() => IdentityVerificationScreen(
                                          id: data.id.toString(),
                                          verificationType: data.categoryName));
                                    },
                                    leading: Container(
                                        height: 36.h,
                                        width: 36.h,
                                        padding: EdgeInsets.all(8.h),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(18.r),
                                          color: AppThemes.getFillColor(),
                                        ),
                                        child: Image.asset(
                                          !verifyCtrl.userVerifiedKycList
                                                  .contains(data.id)
                                              ? "$rootImageDir/required.png"
                                              : "$rootImageDir/tick-mark.png",
                                        )),
                                    title: Text(data.categoryName,
                                        style: t.displayMedium),
                                    trailing: Container(
                                      height: 30.h,
                                      width: 30.h,
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(6.r),
                                        color: AppThemes.getFillColor(),
                                      ),
                                      child: Icon(
                                        Icons.arrow_forward_ios,
                                        size: 16.h,
                                        color: AppThemes.getGreyColor(),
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
