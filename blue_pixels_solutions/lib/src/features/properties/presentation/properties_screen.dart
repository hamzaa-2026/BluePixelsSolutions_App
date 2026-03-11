import 'package:flutter/material.dart';
import 'dart:async';
import '../../../ui/widgets/white_card.dart';
import '../../../ui/styles/palette.dart';
import '../../../ui/widgets/empty_state.dart';
import 'property_details_page.dart';
import '../data/property_api.dart';
import '../domain/property_availability.dart';
import '../../../core/storage/app_storage.dart';

/// Modern Properties Screen with search, filters, list and FAB
class PropertiesScreen extends StatefulWidget {
  const PropertiesScreen({super.key});
  @override
  State<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends State<PropertiesScreen> {
  final _searchCtrl = TextEditingController();
  final List<String> _filters = const ['All', 'Residential', 'Commercial', 'Occupied', 'Vacant'];
  String _selected = 'All';
  String _sortBy = 'Name';
  Timer? _pollTimer;
  Timer? _searchDebounce;
  List<PropertyAvailability> _availability = const [];
  bool _loading = true;

  /// Demo data model
  final List<_PropertyItem> _items = [
    _PropertyItem(id: 'demo-1', name: 'Skyline Tower', address: 'Business Bay, Dubai', units: 48, occupied: 41, revenueMonthly: 36400),
  ];

  List<_PropertyItem> get _filteredItems {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _items.where((p) {
      final matchText = q.isEmpty || p.name.toLowerCase().contains(q) || p.address.toLowerCase().contains(q);
      final matchFilter = _selected == 'All'
          ? true
          : _selected == 'Occupied'
              ? p.occupied > 0
              : _selected == 'Vacant'
                  ? p.vacant > 0
                  : true;
      return matchText && matchFilter;
    }).toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _pollTimer?.cancel();
    _searchDebounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final purple = Colors.deepPurple;
    final totalProps = _items.length;
    final totalUnits = _items.fold<int>(0, (a, b) => a + b.units);
    final totalOccupied = _items.fold<int>(0, (a, b) => a + b.occupied);
    final occRate = totalUnits == 0 ? 0.0 : totalOccupied / totalUnits;
    final totalRevenue = _items.fold<double>(0, (a, b) => a + b.revenueMonthly);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Properties'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).maybePop()),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.filter_list), onPressed: () {}),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text('Add Property'),
        backgroundColor: purple,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _fetchAvailability();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            LayoutBuilder(
              builder: (context, c) {
                final isNarrow = c.maxWidth < 360;
                final columns = isNarrow ? 2 : 3;
                const spacing = 12.0;
                final cardWidth = (c.maxWidth - spacing * (columns - 1)) / columns;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    SizedBox(width: cardWidth, child: _SummaryCard(label: 'Properties', value: '$totalProps', color: purple)),
                    SizedBox(width: cardWidth, child: _SummaryCard(label: 'Occupancy', value: '${(occRate * 100).toStringAsFixed(0)}%', color: Colors.teal)),
                    SizedBox(width: cardWidth, child: _SummaryCard(label: 'Revenue', value: '\$${totalRevenue.toStringAsFixed(0)}', color: Colors.indigo)),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            _SearchBar(
              controller: _searchCtrl,
              onChanged: (v) {
                _searchDebounce?.cancel();
                _searchDebounce = Timer(const Duration(milliseconds: 300), () => setState(() {}));
              },
            ),
            const SizedBox(height: 12),
            _FilterChips(
              filters: _filters,
              selected: _selected,
              onSelected: (v) => setState(() => _selected = v),
              color: purple,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Sort by'),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _sortBy,
                  items: const [
                    DropdownMenuItem(value: 'Name', child: Text('Name')),
                    DropdownMenuItem(value: 'Revenue', child: Text('Revenue')),
                    DropdownMenuItem(value: 'Occupancy', child: Text('Occupancy')),
                  ],
                  onChanged: (v) => setState(() => _sortBy = v ?? 'Name'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_filteredItems.isEmpty && _availability.isEmpty)
              EmptyState(
                title: 'No Properties Yet',
                message: 'Start by adding your first property',
                icon: Icons.domain_add,
                action: ElevatedButton(onPressed: () {}, child: const Text('Add Property')),
              )
            else
              Column(
                children: [
                  ..._filteredItems.map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _PropertyPremiumCard(
                        item: p,
                        color: purple,
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PropertyDetailsPage(id: p.id))),
                        onAction: (action) {},
                      ),
                    ),
                  ),
                  ..._buildAvailabilityWidgets(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _fetchAvailability();
    _pollTimer = Timer.periodic(const Duration(seconds: 20), (_) => _fetchAvailability());
  }

  Future<void> _fetchAvailability() async {
    setState(() => _loading = true);
    final cid = await AppStorage.getCompanyId() ?? 0;
    final api = PropertyApi();
    final list = await api.availability(companyId: cid);
    setState(() {
      _availability = list;
      _loading = false;
    });
  }

  List<Widget> _buildAvailabilityWidgets() {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = _availability.where((a) {
      final matchesText = q.isEmpty || a.propertyName.toLowerCase().contains(q);
      final matchesChip = _selected == 'All'
          ? true
          : _selected == 'Occupied'
              ? a.bookedUnits > 0
              : _selected == 'Vacant'
                  ? a.availableUnits > 0
                  : true;
      return matchesText && matchesChip;
    }).toList();
    filtered.sort((a, b) {
      if (_sortBy == 'Revenue') return b.availableUnits.compareTo(a.availableUnits);
      if (_sortBy == 'Occupancy') {
        final ra = a.totalUnits == 0 ? 0 : a.bookedUnits / a.totalUnits;
        final rb = b.totalUnits == 0 ? 0 : b.bookedUnits / b.totalUnits;
        return rb.compareTo(ra);
      }
      return a.propertyName.toLowerCase().compareTo(b.propertyName.toLowerCase());
    });
    return filtered
        .map((a) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _AvailabilityCard(data: a),
            ))
        .toList();
  }
}

/// Search bar component
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  const _SearchBar({required this.controller, this.onChanged});
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Search properties…',
        filled: true,
        fillColor: Colors.grey.shade100,
        prefixIcon: const Icon(Icons.search),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14)), borderSide: BorderSide(color: Colors.deepPurple)),
      ),
    );
  }
}

/// Scrollable filter chips
class _FilterChips extends StatelessWidget {
  final List<String> filters;
  final String selected;
  final ValueChanged<String> onSelected;
  final Color color;
  const _FilterChips({required this.filters, required this.selected, required this.onSelected, required this.color});
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters
            .map(
              (f) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(f),
                  selected: selected == f,
                  onSelected: (_) => onSelected(f),
                  selectedColor: color.withValues(alpha: 0.2),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _PropertyPremiumCard extends StatelessWidget {
  final _PropertyItem item;
  final VoidCallback onTap;
  final void Function(String action) onAction;
  final Color color;
  const _PropertyPremiumCard({required this.item, required this.onTap, required this.onAction, required this.color});
  @override
  Widget build(BuildContext context) {
    final occRate = item.units == 0 ? 0.0 : item.occupied / item.units;
    final imgUrl = _imageUrlFor(item.name);
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
              child: Stack(
                children: [
                  SizedBox(
                    height: 140,
                    width: double.infinity,
                    child: Image.network(
                      imgUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) {
                        return Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(colors: [SkyPalette.gradientStart, SkyPalette.gradientEnd]),
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned.fill(child: Container(color: Colors.black.withValues(alpha: 0.25))),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    right: 60,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(item.address, style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: PopupMenuButton<String>(
                      color: Colors.white,
                      onSelected: onAction,
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'details', child: Text('View details')),
                        PopupMenuItem(value: 'edit', child: Text('Edit property')),
                        PopupMenuItem(value: 'units', child: Text('View units')),
                        PopupMenuItem(value: 'delete', child: Text('Delete property')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Occupancy', style: TextStyle(color: SkyPalette.textSecondary)),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(value: occRate, minHeight: 8, color: Colors.teal),
                            ),
                            const SizedBox(height: 4),
                            Text('${item.occupied}/${item.units} • ${((occRate) * 100).toStringAsFixed(0)}%'),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('Revenue', style: TextStyle(color: SkyPalette.textSecondary)),
                          const SizedBox(height: 4),
                          Text('\$${item.revenueMonthly.toStringAsFixed(0)}/month', style: const TextStyle(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _ActionButton(icon: Icons.home_work, label: 'Units', onPressed: () {}),
                      _ActionButton(icon: Icons.people, label: 'Tenants', onPressed: () {}),
                      _ActionButton(icon: Icons.payments, label: 'Payments', onPressed: () {}),
                      _ActionButton(icon: Icons.build, label: 'Maintenance', onPressed: () {}),
                    ],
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

// removed unused _InfoPill

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SummaryCard({required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) {
    return WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(backgroundColor: color.withValues(alpha: 0.15), child: Icon(Icons.bar_chart, color: color)),
              const SizedBox(width: 10),
              Expanded(child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
            ],
          ),
          const SizedBox(height: 6),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: SkyPalette.textSecondary)),
        ],
      ),
    );
  }
}

String _imageUrlFor(String name) => 'https://source.unsplash.com/600x300/?building,${Uri.encodeComponent(name)}';

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  const _ActionButton({required this.icon, required this.label, required this.onPressed});
  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

/// Demo item class
class _PropertyItem {
  final String id;
  final String name;
  final String address;
  final int units;
  final int occupied;
  final double revenueMonthly;
  int get vacant => units - occupied;
  _PropertyItem({
    required this.id,
    required this.name,
    required this.address,
    required this.units,
    required this.occupied,
    required this.revenueMonthly,
  });
}

class _AvailabilityCard extends StatelessWidget {
  final PropertyAvailability data;
  const _AvailabilityCard({required this.data});
  @override
  Widget build(BuildContext context) {
    final occRate = data.totalUnits == 0 ? 0.0 : data.bookedUnits / data.totalUnits;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(data.propertyName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Booked', style: TextStyle(color: SkyPalette.textSecondary)),
                      const SizedBox(height: 4),
                      ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: occRate, minHeight: 8, color: Colors.teal)),
                      const SizedBox(height: 4),
                      Text('${data.bookedUnits}/${data.totalUnits} • ${((occRate) * 100).toStringAsFixed(0)}%'),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('Available', style: TextStyle(color: SkyPalette.textSecondary)),
                  const SizedBox(height: 4),
                  Text('${data.availableUnits}', style: const TextStyle(fontWeight: FontWeight.w700)),
                ]),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
