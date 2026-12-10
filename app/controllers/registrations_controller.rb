class RegistrationsController < ApplicationController
  rate_limit to: 10, within: 10.minutes, only: :create

  def new
    @user = User.new
  end

  def create
    @user = User.new(params.expect(user: [:name, :email, :password, :password_confirmation]))
    @user.password_set_at = Time.current

    if @user.save(context: :campus_registration)
      reset_session
      session[:user_id] = @user.id
      redirect_to root_path, notice: "Your CUFind account is ready.", status: :see_other
    else
      render :new, status: :unprocessable_content
    end
  rescue ActiveRecord::RecordNotUnique
    @user.errors.add(:email, "already has a CUFind account")
    render :new, status: :unprocessable_content
  end
end
