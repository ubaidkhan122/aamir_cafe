import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const CafeAdminApp());
}

/// ---------------------------------------------------------------------------
/// Brand
/// ---------------------------------------------------------------------------
class Brand {
  static const ink = Color(0xFF14201C); // deep espresso green
  static const paper = Color(0xFFFBF7F0); // warm paper background
  static const card = Color(0xFFFFFFFF);
  static const teal = Color(0xFF0F5C55);
  static const amber = Color(0xFFE08A1E);
  static const muted = Color(0xFF6B7B76);
  static const line = Color(0xFFE6DFD3);

  static const pending = Color(0xFFC8791A);
  static const cooking = Color(0xFF1E6FA8);
  static const delivered = Color(0xFF2E7D5B);

  static Color forStatus(String s) {
    switch (s) {
      case 'Cooking':
        return cooking;
      case 'Delivered':
        return delivered;
      case 'Pending':
        return pending;
      default:
        return muted;
    }
  }
}

final currency = NumberFormat('#,##0', 'en_US');
String money(num v) => 'PKR ${currency.format(v)}';

class CafeAdminApp extends StatelessWidget {
  const CafeAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Brand.teal,
        primary: Brand.teal,
        secondary: Brand.amber,
        surface: Brand.paper,
      ),
      scaffoldBackgroundColor: Brand.paper,
      fontFamily: 'Poppins',
    );

    return MaterialApp(
      title: 'Aamir\'s Cafe Admin',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        appBarTheme: const AppBarTheme(
          backgroundColor: Brand.paper,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Brand.ink,
        ),
        cardTheme: CardThemeData(
          color: Brand.card,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Brand.line),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Brand.card,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Brand.line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Brand.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Brand.teal, width: 1.4),
          ),
        ),
        textTheme: base.textTheme.apply(
          bodyColor: Brand.ink,
          displayColor: Brand.ink,
        ),
      ),
      home: const AdminShell(),
    );
  }
}

/// ---------------------------------------------------------------------------
/// Model
/// ---------------------------------------------------------------------------
class OrderLine {
  final String name;
  final int qty;
  final num price;

  const OrderLine({required this.name, this.qty = 1, this.price = 0});

  num get lineTotal => price * qty;

  factory OrderLine.fromAny(dynamic raw) {
    if (raw is Map) {
      return OrderLine(
        name: (raw['name'] ?? 'Item').toString(),
        qty: ((raw['qty'] ?? 1) as num).toInt(),
        price: (raw['price'] ?? 0) as num,
      );
    }
    return OrderLine(name: raw.toString());
  }

  Map<String, dynamic> toMap() => {'name': name, 'qty': qty, 'price': price};
}

class CafeOrder {
  final String id;
  final String customer;
  final List<OrderLine> lines;
  final num total;
  final String status;
  final DateTime? placedAt;
  final String? branch;
  final String? address;
  final String? phone;

  const CafeOrder({
    required this.id,
    required this.customer,
    required this.lines,
    required this.total,
    required this.status,
    this.placedAt,
    this.branch,
    this.address,
    this.phone,
  });

  factory CafeOrder.fromDoc(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>? ?? {});
    final rawItems = (data['items'] as List?) ?? const [];
    final ts = data['createdAt'];

    String? clean(dynamic v) {
      final s = v?.toString().trim();
      return (s == null || s.isEmpty) ? null : s;
    }

    return CafeOrder(
      id: doc.id,
      customer: (data['customer'] ?? 'Walk-in').toString(),
      lines: rawItems.map(OrderLine.fromAny).toList(),
      total: (data['total'] ?? 0) as num,
      status: (data['status'] ?? 'Pending').toString(),
      branch: data['table']?.toString() ?? data['branch']?.toString(),
      placedAt: ts is Timestamp ? ts.toDate() : null,
      address: clean(data['address']),
      phone: clean(data['phone']),
    );
  }

  bool get isDelivery => address != null;

  String get shortId => id.length <= 6 ? id : id.substring(0, 6).toUpperCase();

  String get itemsLabel =>
      lines.map((l) => l.qty > 1 ? '${l.name} x${l.qty}' : l.name).join(', ');

  String get searchBlob =>
      '$customer $itemsLabel $shortId ${address ?? ''} ${phone ?? ''}'
          .toLowerCase();
}

/// ---------------------------------------------------------------------------
/// Data access
/// ---------------------------------------------------------------------------
class CafeRepo {
  CafeRepo._();
  static final instance = CafeRepo._();

  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get orders =>
      _db.collection('orders');
  CollectionReference<Map<String, dynamic>> get staff =>
      _db.collection('staff');
  CollectionReference<Map<String, dynamic>> get products =>
      _db.collection('products');

  Stream<List<CafeOrder>> ordersStream() => orders
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(CafeOrder.fromDoc).toList());

  Future<void> addOrder({
    required String customer,
    required List<OrderLine> lines,
    String? branch,
  }) {
    final total = lines.fold<num>(0, (sum, l) => sum + l.lineTotal);
    return orders.add({
      'customer': customer,
      'table': branch,
      'items': lines.map((l) => l.toMap()).toList(),
      'total': total,
      'status': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> addBakeryItem({
    required String name,
    required num price,
    required String imageUrl,
    required String category,
    required int stock,
  }) {
    return products.add({
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'stock': stock,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateStatus(String id, String status) =>
      orders.doc(id).update({'status': status});

  Future<void> deleteOrder(String id) => orders.doc(id).delete();
}

const kStatuses = ['Pending', 'Cooking', 'Delivered'];
const kBranches = ['Main Branch', 'Cantt Branch'];

/// ---------------------------------------------------------------------------
/// Shell
/// ---------------------------------------------------------------------------
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  void _openAddItemDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddBakeryItemDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 900;

    final pages = const [
      DashboardView(),
      OrdersView(),
      OrderHistoryView(),
    ];

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 74,
        titleSpacing: wide ? 24 : 16,
        title: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: Brand.teal,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Text(
                'A',
                style: TextStyle(
                  color: Brand.paper,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Aamir\'s Cafe & Restaurant',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: wide ? 22 : 17,
                      fontWeight: FontWeight.w700,
                      color: Brand.ink,
                    ),
                  ),
                  Text(
                    DateFormat('EEEE, d MMMM').format(DateTime.now()),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: Brand.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Brand.teal,
                side: const BorderSide(color: Brand.teal),
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => _openAddItemDialog(context),
              icon: const Icon(Icons.add_photo_alternate, size: 18),
              label: Text(wide ? 'Add Item' : 'Item'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Brand.amber,
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => _openNewOrder(context),
              icon: const Icon(Icons.add, size: 18),
              label: Text(wide ? 'New order' : 'New'),
            ),
          ),
        ],
      ),
      body: wide
          ? Row(
        children: [
          _SideNav(
            index: _index,
            onChanged: (i) => setState(() => _index = i),
          ),
          const VerticalDivider(width: 1, color: Brand.line),
          Expanded(child: pages[_index]),
        ],
      )
          : pages[_index],
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
        backgroundColor: Brand.card,
        indicatorColor: Brand.teal.withOpacity(0.12),
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(Icons.space_dashboard, color: Brand.teal),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long, color: Brand.teal),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history, color: Brand.teal),
            label: 'History',
          ),
        ],
      ),
    );
  }
}

class _SideNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;

  const _SideNav({required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      backgroundColor: Brand.paper,
      selectedIndex: index,
      onDestinationSelected: onChanged,
      labelType: NavigationRailLabelType.all,
      indicatorColor: Brand.teal.withOpacity(0.12),
      selectedLabelTextStyle: const TextStyle(
        color: Brand.teal,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelTextStyle: const TextStyle(color: Brand.muted),
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.space_dashboard_outlined),
          selectedIcon: Icon(Icons.space_dashboard, color: Brand.teal),
          label: Text('Dashboard'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long, color: Brand.teal),
          label: Text('Orders'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.history_outlined),
          selectedIcon: Icon(Icons.history, color: Brand.teal),
          label: Text('History'),
        ),
      ],
    );
  }
}

/// ---------------------------------------------------------------------------
/// Dashboard
/// ---------------------------------------------------------------------------
class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = CafeRepo.instance;

    return StreamBuilder<List<CafeOrder>>(
      stream: repo.ordersStream(),
      builder: (context, ordersSnap) {
        if (ordersSnap.hasError) {
          return const _ErrorState(
            message:
            'Orders could not load. Check the connection and try again.',
          );
        }
        if (!ordersSnap.hasData) return const _Loading();

        final orders = ordersSnap.data!;
        final today = DateTime.now();

        final todays = orders.where((o) {
          final d = o.placedAt;
          if (d == null) return false;
          return d.year == today.year &&
              d.month == today.month &&
              d.day == today.day;
        }).toList();

        final dailyRevenue = todays
            .where((o) => o.status == 'Delivered')
            .fold<num>(0, (s, o) => s + o.total);

        final sevenDaysAgo = today.subtract(const Duration(days: 7));
        final weeklyRevenue = orders.where((o) {
          final d = o.placedAt;
          return o.status == 'Delivered' &&
              d != null &&
              d.isAfter(sevenDaysAgo);
        }).fold<num>(0, (s, o) => s + o.total);

        final monthlyRevenue = orders.where((o) {
          final d = o.placedAt;
          return o.status == 'Delivered' &&
              d != null &&
              d.year == today.year &&
              d.month == today.month;
        }).fold<num>(0, (s, o) => s + o.total);

        final inKitchen = orders.where((o) => o.status == 'Cooking').length;
        final waiting = orders.where((o) => o.status == 'Pending').length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _SectionTitle(
              'Sales & Performance',
              trailing: '${todays.length} orders today',
            ),
            const SizedBox(height: 12),
            _StatGrid(
              tiles: [
                _StatTile(
                  label: 'Today\'s Sales',
                  value: money(dailyRevenue),
                  hint: 'Delivered orders',
                  icon: Icons.today_outlined,
                  tone: Brand.teal,
                ),
                _StatTile(
                  label: 'Weekly Sales',
                  value: money(weeklyRevenue),
                  hint: 'Last 7 days',
                  icon: Icons.calendar_view_week_outlined,
                  tone: Brand.amber,
                ),
                _StatTile(
                  label: 'Monthly Sales',
                  value: money(monthlyRevenue),
                  hint: DateFormat('MMMM yyyy').format(today),
                  icon: Icons.calendar_month_outlined,
                  tone: Brand.cooking,
                ),
                _StatTile(
                  label: 'In Kitchen',
                  value: '$inKitchen',
                  hint: '$waiting pending',
                  icon: Icons.local_fire_department_outlined,
                  tone: Brand.delivered,
                ),
              ],
            ),
            const SizedBox(height: 28),
            const _SectionTitle('Live Queue'),
            const SizedBox(height: 12),
            if (orders.where((o) => o.status != 'Delivered').isEmpty)
              const _EmptyState(
                title: 'Nothing cooking',
                body: 'New orders will appear here as they come in.',
              )
            else
              ...orders
                  .where((o) => o.status != 'Delivered')
                  .take(6)
                  .map(
                    (o) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: OrderCard(order: o),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _StatGrid extends StatelessWidget {
  final List<Widget> tiles;
  const _StatGrid({required this.tiles});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final columns = c.maxWidth >= 1100
            ? 4
            : c.maxWidth >= 720
            ? 2
            : 1;
        const gap = 14.0;
        final tileWidth = (c.maxWidth - (gap * (columns - 1))) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: tiles
              .map((t) => SizedBox(width: tileWidth, child: t))
              .toList(),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final String hint;
  final IconData icon;
  final Color tone;

  const _StatTile({
    required this.label,
    required this.value,
    required this.hint,
    required this.icon,
    required this.tone,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: tone.withOpacity(0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: tone, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(color: Brand.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    hint,
                    style: const TextStyle(color: Brand.muted, fontSize: 11.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// Orders View
/// ---------------------------------------------------------------------------
class OrdersView extends StatefulWidget {
  const OrdersView({super.key});

  @override
  State<OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<OrdersView> {
  String _query = '';
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final filters = ['All', ...kStatuses];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search by customer, item, phone or order number',
              prefixIcon: Icon(Icons.search, color: Brand.muted),
            ),
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
          ),
        ),
        SizedBox(
          height: 58,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final f = filters[i];
              final selected = f == _filter;
              return ChoiceChip(
                label: Text(f),
                selected: selected,
                onSelected: (_) => setState(() => _filter = f),
                showCheckmark: false,
                backgroundColor: Brand.card,
                selectedColor: Brand.ink,
                labelStyle: TextStyle(
                  color: selected ? Brand.paper : Brand.muted,
                  fontWeight: FontWeight.w500,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: Brand.line),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: StreamBuilder<List<CafeOrder>>(
            stream: CafeRepo.instance.ordersStream(),
            builder: (context, snap) {
              if (snap.hasError) {
                return const _ErrorState(
                  message:
                  'Orders could not load. Check the connection and try again.',
                );
              }
              if (!snap.hasData) return const _Loading();

              final list = snap.data!
                  .where((o) => _filter == 'All' || o.status == _filter)
                  .where((o) => _query.isEmpty || o.searchBlob.contains(_query))
                  .toList();

              if (list.isEmpty) {
                return const _EmptyState(
                  title: 'No matching orders',
                  body: 'Clear the search or pick a different status.',
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) => OrderCard(order: list[i]),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// ---------------------------------------------------------------------------
/// Order History View
/// ---------------------------------------------------------------------------
class OrderHistoryView extends StatelessWidget {
  const OrderHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CafeOrder>>(
      stream: CafeRepo.instance.ordersStream(),
      builder: (context, snap) {
        if (snap.hasError) {
          return const _ErrorState(message: 'Failed to load order history.');
        }
        if (!snap.hasData) return const _Loading();

        final deliveredOrders =
        snap.data!.where((o) => o.status == 'Delivered').toList();

        if (deliveredOrders.isEmpty) {
          return const _EmptyState(
            title: 'No Order History',
            body: 'Delivered orders will show up here.',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: deliveredOrders.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) => OrderCard(order: deliveredOrders[i]),
        );
      },
    );
  }
}

/// ---------------------------------------------------------------------------
/// Add Bakery Item Dialog
/// ---------------------------------------------------------------------------
class AddBakeryItemDialog extends StatefulWidget {
  const AddBakeryItemDialog({super.key});

  @override
  State<AddBakeryItemDialog> createState() => _AddBakeryItemDialogState();
}

class _AddBakeryItemDialogState extends State<AddBakeryItemDialog> {
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _imgCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController(text: 'Bakery');
  final _stockCtrl = TextEditingController(text: '20');

  bool _loading = false;

  Future<void> _submit() async {
    if (_nameCtrl.text.isEmpty ||
        _priceCtrl.text.isEmpty ||
        _imgCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields!')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      await CafeRepo.instance.addBakeryItem(
        name: _nameCtrl.text.trim(),
        price: num.tryParse(_priceCtrl.text.trim()) ?? 0,
        imageUrl: _imgCtrl.text.trim(),
        category: _categoryCtrl.text.trim(),
        stock: int.tryParse(_stockCtrl.text.trim()) ?? 0,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Item added successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding item: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Bakery Item'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Item Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Price (PKR)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _imgCtrl,
              decoration: const InputDecoration(
                labelText: 'Image URL / Link',
                hintText: 'https://...',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _categoryCtrl,
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _stockCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stock'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Add Item'),
        ),
      ],
    );
  }
}

/// ---------------------------------------------------------------------------
/// New order Sheet
/// ---------------------------------------------------------------------------
Future<void> _openNewOrder(BuildContext context) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Brand.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const NewOrderSheet(),
  );
}

class NewOrderSheet extends StatefulWidget {
  const NewOrderSheet({super.key});

  @override
  State<NewOrderSheet> createState() => _NewOrderSheetState();
}

class _NewOrderSheetState extends State<NewOrderSheet> {
  final _formKey = GlobalKey<FormState>();
  final _customer = TextEditingController();
  String _branch = kBranches.first;
  final List<_LineDraft> _drafts = [_LineDraft()];
  bool _saving = false;

  @override
  void dispose() {
    _customer.dispose();
    for (final d in _drafts) {
      d.dispose();
    }
    super.dispose();
  }

  num get _total => _drafts.fold<num>(0, (s, d) => s + d.lineTotal);

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await CafeRepo.instance.addOrder(
        customer: _customer.text.trim().isEmpty
            ? 'Walk-in'
            : _customer.text.trim(),
        branch: _branch,
        lines: _drafts.map((d) => d.toLine()).toList(),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order did not save. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        builder: (context, controller) => Form(
          key: _formKey,
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Brand.line,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'New order',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _customer,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Customer name'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _branch,
                decoration: const InputDecoration(
                  labelText: 'Branch',
                ),
                items: kBranches
                    .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                    .toList(),
                onChanged: (v) => setState(() => _branch = v!),
              ),
              const SizedBox(height: 22),
              const Text(
                'Items',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              ..._drafts.asMap().entries.map(
                    (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _LineRow(
                    draft: e.value,
                    onChanged: () => setState(() {}),
                    onRemove: _drafts.length == 1
                        ? null
                        : () => setState(() {
                      _drafts.removeAt(e.key).dispose();
                    }),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: Brand.teal),
                  onPressed: () => setState(() => _drafts.add(_LineDraft())),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add another item'),
                ),
              ),
              const Divider(color: Brand.line, height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total', style: TextStyle(color: Brand.muted)),
                  Text(
                    money(_total),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Brand.teal,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Text('Send to kitchen'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LineDraft {
  final name = TextEditingController();
  final qty = TextEditingController(text: '1');
  final price = TextEditingController();

  num get lineTotal =>
      (num.tryParse(price.text) ?? 0) * (int.tryParse(qty.text) ?? 0);

  OrderLine toLine() => OrderLine(
    name: name.text.trim(),
    qty: int.tryParse(qty.text) ?? 1,
    price: num.tryParse(price.text) ?? 0,
  );

  void dispose() {
    name.dispose();
    qty.dispose();
    price.dispose();
  }
}

class _LineRow extends StatelessWidget {
  final _LineDraft draft;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  const _LineRow({
    required this.draft,
    required this.onChanged,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: TextFormField(
            controller: draft.name,
            decoration: const InputDecoration(hintText: 'Item'),
            validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Name the item' : null,
            onChanged: (_) => onChanged(),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: draft.qty,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: 'Qty'),
            onChanged: (_) => onChanged(),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: TextFormField(
            controller: draft.price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(hintText: 'Price'),
            validator: (v) =>
            num.tryParse(v ?? '') == null ? 'Price?' : null,
            onChanged: (_) => onChanged(),
          ),
        ),
        if (onRemove != null)
          IconButton(
            tooltip: 'Remove item',
            onPressed: onRemove,
            icon: const Icon(Icons.close, size: 18, color: Brand.muted),
          ),
      ],
    );
  }
}

/// ---------------------------------------------------------------------------
/// Receipt & UI Components
/// ---------------------------------------------------------------------------
Future<void> showReceiptSheet(BuildContext context, CafeOrder order) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Brand.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => ReceiptSheet(order: order),
  );
}

class ReceiptSheet extends StatelessWidget {
  final CafeOrder order;
  const ReceiptSheet({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.82,
      maxChildSize: 0.95,
      builder: (context, controller) => Column(
        children: [
          const SizedBox(height: 14),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: Brand.line,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Expanded(
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              children: [
                const Text(
                  'Receipt preview',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Order #${order.shortId}',
                  style: const TextStyle(color: Brand.muted, fontSize: 13),
                ),
                const SizedBox(height: 18),
                Center(child: _PaperReceipt(order: order)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: const BoxDecoration(
              color: Brand.card,
              border: Border(top: BorderSide(color: Brand.line)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Brand.ink,
                      side: const BorderSide(color: Brand.line),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      final bytes = await buildReceiptPdf(order);
                      await Printing.sharePdf(
                        bytes: bytes,
                        filename: 'receipt-${order.shortId}.pdf',
                      );
                    },
                    icon: const Icon(Icons.ios_share, size: 18),
                    label: const Text('Share'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Brand.teal,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Printing.layoutPdf(
                      name: 'Receipt ${order.shortId}',
                      onLayout: (_) => buildReceiptPdf(order),
                    ),
                    icon: const Icon(Icons.print, size: 18),
                    label: const Text('Print receipt'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaperReceipt extends StatelessWidget {
  final CafeOrder order;
  const _PaperReceipt({required this.order});

  @override
  Widget build(BuildContext context) {
    const mono =
    TextStyle(fontFamily: 'monospace', fontSize: 12.5, height: 1.5);
    const monoWrap =
    TextStyle(fontFamily: 'monospace', fontSize: 11.5, height: 1.4);
    final date = order.placedAt ?? DateTime.now();

    return Container(
      width: MediaQuery.sizeOf(context).width < 340
          ? MediaQuery.sizeOf(context).width - 56
          : 300,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Brand.card,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Brand.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'AAMIR\'S CAFE & RESTAURANT',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            order.isDelivery
                ? 'Delivery order'
                : 'Thank you for eating with us',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Brand.muted),
          ),
          const _Dashes(),
          Text('Order   #${order.shortId}', style: mono),
          Text('Guest   ${order.customer}', style: mono),
          if (order.branch != null) Text('Branch  ${order.branch}', style: mono),
          Text('Time    ${DateFormat('d MMM yyyy, h:mm a').format(date)}',
              style: mono),
          if (order.isDelivery) ...[
            const SizedBox(height: 6),
            if (order.phone != null) Text('Phone   ${order.phone}', style: mono),
            if (order.address != null) ...[
              const SizedBox(height: 2),
              const Text('Deliver to:', style: mono),
              Text(order.address!, style: monoWrap),
            ],
          ],
          const _Dashes(),
          ...order.lines.map(
                (l) => Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${l.qty} x ${l.name}',
                      style: mono,
                      maxLines: 2,
                    ),
                  ),
                  Text(currency.format(l.lineTotal), style: mono),
                ],
              ),
            ),
          ),
          const _Dashes(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TOTAL',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              Text(
                money(order.total),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Prices include applicable taxes',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: Brand.muted),
          ),
        ],
      ),
    );
  }
}

class _Dashes extends StatelessWidget {
  const _Dashes();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 10),
    child: Text(
      '- - - - - - - - - - - - - - - - - - - -',
      maxLines: 1,
      overflow: TextOverflow.clip,
      style: TextStyle(color: Brand.muted, fontSize: 10),
    ),
  );
}

Future<Uint8List> buildReceiptPdf(CafeOrder order) async {
  final doc = pw.Document();
  final date = order.placedAt ?? DateTime.now();

  pw.Widget rule() => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 6),
    child: pw.Divider(height: 0.5, borderStyle: pw.BorderStyle.dashed),
  );

  pw.Widget kv(String k, String v) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 2),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(k, style: const pw.TextStyle(fontSize: 8.5)),
        pw.Flexible(
          child: pw.Text(
            v,
            style: const pw.TextStyle(fontSize: 8.5),
            textAlign: pw.TextAlign.right,
          ),
        ),
      ],
    ),
  );

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.roll80,
      margin: const pw.EdgeInsets.all(12),
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Center(
            child: pw.Text(
              'AAMIR\'S CAFE & RESTAURANT',
              style:
              pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Center(
            child: pw.Text(
              order.isDelivery
                  ? 'Delivery order'
                  : 'Thank you for eating with us',
              style: const pw.TextStyle(fontSize: 8),
            ),
          ),
          rule(),
          kv('Order', '#${order.shortId}'),
          kv('Guest', order.customer),
          if (order.branch != null) kv('Branch', order.branch!),
          kv('Time', DateFormat('d MMM yyyy, h:mm a').format(date)),
          kv('Status', order.status),
          if (order.isDelivery) ...[
            rule(),
            if (order.phone != null) kv('Phone', order.phone!),
            if (order.address != null) ...[
              pw.SizedBox(height: 2),
              pw.Text('Deliver to:',
                  style: pw.TextStyle(
                      fontSize: 8.5, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 2),
              pw.Text(order.address!,
                  style: const pw.TextStyle(fontSize: 8.5)),
            ],
          ],
          rule(),
          ...order.lines.map(
                (l) => pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 3),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Text(
                      '${l.qty} x ${l.name}',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                  ),
                  pw.Text(
                    currency.format(l.lineTotal),
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ],
              ),
            ),
          ),
          rule(),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'TOTAL',
                style:
                pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(
                money(order.total),
                style:
                pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
              ),
            ],
          ),
          pw.SizedBox(height: 10),
          pw.Center(
            child: pw.Text(
              'Prices include applicable taxes',
              style: const pw.TextStyle(fontSize: 7),
            ),
          ),
        ],
      ),
    ),
  );

  return doc.save();
}

class OrderCard extends StatelessWidget {
  final CafeOrder order;
  const OrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final tone = Brand.forStatus(order.status);
    final time = order.placedAt == null
        ? 'Just now'
        : DateFormat('h:mm a').format(order.placedAt!);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => showReceiptSheet(context, order),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 34,
                    decoration: BoxDecoration(
                      color: tone,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                order.customer,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15.5,
                                ),
                              ),
                            ),
                            if (order.isDelivery) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Brand.amber.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'Delivery',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: Brand.amber,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          '#${order.shortId} · $time'
                              '${order.branch != null ? ' · ${order.branch}' : ''}',
                          style: const TextStyle(
                            color: Brand.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    money(order.total),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                order.lines.isEmpty ? 'No items listed' : order.itemsLabel,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Brand.muted, fontSize: 13),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Flexible(child: _StatusMenu(order: order)),
                  const Spacer(),
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: Brand.teal),
                    onPressed: () => showReceiptSheet(context, order),
                    icon: const Icon(Icons.print_outlined, size: 18),
                    label: const Text('Receipt'),
                  ),
                  IconButton(
                    tooltip: 'Delete order',
                    onPressed: () => _confirmDelete(context, order),
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: Brand.muted,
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

class _StatusMenu extends StatelessWidget {
  final CafeOrder order;
  const _StatusMenu({required this.order});

  @override
  Widget build(BuildContext context) {
    final tone = Brand.forStatus(order.status);

    return PopupMenuButton<String>(
      tooltip: 'Change status',
      onSelected: (v) => CafeRepo.instance.updateStatus(order.id, v),
      itemBuilder: (context) => kStatuses
          .map(
            (s) => PopupMenuItem<String>(
          value: s,
          child: Row(
            children: [
              Container(
                height: 8,
                width: 8,
                decoration: BoxDecoration(
                  color: Brand.forStatus(s),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Text(s),
            ],
          ),
        ),
      )
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: tone.withOpacity(0.10),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: tone.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                order.status,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: tone,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.expand_more, size: 16, color: tone),
          ],
        ),
      ),
    );
  }
}

Future<void> _confirmDelete(BuildContext context, CafeOrder order) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Brand.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Delete this order?'),
      content: Text(
        'Order #${order.shortId} for ${order.customer} will be removed for everyone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Keep it'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB3261E)),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete order'),
        ),
      ],
    ),
  );

  if (ok == true) {
    await CafeRepo.instance.deleteOrder(order.id);
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? trailing;
  const _SectionTitle(this.title, {this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: const TextStyle(color: Brand.muted, fontSize: 12.5),
          ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Center(
    child: SizedBox(
      height: 26,
      width: 26,
      child:
      CircularProgressIndicator(strokeWidth: 2.4, color: Brand.teal),
    ),
  );
}

class _EmptyState extends StatelessWidget {
  final String title;
  final String body;
  const _EmptyState({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Brand.muted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  const _ErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Brand.muted),
        ),
      ),
    );
  }
}