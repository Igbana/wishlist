import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:wishlist/viewmodels/view_model.dart';
import 'package:wishlist/widgets/item_card.dart';

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Text(
            'TOTAL VALUE',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Theme.of(context).primaryColor,
            ),
          ),
          Consumer<ViewModel>(
            builder: (context, vm, child) {
              return Text(
                '₦${NumberFormat().format(vm.price)}',
                style: GoogleFonts.poppins(fontSize: 36, fontWeight: .w600),
              );
            },
          ),
          SizedBox(height: 24),
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text('Filter Budget'),
              TextButton(onPressed: () {}, child: Text('Clear all')),
            ],
          ),
          SingleChildScrollView(
            scrollDirection: .horizontal,
            child: Row(
              spacing: 12,
              children: [
                for (int i = 0; i < 10; i++)
                  Chip(
                    label: Text("All items"),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(24),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 12),
          Expanded(
            child: StreamBuilder(
              builder: (context, sn) {
                if (!sn.hasData || sn.data!.docs.isEmpty) {
                  return Center(
                    child: Text("Ready to start curating your wishlist"),
                  );
                } else {
                  final docs = sn.data!.docs;
                  return ListView.separated(
                    itemCount: docs.length,
                    separatorBuilder: (context, index) => SizedBox(height: 24),
                    itemBuilder: (context, index) {
                      return ItemCard(doc: docs[index]);
                    },
                  );
                }
              },
              stream: context.read<ViewModel>().streamItems(),
            ),
          ),
        ],
      ),
    );
  }
}
