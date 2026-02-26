import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/auth/auth_event.dart';
import 'presentation/pages/splash_page.dart';
import 'presentation/pages/onboarding_page.dart';
import 'presentation/auth/pages/phone_input_page.dart';
import 'presentation/auth/pages/otp_verification_page.dart';
import 'presentation/auth/pages/nickname_page.dart';
import 'presentation/app_shell/app_shell_page.dart';
import 'presentation/pages/transactions_history_page.dart';
import 'presentation/blocs/home/home_bloc.dart';
import 'presentation/blocs/transactions/transactions_bloc.dart';
import 'presentation/blocs/category/category_bloc.dart';
import 'presentation/blocs/sync/sync_bloc.dart';
import 'core/usecases/injection_container.dart' as di;
import 'core/utils/app_theme.dart';
import 'core/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  await di.sl<NotificationService>().initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => di.sl<AuthBloc>()..add(CheckAuthStatus())),
        BlocProvider(create: (_) => di.sl<HomeBloc>()),
        BlocProvider(create: (_) => di.sl<TransactionsBloc>()),
        BlocProvider(create: (_) => di.sl<CategoryBloc>()),
        BlocProvider(create: (_) => di.sl<SyncBloc>()),
      ],
      child: MaterialApp(
        title: 'Expense Manager',
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashPage(),
          '/onboarding': (context) => const OnboardingPage(),
          '/login': (context) => const PhoneInputPage(),
          '/otp_verification': (context) => const OtpVerificationPage(),
          '/nickname': (context) => const NicknamePage(),
          '/home': (context) => const AppShellPage(),
          '/history': (context) => const TransactionsHistoryPage(),
        },
      ),
    );
  }
}
