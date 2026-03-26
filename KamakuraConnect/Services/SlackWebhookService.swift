import Foundation

struct SlackWebhookService {
    enum SlackError: LocalizedError {
        case missingWebhookURL

        var errorDescription: String? {
            switch self {
            case .missingWebhookURL:
                return "Webhook URL が未設定のため、ここでは投稿雛形のみを返しています。"
            }
        }
    }

    func postVote(for shop: Shop, organizer: User) async throws -> String {
        guard let webhookURLString = ProcessInfo.processInfo.environment["SLACK_WEBHOOK_URL"],
              let url = URL(string: webhookURLString) else {
            throw SlackError.missingWebhookURL
        }

        let payload = SlackVotePayload(
            text: "🍱 \(organizer.name) さんが \(shop.name) の投票を開始しました",
            blocks: [
                .section("*ランチ候補:* \(shop.name)\n*社内評価:* \(String(format: "%.1f", shop.internalRating))"),
                .actions([
                    SlackAction(text: "参加したい", value: "join_\(shop.id.uuidString)"),
                    SlackAction(text: "今回は見送り", value: "skip_\(shop.id.uuidString)")
                ])
            ]
        )

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(payload)

        let (_, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, 200..<300 ~= httpResponse.statusCode else {
            return "Slack 投稿は試行しましたが、レスポンス確認に失敗しました。"
        }

        return "Slack に投票メッセージを投稿しました。"
    }
}

private struct SlackVotePayload: Encodable {
    let text: String
    let blocks: [SlackBlock]
}

private struct SlackAction: Encodable {
    let type: String = "button"
    let text: SlackPlainText
    let value: String

    init(text: String, value: String) {
        self.text = SlackPlainText(text: text)
        self.value = value
    }
}

private struct SlackPlainText: Encodable {
    let type: String = "plain_text"
    let text: String
}

private enum SlackBlock: Encodable {
    case section(String)
    case actions([SlackAction])

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        switch self {
        case .section(let text):
            try container.encode("section", forKey: .type)
            try container.encode(SlackMarkdown(text: text), forKey: .text)
        case .actions(let elements):
            try container.encode("actions", forKey: .type)
            try container.encode(elements, forKey: .elements)
        }
    }

    private enum CodingKeys: String, CodingKey {
        case type
        case text
        case elements
    }
}

private struct SlackMarkdown: Encodable {
    let type: String = "mrkdwn"
    let text: String
}
