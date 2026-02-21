import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/game_controller.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BlockGameApp());
}

class BlockGameApp extends StatelessWidget {
  const BlockGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => GameController(),
      child: MaterialApp(
        title: 'Wood Block Puzzle',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: AppTheme.backgroundDark,
          colorScheme: ColorScheme.dark(
            primary: AppTheme.textAccent,
            surface: AppTheme.backgroundMedium,
          ),
        ),
        home: const LoginScreen(),
      ),
    );
  }
}
