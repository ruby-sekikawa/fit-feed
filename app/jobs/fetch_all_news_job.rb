# 毎朝のニュース収集バッチ。active な全 NewsSource を順に取得する。
# 個々の失敗は NewsFetcher 側で握りつぶすので、1ソースが落ちても残りは続行する。
class FetchAllNewsJob < ApplicationJob
  queue_as :default

  def perform
    total_created = 0
    NewsSource.active.find_each do |source|
      total_created += NewsFetcher.call(source)
    end
    Rails.logger.info("[FetchAllNewsJob] 新規記事 #{total_created} 件を取得")
    total_created
  end
end
