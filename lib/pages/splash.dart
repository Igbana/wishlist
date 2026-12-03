
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:wishlist/pages/home.dart';
import 'package:wishlist/pages/login.dart';
import 'package:wishlist/viewmodels/view_model.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setEnabledSystemUIMode(.immersiveSticky);
    void checkLoginStatus() {
      if (context.read<ViewModel>().user == null) {
        Navigator.of(
          context,
        ).pushReplacement(MaterialPageRoute(builder: (context) => LoginPage()));
      } else {
        Navigator.of(
          context,
        ).pushReplacement(MaterialPageRoute(builder: (context) => HomePage()));
      }
    }

    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      body: Column(
        children: [
          SizedBox(height: 40),
          Spacer(),
          Center(
            child:
                Text(
                      "Wishlist",
                      style: TextStyle(
                        fontFamily: "Mistral",
                        fontSize: 72,
                        fontWeight: .w600,
                        color: Colors.white,
                      ),
                    )
                    .animate()
                    .fade(duration: Duration(seconds: 8))
                    .scale(
                      duration: Duration(seconds: 8),
                      begin: Offset(1, 1),
                      end: Offset(1.5, 1.5),
                    )
                    .moveY(begin: 36, end: -20, delay: Duration(seconds: 15)),
          ),
          SizedBox(
                height: 36,
                width: 36,
                child: CircularProgressIndicator(color: Colors.white),
              )
              .animate(
                onComplete: (controller) {
                  final vm = context.read<ViewModel>();
                  vm.addListener(checkLoginStatus);
                  vm.checkLogged();
                },
              )
              .fade(
                delay: Duration(seconds: 20),
                duration: Duration(seconds: 10),
              ),
          Spacer(),
          SizedBox(
            height: 40,
            child: Text(
              "developed by Igbana AI",
              style: TextStyle(
                color: Colors.white54,
                fontSize: 14,
                fontWeight: .w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
