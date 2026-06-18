class TopicsController < ApplicationController
  def index
    @topics = Topic.order(created_at: :desc)
  end

  def show
    @topic = Topic.find(params[:id])
    @drafts = @topic.drafts.order(:created_at)
  end

  # ダッシュボードの「ネタにする」から呼ばれる。由来があれば冪等に作る。
  def create
    @topic =
      if params[:source_type].in?(%w[news seasonal]) && params[:source_id].present?
        Topic.from_source(
          source_type: params[:source_type],
          source_id: params[:source_id],
          title: params[:title],
          tags: params[:tags]
        )
      else
        Topic.create!(title: params[:title], source_type: "manual", tags: params[:tags])
      end

    redirect_to @topic, notice: "ネタをストックしました。"
  end
end
