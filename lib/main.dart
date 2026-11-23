
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:vpn_app/Constant.dart';
import 'package:vpn_app/Controller/Helpers/Pref.dart';
import 'package:vpn_app/Controller/HomeProvider.dart';
import 'package:vpn_app/Controller/LocationProvider.dart';
import 'package:vpn_app/Views/HomeScreen.dart';
import 'package:vpn_app/Views/OnBoardingScreen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Pref.initializeHive();
  // Keep the app in portrait orientation.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers:[
        ChangeNotifierProvider<HomeProvider>(create:(context)=>HomeProvider()),
        ChangeNotifierProvider<LocationProvider>(create:(context)=>LocationProvider()),
      ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,

          // App-wide theme
          theme: ThemeData(
            scaffoldBackgroundColor: primarycolor,
            appBarTheme: const AppBarTheme(
              backgroundColor: primarycolor,
              centerTitle: true,
              systemOverlayStyle: SystemUiOverlayStyle(
                statusBarColor: primarycolor,
                systemNavigationBarColor: primarycolor,
              ),
            ),
          ),

          home: const StartupScreen(),
        )
    );

  }
}

class StartupScreen extends StatefulWidget {
  const StartupScreen({super.key});

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen> {
  bool? newUser;

  @override
  void initState() {
    super.initState();
    whereToGo();
  }

  // Check whether onboarding has already been completed.
  Future<void> whereToGo() async {
    final prefs = await SharedPreferences.getInstance();
    final user = prefs.getBool('newUser');

    if (!mounted) return;

    setState(() {
      newUser = user ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Wait until SharedPreferences has been checked.
    if (newUser == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // First launch: show onboarding.
    if (newUser == false) {
      return const OnBoardingScreen();
    }

    // Returning user: show the home screen.
    return const HomeScreen();
  }
}
