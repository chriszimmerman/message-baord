class TopicsController < ApplicationController
  def index
    @topics = Topic.order(:title)
  end

  def show
    @topic = Topic.find(params[:id])
  end
end
