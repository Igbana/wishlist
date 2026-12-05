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
      title: Consumer<ViewModel>(
        builder: (context, vm, child) {
          final title = vm.activeWishlist?.name ?? 'Wishlist';
          return InkWell(
            onTap: () => Scaffold.of(context).openDrawer(),
            borderRadius: BorderRadius.circular(8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(title, overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
              ],
            ),
          );
        },
      ),
      leading: IconButton(
        icon: const Icon(Icons.menu),
        onPressed: () => Scaffold.of(context).openDrawer(),
      ),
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
