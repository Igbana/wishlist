import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:wishlist/pages/login.dart';
import 'package:wishlist/viewmodels/view_model.dart';

class ForgotPage extends StatefulWidget {
  const ForgotPage({super.key});

  @override
  State<ForgotPage> createState() => _ForgotPageState();
}

class _ForgotPageState extends State<ForgotPage> {
  late TextEditingController? emailController;

  @override
  void dispose() {
    emailController!.dispose();
    super.dispose();
  }

  @override
  void initState() {
    emailController = TextEditingController();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final nav = Navigator.of(context);
    final sm = ScaffoldMessenger.of(context);
    return Scaffold(
      backgroundColor: Colors.grey[200],
      resizeToAvoidBottomInset: false,
      body: Center(
        child: Container(
          padding: .all(24),
          width: MediaQuery.of(context).size.width * 0.9,
          decoration: BoxDecoration(
            borderRadius: .circular(24),
            boxShadow: [
              BoxShadow(blurRadius: 8, spreadRadius: 2, color: Colors.black12),
            ],
            color: Colors.white,
          ),
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .stretch,
            children: [
              Text(
                "Reset Password",
                style: GoogleFonts.poppins(fontSize: 24, fontWeight: .w600),
              ),
              SizedBox(height: 24),
              Text(
                'EMAIL ADDRESS',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              SizedBox(height: 12),
              Container(
                padding: .all(4),
                decoration: BoxDecoration(
                  borderRadius: .circular(36),
                  color: Colors.grey[200],
                ),
                child: TextField(
                  controller: emailController,
                  keyboardType: .emailAddress,
                  decoration: InputDecoration(
                    hintText: 'name@example.com',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Theme.of(context).primaryColorLight,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: .circular(12),
                      borderSide: .none,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 36),
              SizedBox(
                height: 54,
                child: Consumer<ViewModel>(
                  builder: (context, vm, child) {
                    return FilledButton(
                      onPressed: () async {
                        await context.read<ViewModel>().resetPassword(
                          emailController!.text.trim(),
                        );
                        if (vm.loadState == .successful) {
                          nav.pushReplacement(
                            MaterialPageRoute(
                              builder: (context) => LoginPage(),
                            ),
                          );
                        } else {
                          sm.showSnackBar(
                            SnackBar(
                              content: Text(
                                vm.errorMessage ?? "I dunno why this showed",
                              ),
                            ),
                          );
                        }
                      },
                      child: Text(
                        'SUBMIT',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: .bold,
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: .center,
                children: [
                  Text('Proceed to ', style: GoogleFonts.poppins(fontSize: 12)),
                  InkWell(
                    onTap: () => nav.pushReplacement(
                      MaterialPageRoute(builder: (context) => LoginPage()),
                    ),
                    child: Text(
                      'login',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: .bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
