import 'package:material_ui/material_ui.dart';
import 'package:wishlist/pages/add.dart';
import 'package:wishlist/pages/gallery.dart';
import 'package:wishlist/widgets/home_top.dart';
import 'package:wishlist/widgets/wishlist_drawer.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HomeTop(),
      drawer: const WishlistDrawer(),
      body: GalleryPage(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).colorScheme.tertiary,
        child: Icon(Icons.add),
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => AddPage())),
      ),
    );
  }
}
