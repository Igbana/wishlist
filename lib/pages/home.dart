import 'package:material_ui/material_ui.dart';
import 'package:wishlist/pages/add.dart';
import 'package:wishlist/pages/gallery.dart';
import 'package:wishlist/widgets/home_top.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HomeTop(),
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
