import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/controllers/app_controller.dart';
import 'package:gamers_arena/controllers/profile_controller.dart';
import 'package:gamers_arena/utils/services/helpers.dart';
import 'package:gamers_arena/utils/services/localstorage/hive.dart';
import 'package:gamers_arena/utils/services/localstorage/keys.dart';
import 'package:gamers_arena/views/widgets/app_button.dart';
import 'package:gamers_arena/views/widgets/mediaquery_extension.dart';
import 'package:gamers_arena/views/widgets/text_theme_extension.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_view/photo_view.dart';
import '../../../../config/app_colors.dart';
import '../../../config/dimensions.dart';
import '../../../data/models/language_model.dart';
import '../../../themes/themes.dart';
import '../../../utils/app_constants.dart';
import '../../widgets/app_custom_dropdown.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/spacing.dart';

// ignore: must_be_immutable
class EditProfileScreen extends StatelessWidget {
  EditProfileScreen({super.key});

  var selectedLanguageVal;

  @override
  Widget build(BuildContext context) {
    TextTheme t = Theme.of(context).textTheme;
    Get.find<ProfileController>().isLanguageSelected = false;
    return GetBuilder<ProfileController>(builder: (profileController) {
      return GetBuilder<AppController>(builder: (appController) {
        var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
        return Scaffold(
          backgroundColor: Get.isDarkMode
              ? AppColors.darkCardColor
              : AppColors.fillColorColor,
          appBar: CustomAppBar(
            bgColor: Get.isDarkMode
                ? AppColors.darkCardColor
                : AppColors.fillColorColor,
            isReverseIconBgColor: true,
            title: storedLanguage['Edit Profile'] ?? "Edit Profile",
          ),
          body: RefreshIndicator(
            color: AppColors.mainColor,
            onRefresh: () async {
              await profileController.getProfile();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: Dimensions.screenHeight * .1,
                  ),
                  Container(
                    height: Dimensions.screenHeight,
                    width: double.maxFinite,
                    padding: Dimensions.kDefaultPadding,
                    decoration: BoxDecoration(
                      color: AppThemes.getDarkBgColor(),
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20.r),
                          topRight: Radius.circular(20.r)),
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          top: -Dimensions.screenHeight * .07,
                          child: GestureDetector(
                            onTap: () {
                              if (Get.find<ProfileController>().userPhoto !=
                                  '') {
                                Get.to(() => Scaffold(
                                    appBar: const CustomAppBar(title: ""),
                                    body: PhotoView(
                                      imageProvider: NetworkImage(
                                          Get.find<ProfileController>()
                                              .userPhoto),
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
                                  image:
                                      Get.find<ProfileController>().isLoading ||
                                              Get.find<ProfileController>()
                                                      .userPhoto ==
                                                  ''
                                          ? DecorationImage(
                                              image: AssetImage(
                                                "$rootImageDir/avatar.webp",
                                              ),
                                              fit: BoxFit.cover,
                                            )
                                          : DecorationImage(
                                              image: CachedNetworkImageProvider(
                                                Get.find<ProfileController>()
                                                    .userPhoto,
                                              ),
                                              fit: BoxFit.cover,
                                            )),
                              alignment: Alignment.bottomRight,
                              child: Stack(
                                alignment: Alignment.bottomRight,
                                clipBehavior: Clip.none,
                                children: [
                                  Positioned(
                                    bottom: -9.h,
                                    right: -8.w,
                                    child: InkResponse(
                                      onTap: () async {
                                        await showbottomsheet(
                                            context, storedLanguage);
                                      },
                                      child: Container(
                                        padding: EdgeInsets.all(8.h),
                                        decoration: BoxDecoration(
                                          color: AppColors.mainColor,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.camera_alt_outlined,
                                          color: AppColors.whiteColor,
                                          size: 20.h,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                            child: profileController.isLoading
                                ? Helpers.appLoader()
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      VSpace(70.h),
                                      Text(
                                          storedLanguage['First Name'] ??
                                              "First Name",
                                          style: t.displayMedium),
                                      VSpace(10.h),
                                      CustomTextField(
                                        height: 50.h,
                                        hintext: storedLanguage[
                                                'Enter First Name'] ??
                                            "Enter First Name",
                                        controller: profileController
                                            .firstNameEditingController,
                                        contentPadding:
                                            EdgeInsets.only(left: 20.w),
                                      ),
                                      VSpace(24.h),
                                      Text(
                                          storedLanguage['Last Name'] ??
                                              "Last Name",
                                          style: t.displayMedium),
                                      VSpace(10.h),
                                      CustomTextField(
                                        height: 50.h,
                                        hintext:
                                            storedLanguage['Enter Last Name'] ??
                                                "Enter Last Name",
                                        controller: profileController
                                            .lastNameEditingController,
                                        contentPadding:
                                            EdgeInsets.only(left: 20.w),
                                      ),
                                      VSpace(24.h),
                                      Text(
                                          storedLanguage['Username'] ??
                                              "Username",
                                          style: t.displayMedium),
                                      VSpace(10.h),
                                      CustomTextField(
                                        height: 50.h,
                                        hintext: storedLanguage['Username'] ??
                                            "Username",
                                        controller: profileController
                                            .userNameEditingController,
                                        contentPadding:
                                            EdgeInsets.only(left: 20.w),
                                      ),
                                      VSpace(24.h),
                                      Text(
                                          storedLanguage['Email Address'] ??
                                              "Email Address",
                                          style: t.displayMedium),
                                      VSpace(10.h),
                                      CustomTextField(
                                        height: 50.h,
                                        hintext: storedLanguage[
                                                'Enter Email Address'] ??
                                            "Enter Email Address",
                                        controller: profileController
                                            .emailEditingController,
                                        contentPadding:
                                            EdgeInsets.only(left: 20.w),
                                      ),
                                      VSpace(24.h),
                                      Text(
                                          storedLanguage['Phone Number'] ??
                                              "Phone Number",
                                          style: t.displayMedium),
                                      VSpace(10.h),
                                      CustomTextField(
                                        height: 50.h,
                                        hintext:
                                            storedLanguage['Enter Number'] ??
                                                "Enter Number",
                                        controller: profileController
                                            .phoneNumberEditingController,
                                        contentPadding:
                                            EdgeInsets.only(left: 20.w),
                                        keyboardType: TextInputType.phone,
                                        inputFormatters: <TextInputFormatter>[
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                        ],
                                      ),
                                      VSpace(24.h),
                                      if (appController.languageList.isNotEmpty)
                                        Text(
                                            storedLanguage[
                                                    'Preferred Language'] ??
                                                "Preferred Language",
                                            style: t.displayMedium),
                                      if (appController.languageList.isNotEmpty)
                                        VSpace(10.h),
                                      if (appController.languageList.isNotEmpty)
                                        Container(
                                          height: 50.h,
                                          decoration: BoxDecoration(
                                            color: AppThemes.getFillColor(),
                                            borderRadius:
                                                Dimensions.kBorderRadius,
                                            border: Border.all(
                                                color: AppColors.mainColor,
                                                width: .2),
                                          ),
                                          child: AppCustomDropDown(
                                            height: 46.h,
                                            width: double.infinity,
                                            items: appController.languageList
                                                .map((Language e) => e.name)
                                                .toList(),
                                            selectedValue:
                                                selectedLanguageVal ??
                                                    profileController
                                                        .selectedLanguage,
                                            onChanged: (value) async {
                                              selectedLanguageVal = value;
                                              Language selectedList =
                                                  await appController
                                                      .languageList
                                                      .firstWhere((e) =>
                                                          e.name.toString() ==
                                                          value.toString());
                                              profileController
                                                      .selectedLanguageId =
                                                  selectedList.id.toString();
                                              profileController
                                                  .isLanguageSelected = true;
                                              profileController.update();
                                            },
                                            hint: storedLanguage[
                                                    'Select Language'] ??
                                                "Select Language",
                                            selectedStyle: t.displayMedium,
                                          ),
                                        ),
                                      VSpace(24.h),
                                      Text(
                                          storedLanguage['Address'] ??
                                              "Address",
                                          style: t.displayMedium),
                                      VSpace(10.h),
                                      CustomTextField(
                                        hintext:
                                            storedLanguage['Enter Address'] ??
                                                "Enter Address",
                                        controller: profileController
                                            .addressEditingController,
                                        contentPadding:
                                            EdgeInsets.only(left: 20.w),
                                      ),
                                      VSpace(24.h),
                                      Material(
                                        color: Colors.transparent,
                                        child: AppButton(
                                          isLoading:
                                              profileController.isUpdateProfile
                                                  ? true
                                                  : false,
                                          onTap: () async {
                                            Helpers.hideKeyboard();
                                            if (profileController
                                                    .isLanguageSelected ==
                                                true) {
                                              await appController
                                                  .getLanguageListBuyId(
                                                      id: profileController
                                                          .selectedLanguageId);
                                              await profileController
                                                  .validateEditProfile(context);
                                            } else if (profileController
                                                    .isLanguageSelected ==
                                                false) {
                                              await profileController
                                                  .validateEditProfile(context);
                                            }
                                          },
                                          text: storedLanguage[
                                                  'Update Profile'] ??
                                              'Update Profile',
                                        ),
                                      ),
                                    ],
                                  )),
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

  Future<dynamic> showbottomsheet(BuildContext context, storedLanguage) {
    return showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return GetBuilder<AppController>(builder: (_) {
          return GetBuilder<ProfileController>(builder: (profileController) {
            return SizedBox(
              height: context.mQuery.height * 0.2,
              width: double.infinity,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  SizedBox(height: 10.h),
                  GestureDetector(
                    onTap: () async {
                      Get.back();
                      profileController.pickImage(ImageSource.camera);
                    },
                    child: Container(
                      height: 80.h,
                      width: 150.w,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: AppThemes.getDarkBgColor(),
                          border: Border.all(
                              color: AppColors.mainColor, width: .2)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.camera_alt,
                            size: 35.h,
                            color: Get.isDarkMode
                                ? AppColors.whiteColor
                                : AppColors.black50,
                          ),
                          Text(
                            storedLanguage['Pick from Camera'] ??
                                'Pick from Camera',
                            style: context.t.bodySmall?.copyWith(
                                color: AppThemes.getIconBlackColor()),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 10.w,
                  ),
                  GestureDetector(
                    onTap: () async {
                      Get.back();
                      profileController.pickImage(ImageSource.gallery);
                    },
                    child: Container(
                      height: 80.h,
                      width: 150.w,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: AppThemes.getDarkBgColor(),
                          border: Border.all(
                              color: AppColors.mainColor, width: .2)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.camera,
                            size: 35.h,
                            color: Get.isDarkMode
                                ? AppColors.whiteColor
                                : AppColors.black50,
                          ),
                          Text(
                            storedLanguage['Pick from Gallery'] ??
                                'Pick from Gallery',
                            style: context.t.bodySmall?.copyWith(
                                color: AppThemes.getIconBlackColor()),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          });
        });
      },
    );
  }
}
