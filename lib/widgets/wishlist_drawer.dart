import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wishlist/models/wishlist.dart';
import 'package:wishlist/viewmodels/view_model.dart';

class WishlistDrawer extends StatelessWidget {
  const WishlistDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Consumer<ViewModel>(
          builder: (context, vm, child) {
            final primary = Theme.of(context).primaryColor;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Wishlists',
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: primary,
                        ),
                      ),
                      if (vm.user?.email != null)
                        Text(
                          vm.user!.email!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: vm.loadingWishlists && vm.wishlists.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : vm.wishlists.isEmpty
                      ? const Center(child: Text('No wishlists yet'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: vm.wishlists.length,
                          itemBuilder: (context, index) {
                            final wishlist = vm.wishlists[index];
                            final selected =
                                wishlist.id == vm.activeWishlistId;
                            final isOwner = wishlist.ownerId == vm.user?.uid;

                            return ListTile(
                              selected: selected,
                              selectedTileColor: primary.withValues(
                                alpha: 0.08,
                              ),
                              leading: Icon(
                                wishlist.type == WishlistType.shared
                                    ? Icons.group_outlined
                                    : Icons.lock_outline_rounded,
                                color: selected ? primary : Colors.grey[700],
                              ),
                              title: Text(
                                wishlist.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                              ),
                              subtitle: Text(
                                wishlist.type == WishlistType.shared
                                    ? 'Shared'
                                    : 'Personal',
                                style: GoogleFonts.poppins(fontSize: 12),
                              ),
                              trailing: isOwner
                                  ? PopupMenuButton<String>(
                                      onSelected: (action) async {
                                        if (action == 'rename') {
                                          await _showWishlistDialog(
                                            context,
                                            vm,
                                            existing: wishlist,
                                          );
                                        } else if (action == 'delete') {
                                          await _confirmDelete(
                                            context,
                                            vm,
                                            wishlist,
                                          );
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(
                                          value: 'rename',
                                          child: Text('Rename'),
                                        ),
                                        if (vm.wishlists.length > 1)
                                          const PopupMenuItem(
                                            value: 'delete',
                                            child: Text(
                                              'Delete',
                                              style: TextStyle(
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                      ],
                                    )
                                  : null,
                              onTap: () {
                                vm.selectWishlist(wishlist);
                                Navigator.of(context).pop();
                              },
                            );
                          },
                        ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton.icon(
                    onPressed: () => _showWishlistDialog(context, vm),
                    icon: const Icon(Icons.add),
                    label: const Text('New Wishlist'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _showWishlistDialog(
    BuildContext context,
    ViewModel vm, {
    Wishlist? existing,
  }) async {
    final controller = TextEditingController(text: existing?.name ?? '');
    var selectedType = existing?.type ?? WishlistType.personal;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'New Wishlist' : 'Rename Wishlist'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Wishlist name',
                  hintText: 'e.g. Birthday, Home Setup',
                ),
              ),
              if (existing == null) ...[
                const SizedBox(height: 16),
                SegmentedButton<WishlistType>(
                  segments: const [
                    ButtonSegment(
                      value: WishlistType.personal,
                      label: Text('Personal'),
                      icon: Icon(Icons.lock_outline_rounded),
                    ),
                    ButtonSegment(
                      value: WishlistType.shared,
                      label: Text('Shared'),
                      icon: Icon(Icons.group_outlined),
                    ),
                  ],
                  selected: {selectedType},
                  onSelectionChanged: (selection) {
                    setDialogState(() {
                      selectedType = selection.first;
                    });
                  },
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(existing == null ? 'Create' : 'Save'),
            ),
          ],
        ),
      ),
    );

    final name = controller.text.trim();
    controller.dispose();
    if (confirmed != true || name.isEmpty) return;

    if (existing == null) {
      await vm.createWishlist(name, type: selectedType);
      if (context.mounted && vm.loadState == LoadState.successful) {
        Navigator.of(context).pop();
      }
    } else {
      await vm.renameWishlist(existing.id, name);
    }

    if (context.mounted && vm.loadState == LoadState.failed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.errorMessage ?? 'Could not save wishlist'),
        ),
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ViewModel vm,
    Wishlist wishlist,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete wishlist?'),
        content: Text(
          'Delete "${wishlist.name}" and all of its items? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await vm.deleteWishlist(wishlist.id);
    if (context.mounted && vm.loadState == LoadState.failed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.errorMessage ?? 'Could not delete wishlist'),
        ),
      );
    }
  }
}
