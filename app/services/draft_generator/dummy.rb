# APIキーが無いときのダミー生成器。
# 形式や動線の確認用に、それらしい投稿案を決め打ちで返す（外部通信なし）。
module DraftGenerator
  module Dummy
    module_function

    def generate(topic, count: DraftGenerator::DEFAULT_COUNT)
      templates = [
        { body: "【#{topic.title}】\nアーバンフィットで、無理なく一歩前へ。今日のあなたを応援します💪", hashtags: "#アーバンフィット #フィットネス" },
        { body: "#{topic.title}のシーズン到来。\nまずは10分の運動から。続けられる工夫、スタッフがサポートします！", hashtags: "#筋トレ #健康習慣" },
        { body: "「#{topic.title}」が気になるあなたへ。\n体験から始めてみませんか？お気軽にお問い合わせください。", hashtags: "#ジム #体験トレーニング" },
      ]
      templates.first(count)
    end
  end
end
