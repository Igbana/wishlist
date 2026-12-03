import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:wishlist/pages/add.dart';
import 'package:wishlist/viewmodels/view_model.dart';

enum SampleItem { itemOne, itemTwo, itemThree }

class ItemCard extends StatelessWidget {
  const ItemCard({super.key, required this.doc});
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;

  @override
  Widget build(BuildContext context) {
    final data = doc.data();
    final title = data['title'];
    final description = data['description'];
    final price = data['price'];
    final image = data['image'];
    return AspectRatio(
      aspectRatio: 1.1,
      child: Container(
        margin: .all(8),
        decoration: BoxDecoration(
          borderRadius: .circular(12),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              spreadRadius: 1,
              blurRadius: 1,
              color: Colors.black26,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: .circular(12),
          child: Stack(
            alignment: .topRight,
            children: [
              InkWell(
                onTap: () => debugPrint("Tapped"),
                child: Column(
                  mainAxisSize: .max,
                  crossAxisAlignment: .stretch,
                  children: [
                    Expanded(
                      child: Container(
                        color: Theme.of(context).primaryColor,
                        child: image.isEmpty
                            ? Icon(
                                Icons.shopping_cart,
                                color: Theme.of(context).colorScheme.onPrimary,
                                size: 64,
                              )
                            : Image.file(File(image), fit: .cover),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 24.0,
                        horizontal: 24.0,
                      ),
                      child: Row(
                        mainAxisAlignment: .spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: .start,
                            children: [
                              Text(
                                title,
                                style: GoogleFonts.poppins(
                                  fontSize: 22,
                                  fontWeight: .w600,
                                ),
                              ),
                              Text(description, overflow: .ellipsis),
                            ],
                          ),
                          Text(
                            "₦$price",
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: .w600,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton(
                menuPadding: .all(0),
                icon: Icon(
                  Icons.more_vert,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
                itemBuilder: (BuildContext context) => [
                  PopupMenuItem(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => AddPage(data: data, id: doc.id),
                      ),
                    ),
                    child: SizedBox(
                      width: .infinity,
                      height: 48,
                      child: Center(
                        child: Row(
                          spacing: 12,
                          children: [
                            Icon(Icons.edit),
                            Text('Edit', style: TextStyle(fontWeight: .w700)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  PopupMenuItem(
                    onTap: () {
                      context.read<ViewModel>().removeItem(doc.id);
                    },
                    child: SizedBox(
                      width: .infinity,
                      height: 48,
                      child: Center(
                        child: Row(
                          spacing: 12,
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            Text(
                              'Delete',
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: .w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
