import 'package:flutter/material.dart';

import '../models/match_recommendation.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'widgets/common_widgets.dart';

enum RecommendationFilter {
  all('すべて'),
  crossDepartment('別部署'),
  sharedInterest('共通の興味'),
  highScore('高相性');

  const RecommendationFilter(this.label);
  final String label;
}

class HomeView extends StatefulWidget {
  const HomeView({super.key, required this.appState});

  final AppState appState;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  RecommendationFilter activeFilter = RecommendationFilter.all;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        final recommendations = _filteredRecommendations(widget.appState.recommendations);
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  [
                    _Header(appState: widget.appState),
                    const SizedBox(height: 24),
                    const SectionTitle(
                      title: 'おすすめの相手',
                      subtitle: '気になる相手を見つけて、詳細を開けます',
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(
                        children: RecommendationFilter.values.map((filter) {
                          final selected = filter == activeFilter;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2),
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  backgroundColor: selected
                                      ? AppTheme.primary.withValues(alpha: 0.14)
                                      : Colors.transparent,
                                  foregroundColor:
                                      selected ? AppTheme.primary : AppTheme.textPrimary,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: () {
                                  setState(() {
                                    activeFilter = filter;
                                  });
                                },
                                child: Text(
                                  filter.label,
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...recommendations.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: MatchCard(
                            key: ValueKey(item.user.id),
                            recommendation: item,
                            liked: widget.appState.likedUserIds.contains(item.user.id),
                            onLike: () => widget.appState.sendLunchLike(item.user.id),
                          ),
                        )),
                    if (recommendations.isEmpty)
                      const SurfaceCard(
                        padding: EdgeInsets.all(18),
                        child: Text('条件に合うおすすめ相手はいません。'),
                      ),
                    if (widget.appState.slackStatusMessage != null) ...[
                      const SizedBox(height: 4),
                      SurfaceCard(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          widget.appState.slackStatusMessage!,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.black54,
                              ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  List<MatchRecommendation> _filteredRecommendations(
    List<MatchRecommendation> recommendations,
  ) {
    switch (activeFilter) {
      case RecommendationFilter.all:
        return recommendations;
      case RecommendationFilter.crossDepartment:
        return recommendations
            .where(
              (item) =>
                  item.user.department != widget.appState.currentUser.department,
            )
            .toList();
      case RecommendationFilter.sharedInterest:
        return recommendations
            .where((item) => item.reasons.any((reason) => reason.contains('共通の興味')))
            .toList();
      case RecommendationFilter.highScore:
        return recommendations.where((item) => item.score >= 75).toList();
    }
  }
}

class MatchCard extends StatefulWidget {
  const MatchCard({
    super.key,
    required this.recommendation,
    required this.liked,
    required this.onLike,
  });

  final MatchRecommendation recommendation;
  final bool liked;
  final VoidCallback onLike;

  @override
  State<MatchCard> createState() => _MatchCardState();
}

class _MatchCardState extends State<MatchCard> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final recommendation = widget.recommendation;
    final user = recommendation.user;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              setState(() {
                expanded = !expanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.furigana,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.black45,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.name,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 24),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${user.department} / ${user.role}',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${recommendation.score}%',
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Icon(
                        expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        color: Colors.black45,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...user.interests.take(3).map((item) => InterestChip(label: item)),
              if (recommendation.reasons.isNotEmpty)
                InterestChip(label: recommendation.reasons.first),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            recommendation.suggestedScene,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.black54,
                ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.background,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '自己紹介',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        user.selfIntroduction,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              height: 1.7,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'この人と合いそうな理由',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.black54,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      ...recommendation.reasons.map(
                        (reason) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text('・$reason'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: widget.liked ? AppTheme.textPrimary : AppTheme.primary,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: widget.liked ? null : widget.onLike,
                        icon: Icon(
                          widget.liked ? Icons.check_circle : Icons.favorite_border,
                          size: 18,
                        ),
                        label: Text(widget.liked ? '送信済み' : 'ランチ行きたい'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            crossFadeState:
                expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 180),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ランチの相手を探す',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ],
    );
  }
}
