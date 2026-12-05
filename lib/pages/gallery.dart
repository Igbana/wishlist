import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:wishlist/viewmodels/view_model.dart';
import 'package:wishlist/widgets/item_card.dart';

enum BudgetFilter { all, under50k, from50kTo100k, from100kTo250k, above250k }

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  BudgetFilter _selectedFilter = BudgetFilter.all;

  final filters = const [
    (BudgetFilter.all, 'All items'),
    (BudgetFilter.under50k, 'Under ₦50k'),
    (BudgetFilter.from50kTo100k, '₦50k - ₦100k'),
    (BudgetFilter.from100kTo250k, '₦100k - ₦250k'),
    (BudgetFilter.above250k, 'Above ₦250k'),
  ];

  int _priceFrom(dynamic value) {
    final digits = value?.toString().replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits ?? '') ?? 0;
  }

  bool _matchesFilter(dynamic rawPrice) {
    final price = _priceFrom(rawPrice);
    return switch (_selectedFilter) {
      BudgetFilter.all => true,
      BudgetFilter.under50k => price < 50000,
      BudgetFilter.from50kTo100k => price >= 50000 && price <= 100000,
      BudgetFilter.from100kTo250k => price > 100000 && price <= 250000,
      BudgetFilter.above250k => price > 250000,
    };
  }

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
              TextButton(
                onPressed: _selectedFilter == BudgetFilter.all
                    ? null
                    : () => setState(() => _selectedFilter = BudgetFilter.all),
                child: const Text('Clear all'),
              ),
            ],
          ),
          SingleChildScrollView(
            scrollDirection: .horizontal,
            child: Row(
              spacing: 12,
              children: [
                for (final filter in filters)
                  ChoiceChip(
                    selected: _selectedFilter == filter.$1,
                    selectedColor: Theme.of(context).primaryColor,
                    backgroundColor: Colors.grey[200],
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: _selectedFilter == filter.$1 ? .w600 : .w400,
                      color: _selectedFilter == filter.$1
                          ? Colors.white
                          : Colors.black87,
                    ),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    label: Text(filter.$2),
                    onSelected: (_) {
                      setState(() => _selectedFilter = filter.$1);
                    },
                  ),
              ],
            ),
          ),
          SizedBox(height: 12),
          Expanded(
            child: Consumer<ViewModel>(
              builder: (context, vm, child) {
                if ((vm.loadingWishlists || vm.loadingItems) &&
                    vm.items.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (vm.itemsError != null) {
                  return Center(
                    child: Text('Failed to load items: ${vm.itemsError}'),
                  );
                }
                if (vm.items.isEmpty) {
                  return Center(
                    child: Text(
                      _selectedFilter == BudgetFilter.all
                          ? "Ready to start curating your wishlist"
                          : "No items match this budget",
                    ),
                  );
                }
                final docs = vm.items
                    .where((doc) => _matchesFilter(doc.data()['price']))
                    .toList();
                if (docs.isEmpty) {
                  return const Center(
                    child: Text("No items match this budget"),
                  );
                }
                return ListView.separated(
                  itemCount: docs.length,
                  separatorBuilder: (context, index) => SizedBox(height: 24),
                  itemBuilder: (context, index) {
                    return ItemCard(doc: docs[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
