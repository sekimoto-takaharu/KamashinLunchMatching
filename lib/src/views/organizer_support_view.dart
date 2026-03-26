import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'widgets/common_widgets.dart';

class OrganizerSupportView extends StatefulWidget {
  const OrganizerSupportView({super.key, required this.appState});

  final AppState appState;

  @override
  State<OrganizerSupportView> createState() => _OrganizerSupportViewState();
}

class _OrganizerSupportViewState extends State<OrganizerSupportView> {
  late String selectedShopId;
  final Set<String> selectedParticipants = <String>{};
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    selectedShopId = widget.appState.selectedShop.id;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('幹事支援')),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SectionTitle(
                title: 'Slack投票',
                subtitle: '候補店を選んで投稿',
              ),
              const SizedBox(height: 12),
              ...widget.appState.shops.map(
                (shop) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SelectableTile(
                    selected: selectedShopId == shop.id,
                    title: shop.name,
                    subtitle: '社内評価 ${shop.internalRating.toStringAsFixed(1)}',
                    icon: Icons.storefront_outlined,
                    onTap: () {
                      setState(() {
                        selectedShopId = shop.id;
                      });
                      widget.appState.selectShop(shop);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: isSubmitting
                    ? null
                    : () async {
                        setState(() {
                          isSubmitting = true;
                        });
                        final shop = widget.appState.shops.firstWhere(
                          (entry) => entry.id == selectedShopId,
                        );
                        await widget.appState.startSlackVote(shop);
                        if (mounted) {
                          setState(() {
                            isSubmitting = false;
                          });
                        }
                      },
                child: Text(isSubmitting ? '投稿中...' : 'Slackで投票開始'),
              ),
              if (widget.appState.slackStatusMessage != null) ...[
                const SizedBox(height: 10),
                Text(
                  widget.appState.slackStatusMessage!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.black54,
                      ),
                ),
              ],
              const SizedBox(height: 28),
              const SectionTitle(
                title: '徳ポイント付与',
                subtitle: '参加者から幹事へ感謝を反映',
              ),
              const SizedBox(height: 12),
              ...widget.appState.otherMembers.map(
                (member) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SelectableTile(
                    selected: selectedParticipants.contains(member.id),
                    title: member.name,
                    subtitle: '${member.department} / ${member.role}',
                    icon: Icons.favorite_border,
                    onTap: () {
                      setState(() {
                        if (selectedParticipants.contains(member.id)) {
                          selectedParticipants.remove(member.id);
                        } else {
                          selectedParticipants.add(member.id);
                        }
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.textPrimary,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: () {
                  widget.appState.grantVirtuePoints(
                    organizerId: widget.appState.currentUser.id,
                    participantIds: selectedParticipants.toList(),
                  );
                  setState(() {
                    selectedParticipants.clear();
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('徳ポイントを付与しました。')),
                  );
                },
                child: const Text('イベント完了として徳ポイントを付与'),
              ),
            ],
          ),
        );
      },
    );
  }
}
