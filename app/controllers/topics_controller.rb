class TopicsController < ApplicationController
  def index
    @topics = Topic.order(:title)
  end

  def show
    @topic = Topic.find(params[:id])
    @posts = @topic.posts.includes(:user).order(created_at: :desc)
    @post = @topic.posts.build
  end
end
