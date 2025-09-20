import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../config/app_colors.dart';
import '../../../config/dimensions.dart';
import '../../../controllers/auth_controller.dart';
import '../../../routes/routes_name.dart';
import '../../../themes/themes.dart';
import '../../../utils/services/helpers.dart';
import '../../widgets/app_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/spacing.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    TextTheme t = Theme.of(context).textTheme;
    AuthController controller = Get.find<AuthController>();
    return GetBuilder<AuthController>(builder: (_) {
      return Scaffold(
          body: SingleChildScrollView(
        child: Padding(
          padding: Dimensions.kDefaultPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VSpace(100.h),
              Text("Create Account", style: t.titleMedium?.copyWith(fontSize: 24.sp,)),
              VSpace(5.h),
              Text("Hello there, Sign Up to continue!",
                  style: t.bodySmall
                      ?.copyWith(fontSize: 14.sp,color: AppThemes.getBlack20Color())),
              VSpace(40.h),
              CustomTextField(
                hintext: "First Name",
                isPrefixIcon: true,
                prefixIcon: 'edit',
                controller: controller.signupFirstNameEditingController,
                onChanged: (v) {
                  controller.signupFirstNameVal = v;
                  controller.update();
                },
              ),
              VSpace(36.h),
              CustomTextField(
                hintext: "Last Name",
                isPrefixIcon: true,
                prefixIcon: 'edit',
                controller: controller.signupLastNameEditingController,
                onChanged: (v) {
                  controller.signupLastNameVal = v;
                  controller.update();
                },
              ),
              VSpace(36.h),
              CustomTextField(
                hintext: "Username",
                isPrefixIcon: true,
                prefixIcon: 'person',
                controller: controller.signUpUserNameEditingController,
                onChanged: (v) {
                  controller.signUpUserNameVal = v;
                  controller.update();
                },
              ),
              VSpace(36.h),
              CustomTextField(
                hintext: "Email Address",
                isPrefixIcon: true,
                prefixIcon: 'email',
                controller: controller.emailEditingController,
                onChanged: (v) {
                  controller.emailVal = v;
                  if (!v.contains('@')) {
                    controller.emailVal = "";
                  }
                  controller.update();
                },
              ),
              VSpace(36.h),
              Row(
                children: [
                  Container(
                    height: Dimensions.textFieldHeight,
                    decoration: BoxDecoration(
                      color: AppThemes.getFillColor(),
                      borderRadius: BorderRadius.circular(32.r),
                      border: Border.all(color: AppColors.mainColor, width: .2),
                    ),
                    child: CountryCodePicker(
                      padding: EdgeInsets.zero,
                      dialogBackgroundColor: AppThemes.getDarkCardColor(),
                      dialogTextStyle: t.bodyMedium?.copyWith(fontSize: 16.sp,),
                      flagWidth: 29.w,
                      textStyle:
                          t.displayMedium?.copyWith(color: AppColors.mainColor),
                      onChanged: (CountryCode countryCode) {
                        controller.countryCode = countryCode.code!;
                        controller.phoneCode = countryCode.dialCode!;
                      },
                      initialSelection: 'US',
                      showCountryOnly: false,
                      showOnlyCountryWhenClosed: false,
                      alignLeft: false,
                    ),
                  ),
                  HSpace(16.w),
                  Expanded(
                    child: CustomTextField(
                      hintext: "Phone Number",
                      isPrefixIcon: true,
                      prefixIcon: 'call',
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      controller: controller.phoneNumberEditingController,
                      onChanged: (v) {
                        controller.phoneNumberVal = v;
                        controller.update();
                      },
                    ),
                  ),
                ],
              ),
              VSpace(36.h),
              CustomTextField(
                hintext: "Password",
                isPrefixIcon: true,
                isSuffixIcon: true,
                obsCureText: controller.isNewPassShow ? true : false,
                prefixIcon: 'lock',
                suffixIcon: controller.isNewPassShow ? 'hide' : 'show',
                controller: controller.signUpPassEditingController,
                onChanged: (v) {
                  controller.signUpPassVal = v;
                  controller.update();
                },
                onSuffixPressed: () {
                  controller.isNewPassShow = !controller.isNewPassShow;
                  controller.update();
                },
              ),
              VSpace(36.h),
              CustomTextField(
                hintext: "Confirm Password",
                isPrefixIcon: true,
                isSuffixIcon: true,
                obsCureText: controller.isConfirmPassShow ? true : false,
                prefixIcon: 'lock',
                suffixIcon: controller.isConfirmPassShow ? 'hide' : 'show',
                controller: controller.confirmPassEditingController,
                onChanged: (v) {
                  controller.signUpConfirmPassVal = v;
                  controller.update();
                },
                onSuffixPressed: () {
                  controller.isConfirmPassShow = !controller.isConfirmPassShow;
                  controller.update();
                },
              ),
              VSpace(48.h),
              AppButton(
                text: "Register",
                isLoading: controller.isLoading ? true : false,
                bgColor: controller.signupFirstNameVal.isEmpty ||
                        controller.signupLastNameVal.isEmpty ||
                        controller.emailVal.isEmpty ||
                        controller.signUpUserNameVal.isEmpty ||
                        controller.phoneNumberVal.isEmpty ||
                        controller.signUpPassVal.isEmpty ||
                        controller.signUpConfirmPassVal.isEmpty
                    ? AppThemes.getInactiveColor()
                    : AppColors.mainColor,
                onTap: controller.signupFirstNameVal.isEmpty ||
                        controller.signupLastNameVal.isEmpty ||
                        controller.emailVal.isEmpty ||
                        controller.signUpUserNameVal.isEmpty ||
                        controller.phoneNumberVal.isEmpty ||
                        controller.signUpPassVal.isEmpty ||
                        controller.signUpConfirmPassVal.isEmpty
                    ? null
                    : controller.isLoading
                        ? null
                        : () async {
                            if (controller.signUpPassEditingController.text !=
                                controller.confirmPassEditingController.text) {
                              Helpers.showSnackBar(
                                  msg:
                                      "Your Password and Confirm Password didn't match!");
                            } else {
                              Helpers.hideKeyboard();
                              await controller.register();
                            }
                          },
              ),
              VSpace(10.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Already have an account?",
                    style: t.displayMedium
                        ?.copyWith(fontSize: 16.sp,color: AppThemes.getHintColor()),
                  ),
                  TextButton(
                    onPressed: () {
                      Get.toNamed(RoutesName.loginScreen);
                    },
                    child: Text(
                      "Login",
                      style:
                          t.displayMedium?.copyWith(fontSize: 16.sp,color: AppColors.mainColor),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ));
    });
  }
}
