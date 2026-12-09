class EmailChallenge < ApplicationRecord
  ADDRESS = /\A[a-z0-9_+%-]+(?:\.[a-z0-9_+%-]+)*@(?:link\.)?cuhk\.edu\.hk\z/i

  def self.issue(email)
    code = SecureRandom.random_number(100_000_000).to_s.rjust(8, "0")
    upsert({ email: email, digest: fingerprint(email, code), attempts: 0, expires_at: 10.minutes.from_now }, unique_by: :email)
    code
  end

  def self.fingerprint(email, code)
    OpenSSL::HMAC.hexdigest("SHA256", Rails.application.secret_key_base, "#{email}:#{code}")
  end

  def self.redeem(email, code)
    transaction do
      challenge = lock.find_by(email: email)
      next unless challenge && challenge.expires_at.future? && challenge.attempts < 5
      unless ActiveSupport::SecurityUtils.secure_compare(challenge.digest, fingerprint(email, code))
        challenge.increment!(:attempts)
        next
      end
      user = User.find_or_initialize_by(email: email)
      if user.new_record?
        user.name = email.split("@").first
        user.password = SecureRandom.hex(32)
      end
      user.update!(email_verified_at: Time.current)
      challenge.destroy!
      user
    end
  end
end
