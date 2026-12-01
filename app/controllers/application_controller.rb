class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  helper_method :current_user

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def require_authentication
    return if current_user

    redirect_to login_path, alert: "Please log in to continue."
  end

  def require_active_user
    return unless current_user&.banned?

    redirect_to user_path(current_user), alert: "Your account is banned: #{current_user.ban_reason}"
  end
end
