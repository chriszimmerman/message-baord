class PostsController < ApplicationController
  before_action :require_authentication, only: :create
  before_action :require_active_user, only: :create
  before_action :set_topic

  def show
    @post = @topic.posts.includes(:user).find(params[:id])
    @comments = @post.comments.includes(:user).order(:created_at)
    @comment = @post.comments.build
  end

  def create
    @post = @topic.posts.build(post_params.merge(user: current_user))
    if @post.save
      redirect_to topic_post_path(@topic, @post), notice: "Post published."
    else
      @posts = @topic.posts.includes(:user).order(created_at: :desc)
      render "topics/show", status: :unprocessable_entity
    end
  end

  private

  def set_topic
    @topic = Topic.find(params[:topic_id])
  end

  def post_params
    params.require(:post).permit(:title, :body)
  end
end
