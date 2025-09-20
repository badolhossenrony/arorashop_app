import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/controllers/verification_controller.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:photo_view/photo_view.dart';
import '../../../../config/app_colors.dart';
import '../../../controllers/app_controller.dart';
import '../../../controllers/profile_controller.dart';
import '../../../routes/routes_name.dart';
import '../../../themes/themes.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/spacing.dart';

class ProfileSettingScreen extends StatelessWidget {
  final bool? isFromHomePage;
  final bool? isIdentityVerification;
  final bool? isAddressVerification;
  const ProfileSettingScreen(
      {super.key,
      this.isFromHomePage = false,
      this.isIdentityVerification = false,
      this.isAddressVerification = false});

  @override
  Widget build(BuildContext context) {
    Get.put(ProfileController());

    TextTheme t = Theme.of(context).textTheme;
    return GetBuilder<AppController>(builder: (_) {
      var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
      return GetBuilder<ProfileController>(builder: (profileController) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) {
              return;
            }
            if (isIdentityVerification == true ||
                isAddressVerification == true) {
              Get.offAllNamed(RoutesName.bottomNavBar);
            } else {
              Get.back();
            }
          },
          child: Scaffold(
            appBar: CustomAppBar(
              bgColor: AppColors.mainColor.withOpacity(.01),
              title: storedLanguage['Profile Settings'] ?? "Profile Settings",
              toolberHeight: 100.h,
              prefferSized: 100.h,
              leading: isFromHomePage == true ||isIdentityVerification == true
                  ? IconButton(
                      onPressed: () {
                        if (isIdentityVerification == true ||
                            isAddressVerification == true) {
                          Get.offAllNamed(RoutesName.bottomNavBar);
                        } else {
                          Get.back();
                        }
                      },
                      icon: Container(
                        width: 34.h,
                        height: 34.h,
                        padding: EdgeInsets.all(10.5.h),
                        decoration: BoxDecoration(
                          color: Get.isDarkMode
                              ? AppColors.darkBgColor
                              : AppColors.black5,
                          borderRadius: BorderRadius.circular(12.r),
                          border:
                              Border.all(color: AppColors.mainColor, width: .2),
                        ),
                        child: Image.asset(
                          "$rootImageDir/back.png",
                          height: 32.h,
                          width: 32.h,
                          color: Get.isDarkMode
                              ? AppColors.whiteColor
                              : AppColors.blackColor,
                          fit: BoxFit.fitHeight,
                        ),
                      ))
                  : const SizedBox(),
            ),
            body: SingleChildScrollView(
              child: Column(
                children: [
                  // HEADER PORTION
                  GestureDetector(
                    onTap: () {
                      if (Get.find<ProfileController>().userPhoto != '') {
                        Get.to(() => Scaffold(
                            appBar: const CustomAppBar(title: ""),
                            body: PhotoView(
                              imageProvider: NetworkImage(
                                  Get.find<ProfileController>().userPhoto),
                            )));
                      }
                    },
                    child: Container(
                      height: 110.h,
                      width: 110.h,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24.r),
                          border: Border.all(
                            color: Get.isDarkMode
                                ? AppColors.darkCardColor
                                : AppColors.black30,
                            width: 4.h,
                          ),
                          color: AppColors.imageBgColor,
                          image: Get.find<ProfileController>().isLoading ||
                                  Get.find<ProfileController>().userPhoto == ''
                              ? DecorationImage(
                                  image: AssetImage(
                                    "$rootImageDir/avatar.webp",
                                  ),
                                  fit: BoxFit.cover,
                                )
                              : DecorationImage(
                                  image: CachedNetworkImageProvider(
                                    Get.find<ProfileController>().userPhoto,
                                  ),
                                  fit: BoxFit.cover,
                                )),
                    ),
                  ),
                  VSpace(12.h),
                  Text(
                      Get.find<ProfileController>().isLoading
                          ? ""
                          : Get.find<ProfileController>().userName,
                      style: t.bodyLarge),
                  VSpace(5.h),
                  Text(
                      Get.find<ProfileController>().isLoading
                          ? ""
                          : Get.find<ProfileController>().join_date == ""
                              ? ""
                              : storedLanguage['Joined At'] ??
                                  "Joined At " +
                                      DateFormat("dd MMM yyyy").format(
                                          DateTime.parse(
                                              Get.find<ProfileController>()
                                                  .join_date)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySmall
                          ?.copyWith(color: AppThemes.getBlack50Color())),

                  VSpace(35.h),

                  // FOOTER PORTION
                  Container(
                    width: double.maxFinite,
                    padding:
                        EdgeInsets.symmetric(vertical: 24.h, horizontal: 24.w),
                    decoration: BoxDecoration(
                      color: AppThemes.getFillColor(),
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(color: AppColors.mainColor, width: .2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          storedLanguage['Theme'] ?? "Theme",
                          style: t.bodyLarge?.copyWith(
                              color: AppColors.mainColor,
                              fontWeight: FontWeight.w400),
                        ),
                        VSpace(10.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  height: 38.h,
                                  width: 38.h,
                                  padding: EdgeInsets.all(7.h),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18.r),
                                    color: AppColors.mainColor.withOpacity(.1),
                                  ),
                                  child: Image.asset(
                                    Get.isDarkMode
                                        ? "$rootImageDir/light.png"
                                        : "$rootImageDir/moon.png",
                                    color: AppColors.mainColor,
                                  ),
                                ),
                                HSpace(10.w),
                                Text(
                                  storedLanguage['Dark Mode'] ?? "Dark Mode",
                                  style: t.bodyLarge
                                      ?.copyWith(fontWeight: FontWeight.w400),
                                ),
                              ],
                            ),
                            Transform.scale(
                                scale: .8,
                                child: Switch(
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  thumbColor: WidgetStatePropertyAll(
                                      AppThemes.getGreyColor()),
                                  trackColor: WidgetStatePropertyAll(
                                      !Get.isDarkMode
                                          ? Colors.grey.shade300
                                          : AppColors.mainColor),
                                  value: HiveHelp.read(Keys.isDark) ?? true,
                                  onChanged: _.onChanged,
                                )),
                          ],
                        ),
                      ],
                    ),
                  ),
                  VSpace(24.h),
                  Container(
                    padding:
                        EdgeInsets.symmetric(vertical: 32.h, horizontal: 20.w),
                    decoration: BoxDecoration(
                      color: AppThemes.getFillColor(),
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(24.r)),
                      border: Border(
                          top: BorderSide(
                              color: AppColors.mainColor, width: .2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        VSpace(32.h),
                        Text(
                          storedLanguage['Profile Settings'] ??
                              "Profile Settings",
                          style: t.bodyLarge?.copyWith(
                              color: AppColors.mainColor,
                              fontWeight: FontWeight.w400),
                        ),
                        VSpace(25.h),
                        ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: 6,
                            itemBuilder: (context, i) {
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                onTap: () {
                                  if (i == 0) {
                                    Get.find<AppController>().getLanguageList();
                                    Get.toNamed(RoutesName.editProfileScreen);
                                  } else if (i == 1) {
                                    Get.toNamed(
                                        RoutesName.changePasswordScreen);
                                  } else if (i == 2) {
                                    Get.find<VerificationController>()
                                        .getVerificationList();
                                    Get.toNamed(
                                        RoutesName.verificationListScreen);
                                  } else if (i == 3) {
                                    Get.find<VerificationController>()
                                        .getTwoFa();
                                    Get.toNamed(
                                        RoutesName.twoFaVerificationScreen);
                                  } else if (i == 4) {
                                    Get.toNamed(RoutesName.deleteAccountScreen);
                                  } else {
                                    buildLogoutDialog(
                                        context, t, storedLanguage);
                                  }
                                },
                                leading: Container(
                                  height: 36.h,
                                  width: 36.h,
                                  padding: EdgeInsets.all(10.h),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18.r),
                                    color: i == 0
                                        ? AppColors.topupColor.withOpacity(.1)
                                        : i == 1
                                            ? AppColors.voucherColor
                                                .withOpacity(.1)
                                            : i == 2
                                                ? AppColors.topupColor
                                                    .withOpacity(.1)
                                                : i == 3
                                                    ? AppColors.mainColor
                                                        .withOpacity(.1)
                                                    : i == 4
                                                        ? AppColors.redColor
                                                            .withOpacity(.1)
                                                        : AppColors
                                                            .giftcardColor
                                                            .withOpacity(.1),
                                  ),
                                  child: i == 0
                                      ? Image.asset(
                                          "$rootImageDir/profile_edit.png")
                                      : i == 1
                                          ? Image.asset(
                                              "$rootImageDir/lock_main.png")
                                          : i == 2
                                              ? Image.asset(
                                                  "$rootImageDir/verification.png")
                                              : i == 3
                                                  ? Image.asset(
                                                      "$rootImageDir/2fa.png")
                                                  : i == 4
                                                      ? Image.asset(
                                                          "$rootImageDir/delete_account.png",
                                                          color: AppColors
                                                              .redColor,
                                                        )
                                                      : Image.asset(
                                                          "$rootImageDir/log_out.png"),
                                ),
                                title: Text(
                                    i == 0
                                        ? storedLanguage['Edit Profile'] ??
                                            "Edit Profile"
                                        : i == 1
                                            ? storedLanguage[
                                                    'Change Password'] ??
                                                "Change Password"
                                            : i == 2
                                                ? storedLanguage[
                                                        'KYC information'] ??
                                                    "KYC information"
                                                : i == 3
                                                    ? storedLanguage[
                                                            '2FA Security'] ??
                                                        "2FA Security"
                                                    : i == 4
                                                        ? storedLanguage[
                                                                'Delete Account'] ??
                                                            "Delete Account"
                                                        : storedLanguage[
                                                                'Log Out'] ??
                                                            "Log Out",
                                    style: t.displayMedium),
                                trailing: i == 5
                                    ? const SizedBox.shrink()
                                    : Container(
                                        height: 36.h,
                                        width: 36.h,
                                        padding: EdgeInsets.all(10.h),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(6.r),
                                          color: AppThemes.getDarkCardColor(),
                                        ),
                                        child: Icon(
                                          Icons.arrow_forward_ios,
                                          size: 16.h,
                                          color: AppThemes.getGreyColor(),
                                        ),
                                      ),
                              );
                            }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      });
    });
  }

  Future<dynamic> buildLogoutDialog(
      BuildContext context, TextTheme t, storedLanguage) {
    return showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text(
            storedLanguage['Log Out'] ?? "Log Out",
            style: t.bodyLarge?.copyWith(fontSize: 20.sp),
          ),
          content: Text(
            storedLanguage['Do you want to Log Out?'] ??
                "Do you want to Log Out?",
            style: t.bodyMedium,
          ),
          actions: [
            MaterialButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(
                  storedLanguage['No'] ?? "No",
                  style: t.bodyLarge,
                )),
            MaterialButton(
                onPressed: () async {
                  HiveHelp.remove(Keys.token);
                  Get.offAllNamed(RoutesName.loginScreen);
                },
                child: Text(
                  storedLanguage['Yes'] ?? "Yes",
                  style: t.bodyLarge,
                )),
          ],
        );
      },
    );
  }
}
