import 'package:flutter/material.dart';

import '../models/shop.dart';
import '../models/user.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'widgets/common_widgets.dart';

class MapView extends StatefulWidget {
  const MapView({super.key, required this.appState});

  final AppState appState;

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final Set<ShopArea> selectedAreas = <ShopArea>{};
  PriceRange? selectedPriceRange;
  final Set<PaymentMethod> selectedPaymentMethods = <PaymentMethod>{};
  CuisineType? selectedCuisineType;
  PriceSortOrder priceSortOrder = PriceSortOrder.lowToHigh;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        final shops = _filteredShops(widget.appState.shops);
        final selectedShop = shops.contains(widget.appState.selectedShop)
            ? widget.appState.selectedShop
            : shops.isNotEmpty
                ? shops.first
                : widget.appState.selectedShop;

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              title: const Text('ランチマップ'),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: TextButton.icon(
                    onPressed: () => _openShopEditor(context),
                    icon: const Icon(Icons.add),
                    label: const Text('追加'),
                  ),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  [
                    const SectionTitle(
                      title: 'エリアから探す',
                      subtitle: '地図の上から気になる店を選べます',
                    ),
                    const SizedBox(height: 12),
                    SurfaceCard(
                      padding: const EdgeInsets.all(0),
                      child: SizedBox(
                        height: 280,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: const LinearGradient(
                              colors: [Color(0xFFEFF7E7), Color(0xFFFFFFFF)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                left: 20,
                                top: 20,
                                child: _MapLabel(
                                  text: selectedAreas.isEmpty
                                      ? 'ALL AREA'
                                      : selectedAreas
                                          .map((area) => area.label.toUpperCase())
                                          .join(' / '),
                                  color: Colors.black54,
                                ),
                              ),
                              const Positioned(
                                left: 46,
                                top: 134,
                                child: _OfficeMarker(),
                              ),
                              ...widget.appState.shops.map(
                                (shop) => _ShopMarker(
                                  shop: shop,
                                  selected: selectedShop.id == shop.id,
                                  dimmed: selectedAreas.isNotEmpty &&
                                      !selectedAreas.contains(shop.area),
                                  onTap: () {
                                    setState(() {
                                      selectedAreas
                                        ..clear()
                                        ..add(shop.area);
                                    });
                                    widget.appState.selectShop(shop);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _FilterSection(
                      selectedAreas: selectedAreas,
                      selectedPriceRange: selectedPriceRange,
                      selectedPaymentMethods: selectedPaymentMethods,
                      selectedCuisineType: selectedCuisineType,
                      priceSortOrder: priceSortOrder,
                      onToggleArea: (area) {
                        setState(() {
                          if (selectedAreas.contains(area)) {
                            selectedAreas.remove(area);
                          } else {
                            selectedAreas.add(area);
                          }
                        });
                      },
                      onSelectPrice: (price) {
                        setState(() {
                          selectedPriceRange = price;
                        });
                      },
                      onTogglePayment: (payment) {
                        setState(() {
                          if (selectedPaymentMethods.contains(payment)) {
                            selectedPaymentMethods.remove(payment);
                          } else {
                            selectedPaymentMethods.add(payment);
                          }
                        });
                      },
                      onSelectCuisine: (cuisine) {
                        setState(() {
                          selectedCuisineType = cuisine;
                        });
                      },
                      onSelectSort: (sort) {
                        if (sort != null) {
                          setState(() {
                            priceSortOrder = sort;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    if (shops.isEmpty)
                      const SurfaceCard(
                        padding: EdgeInsets.all(18),
                        child: Text('条件に合うお店がありません。'),
                      ),
                    ...shops.map(
                      (shop) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ShopListCard(
                          shop: shop,
                          selected: selectedShop.id == shop.id,
                          interested: widget.appState.interestedShopIds.contains(shop.id),
                          onTap: () => widget.appState.selectShop(shop),
                          onEdit: () => _openShopEditor(context, shop: shop),
                          onToggleInterested: () => widget.appState.toggleInterestedShop(shop.id),
                          onRecordVisited: () => _openVisitLogger(context, shop),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  List<Shop> _filteredShops(List<Shop> shops) {
    final filtered = shops.where((shop) {
      final areaOk = selectedAreas.isEmpty || selectedAreas.contains(shop.area);
      final priceOk = selectedPriceRange == null || shop.priceRange == selectedPriceRange;
      final paymentOk = selectedPaymentMethods.isEmpty ||
          selectedPaymentMethods.any((method) => shop.paymentMethods.contains(method));
      final cuisineOk = selectedCuisineType == null || shop.cuisineType == selectedCuisineType;
      return areaOk && priceOk && paymentOk && cuisineOk;
    }).toList();

    filtered.sort((a, b) {
      final left = _priceValue(a.priceRange);
      final right = _priceValue(b.priceRange);
      return priceSortOrder == PriceSortOrder.lowToHigh
          ? left.compareTo(right)
          : right.compareTo(left);
    });

    return filtered;
  }

  int _priceValue(PriceRange priceRange) {
    switch (priceRange) {
      case PriceRange.budget:
        return 1;
      case PriceRange.standard:
        return 2;
      case PriceRange.premium:
        return 3;
    }
  }

  Future<void> _openShopEditor(BuildContext context, {Shop? shop}) async {
    final result = await showModalBottomSheet<_ShopEditorResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _ShopEditorSheet(shop: shop),
    );

    if (!mounted || result == null) {
      return;
    }

    if (shop == null) {
      widget.appState.addShop(
        Shop(
          id: 'shop_${DateTime.now().millisecondsSinceEpoch}',
          name: result.name,
          rating: result.rating,
          internalRating: result.internalRating,
          reviews: [
            ShopReview(
              department: widget.appState.currentUser.department,
              comment: result.reviewComment,
            ),
          ],
          location: '${result.area.label}エリア',
          latitude: result.latitude,
          longitude: result.longitude,
          area: result.area,
          priceRange: result.priceRange,
          paymentMethods: result.paymentMethods,
          cuisineType: result.cuisineType,
        ),
      );
      return;
    }

    widget.appState.updateShop(
      shop.copyWith(
        name: result.name,
        rating: result.rating,
        internalRating: result.internalRating,
        reviews: [
          ShopReview(
            department: widget.appState.currentUser.department,
            comment: result.reviewComment,
          ),
        ],
        location: '${result.area.label}エリア',
        latitude: result.latitude,
        longitude: result.longitude,
        area: result.area,
        priceRange: result.priceRange,
        paymentMethods: result.paymentMethods,
        cuisineType: result.cuisineType,
      ),
    );
  }

  Future<void> _openVisitLogger(BuildContext context, Shop shop) async {
    final result = await showModalBottomSheet<_VisitLogResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _VisitLogSheet(
        shop: shop,
        companionCandidates: widget.appState.otherMembers,
      ),
    );

    if (!mounted || result == null) {
      return;
    }

    widget.appState.recordShopVisit(
      shopId: shop.id,
      visitedOn: result.visitedOn,
      companionNames: result.companionNames,
    );
  }
}

enum PriceSortOrder { lowToHigh, highToLow }

extension PriceSortOrderLabel on PriceSortOrder {
  String get label {
    switch (this) {
      case PriceSortOrder.lowToHigh:
        return '安い順';
      case PriceSortOrder.highToLow:
        return '高い順';
    }
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.selectedAreas,
    required this.selectedPriceRange,
    required this.selectedPaymentMethods,
    required this.selectedCuisineType,
    required this.priceSortOrder,
    required this.onToggleArea,
    required this.onSelectPrice,
    required this.onTogglePayment,
    required this.onSelectCuisine,
    required this.onSelectSort,
  });

  final Set<ShopArea> selectedAreas;
  final PriceRange? selectedPriceRange;
  final Set<PaymentMethod> selectedPaymentMethods;
  final CuisineType? selectedCuisineType;
  final PriceSortOrder priceSortOrder;
  final ValueChanged<ShopArea> onToggleArea;
  final ValueChanged<PriceRange?> onSelectPrice;
  final ValueChanged<PaymentMethod> onTogglePayment;
  final ValueChanged<CuisineType?> onSelectCuisine;
  final ValueChanged<PriceSortOrder?> onSelectSort;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('絞り込み', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 14),
          _FilterBlock(
            title: '複数選択',
            subtitle: 'エリアと決済方法は組み合わせて選べます',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'エリア',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.black54,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                _MultiChipRow<ShopArea>(
                  items: ShopArea.values,
                  selectedItems: selectedAreas,
                  labelFor: (item) => item.label,
                  onToggle: onToggleArea,
                ),
                const SizedBox(height: 12),
                Text(
                  '決済方法',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.black54,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                _MultiChipRow<PaymentMethod>(
                  items: PaymentMethod.values,
                  selectedItems: selectedPaymentMethods,
                  labelFor: (item) => item.label,
                  onToggle: onTogglePayment,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _FilterBlock(
            title: '条件を選ぶ',
            subtitle: '1つだけ選ぶ基本条件',
            child: Row(
              children: [
                Expanded(
                  child: _DropdownFilter<PriceRange?>(
                    label: '料金帯',
                    value: selectedPriceRange,
                    items: [
                      const DropdownMenuItem(value: null, child: Text('すべて')),
                      ...PriceRange.values.map(
                        (item) => DropdownMenuItem(value: item, child: Text(item.label)),
                      ),
                    ],
                    onChanged: onSelectPrice,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DropdownFilter<CuisineType?>(
                    label: '料理ジャンル',
                    value: selectedCuisineType,
                    items: [
                      const DropdownMenuItem(value: null, child: Text('すべて')),
                      ...CuisineType.values.map(
                        (item) => DropdownMenuItem(value: item, child: Text(item.label)),
                      ),
                    ],
                    onChanged: onSelectCuisine,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _FilterBlock(
            title: '並び替え',
            subtitle: '金額で見やすく並べる',
            child: _DropdownFilter<PriceSortOrder>(
              label: '金額順',
              value: priceSortOrder,
              items: PriceSortOrder.values
                  .map(
                    (item) => DropdownMenuItem(
                      value: item,
                      child: Text(item.label),
                    ),
                  )
                  .toList(),
              onChanged: onSelectSort,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBlock extends StatelessWidget {
  const _FilterBlock({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.black54,
                ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _MultiChipRow<T> extends StatelessWidget {
  const _MultiChipRow({
    required this.items,
    required this.selectedItems,
    required this.labelFor,
    required this.onToggle,
  });

  final List<T> items;
  final Set<T> selectedItems;
  final String Function(T item) labelFor;
  final ValueChanged<T> onToggle;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(labelFor(item)),
                selected: selectedItems.contains(item),
                onSelected: (_) => onToggle(item),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DropdownFilter<T> extends StatelessWidget {
  const _DropdownFilter({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: items,
      onChanged: onChanged,
    );
  }
}

class _ShopListCard extends StatelessWidget {
  const _ShopListCard({
    required this.shop,
    required this.selected,
    required this.interested,
    required this.onTap,
    required this.onEdit,
    required this.onToggleInterested,
    required this.onRecordVisited,
  });

  final Shop shop;
  final bool selected;
  final bool interested;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onToggleInterested;
  final VoidCallback onRecordVisited;

  @override
  Widget build(BuildContext context) {
    final firstReview = shop.reviews.first;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(shop.name, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(
                        '${shop.area.label}エリア / ${shop.cuisineType.label} / ${shop.priceRange.label}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.black54,
                            ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppTheme.primary.withValues(alpha: 0.16)
                        : AppTheme.background,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    selected ? '選択中' : '候補',
                    style: TextStyle(
                      color: selected ? AppTheme.primary : Colors.black54,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _MetricPill(icon: Icons.star, label: 'Google ${shop.rating.toStringAsFixed(1)}'),
                _MetricPill(
                  icon: Icons.favorite,
                  label: '社内 ${shop.internalRating.toStringAsFixed(1)}',
                ),
                ...shop.paymentMethods
                    .map((method) => _MetricPill(icon: Icons.payments_outlined, label: method.label)),
              ],
            ),
            const SizedBox(height: 14),
            Text(firstReview.comment, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 6),
            Text(
              '${firstReview.department}レビュー',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black54),
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('編集'),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      side: const BorderSide(color: AppTheme.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: onToggleInterested,
                    icon: Icon(
                      interested ? Icons.bookmark : Icons.bookmark_border,
                      size: 18,
                      color: interested ? AppTheme.primary : Colors.black54,
                    ),
                    label: Text(interested ? '気になる済み' : '気になる'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      backgroundColor: AppTheme.textPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: onRecordVisited,
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text('行った'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.primary),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _ShopEditorResult {
  const _ShopEditorResult({
    required this.name,
    required this.area,
    required this.latitude,
    required this.longitude,
    required this.priceRange,
    required this.paymentMethods,
    required this.cuisineType,
    required this.rating,
    required this.internalRating,
    required this.reviewComment,
  });

  final String name;
  final ShopArea area;
  final double latitude;
  final double longitude;
  final PriceRange priceRange;
  final List<PaymentMethod> paymentMethods;
  final CuisineType cuisineType;
  final double rating;
  final double internalRating;
  final String reviewComment;
}

class _VisitLogResult {
  const _VisitLogResult({
    required this.visitedOn,
    required this.companionNames,
  });

  final DateTime visitedOn;
  final List<String> companionNames;
}

class _ShopEditorSheet extends StatefulWidget {
  const _ShopEditorSheet({this.shop});

  final Shop? shop;

  @override
  State<_ShopEditorSheet> createState() => _ShopEditorSheetState();
}

class _VisitLogSheet extends StatefulWidget {
  const _VisitLogSheet({
    required this.shop,
    required this.companionCandidates,
  });

  final Shop shop;
  final List<User> companionCandidates;

  @override
  State<_VisitLogSheet> createState() => _VisitLogSheetState();
}

class _VisitLogSheetState extends State<_VisitLogSheet> {
  late DateTime visitedOn;
  final Set<String> selectedCompanions = <String>{};

  @override
  void initState() {
    super.initState();
    visitedOn = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('行ったお店を記録', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              widget.shop.name,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.primary,
                  ),
            ),
            const SizedBox(height: 14),
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: visitedOn,
                  firstDate: DateTime(2024),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() {
                    visitedOn = picked;
                  });
                }
              },
              child: InputDecorator(
                decoration: const InputDecoration(labelText: '行った日'),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month_outlined),
                    const SizedBox(width: 12),
                    Text('${visitedOn.year}年${visitedOn.month}月${visitedOn.day}日'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '誰と行ったか',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.black54,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.companionCandidates.map((candidate) {
                final selected = selectedCompanions.contains(candidate.name);
                return FilterChip(
                  label: Text(candidate.name),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      if (selected) {
                        selectedCompanions.remove(candidate.name);
                      } else {
                        selectedCompanions.add(candidate.name);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop(
                  _VisitLogResult(
                    visitedOn: visitedOn,
                    companionNames: selectedCompanions.toList(),
                  ),
                );
              },
              child: const Text('履歴に追加する'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopEditorSheetState extends State<_ShopEditorSheet> {
  late final TextEditingController nameController;
  late final TextEditingController googleRatingController;
  late final TextEditingController internalRatingController;
  late final TextEditingController reviewController;
  late ShopArea area;
  late PriceRange priceRange;
  late CuisineType cuisineType;
  late Set<PaymentMethod> paymentMethods;
  late Alignment pinAlignment;

  @override
  void initState() {
    super.initState();
    final shop = widget.shop;
    nameController = TextEditingController(text: shop?.name ?? '');
    googleRatingController = TextEditingController(
      text: shop != null ? shop.rating.toStringAsFixed(1) : '4.0',
    );
    internalRatingController = TextEditingController(
      text: shop != null ? shop.internalRating.toStringAsFixed(1) : '4.0',
    );
    reviewController = TextEditingController(
      text: shop?.reviews.firstOrNull?.comment ?? '',
    );
    area = shop?.area ?? ShopArea.kyobashi;
    priceRange = shop?.priceRange ?? PriceRange.standard;
    cuisineType = shop?.cuisineType ?? CuisineType.washoku;
    paymentMethods = {...?shop?.paymentMethods, if (shop == null) PaymentMethod.cash};
    pinAlignment = shop == null
        ? const Alignment(0.0, 0.04)
        : _alignmentForCoordinates(
            area: shop.area,
            latitude: shop.latitude,
            longitude: shop.longitude,
          );
  }

  @override
  void dispose() {
    nameController.dispose();
    googleRatingController.dispose();
    internalRatingController.dispose();
    reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.shop == null ? 'お店を追加' : 'お店情報を編集',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: '店名'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _DropdownFilter<ShopArea>(
                    label: 'エリア',
                    value: area,
                    items: ShopArea.values
                        .map((item) => DropdownMenuItem(value: item, child: Text(item.label)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          area = value;
                          pinAlignment = const Alignment(0.0, 0.04);
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DropdownFilter<CuisineType>(
                    label: '料理',
                    value: cuisineType,
                    items: CuisineType.values
                        .map((item) => DropdownMenuItem(value: item, child: Text(item.label)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          cuisineType = value;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _DropdownFilter<PriceRange>(
              label: '料金帯',
              value: priceRange,
              items: PriceRange.values
                  .map((item) => DropdownMenuItem(value: item, child: Text(item.label)))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    priceRange = value;
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            _LocationPickerCard(
              area: area,
              pinAlignment: pinAlignment,
              onChanged: (value) {
                setState(() {
                  pinAlignment = value;
                });
              },
            ),
            const SizedBox(height: 12),
            Text(
              '決済方法',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.black54,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: PaymentMethod.values.map((method) {
                return FilterChip(
                  label: Text(method.label),
                  selected: paymentMethods.contains(method),
                  onSelected: (_) {
                    setState(() {
                      if (paymentMethods.contains(method)) {
                        paymentMethods.remove(method);
                      } else {
                        paymentMethods.add(method);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: googleRatingController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Google評価'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: internalRatingController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: '社内評価'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reviewController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'レビュー'),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _submit,
              child: Text(widget.shop == null ? '追加する' : '更新する'),
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    final name = nameController.text.trim();
    if (name.isEmpty || paymentMethods.isEmpty) {
      return;
    }

    Navigator.of(context).pop(
      _ShopEditorResult(
        name: name,
        area: area,
        latitude: _latitudeForAlignment(area: area, alignment: pinAlignment),
        longitude: _longitudeForAlignment(area: area, alignment: pinAlignment),
        priceRange: priceRange,
        paymentMethods: paymentMethods.toList(),
        cuisineType: cuisineType,
        rating: double.tryParse(googleRatingController.text) ?? 4.0,
        internalRating: double.tryParse(internalRatingController.text) ?? 4.0,
        reviewComment: reviewController.text.trim().isEmpty
            ? '新しく追加されたお店です。'
            : reviewController.text.trim(),
      ),
    );
  }
}

class _MapLabel extends StatelessWidget {
  const _MapLabel({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _OfficeMarker extends StatelessWidget {
  const _OfficeMarker();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            color: AppTheme.primary,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.business, color: Colors.white),
        ),
        const SizedBox(height: 6),
        const _MapLabel(text: '京橋オフィス', color: AppTheme.textPrimary),
      ],
    );
  }
}

class _ShopMarker extends StatelessWidget {
  const _ShopMarker({
    required this.shop,
    required this.selected,
    required this.dimmed,
    required this.onTap,
  });

  final Shop shop;
  final bool selected;
  final bool dimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: _alignmentForCoordinates(
        area: shop.area,
        latitude: shop.latitude,
        longitude: shop.longitude,
      ),
      child: Opacity(
        opacity: dimmed ? 0.35 : 1,
        child: GestureDetector(
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: selected ? 38 : 34,
                height: selected ? 38 : 34,
                decoration: BoxDecoration(
                  color: selected ? AppTheme.primary : AppTheme.textPrimary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Icon(Icons.restaurant, color: Colors.white, size: 18),
              ),
              const SizedBox(height: 6),
              Container(
                constraints: const BoxConstraints(maxWidth: 124),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  shop.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: selected ? AppTheme.primary : AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationPickerCard extends StatelessWidget {
  const _LocationPickerCard({
    required this.area,
    required this.pinAlignment,
    required this.onChanged,
  });

  final ShopArea area;
  final Alignment pinAlignment;
  final ValueChanged<Alignment> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('場所をピンで指定', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            '${area.label}エリアの地図をタップして位置を決めます',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.black54,
                ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, 190);
              return GestureDetector(
                onTapDown: (details) {
                  onChanged(_alignmentFromOffset(details.localPosition, size));
                },
                child: Container(
                  height: 190,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: LinearGradient(
                      colors: [
                        _mapTintForArea(area).withValues(alpha: 0.22),
                        Colors.white,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 14,
                        top: 14,
                        child: _MapLabel(
                          text: area.label.toUpperCase(),
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      ..._editorAreaLabels(area),
                      const Positioned(
                        left: 28,
                        top: 92,
                        child: _OfficeMarker(),
                      ),
                      Align(
                        alignment: pinAlignment,
                        child: const _PinMarker(),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PinMarker extends StatelessWidget {
  const _PinMarker();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.textPrimary,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: AppTheme.textPrimary.withValues(alpha: 0.16),
                blurRadius: 16,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(Icons.location_on, color: Colors.white, size: 20),
        ),
        const SizedBox(height: 6),
        const _MapLabel(text: 'ここに追加', color: AppTheme.textPrimary),
      ],
    );
  }
}

Color _mapTintForArea(ShopArea area) {
  switch (area) {
    case ShopArea.kyobashi:
      return const Color(0xFF78B946);
    case ShopArea.nihonbashi:
      return const Color(0xFFE8B760);
    case ShopArea.hatchobori:
      return const Color(0xFF87B9C8);
  }
}

List<Widget> _editorAreaLabels(ShopArea area) {
  switch (area) {
    case ShopArea.kyobashi:
      return const [
        Positioned(right: 18, top: 34, child: _MapLabel(text: '駅前', color: Colors.black54)),
        Positioned(left: 20, bottom: 18, child: _MapLabel(text: '昭和通り', color: Colors.black54)),
      ];
    case ShopArea.nihonbashi:
      return const [
        Positioned(right: 18, top: 34, child: _MapLabel(text: '日本橋駅', color: Colors.black54)),
        Positioned(left: 18, bottom: 18, child: _MapLabel(text: 'コレド周辺', color: Colors.black54)),
      ];
    case ShopArea.hatchobori:
      return const [
        Positioned(right: 18, top: 34, child: _MapLabel(text: '新川方面', color: Colors.black54)),
        Positioned(left: 18, bottom: 18, child: _MapLabel(text: '八丁堀駅', color: Colors.black54)),
      ];
  }
}

Alignment _alignmentFromOffset(Offset offset, Size size) {
  final dx = ((offset.dx / size.width) * 2 - 1).clamp(-0.82, 0.82);
  final dy = ((offset.dy / size.height) * 2 - 1).clamp(-0.76, 0.76);
  return Alignment(dx, dy);
}

Alignment _alignmentForCoordinates({
  required ShopArea area,
  required double latitude,
  required double longitude,
}) {
  final center = _areaCenter(area);
  final halfLatSpan = _areaHalfLatSpan(area);
  final halfLngSpan = _areaHalfLngSpan(area);
  final dx = ((longitude - center.$2) / halfLngSpan).clamp(-0.82, 0.82);
  final dy = ((center.$1 - latitude) / halfLatSpan).clamp(-0.76, 0.76);
  return Alignment(dx, dy);
}

double _latitudeForAlignment({
  required ShopArea area,
  required Alignment alignment,
}) {
  final center = _areaCenter(area);
  return center.$1 - (alignment.y * _areaHalfLatSpan(area));
}

double _longitudeForAlignment({
  required ShopArea area,
  required Alignment alignment,
}) {
  final center = _areaCenter(area);
  return center.$2 + (alignment.x * _areaHalfLngSpan(area));
}

(double, double) _areaCenter(ShopArea area) {
  switch (area) {
    case ShopArea.kyobashi:
      return (35.6765, 139.7708);
    case ShopArea.nihonbashi:
      return (35.6834, 139.7748);
    case ShopArea.hatchobori:
      return (35.6743, 139.7778);
  }
}

double _areaHalfLatSpan(ShopArea area) {
  switch (area) {
    case ShopArea.kyobashi:
      return 0.0042;
    case ShopArea.nihonbashi:
      return 0.0048;
    case ShopArea.hatchobori:
      return 0.0042;
  }
}

double _areaHalfLngSpan(ShopArea area) {
  switch (area) {
    case ShopArea.kyobashi:
      return 0.0056;
    case ShopArea.nihonbashi:
      return 0.0062;
    case ShopArea.hatchobori:
      return 0.0055;
  }
}
