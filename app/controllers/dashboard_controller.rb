class DashboardController < ApplicationController
  # 「今日のネタ候補」ダッシュボード。1画面完結の動線にする。
  def index
    @today = Date.current
    # 季節・イベントネタ（フェーズ1）
    @upcoming_events = SeasonalEvent.upcoming(from: @today)
    # ニュースネタ（フェーズ2）。新着順に表示。
    @recent_news = NewsItem.includes(:news_source).recent.limit(20)
  end
end
