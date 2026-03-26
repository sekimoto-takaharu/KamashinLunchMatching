import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/shop.dart';
import '../models/user.dart';

class SlackWebhookService {
  const SlackWebhookService();

  static const String _webhookUrl = String.fromEnvironment('SLACK_WEBHOOK_URL');

  Future<String> postVote({
    required Shop shop,
    required User organizer,
  }) async {
    if (_webhookUrl.isEmpty) {
      return 'SLACK_WEBHOOK_URL 未設定のため、投稿雛形のみ表示しています。';
    }

    final payload = <String, Object?>{
      'text': '${organizer.name} さんが ${shop.name} の投票を開始しました',
      'blocks': [
        {
          'type': 'section',
          'text': {
            'type': 'mrkdwn',
            'text':
                '*ランチ候補:* ${shop.name}\n*社内評価:* ${shop.internalRating.toStringAsFixed(1)}',
          },
        },
        {
          'type': 'actions',
          'elements': [
            {
              'type': 'button',
              'text': {'type': 'plain_text', 'text': '参加したい'},
              'value': 'join_${shop.id}',
            },
            {
              'type': 'button',
              'text': {'type': 'plain_text', 'text': '今回は見送り'},
              'value': 'skip_${shop.id}',
            },
          ],
        },
      ],
    };

    final response = await http.post(
      Uri.parse(_webhookUrl),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return 'Slack に投票メッセージを投稿しました。';
    }
    return 'Slack 投稿は試行しましたが、レスポンス確認に失敗しました。';
  }

  Future<String> postLunchInterest({
    required User fromUser,
    required User toUser,
    required List<String> sharedInterests,
    required String suggestedScene,
  }) async {
    if (_webhookUrl.isEmpty) {
      return '${toUser.name} さんへのランチ希望を記録しました。Slack 連携は未設定です。';
    }

    final payload = <String, Object?>{
      'text': '${fromUser.name} さんから ${toUser.name} さんへランチのお誘いが届きました',
      'blocks': [
        {
          'type': 'section',
          'text': {
            'type': 'mrkdwn',
            'text':
                '*${fromUser.name}* さんから *${toUser.name}* さんへランチのお誘いが届きました。',
          },
        },
        {
          'type': 'section',
          'fields': [
            {
              'type': 'mrkdwn',
              'text': '*相性ポイント*\n${sharedInterests.isEmpty ? '部署横断で話が広がりやすい' : sharedInterests.join(' / ')}',
            },
            {
              'type': 'mrkdwn',
              'text': '*おすすめシーン*\n$suggestedScene',
            },
          ],
        },
        {
          'type': 'section',
          'text': {
            'type': 'mrkdwn',
            'text': '都合がよければこのスレッドで返信してください。',
          },
        },
      ],
    };

    final response = await http.post(
      Uri.parse(_webhookUrl),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return '${toUser.name} さんへのランチ希望を Slack に通知しました。';
    }
    return 'Slack 通知は試行しましたが、レスポンス確認に失敗しました。';
  }
}
