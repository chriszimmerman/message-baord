class Admin::UsersController < Admin::BaseController
  def index
    @users = User.order(:username)
  end

  def ban
    user = User.find(params[:id])
    reason = params[:reason].to_s.strip

    if user.admin?
      redirect_to admin_users_path, alert: "Administrator accounts cannot be banned."
    elsif reason.blank?
      redirect_to admin_users_path, alert: "A reason is required to ban a user."
    elsif reason.length > 500
      redirect_to admin_users_path, alert: "Ban reasons must be 500 characters or fewer."
    else
      user.ban!(reason)
      redirect_to admin_users_path, notice: "#{user.username} was banned."
    end
  end
end
