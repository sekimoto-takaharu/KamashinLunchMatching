class ShopVisit {
  const ShopVisit({
    required this.id,
    required this.shopId,
    required this.userId,
    required this.visitedOn,
    required this.companionNames,
  });

  final String id;
  final String shopId;
  final String userId;
  final DateTime visitedOn;
  final List<String> companionNames;
}
