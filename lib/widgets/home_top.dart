import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wishlist/pages/profile.dart';
import 'package:wishlist/viewmodels/view_model.dart';

class HomeTop extends StatelessWidget implements PreferredSizeWidget {
  const HomeTop({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      actionsPadding: .only(right: 12),
      title: const Text('Wishlist'),
      leading: IconButton(icon: const Icon(Icons.menu), onPressed: () {}),
      actions: [
        GestureDetector(
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => ProfilePage())),
          child: Consumer<ViewModel>(
            builder: (context, vm, child) {
              return CircleAvatar(
                child: (vm.user != null && vm.user!.photoURL != null)
                    ? ClipOval(child: Image.network(vm.user!.photoURL!))
                    : const Icon(Icons.person),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}
