class Admin::BaseController < ApplicationController
  before_action :require_authentication
  before_action :require_admin

  private

  def require_admin
    return if current_user&.admin? && !current_user.banned?

    redirect_to root_path, alert: "Administrator access is required."
  end
end
