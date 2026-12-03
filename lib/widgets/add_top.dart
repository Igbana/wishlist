import 'package:material_ui/material_ui.dart';

class AddTop extends StatelessWidget implements PreferredSizeWidget {
  const AddTop({super.key, required this.saveFunc});

  final VoidCallback saveFunc;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      actionsPadding: .only(right: 12),
      title: const Text('Wishlist'),
      leading: IconButton(
        icon: const Icon(Icons.close),
        onPressed: () => Navigator.of(context).pop(),
      ),
      actions: [
        FilledButton(
          onPressed: saveFunc,
          child: Text(
            'SAVE',
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}
