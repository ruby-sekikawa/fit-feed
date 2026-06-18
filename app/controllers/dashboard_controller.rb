class DashboardController < ApplicationController
  # 「今日のネタ候補」ダッシュボード。1画面完結の動線にする。
  def index
    @today = Date.current
    # フェーズ1: 季節・イベントネタ。今後ニュース・手動ネタもここに合流させる。
    @upcoming_events = SeasonalEvent.upcoming(from: @today)
  end
end
