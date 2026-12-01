class CommentsController < ApplicationController
  before_action :require_authentication
  before_action :require_active_user
  before_action :set_topic_and_post

  def create
    @comment = @post.comments.build(comment_params.merge(user: current_user))
    if @comment.save
      redirect_to topic_post_path(@topic, @post, anchor: "comments"), notice: "Comment added."
    else
      @comments = @post.comments.includes(:user).order(:created_at)
      render "posts/show", status: :unprocessable_entity
    end
  end

  private

  def set_topic_and_post
    @topic = Topic.find(params[:topic_id])
    @post = @topic.posts.find(params[:post_id])
  end

  def comment_params
    params.require(:comment).permit(:body)
  end
end
