class AppConstants {
  static const String appName = 'Arora-Shop';

  //BASE_URL
  static const String baseUrl = 'https://arorashop.com/api/'; // baseUrl/api

  //END_POINTS_URL
  static const String registerUrl = '/register';
  static const String loginUrl = '/login';
  static const String forgotPassUrl = '/recovery-pass/get-email';
  static const String forgotPassGetCodeUrl = '/recovery-pass/get-code';
  static const String updatePassUrl = '/update-pass';
  static const String appConfigUrl = '/app/config';
  static const String languageUrl = '/language';
  static const String profileUrl = '/profile';
  static const String profileUpdateUrl = '/profile/information/update';
  static const String profileImageUploadUrl = '/profile/image/upload';
  static const String profilePassUpdateUrl = '/profile/password/update';
  static const String identityVerificationUrl = '/profile/kyc/submit';
  static const String twoFaSecurityUrl = '/2FA-security';
  static const String twoFaSecurityEnableUrl = '/2FA-security/enable';
  static const String twoFaSecurityDisableUrl = '/2FA-security/disable';
  static const String mailUrl = '/mail-verify';
  static const String smsVerifyUrl = '/sms-verify';
  static const String towFaVerifyUrl = '/twoFA-Verify';
  static const String resendCodeUrl = '/resend-code';
  //----------------SHOP MODULE---------------
  static const String applyCouponUrl = '/apply-coupon';
  static const String topupCategoriesUrl = '/top-up/categories';
  static const String topupListUrl = '/top-up/list';
  static const String topupDetailsUrl = '/top-up/details';
  static const String topupReviewUrl = '/topup/review';
  static const String topupMakeOrder = '/top-up/make-order';
  static const String topupPayment = '/top-up/make-payment';
  static const String cardCategoriesUrl = '/card/categories';
  static const String cardListUrl = '/get-card';
  static const String cardDetailsUrl = '/card/details';
  static const String cardReviewUrl = '/card/review';
  static const String cardOrder = '/card/make-order';
  static const String cardPayment = '/card/make-payment';
  static const String manualPaymentUrl = '/manual-payment';
  static const String otherPaymentUrl = '/show-other-payment';
  static const String cardPaymentUrl = '/card-payment';
  static const String onPaymentDoneUrl = '/payment-done';
  //------------
  static const String transactionUrl = '/transaction/search';
  static const String paymentLogUrl = '/payment-log/search';
  static const String withdrawLogUrl = '/payout-history/search';
  static const String topupOrderUrl = '/topUp/order';
  static const String cardOrderUrl = '/card/order';
  static const String orderListUrl = '/id/purchases';
  static const String myBuyIdDetailsUrl = '/buy/id/details';
  //----support ticket
  static const String supportTicketListUrl = '/support-ticket/list';
  static const String supportTicketCreateUrl = '/support-ticket/create';
  static const String supportTicketReplyUrl = '/support-ticket/reply';
  static const String supportTicketViewUrl = '/support-ticket/view';
  //-----my sales
  static const String sellPostListUrl = "/sell-post/list";
  static const String sellPostCategoryUrl = "/sell-post/category";
  static const String createPostUrl = "/sell-post/create";
  static const String editPostUrl = "/sell-post/edit";
  static const String updatePostUrl = "/sell-post/update";
  static const String sellPostDeleteUrl = "/sell-post/delete";
  //
  static const String buyIdUrl = "/buy/id";
  static const String makeOfferUrl = "/make/offer";
  static const String buyIdMakePayment = "/buy/id/make-payment";
  static const String gatewaysUrl = "/get/gateways";
  static const String addFund = "/add-fund";
  //-----conversation
  static const String offerListUrl = "/offer/list";
  static const String conversationUrl = "/offer/conversation";
  static const String newMessageUrl = "/offer/new-message";
  static const String offerLockUrl = "/offer/payment-lock";
  static const String offerAcceptUrl = "/offer/accept";
  static const String offerRejectUrl = "/offer/reject";
  static const String offerRemoveUrl = "/offer/remove";
  //-----Withdraw
  static const String payoutUrl = "/payout";
  static const String payoutSubmitUrl = "/payout/submit/confirm";
  static const String getBankFromBankUrl = "/payout/get-bank/from";
  static const String getBankFromCurrencyUrl = "/payout/get-bank/list";
  static const String flutterwaveSubmitUrl = "/payout/flutterwave/submit";
  static const String paystackSubmitUrl = "/payout/paystack/submit";

  static const String dashboardUrl = "/dashboard";
  static const String pusherConfigUrl = "/pusher/config";
  static const String deleteAccountUrl = "/account/delete";

  static const String apiKeyUrl = "/api-key";
}

//----------IMAGE DIRECTORY---------//
String rootImageDir = "assets/images";
String rootIconDir = "assets/icons";
String rootJsonDir = "assets/json";
