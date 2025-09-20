import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gamers_arena/data/repositories/profile_repo.dart';
import 'package:gamers_arena/utils/services/localstorage/hive.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../config/app_colors.dart';
import '../data/models/profile_model.dart';
import '../data/source/error/check_status.dart';
import '../routes/routes_name.dart';
import '../utils/services/helpers.dart';
import '../utils/services/localstorage/keys.dart';

class ProfileController extends GetxController {
  static ProfileController get to => Get.find<ProfileController>();

  bool isLoading = false;

  // -----------------------edit profile--------------------------
  TextEditingController firstNameEditingController = TextEditingController();
  TextEditingController lastNameEditingController = TextEditingController();
  TextEditingController userNameEditingController = TextEditingController();
  TextEditingController deleteEditingController = TextEditingController();
  TextEditingController emailEditingController = TextEditingController();
  TextEditingController phoneNumberEditingController = TextEditingController();
  TextEditingController addressEditingController = TextEditingController();

  Future validateEditProfile(context) async {
    if (firstNameEditingController.text.isEmpty) {
      Helpers.showSnackBar(
        msg: 'First Name is required',
      );
    } else if (lastNameEditingController.text.isEmpty) {
      Helpers.showSnackBar(
        msg: 'Last Name is required',
      );
    } else if (userNameEditingController.text.isEmpty) {
      Helpers.showSnackBar(
        msg: 'User Name is required',
      );
    } else if (emailEditingController.text.isEmpty) {
      Helpers.showSnackBar(
        msg: 'Email Address is required',
      );
    } else if (phoneNumberEditingController.text.isEmpty) {
      Helpers.showSnackBar(
        msg: 'Phone Nubmer is required',
      );
    } else {
      await updateProfile(context);
    }
  }

  List<ProfileModel> profileList = [];
  String userPhoto = '';
  String userName = '';
  String join_date = '';
  String addressVerificationMsg = "";
  String selectedLanguage = "";
  String selectedLanguageId = "1";
  bool isLanguageSelected = false;
  String userEmail = "";
  Future getProfile() async {
    isLoading = true;
    update();
    http.Response response = await ProfileRepo.getProfile();
    profileList.clear();
    isLoading = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      if (data['status'] == 'success') {
        profileList.add(ProfileModel.fromJson(data));
        if (profileList.isNotEmpty) {
          var data = profileList[0].message;
          _getInfo(data);
        }
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
      }
    } else {
      Helpers.showSnackBar(msg: '${"lfjlkdfjsdlkfs"}');
    }
  }

  _getInfo(Message? data) {
    userName =
        data == null ? '' : data.userFirstName! + " " + data.userLastName!;
    userEmail = data == null ? '' : data.userEmail ?? '';
    join_date = data == null ? '' : data.userJoinDate ?? "";
    addressVerificationMsg =
        data == null ? "" : data.userAddressVerifyMsg ?? "";
    userPhoto = data == null ? '' : data.userImage ?? "";
    firstNameEditingController.text =
        data == null ? '' : data.userFirstName ?? "";
    lastNameEditingController.text =
        data == null ? '' : data.userLastName ?? "";
    userNameEditingController.text =
        data == null ? '' : data.userUsername ?? "";
    emailEditingController.text = data == null ? '' : data.userEmail ?? "";
    phoneNumberEditingController.text =
        data == null ? '' : data.userPhone ?? "";
    addressEditingController.text = data == null ? '' : data.userAddress ?? "";
    dynamic userLanguageId = data == null ? 1 : data.userLanguageId ?? 1;
    selectedLanguageId = data == null ? "1" : data.userLanguageId.toString();
    var list = data!.languages!.firstWhere((e) => e.id == userLanguageId);
    selectedLanguage = list.name ?? "";
    HiveHelp.write(Keys.userEmail, userEmail);
    HiveHelp.write(Keys.UNIQUE_ID, join_date);
    HiveHelp.write(Keys.userPhone, phoneNumberEditingController.text);
  }

  bool isUpdateProfile = false;
  Future updateProfile(context) async {
    isUpdateProfile = true;
    update();
    http.Response response = await ProfileRepo.profileUpdate(data: {
      "firstname": firstNameEditingController.text,
      "lastname": lastNameEditingController.text,
      "username": userNameEditingController.text,
      "email": emailEditingController.text,
      "phone": phoneNumberEditingController.text,
      "language_id": selectedLanguageId,
      "address": addressEditingController.text,
    });
    isUpdateProfile = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      ApiStatus.checkStatus(data['status'], data['message']);
      if (data['status'] == 'success') {
        getProfile();
        Navigator.of(context).pop();
        update();
      }
      update();
    } else {
      Helpers.showSnackBar(msg: '${data}');
    }
  }

  XFile? pickedImage;
  Future<void> pickImage(ImageSource source) async {
    final checkPermission = await Permission.camera.request();
    if (checkPermission.isGranted) {
      final picker = ImagePicker();
      final pickedImageFile = await picker.pickImage(source: source);

      pickedImage = pickedImageFile;
      if (pickedImage != null) {
        await ProfileController.to
            .updateProfilePhoto(filePath: pickedImage!.path);
      }
      update();
    } else {
      Helpers.showSnackBar(
          msg:
              "Please grant camera permission in app settings to use this feature.");
      await Future.delayed(Duration(seconds: 2));
      await openAppSettings();
    }
  }

  bool isUploadingPhoto = false;
  Future updateProfilePhoto({required String filePath}) async {
    isUploadingPhoto = true;
    update();
    http.Response response = await ProfileRepo.profileImageUpload(
        files: await http.MultipartFile.fromPath('image', filePath));
    isUploadingPhoto = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      ApiStatus.checkStatus(data['status'], data['message']);
      if (data['status'] == 'success') {
        await getProfile();
        update();
      }
      update();
    } else {
      Helpers.showSnackBar(msg: '${data}');
    }
  }

  //--------------------------change password--------------------------
  TextEditingController currentPassEditingController = TextEditingController();
  TextEditingController newPassEditingController = TextEditingController();
  TextEditingController confirmEditingController = TextEditingController();

  RxString currentPassVal = "".obs;
  RxString newPassVal = "".obs;
  RxString confirmPassVal = "".obs;

  bool currentPassShow = true;
  bool isNewPassShow = true;
  bool isConfirmPassShow = true;

  currentPassObscure() {
    currentPassShow = !currentPassShow;
    update();
  }

  newPassObscure() {
    isNewPassShow = !isNewPassShow;
    update();
  }

  confirmPassObscure() {
    isConfirmPassShow = !isConfirmPassShow;
    update();
  }

  void validateUpdatePass(context) async {
    if (newPassVal.value != confirmPassVal.value) {
      Helpers.showToast(
        msg: "New Password and Confirm Password didn't match!",
        gravity: ToastGravity.CENTER,
        bgColor: AppColors.redColor,
      );
    } else {
      await updateProfilePass(context);
    }
  }

  clearChangePasswordVal() {
    currentPassEditingController.clear();
    newPassEditingController.clear();
    confirmEditingController.clear();
    currentPassVal.value = '';
    newPassVal.value = '';
    confirmPassVal.value = '';
  }

  Future updateProfilePass(context) async {
    isLoading = true;
    update();
    http.Response response = await ProfileRepo.profilePassUpdate(data: {
      "current_password": currentPassVal.value,
      "password": newPassVal.value,
      "password_confirmation": confirmPassVal.value,
    });
    isLoading = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      ApiStatus.checkStatus(data['status'], data['message']);
      if (data['status'] == 'success') {
        clearChangePasswordVal();
        Navigator.of(context).pop();

        update();
      }
      update();
    } else {
      Helpers.showSnackBar(msg: '${data}');
    }
  }

  bool isDeleteAccount = false;
  Color deleteFieldColor = AppColors.sliderInActiveColor;
  Future deleteAccount() async {
    isDeleteAccount = true;
    update();
    http.Response response = await ProfileRepo.deleteAccount();
    isDeleteAccount = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      ApiStatus.checkStatus(data['status'], data['message']);
      if (data['status'] == 'success') {
        HiveHelp.cleanall();
        deleteFieldColor = AppColors.sliderInActiveColor;
        deleteEditingController.clear();
        Get.offAllNamed(RoutesName.loginScreen);
      }
      update();
    } else {
      Helpers.showSnackBar(msg: '${data['message']}');
    }
  }
}
