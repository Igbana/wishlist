import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:wishlist/pages/forgot.dart';
import 'package:wishlist/pages/home.dart';
import 'package:wishlist/pages/register.dart';
import 'package:wishlist/viewmodels/view_model.dart';
import 'package:wishlist/widgets/password_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late TextEditingController? emailController;
  late TextEditingController? passController;

  @override
  void dispose() {
    emailController!.dispose();
    passController!.dispose();
    super.dispose();
  }

  @override
  void initState() {
    emailController = TextEditingController();
    passController = TextEditingController();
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
                "Welcome back",
                style: GoogleFonts.poppins(fontSize: 24, fontWeight: .w600),
              ),
              Text(
                'Continue curating your collection',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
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
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  Text(
                    'PASSWORD',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  TextButton(
                    onPressed: () => nav.pushReplacement(
                      MaterialPageRoute(builder: (context) => ForgotPage()),
                    ),
                    child: Text(
                      'Forgot?',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: .bold,
                      ),
                    ),
                  ),
                ],
              ),
              PasswordField(passController: passController),
              SizedBox(height: 36),
              SizedBox(
                height: 54,
                child: Consumer<ViewModel>(
                  builder: (context, vm, child) {
                    return FilledButton(
                      onPressed: () async {
                        await context.read<ViewModel>().login(
                          emailController!.text.trim(),
                          passController!.text.trim(),
                        );
                        if (vm.loadState == .successful) {
                          nav.pushReplacement(
                            MaterialPageRoute(builder: (context) => HomePage()),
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
                        'LOGIN',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: .bold,
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 12),
              Row(
                spacing: 4,
                children: [
                  Expanded(child: Divider(color: Colors.grey[500])),
                  Text(
                    'OR CONNECT WITH',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                  Expanded(child: Divider(color: Colors.grey[500])),
                ],
              ),
              SizedBox(height: 12),
              Consumer<ViewModel>(
                builder: (context, vm, child) {
                  if (vm.loadState == .loading) {
                    return Center(child: CircularProgressIndicator());
                  } else {
                    return SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () async {
                          await context.read<ViewModel>().googleSignin();
                          if (vm.loadState == .successful) {
                            nav.pushReplacement(
                              MaterialPageRoute(
                                builder: (context) => HomePage(),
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
                        child: Row(
                          spacing: 8,
                          mainAxisAlignment: .center,
                          children: [
                            SvgPicture.asset(
                              'lib/assets/google.svg',
                              width: 18,
                              height: 18,
                            ),
                            Text(
                              'Google',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: .bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                },
              ),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: .center,
                children: [
                  Text(
                    'New to the collection, ',
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                  InkWell(
                    onTap: () => nav.pushReplacement(
                      MaterialPageRoute(builder: (context) => RegisterPage()),
                    ),
                    child: Text(
                      'create account',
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
