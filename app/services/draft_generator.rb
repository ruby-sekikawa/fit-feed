# Topic から投稿ドラフトを2〜3案生成し、Draft レコードとして保存する。
#
# ANTHROPIC_API_KEY があれば Claude API を、無ければダミー生成器を自動で使う。
# これによりキーが無くても全画面・全動線が動作し、キーを入れた瞬間に本物に切り替わる。
module DraftGenerator
  DEFAULT_COUNT = 3

  # 生成に失敗したとき（APIエラー・応答パース失敗など）に投げる。
  class GenerationError < StandardError; end

  module_function

  # 生成して Draft を作成し、作成した Draft 配列を返す。Topic は drafting に進める。
  def call(topic, count: DEFAULT_COUNT, backend: self.backend)
    candidates = backend.generate(topic, count: count)

    drafts = candidates.map do |c|
      topic.drafts.create!(body: c.fetch(:body), hashtags: c[:hashtags])
    end
    topic.drafting! if topic.candidate?
    drafts
  end

  # キーの有無でバックエンドを選ぶ。
  def backend
    if ENV["ANTHROPIC_API_KEY"].present?
      DraftGenerator::Claude
    else
      DraftGenerator::Dummy
    end
  end

  # 生成器がClaude/Dummyどちらかを画面表示などに使うためのラベル。
  def backend_name
    backend == DraftGenerator::Claude ? "Claude API" : "ダミー生成"
  end

  # Topic から生成プロンプト用の文脈テキストを組み立てる（両バックエンド共通）。
  def context_for(topic)
    lines = ["ネタ: #{topic.title}"]
    lines << "タグ: #{topic.tags}" if topic.tags.present?

    case record = topic.source_record
    when SeasonalEvent
      lines << "時期: #{record.month}月#{record.day}日ごろ"
      lines << "推奨トーン: #{record.recommended_tone}" if record.recommended_tone.present?
    when NewsItem
      lines << "記事概要: #{record.summary}" if record.summary.present?
      lines << "記事URL: #{record.url}" if record.url.present?
    end

    lines.join("\n")
  end
end
