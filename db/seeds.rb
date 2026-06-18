# 季節・イベントカレンダーのシード。
# docs/seasonal-events.yml（担当者と編集するたたき台）を正本として読み込み、
# name をキーに upsert する。複数回実行しても重複しない（冪等）。
seasonal_events_path = Rails.root.join("docs", "seasonal-events.yml")

if seasonal_events_path.exist?
  events = YAML.safe_load_file(seasonal_events_path) || []

  events.each do |attrs|
    event = SeasonalEvent.find_or_initialize_by(name: attrs.fetch("name"))
    event.update!(
      month: attrs.fetch("month"),
      day: attrs.fetch("day"),
      lead_time_days: attrs.fetch("lead_time_days"),
      recommended_tone: attrs["recommended_tone"],
      recurring: attrs.fetch("recurring", false)
    )
  end

  puts "Seeded SeasonalEvent: #{SeasonalEvent.count} 件"
else
  warn "seeds: #{seasonal_events_path} が見つかりません。スキップします。"
end

# ニュース収集元フィード。docs/news-sources.yml を正本に feed_url をキーで upsert。
news_sources_path = Rails.root.join("docs", "news-sources.yml")

if news_sources_path.exist?
  sources = YAML.safe_load_file(news_sources_path) || []

  sources.each do |attrs|
    source = NewsSource.find_or_initialize_by(feed_url: attrs.fetch("feed_url"))
    source.update!(
      name: attrs.fetch("name"),
      category: attrs["category"],
      active: attrs.fetch("active", true)
    )
  end

  puts "Seeded NewsSource: #{NewsSource.count} 件"
else
  warn "seeds: #{news_sources_path} が見つかりません。スキップします。"
end
