import 'package:flutter/foundation.dart';

import '../models/daily_quest.dart';
import '../models/match_recommendation.dart';
import '../models/shop.dart';
import '../models/shop_visit.dart';
import '../models/user.dart';
import '../services/slack_webhook_service.dart';
import '../services/virtue_point_service.dart';

class AppState extends ChangeNotifier {
  AppState({
    required User currentUser,
    required List<User> members,
    required List<Shop> shops,
    required DailyQuest dailyQuest,
    required SlackWebhookService slackService,
    required VirtuePointService virtueService,
  })  : _currentUser = currentUser,
        _members = List<User>.from(members),
        _shops = List<Shop>.from(shops),
        _dailyQuest = dailyQuest,
        _selectedShop = shops.first,
        _slackService = slackService,
        _virtueService = virtueService;

  User _currentUser;
  List<User> _members;
  final List<Shop> _shops;
  final DailyQuest _dailyQuest;
  Shop _selectedShop;
  final SlackWebhookService _slackService;
  final VirtuePointService _virtueService;
  String? _slackStatusMessage;
  bool _isAuthenticated = false;
  String? _authErrorMessage;
  final Set<String> _likedUserIds = <String>{};
  final Set<String> _interestedShopIds = <String>{};
  final List<ShopVisit> _shopVisits = <ShopVisit>[];
  String? _authProviderLabel;

  User get currentUser => _currentUser;
  List<User> get members => List<User>.unmodifiable(_members);
  List<Shop> get shops => List<Shop>.unmodifiable(_shops);
  DailyQuest get dailyQuest => _dailyQuest;
  Shop get selectedShop => _selectedShop;
  String? get slackStatusMessage => _slackStatusMessage;
  bool get isAuthenticated => _isAuthenticated;
  String? get authErrorMessage => _authErrorMessage;
  Set<String> get likedUserIds => Set<String>.unmodifiable(_likedUserIds);
  Set<String> get interestedShopIds => Set<String>.unmodifiable(_interestedShopIds);
  Set<String> get visitedShopIds => shopVisitsForCurrentUser
      .map((visit) => visit.shopId)
      .toSet();
  List<ShopVisit> get shopVisitsForCurrentUser => _shopVisits
      .where((visit) => visit.userId == _currentUser.id)
      .toList()
    ..sort((a, b) => b.visitedOn.compareTo(a.visitedOn));
  String? get authProviderLabel => _authProviderLabel;

  List<User> get otherMembers =>
      _members.where((user) => user.id != _currentUser.id).toList();

  Shop? shopById(String id) => _shops.where((shop) => shop.id == id).cast<Shop?>().firstOrNull;

  List<MatchRecommendation> get recommendations {
    final baseDate = DateTime(_currentUser.joinDate.year, _currentUser.joinDate.month);
    final currentInterests = _currentUser.interests.toSet();

    final ranked = otherMembers.map((candidate) {
      final candidateDate = DateTime(candidate.joinDate.year, candidate.joinDate.month);
      final monthDistance =
          ((baseDate.year - candidateDate.year) * 12 + baseDate.month - candidateDate.month)
              .abs();
      final sharedInterests = candidate.interests
          .where((interest) => currentInterests.contains(interest))
          .toList();

      var score = 40;
      final reasons = <String>[];

      if (candidate.department != _currentUser.department) {
        score += 24;
        reasons.add('別部署で新しい接点がつくりやすい');
      } else {
        score += 8;
        reasons.add('同じ部署で会話の立ち上がりが早い');
      }

      if (sharedInterests.isNotEmpty) {
        score += 12 + (sharedInterests.length * 8);
        reasons.add('共通の興味: ${sharedInterests.join(' / ')}');
      }

      if (monthDistance <= 18) {
        score += 16;
        reasons.add('入社時期が近く、共通の話題が出しやすい');
      } else if (monthDistance <= 36) {
        score += 8;
        reasons.add('年次が近く、相談しやすい距離感');
      }

      if (candidate.role.contains('営業') || candidate.role.contains('採用')) {
        score += 6;
        reasons.add('対話量の多い職種でランチ相性が高い');
      }

      final suggestedScene = sharedInterests.isNotEmpty
          ? '${sharedInterests.first} の話から入りやすいランチ'
          : candidate.department != _currentUser.department
              ? '部署を越えた情報交換ランチ'
              : '気軽な近況共有ランチ';

      return MatchRecommendation(
        user: candidate,
        score: score.clamp(0, 99),
        reasons: reasons.take(3).toList(),
        suggestedScene: suggestedScene,
      );
    }).toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    return ranked;
  }

  bool login({
    required String userId,
    required String password,
  }) {
    final matchedUser = _members
        .where((user) => user.id == userId)
        .cast<User?>()
        .firstOrNull;

    if (matchedUser == null || password != _passwordForUser(userId)) {
      _authErrorMessage = 'ログイン情報が正しくありません。';
      _isAuthenticated = false;
      notifyListeners();
      return false;
    }

    _currentUser = matchedUser;
    _authErrorMessage = null;
    _isAuthenticated = true;
    _authProviderLabel = 'パスワードログイン';
    notifyListeners();
    return true;
  }

  bool loginWithSlackDemo(String userId) {
    final matchedUser = _members
        .where((user) => user.id == userId)
        .cast<User?>()
        .firstOrNull;

    if (matchedUser == null) {
      _authErrorMessage = 'Slack 紐付けされたユーザーが見つかりません。';
      _isAuthenticated = false;
      notifyListeners();
      return false;
    }

    _currentUser = matchedUser;
    _authErrorMessage = null;
    _isAuthenticated = true;
    _authProviderLabel = 'Slackログイン';
    _slackStatusMessage = null;
    notifyListeners();
    return true;
  }

  bool loginWithGoogleDemo(String userId) {
    final matchedUser = _members
        .where((user) => user.id == userId)
        .cast<User?>()
        .firstOrNull;

    if (matchedUser == null) {
      _authErrorMessage = 'Google 紐付けされたユーザーが見つかりません。';
      _isAuthenticated = false;
      notifyListeners();
      return false;
    }

    _currentUser = matchedUser;
    _authErrorMessage = null;
    _isAuthenticated = true;
    _authProviderLabel = 'Googleログイン';
    _slackStatusMessage = null;
    notifyListeners();
    return true;
  }

  void logout() {
    _isAuthenticated = false;
    _authErrorMessage = null;
    _slackStatusMessage = null;
    _authProviderLabel = null;
    _likedUserIds.clear();
    _interestedShopIds.clear();
    notifyListeners();
  }

  void selectShop(Shop shop) {
    _selectedShop = shop;
    notifyListeners();
  }

  void toggleInterestedShop(String shopId) {
    if (_interestedShopIds.contains(shopId)) {
      _interestedShopIds.remove(shopId);
      _slackStatusMessage = '気になるリストから外しました。';
    } else {
      _interestedShopIds.add(shopId);
      _slackStatusMessage = '気になるお店に追加しました。';
    }
    notifyListeners();
  }

  void recordShopVisit({
    required String shopId,
    required DateTime visitedOn,
    required List<String> companionNames,
  }) {
    _shopVisits.insert(
      0,
      ShopVisit(
        id: 'visit_${DateTime.now().millisecondsSinceEpoch}',
        shopId: shopId,
        userId: _currentUser.id,
        visitedOn: DateTime(visitedOn.year, visitedOn.month, visitedOn.day),
        companionNames: companionNames,
      ),
    );
    _slackStatusMessage = '行ったお店を記録しました。';
    notifyListeners();
  }

  void addShop(Shop shop) {
    _shops.add(shop);
    _selectedShop = shop;
    _slackStatusMessage = '新しいお店を追加しました。';
    notifyListeners();
  }

  void updateShop(Shop updatedShop) {
    final index = _shops.indexWhere((shop) => shop.id == updatedShop.id);
    if (index == -1) {
      return;
    }
    _shops[index] = updatedShop;
    _selectedShop = updatedShop;
    _slackStatusMessage = 'お店情報を更新しました。';
    notifyListeners();
  }

  void updateProfile(User updatedUser) {
    _currentUser = updatedUser;
    _members = _members
        .map((member) => member.id == updatedUser.id ? updatedUser : member)
        .toList();
    notifyListeners();
  }

  Future<void> startSlackVote(Shop shop) async {
    _slackStatusMessage = 'Slackへ投稿しています...';
    notifyListeners();

    try {
      _slackStatusMessage = await _slackService.postVote(
        shop: shop,
        organizer: _currentUser,
      );
    } catch (_) {
      _slackStatusMessage = 'Slack 投稿に失敗しました。Webhook 設定を確認してください。';
    }

    notifyListeners();
  }

  Future<void> sendLunchLike(String targetUserId) async {
    if (_likedUserIds.contains(targetUserId)) {
      _slackStatusMessage = 'この相手にはすでにランチ希望を送っています。';
      notifyListeners();
      return;
    }

    final recommendation = recommendations.firstWhere((item) => item.user.id == targetUserId);
    _slackStatusMessage = '${recommendation.user.name} さんへ連携しています...';
    notifyListeners();

    try {
      _slackStatusMessage = await _slackService.postLunchInterest(
        fromUser: _currentUser,
        toUser: recommendation.user,
        sharedInterests: _sharedInterestsWith(recommendation.user),
        suggestedScene: recommendation.suggestedScene,
      );
      _likedUserIds.add(targetUserId);
    } catch (_) {
      _slackStatusMessage = 'ランチ希望の送信に失敗しました。';
    }

    notifyListeners();
  }

  void grantVirtuePoints({
    required String organizerId,
    required List<String> participantIds,
  }) {
    _members = _virtueService.grantPoints(
      organizerId: organizerId,
      participantIds: participantIds,
      users: _members,
    );
    _currentUser = _members.firstWhere((user) => user.id == _currentUser.id);
    notifyListeners();
  }

  String _passwordForUser(String userId) {
    switch (userId) {
      case 'misaki':
        return 'green123';
      case 'ken':
        return 'flutter123';
      case 'yuka':
        return 'tokudrive';
      default:
        return '';
    }
  }

  List<String> _sharedInterestsWith(User other) {
    final currentInterests = _currentUser.interests.toSet();
    return other.interests.where((interest) => currentInterests.contains(interest)).toList();
  }
}
