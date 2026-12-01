class SessionsController < ApplicationController
  def new
    redirect_to root_path if current_user
  end

  def create
    user = User.find_by(email: params[:email].to_s.strip.downcase)&.authenticate(params[:password].to_s)
    if user
      reset_session
      session[:user_id] = user.id
      redirect_to root_path, notice: "You are now logged in."
    else
      flash.now[:alert] = "Invalid email or password."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to root_path, notice: "You are now logged out."
  end
end
