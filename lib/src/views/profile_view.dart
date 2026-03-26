import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/mock_data.dart';
import '../models/shop.dart';
import '../models/user.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'widgets/common_widgets.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key, required this.appState});

  final AppState appState;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final ImagePicker imagePicker = ImagePicker();
  late final TextEditingController nameController;
  late final TextEditingController furiganaController;
  late final TextEditingController selfIntroductionController;
  late final TextEditingController departmentController;
  late final TextEditingController roleController;
  late final TextEditingController genderController;
  late DateTime joinDate;
  late AgeGroup ageGroup;
  late List<String> selectedInterests;
  late List<String> availableInterestTags;
  Uint8List? photoBytes;

  @override
  void initState() {
    super.initState();
    final user = widget.appState.currentUser;
    nameController = TextEditingController(text: user.name);
    furiganaController = TextEditingController(text: user.furigana);
    selfIntroductionController = TextEditingController(text: user.selfIntroduction);
    departmentController = TextEditingController(text: user.department);
    roleController = TextEditingController(text: user.role);
    genderController = TextEditingController(text: user.gender);
    joinDate = user.joinDate;
    ageGroup = user.ageGroup;
    selectedInterests = List<String>.from(user.interests);
    photoBytes = user.photoBytes;
    availableInterestTags = [
      ...MockData.availableInterestTags,
      ...user.interests.where((tag) => !MockData.availableInterestTags.contains(tag)),
    ];
  }

  @override
  void dispose() {
    nameController.dispose();
    furiganaController.dispose();
    selfIntroductionController.dispose();
    departmentController.dispose();
    roleController.dispose();
    genderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SectionTitle(
              title: 'プロフィール',
              subtitle: '社内交流のための基本情報',
            ),
            const SizedBox(height: 12),
            SurfaceCard(
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'プロフィール写真',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _PhotoPreview(
                        label: nameController.text.isEmpty ? '写' : nameController.text.characters.first,
                        photoBytes: photoBytes,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.textPrimary,
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: _pickPhoto,
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('写真を選ぶ'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: '名前'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: furiganaController,
                    decoration: const InputDecoration(labelText: 'ふりがな'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: selfIntroductionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: '自己紹介',
                      hintText: 'ランチで話したいことや雰囲気を書いてください',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: departmentController,
                    decoration: const InputDecoration(labelText: '部署'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: roleController,
                    decoration: const InputDecoration(labelText: '職種'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: genderController,
                    decoration: const InputDecoration(labelText: '性別'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<AgeGroup>(
                    initialValue: ageGroup,
                    decoration: const InputDecoration(labelText: '年齢層'),
                    items: AgeGroup.values
                        .map(
                          (group) => DropdownMenuItem(
                            value: group,
                            child: Text(group.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          ageGroup = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: joinDate,
                        firstDate: DateTime(2010),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setState(() {
                          joinDate = DateTime(picked.year, picked.month);
                        });
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: '入社年月'),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_month_outlined),
                          const SizedBox(width: 12),
                          Text('${joinDate.year}年${joinDate.month}月'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '興味・関心',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...availableInterestTags.map((tag) {
                        final selected = selectedInterests.contains(tag);
                        return FilterChip(
                          label: Text(tag),
                          selected: selected,
                          onSelected: (_) => _toggleInterest(tag),
                          selectedColor: AppTheme.primary.withValues(alpha: 0.16),
                          checkmarkColor: AppTheme.primary,
                          side: const BorderSide(color: AppTheme.border),
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: selected ? AppTheme.primary : AppTheme.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        );
                      }),
                      ActionChip(
                        avatar: const Icon(Icons.add, size: 18, color: AppTheme.primary),
                        label: const Text('追加'),
                        onPressed: _showAddInterestDialog,
                        side: const BorderSide(color: AppTheme.border),
                        backgroundColor: Colors.white,
                        labelStyle: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: _save,
                    child: const Text('プロフィールを保存'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      side: const BorderSide(color: AppTheme.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: widget.appState.logout,
                    child: const Text('ログアウト'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const SectionTitle(
              title: '行ったお店履歴',
              subtitle: 'いつ・誰と行ったかをあとから見返せます',
            ),
            const SizedBox(height: 12),
            if (widget.appState.shopVisitsForCurrentUser.isEmpty)
              const SurfaceCard(
                child: Text('まだ履歴がありません。マップから「行った」を記録してください。'),
              ),
            ...widget.appState.shopVisitsForCurrentUser.map((visit) {
              final shop = widget.appState.shopById(visit.shopId);
              if (shop == null) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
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
                                Text(shop.name, style: Theme.of(context).textTheme.titleMedium),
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
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.background,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${visit.visitedOn.month}/${visit.visitedOn.day}',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        visit.companionNames.isEmpty
                            ? '一人で開拓'
                            : '一緒に行った人: ${visit.companionNames.join(' / ')}',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  void _save() {
    final current = widget.appState.currentUser;
    widget.appState.updateProfile(
      current.copyWith(
        name: nameController.text,
        furigana: furiganaController.text,
        selfIntroduction: selfIntroductionController.text,
        department: departmentController.text,
        role: roleController.text,
        gender: genderController.text,
        ageGroup: ageGroup,
        joinDate: joinDate,
        interests: selectedInterests,
        photoBytes: photoBytes,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('プロフィールを更新しました。')),
    );
  }

  Future<void> _pickPhoto() async {
    final file = await imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 88,
    );

    if (file == null) {
      return;
    }

    final bytes = await file.readAsBytes();
    setState(() {
      photoBytes = bytes;
    });
  }

  void _toggleInterest(String tag) {
    setState(() {
      if (selectedInterests.contains(tag)) {
        selectedInterests.remove(tag);
      } else {
        selectedInterests.add(tag);
      }
    });
  }

  Future<void> _showAddInterestDialog() async {
    final controller = TextEditingController();

    final newTag = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('興味・関心を追加'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: '新しいタグ',
              hintText: '例: 韓国料理',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
              child: const Text('追加'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (newTag == null || newTag.isEmpty) {
      return;
    }

    setState(() {
      if (!availableInterestTags.contains(newTag)) {
        availableInterestTags.add(newTag);
      }
      if (!selectedInterests.contains(newTag)) {
        selectedInterests.add(newTag);
      }
    });
  }
}

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({
    required this.label,
    required this.photoBytes,
  });

  final String label;
  final Uint8List? photoBytes;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: photoBytes != null
          ? Image.memory(photoBytes!, fit: BoxFit.cover)
          : Center(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
    );
  }
}
