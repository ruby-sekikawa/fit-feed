module TopicsHelper
  STATUS_LABELS = {
    "candidate" => "候補",
    "drafting" => "下書き中",
    "posted" => "投稿済み",
  }.freeze

  def topic_status_label(topic)
    STATUS_LABELS.fetch(topic.status, topic.status)
  end
end
