class VerificationMailer < ActionMailer::Base
  def code(email, code)
    mail(from: ENV.fetch("CUFIND_MAIL_FROM", "CUFind <demo@cufind.test>"), to: email,
         subject: "Your CUFind verification code", content_type: "text/plain",
         body: "Your CUFind code is #{code}. Enter it within 10 minutes. If you did not request this, you can ignore this email.")
  end
end
