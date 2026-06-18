require "anthropic"
require "json"

# Claude API を使った本番のドラフト生成器。
# ANTHROPIC_API_KEY が環境変数にあるときに DraftGenerator が選択する。
module DraftGenerator
  module Claude
    MODEL = :"claude-opus-4-8"
    MAX_TOKENS = 2000

    SYSTEM_PROMPT = <<~PROMPT.freeze
      あなたはフィットネスジム「アーバンフィット」のSNS(X)運用担当者です。
      与えられたネタから、Xに投稿する日本語の投稿案を作成します。

      ブランドのトーン:
      - 前向きで親しみやすく、押し付けがましくない
      - 読者(運動を始めたい・続けたい人)に寄り添う
      - 絵文字は1〜2個まで。誇大な表現や断定的な効果保証はしない

      制約:
      - 各案の本文は140字以内
      - ハッシュタグは2〜3個、本文とは別に返す
      - 必ず次のJSONのみを出力する(前後の説明文やコードフェンスは付けない):
        [{"body": "本文", "hashtags": "#タグ1 #タグ2"}, ...]
    PROMPT

    module_function

    def generate(topic, count: DraftGenerator::DEFAULT_COUNT)
      message = client.messages.create(
        model: MODEL,
        max_tokens: MAX_TOKENS,
        system_: SYSTEM_PROMPT,
        messages: [{ role: "user", content: user_prompt(topic, count) }]
      )

      parse(text_of(message)).first(count)
    end

    def client
      @client ||= Anthropic::Client.new
    end

    def user_prompt(topic, count)
      <<~TEXT
        次のネタについて、投稿案を#{count}パターン作成してください。

        #{DraftGenerator.context_for(topic)}
      TEXT
    end

    # レスポンスのテキストブロックを連結する。
    def text_of(message)
      message.content.select { |block| block.type == :text }.map(&:text).join
    end

    # JSON配列をパースして [{body:, hashtags:}] に正規化する。
    def parse(text)
      json = text.strip.delete_prefix("```json").delete_prefix("```").delete_suffix("```").strip
      Array(JSON.parse(json)).filter_map do |item|
        body = item["body"].to_s.strip
        next if body.empty?

        { body: body, hashtags: item["hashtags"].to_s.strip.presence }
      end
    rescue JSON::ParserError => e
      raise DraftGenerator::GenerationError, "Claudeの応答をJSONとして解釈できませんでした: #{e.message}"
    end
  end
end
