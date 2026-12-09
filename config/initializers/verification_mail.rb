mailer = Rails.application.config.action_mailer
if Rails.env.test?
  mailer.delivery_method = :test
elsif ENV["CUFIND_SMTP_HOST"].present?
  mailer.delivery_method = :smtp
  mailer.smtp_settings = {
    address: ENV.fetch("CUFIND_SMTP_HOST"), port: ENV.fetch("CUFIND_SMTP_PORT", 587).to_i,
    user_name: ENV["CUFIND_SMTP_USER"], password: ENV["CUFIND_SMTP_PASSWORD"],
    enable_starttls: true
  }
elsif Rails.env.development?
  mailer.delivery_method = :file
  mailer.file_settings = { location: Rails.root.join("tmp/demo-mail") }
end
mailer.logger = Logger.new(IO::NULL)
