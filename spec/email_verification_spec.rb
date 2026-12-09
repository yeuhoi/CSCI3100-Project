require_relative "environment"
require "rspec/rails"

RSpec.describe "CUHK mailbox verification", type: :request do
  include ActiveSupport::Testing::TimeHelpers
  self.use_transactional_tests = true
  ["a@link.cuhk.edu.hk", "a@cuhk.edu.hk"].each do |email|
    it "signs in #{email} only after mailbox proof" do
      post email_verification_path, params: { email: email.upcase }
      message = ActionMailer::Base.deliveries.last
      expect(message.to).to eq([email])
      code = message.body.decoded[/\b\d{8}\b/]
      expect(User.find_by(email: email)).to be_nil
      patch email_verification_path, params: { code: code }
      expect(response).to redirect_to(root_path)
      user = User.find_by!(email: email)
      expect(user.email_verified_at).to be_present
      expect(user.facility_id).to be_nil
      expect(EmailChallenge.redeem(email, code)).to be_nil
      get activity_path
      expect(response).to have_http_status(:ok)
    end
  end

  it "rejects lookalike domains without issuing a challenge" do
    expect { post email_verification_path, params: { email: "a@link.cuhk.edu.hk.example.org" } }.not_to change(EmailChallenge, :count)
    expect(response).to redirect_to(new_email_verification_path)
  end

  it "enforces expiry, replacement and the attempt limit" do
    email = "limits@cuhk.edu.hk"
    first = EmailChallenge.issue(email)
    travel 11.minutes do
      expect(EmailChallenge.redeem(email, first)).to be_nil
    end
    second = EmailChallenge.issue(email)
    expect(EmailChallenge.redeem(email, first)).to be_nil
    4.times { EmailChallenge.redeem(email, "wrong") }
    expect(EmailChallenge.redeem(email, second)).to be_nil
  end
end
