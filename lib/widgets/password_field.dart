import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class PasswordField extends StatefulWidget {
  const PasswordField({super.key, required this.passController});

  final TextEditingController? passController;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool obscureText = true;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .all(4),
      decoration: BoxDecoration(
        borderRadius: .circular(36),
        color: Colors.grey[200],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              obscureText: obscureText,
              controller: widget.passController,
              obscuringCharacter: "*",
              decoration: InputDecoration(
                hintText: '********',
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
          IconButton(
            onPressed: () => setState(() {
              obscureText = !obscureText;
            }),
            icon: Icon(
              obscureText
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            color: Theme.of(context).primaryColor,
          ),
        ],
      ),
    );
  }
}
