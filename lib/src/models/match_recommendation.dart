import 'user.dart';

class MatchRecommendation {
  const MatchRecommendation({
    required this.user,
    required this.score,
    required this.reasons,
    required this.suggestedScene,
  });

  final User user;
  final int score;
  final List<String> reasons;
  final String suggestedScene;
}
