import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:local_session_timeout/local_session_timeout.dart';
import 'controllers/bindings/bindings.dart';
import 'controllers/bindings/controller_index.dart';
import 'notification_service/local_notification_service.dart';
import 'routes/routes_helper.dart';
import 'routes/routes_name.dart';
import 'themes/themes.dart';
import 'utils/app_constants.dart';
import 'utils/services/custom_error.dart';
import 'utils/services/helpers.dart';
import 'utils/services/localstorage/hive.dart';
import 'utils/services/localstorage/init_hive.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'utils/services/localstorage/keys.dart';
import 'views/widgets/time_custom_message.dart';
import 'views/widgets/timeout_dialog.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    throw Exception('Error loading .env file: $e');
  }
  Stripe.publishableKey = dotenv.env['STRIPE_PUBLISHABLE_KEY'] ?? 'DEFAULT_KEY';
  await Future.wait([
    Stripe.instance.applySettings(),
    LocalNotificationService().initNotification(),
    initHive(),
    Future.delayed(const Duration(milliseconds: 400)),
  ]);
  Get.put(PushNotificationController());
  Get.put(ConversationController());
  timeago.setLocaleMessages('en', MyCustomMessages());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Create a custom 404 error page to replace Flutter's default red error screen.
    ErrorWidget.builder = (FlutterErrorDetails errorDetails) {
      String errorString = errorDetails.exceptionAsString();
      String stackTrace = errorDetails.stack.toString();
      // Check if the error involves GetBuilder
      if (errorString.contains('GetBuilder') ||
          stackTrace.contains('GetBuilder') ||
          errorString.contains('Scaffold')) {
        return CustomError(errorDetails: errorDetails);
      } else {
        // Use the default error widget for other cases
        return kDebugMode
            ? ErrorWidget(errorDetails.exception)
            : Center(
                child: Image.asset(
                  '$rootImageDir/404.png',
                  height: 120.h,
                  width: double.maxFinite,
                  fit: BoxFit.cover,
                ),
              );
      }
    };

    // SESSION TIMEOUT
    final sessionConfig = SessionConfig(
        invalidateSessionForAppLostFocus: const Duration(minutes: 5),
        invalidateSessionForUserInactivity: const Duration(minutes: 5));

    sessionConfig.stream.listen((SessionTimeoutState timeoutEvent) {
      if (timeoutEvent == SessionTimeoutState.userInactivityTimeout ||
          timeoutEvent == SessionTimeoutState.appFocusTimeout) {
        // handle user  inactive timeout
        Helpers.showSnackBar(msg: "Your session has timed out!");
        HiveHelp.remove(Keys.token);
        Get.offAllNamed(RoutesName.loginScreen);
        Get.dialog(Timeout());
      }
    });
    return ScreenUtilInit(
        designSize: const Size(430, 932),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return SessionTimeoutManager(
            sessionConfig: sessionConfig,
            child: GetMaterialApp(
              title: AppConstants.appName,
              debugShowCheckedModeBanner: false,
              theme: AppThemes.lightTheme,
              darkTheme: AppThemes.darkTheme,
              initialBinding: InitBindings(),
              themeMode: Get.put(AppController()).themeManager(),
              initialRoute: RoutesName.INITIAL,
              getPages: RouteHelper.routes(),
              builder: (BuildContext context, Widget? widget) {
                return widget ?? Container(child: Text("Widget is null"));
              },
            ),
          );
        });
  }
}
