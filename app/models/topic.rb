class Topic < ApplicationRecord
  SOURCE_TYPES = %w[news seasonal manual].freeze

  has_many :drafts, dependent: :destroy

  enum :status, { candidate: "candidate", drafting: "drafting", posted: "posted" }

  validates :title, presence: true
  validates :source_type, inclusion: { in: SOURCE_TYPES }

  # 由来レコード（NewsItem / SeasonalEvent）から Topic を冪等に作る。
  # 既に同じ由来で作られていればそれを返す（manual は常に新規）。
  def self.from_source(source_type:, source_id:, title:, tags: nil)
    find_or_create_by!(source_type: source_type, source_id: source_id) do |topic|
      topic.title = title
      topic.tags = tags
    end
  end
end
