class NewsSource < ApplicationRecord
  has_many :news_items, dependent: :destroy

  validates :name, presence: true
  validates :feed_url, presence: true, uniqueness: true

  scope :active, -> { where(active: true) }
end
