import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:wishlist/pages/splash.dart';
import 'firebase_options.dart';
import 'viewmodels/view_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    ChangeNotifierProvider(
      create: (context) => ViewModel(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.light(
            primary: Color(0xFF0D5257),
            secondary: Color(0xFF6366F1),
            tertiary: Color(0xFFF59E0B),
            onPrimary: Color(0xFFF8FAFC),
          ),
        ),
        home: SplashPage(),
      ),
    ),
  );
}
