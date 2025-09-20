import 'package:gamers_arena/routes/page_index.dart';
import '../views/screens/card/my_cart_screen.dart';
import '../views/screens/card/card_details_screen.dart';
import '../views/screens/card/card_screen.dart';
import '../views/screens/my_sales/sales_category_screen.dart';
import '../views/screens/payment/shop_payment_screen.dart';
import '../views/screens/review/review_screen.dart';
import '../views/screens/topup/topup_details_screen.dart';
import 'routes_name.dart';

class RouteHelper {
  static List<GetPage> routes() => [
        GetPage(
            name: RoutesName.INITIAL,
            page: () => SplashScreen(),
            transition: Transition.zoom),
        GetPage(
            name: RoutesName.onbordingScreen,
            page: () => OnbordingScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.bottomNavBar,
            page: () => BottomNavBar(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.homeScreen,
            page: () => HomeScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.topupScreen,
            page: () => TopupScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.topupDetailsScreen,
            page: () => TopupDetailsScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.cardScreen,
            page: () => CardScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.cardDetailsScreen,
            page: () => CardDetailsScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.reviewScreen,
            page: () => ReviewScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.myCartScreen,
            page: () => MyCartScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.shopPaymentScreen,
            page: () => ShopPaymentScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.loginScreen,
            page: () => LoginScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.signUpScreen,
            page: () => SignUpScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.forgotPassScreen,
            page: () => ForgotPassScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.otpScreen,
            page: () => OtpScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.createNewPassScreen,
            page: () => CreateNewPassScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.profileSettingScreen,
            page: () => ProfileSettingScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.editProfileScreen,
            page: () => EditProfileScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.changePasswordScreen,
            page: () => ChangePasswordScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.transactionScreen,
            page: () => TransactionScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.paymenmtLogScreen,
            page: () => PaymenmtLogScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.withdrawLogScreen,
            page: () => WithdrawLogScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.createSupportTicketScreen,
            page: () => CreateSupportTicketScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.supportTicketListScreen,
            page: () => SupportTicketListScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.supportTicketViewScreen,
            page: () => SupportTicketViewScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.twoFaVerificationScreen,
            page: () => TwoFaVerificationScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.notificationScreen,
            page: () => NotificationScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.OrderListScreen,
            page: () => OrderListScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.idBuyScreen,
            page: () => IdBuyScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.idBuyDetailsScreen,
            page: () => IdBuyDetailsScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.addFundScreen,
            page: () => AddFundScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.withdrawScreen,
            page: () => WithdrawScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.withdrawPreviewScreen,
            page: () => WithdrawPreviewScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.sellsCategoryScreen,
            page: () => SellsCategoryScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.createPostScreen,
            page: () => CreatePostScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.salesListScreen,
            page: () => SalesListScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.salesPostDetailsScreen,
            page: () => SalesPostDetailsScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.identityVerificationScreen,
            page: () => IdentityVerificationScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.verificationListScreen,
            page: () => VerificationListScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.manualPaymentScreen,
            page: () => ManualPaymentScreen(title: ""),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.cardPaymentScreen,
            page: () => CardPaymentScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.topupOrderScreen,
            page: () => TopupOrderScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.topupOrderDetailsScreen,
            page: () => TopupOrderDetailsScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.cardOrderScreen,
            page: () => CardOrderScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.cardOrderDetailsScreen,
            page: () => CardOrderDetailsScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.myOfferDetailsScreen,
            page: () => MyOfferDetailsScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.checkoutWebView,
            page: () => CheckoutWebView(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.paymentSuccessScreen,
            page: () => PaymentSuccessScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.idBuyPaymentScreen,
            page: () => IdBuyPaymentScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.conversationListScreen,
            page: () => ConversationListScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.inboxScreen,
            page: () => InboxScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.flutterWaveWithdrawScreen,
            page: () => FlutterWaveWithdrawScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.verficiationCheckScreen,
            page: () => VerficiationCheckScreen(verficationType: 'Email'),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.deleteAccountScreen,
            page: () => DeleteAccountScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.apiKeyScreen,
            page: () => ApiKeyScreen(),
            transition: Transition.fade),
      ];
}
