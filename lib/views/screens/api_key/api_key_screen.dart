import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gamers_arena/config/dimensions.dart';
import 'package:gamers_arena/controllers/api_key_controller.dart';
import 'package:gamers_arena/themes/themes.dart';
import 'package:gamers_arena/views/widgets/app_button.dart';
import 'package:gamers_arena/views/widgets/custom_appbar.dart';
import 'package:gamers_arena/views/widgets/spacing.dart';
import 'package:get/get.dart';
import '../../../config/app_colors.dart';
import '../../../utils/services/helpers.dart';
import '../../widgets/custom_textfield.dart';

class ApiKeyScreen extends StatelessWidget {
  const ApiKeyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    TextTheme t = Theme.of(context).textTheme;
    return GetBuilder<ApiKeyController>(builder: (_) {
      return Scaffold(
        appBar: const CustomAppBar(title: 'Api Key'),
        body: RefreshIndicator(
          color: AppColors.mainColor,
          onRefresh: () async {
            await _.getApiKey(isGenerating: false);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: Dimensions.kDefaultPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VSpace(30.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Api Key", style: t.bodyLarge),
                      AppButton(
                        buttonWidth: 160.w,
                        buttonHeight: 40.h,
                        onTap: () async {
                          await _.generateApiKey(isGenerating: true);
                        },
                        text: 'Generate Key',
                      ),
                    ],
                  ),
                  VSpace(80.h),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                    decoration: BoxDecoration(
                        color: AppThemes.getFillColor(),
                        borderRadius: BorderRadius.circular(8.r)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Public Key:", style: t.displayMedium),
                        VSpace(10.h),
                        CustomTextField(
                          readOnly: true,
                          height: 45.h,
                          hintext: "",
                          isSuffixIcon: true,
                          isPrefixIcon: true,
                          obsCureText: _.isPublicKeyShow != true ? true : false,
                          prefixIcon:
                              _.isPublicKeyShow != true ? 'hide' : 'show',
                          suffixIcon: 'copy',
                          suffixFit: BoxFit.fitHeight,
                          suffixIconSize: 14.h,
                          preffixIconSize: 18.h,
                          controller: _.publicKeyCtrl,
                          onPreffixPressed: () {
                            _.isPublicKeyShow = !_.isPublicKeyShow;
                            _.update();
                          },
                          onSuffixPressed: () {
                            ScaffoldMessenger.of(context)
                                .removeCurrentSnackBar();
                            Clipboard.setData(new ClipboardData(
                                text: "${_.publicKeyCtrl.text}"));

                            Helpers.showSnackBar(
                                msg: "Copied Successfully",
                                title: 'Success',
                                bgColor: AppColors.greenColor);
                          },
                        ),
                        VSpace(30.h),
                        Text("Secret Key:", style: t.displayMedium),
                        VSpace(10.h),
                        CustomTextField(
                          readOnly: true,
                          height: 45.h,
                          hintext: "",
                          isSuffixIcon: true,
                          isPrefixIcon: true,
                          obsCureText: _.isSecretKeyShow != true ? true : false,
                          prefixIcon:
                              _.isSecretKeyShow != true ? 'hide' : 'show',
                          suffixIcon: 'copy',
                          suffixFit: BoxFit.fitHeight,
                          suffixIconSize: 14.h,
                          preffixIconSize: 18.h,
                          controller: _.secretKeyCtrl,
                          onPreffixPressed: () {
                            _.isSecretKeyShow = !_.isSecretKeyShow;
                            _.update();
                          },
                          onSuffixPressed: () {
                            ScaffoldMessenger.of(context)
                                .removeCurrentSnackBar();
                            Clipboard.setData(new ClipboardData(
                                text: "${_.secretKeyCtrl.text}"));

                            Helpers.showSnackBar(
                                msg: "Copied Successfully",
                                title: 'Success',
                                bgColor: AppColors.greenColor);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
