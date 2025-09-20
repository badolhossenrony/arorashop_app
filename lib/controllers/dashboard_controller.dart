import 'dart:convert';
import 'package:gamers_arena/data/repositories/dashboard_repo.dart';
import 'package:gamers_arena/utils/services/localstorage/hive.dart';
import 'package:http/http.dart' as http;
import '../data/source/error/check_status.dart';
import '../routes/page_index.dart';
import '../utils/services/helpers.dart';
import '../utils/services/localstorage/keys.dart';

class DashboardController extends GetxController {
  static DashboardController get to => Get.find<DashboardController>();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String heading = "";
  String subHeading = "";
  String buttonName = "";
  String homeImage = "";

  String baseCurrencySymbol = "";
  String walletBalance = "0.00";
  String topup = "0";
  String giftCard = "0";
  String supportTicket = "0";
  Future getDashboardData() async {
    _isLoading = true;
    update();
    http.Response response = await DashboardRepo.getDashboardData();
    _isLoading = false;
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        heading = data['message']['banner']['heading'];
        subHeading = data['message']['banner']['sub_heading'];
        buttonName = data['message']['banner']['button_name'];
        homeImage = data['message']['banner']['image'] ?? "";

        baseCurrencySymbol = data['message']['baseCurrencySymbol'];
        HiveHelp.write(Keys.baseCurrencySymbol,
            data['message']['baseCurrencySymbol'].toString());
        HiveHelp.write(
            Keys.baseCurrency, data['message']['baseCurrency'].toString());
        walletBalance = data['message']['walletBalance'].toString();
        topup = data['message']['orderInfo'] == null
            ? '0'
            : data['message']['orderInfo']['totalTopUpOrder'].toString();
        giftCard = data['message']['orderInfo'] == null
            ? '0'
            : data['message']['orderInfo']['totalCardOrder'].toString();
        supportTicket = data['message']['supportTickets'].toString();
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['message']);
      }
    } else {
      Helpers.showSnackBar(msg: response.body);
    }
  }

  @override
  void onInit() {
    super.onInit();
    getDashboardData();
  }
}
