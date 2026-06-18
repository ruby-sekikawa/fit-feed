class Draft < ApplicationRecord
  belongs_to :topic

  validates :body, presence: true

  # X(旧Twitter)の投稿画面を開くためのintent URL。本文とハッシュタグを載せる。
  # 投稿そのものはユーザーが手動で行う（Xの公式APIには依存しない）。
  def x_intent_url
    text = [body, hashtags].compact_blank.join("\n\n")
    "https://twitter.com/intent/tweet?#{URI.encode_www_form(text: text)}"
  end
end
