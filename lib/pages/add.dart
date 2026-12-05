import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:wishlist/widgets/add_top.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wishlist/viewmodels/view_model.dart';

class AddPage extends StatefulWidget {
  const AddPage({super.key, this.data, this.id});

  final Map? data;
  final String? id;

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  File? file;
  late TextEditingController? titleController;
  late TextEditingController? priceController;
  late TextEditingController? linkController;
  late TextEditingController? descController;

  @override
  void dispose() {
    titleController!.dispose();
    priceController!.dispose();
    linkController!.dispose();
    descController!.dispose();
    super.dispose();
  }

  @override
  void initState() {
    titleController = TextEditingController(text: widget.data?['title']);
    priceController = TextEditingController(text: widget.data?['price']);
    linkController = TextEditingController(text: widget.data?['link']);
    descController = TextEditingController(text: widget.data?['description']);
    final existingImage = widget.data?['image'] as String?;
    if (existingImage != null && existingImage.isNotEmpty) {
      file = File(existingImage);
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final nav = Navigator.of(context);
    final sm = ScaffoldMessenger.of(context);
    final vm = context.read<ViewModel>();
    void save() async {
      if (widget.data == null) {
        await context.read<ViewModel>().addItem(
          titleController!.text.trim(),
          (file != null) ? file!.path : "",
          priceController!.text.trim(),
          linkController!.text.trim(),
          descController!.text.trim(),
        );
      } else {
        final newTitle = titleController!.text.trim();
        final newPrice = priceController!.text.trim();
        final newLink = linkController!.text.trim();
        final newDesc = descController!.text.trim();
        final newImage = file?.path ?? "";

        await context.read<ViewModel>().editItem(
          itemId: widget.id!,
          title: newTitle != (widget.data?['title'] ?? "") ? newTitle : null,
          price: newPrice != (widget.data?['price'] ?? "") ? newPrice : null,
          link: newLink != (widget.data?['link'] ?? "") ? newLink : null,
          description: newDesc != (widget.data?['description'] ?? "")
              ? newDesc
              : null,
          image: newImage != (widget.data?['image'] ?? "") ? newImage : null,
        );
      }

      if (vm.loadState == .successful) {
        nav.pop();
        sm.showSnackBar(
          SnackBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            content: Container(
              padding: .all(24),
              decoration: BoxDecoration(
                color: Colors.teal,
                borderRadius: .circular(12),
              ),
              child: Center(
                child: Text(
                  "${titleController!.text.trim()} was ${widget.data == null ? "added" : "updated"} successfully",
                  style: TextStyle(fontWeight: .w600, color: Colors.white),
                ),
              ),
            ),
          ),
        );
      } else {
        sm.showSnackBar(
          SnackBar(content: Text(vm.errorMessage ?? "I dunno why this showed")),
        );
      }
    }

    void showCancelled() {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          content: Container(
            padding: .all(24),
            decoration: BoxDecoration(
              color: Colors.red[200],
              borderRadius: .circular(12),
            ),
            child: Center(
              child: Text(
                "File selection cancelled",
                style: TextStyle(fontWeight: .w600),
              ),
            ),
          ).animate().fade(),
        ),
      );
    }

    return Scaffold(
      appBar: AddTop(saveFunc: save),
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              Text('SCREENSHOT', style: GoogleFonts.poppins(fontSize: 12)),
              InkWell(
                onTap: () async {
                  final result = await FilePicker.pickFile();
                  if (result != null) {
                    setState(() {
                      file = File(result.path!);
                    });
                  } else {
                    showCancelled();
                  }
                },
                child: AspectRatio(
                  aspectRatio: 1.5,
                  child: Container(
                    margin: .all(8),
                    decoration: BoxDecoration(
                      borderRadius: .circular(12),
                      color: Theme.of(context).primaryColor,
                    ),
                    child: file != null
                        ? ClipRRect(
                            borderRadius: .circular(12),
                            child: Image.file(file!, fit: .cover),
                          )
                        : Icon(
                            Icons.add_a_photo,
                            color: Theme.of(context).colorScheme.onPrimary,
                            size: 64,
                          ),
                  ),
                ),
              ),
              SizedBox(height: 12),
              Text(
                'ITEM TITLE',
                style: GoogleFonts.poppins(fontSize: 14, fontWeight: .w600),
              ),
              SizedBox(height: 8),
              Container(
                padding: .all(4),
                decoration: BoxDecoration(
                  borderRadius: .circular(24),
                  color: Colors.grey[200],
                ),
                child: TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    hintText: 'E.g., Nike Air',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Theme.of(context).primaryColor.withAlpha(126),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: .circular(12),
                      borderSide: .none,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 24),
              Text(
                'ESTIMATED VALUE',
                style: GoogleFonts.poppins(fontSize: 14, fontWeight: .w600),
              ),
              SizedBox(height: 8),
              Container(
                padding: .all(4),
                decoration: BoxDecoration(
                  borderRadius: .circular(24),
                  color: Colors.grey[200],
                ),
                child: Row(
                  children: [
                    Padding(
                      padding: const .only(left: 16),
                      child: Text(
                        '₦',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: priceController,
                        // keyboardType: .number,
                        inputFormatters: vm.numberFormatter,
                        decoration: InputDecoration(
                          hintText: 'E.g., 1,234,567',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 16,
                            color: Theme.of(
                              context,
                            ).primaryColor.withAlpha(126),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: .circular(12),
                            borderSide: .none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
              Text(
                'SOURCE LINK',
                style: GoogleFonts.poppins(fontSize: 14, fontWeight: .w600),
              ),
              SizedBox(height: 8),
              Container(
                padding: .all(4),
                decoration: BoxDecoration(
                  borderRadius: .circular(24),
                  color: Colors.grey[200],
                ),
                child: TextField(
                  controller: linkController,
                  decoration: InputDecoration(
                    hintText: 'http://store.item.buy',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Theme.of(context).primaryColor.withAlpha(126),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: .circular(12),
                      borderSide: .none,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 24),
              Text(
                'DESCRIPTION',
                style: GoogleFonts.poppins(fontSize: 14, fontWeight: .w600),
              ),
              SizedBox(height: 8),
              Container(
                padding: .all(4),
                decoration: BoxDecoration(
                  borderRadius: .circular(24),
                  color: Colors.grey[200],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: descController,
                        minLines: 2,
                        maxLines: null,
                        decoration: InputDecoration(
                          hintText: 'For my birthday',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 16,
                            color: Theme.of(
                              context,
                            ).primaryColor.withAlpha(126),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: .circular(12),
                            borderSide: .none,
                          ),
                        ),
                      ),
                    ),
                    Icon(Icons.link, color: Colors.black),
                    SizedBox(width: 12),
                  ],
                ),
              ),
              SizedBox(height: 72),
            ],
          ),
        ),
      ),
    );
  }
}
