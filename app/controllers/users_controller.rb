class UsersController < ApplicationController
  def show
    @user = User.find_by!(username: params[:username])
    @posts = @user.posts.includes(:topic).order(created_at: :desc)
  end
end
