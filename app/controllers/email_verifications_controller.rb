class EmailVerificationsController < ApplicationController
  rate_limit to: 6, within: 10.minutes, only: :create, store: Rails.cache
  def new
  end

  def create
    email = params[:email].to_s.strip.downcase
    unless email.bytesize <= 254 && EmailChallenge::ADDRESS.match?(email)
      return redirect_to new_email_verification_path, alert: "Enter a CUHK student or staff email address."
    end
    if Rails.env.production? && ENV["CUFIND_SMTP_HOST"].blank?
      return redirect_to new_email_verification_path, alert: "Email delivery is currently unavailable."
    end
    code = EmailChallenge.issue(email)
    VerificationMailer.code(email, code).deliver_now
    session[:verification_email] = email
    redirect_to email_verification_path
  rescue IOError, SystemCallError, SocketError, Timeout::Error, Net::SMTPError, OpenSSL::SSL::SSLError
    redirect_to new_email_verification_path, alert: "Email delivery failed. Please try again later."
  end

  def show
    @email = session[:verification_email]
    redirect_to new_email_verification_path unless @email
  end

  def update
    user = EmailChallenge.redeem(session[:verification_email], params[:code].to_s.strip)
    unless user
      return redirect_to email_verification_path, alert: "Invalid or expired code. Try again or request a new code."
    end

    reset_session
    if user.password_set_at?
      session[:user_id] = user.id
      redirect_to root_path, notice: "CUHK email verified. You’re signed in."
    else
      session[:password_setup_user_id] = user.id
      session[:password_setup_expires_at] = 10.minutes.from_now.to_i
      redirect_to password_setup_path, status: :see_other
    end
  end
end
