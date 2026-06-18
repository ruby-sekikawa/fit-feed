class DraftsController < ApplicationController
  # Topic に対してドラフトを生成する（Claude or ダミー）。
  def create
    topic = Topic.find(params[:topic_id])
    DraftGenerator.call(topic)
    redirect_to topic, notice: "ドラフトを生成しました（#{DraftGenerator.backend_name}）。"
  rescue DraftGenerator::GenerationError => e
    redirect_to topic, alert: "生成に失敗しました: #{e.message}"
  rescue => e
    Rails.logger.error("[DraftsController] 生成失敗: #{e.class} #{e.message}")
    redirect_to topic, alert: "生成に失敗しました（#{e.class}）。APIキーや通信状況を確認してください。"
  end
end
