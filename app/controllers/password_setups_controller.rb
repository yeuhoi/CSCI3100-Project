class PasswordSetupsController < ApplicationController
  before_action :require_setup_session

  def show
  end

  def update
    password, confirmation = params.permit(:password, :password_confirmation).values_at(:password, :password_confirmation)
    @user.with_lock do
      return redirect_to new_session_path if @user.password_set_at?

      if password.blank? || password.length < 12 || password.bytesize > 72
        @user.errors.add(:password, "must have at least 12 characters and fit within 72 bytes")
      elsif password != confirmation
        @user.errors.add(:password_confirmation, "must match your password")
      else
        @user.update!(password: password, password_confirmation: confirmation, password_set_at: Time.current)
      end
    end

    if @user.errors.any?
      render :show, status: :unprocessable_content
    else
      reset_session
      session[:user_id] = @user.id
      redirect_to root_path, notice: "Password set. You’re signed in.", status: :see_other
    end
  end

  private

  def require_setup_session
    expires_at = session[:password_setup_expires_at]
    if expires_at && expires_at > Time.current.to_i
      @user = User.find_by(id: session[:password_setup_user_id], password_set_at: nil)
    end
    return if @user&.email_verified_at?

    redirect_to new_email_verification_path, alert: "Verify your CUHK email to set your password."
  end
end
