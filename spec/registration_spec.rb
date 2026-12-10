require_relative "environment"
require "rspec/rails"

RSpec.describe "CUHK registration", type: :request do
  self.use_transactional_tests = true
  let(:password) { "unique campus password" }
  let(:details) { { name: "Campus member", password: password, password_confirmation: password } }

  ["person@link.cuhk.edu.hk", "person@cuhk.edu.hk"].each do |email|
    it "registers #{email} as a member without granting facility access" do
      place = Facility.create!(name: "Test facility")
      expect {
        post registration_path, params: { user: details.merge(email: email.upcase, facility_id: place.id) }
      }.not_to change { ActionMailer::Base.deliveries.size }
      expect(response).to redirect_to(root_path)
      user = User.find_by!(email: email)
      expect(user.facility_id).to be_nil
      expect(user.email_verified_at).to be_nil
      delete session_path
      post session_path, params: { email: email, password: password }
      expect(response).to redirect_to(root_path)
    end
  end

  it "rejects a lookalike domain and a mismatched password" do
    expect {
      post registration_path, params: { user: details.merge(email: "person@cuhk.edu.hk.example.org", password_confirmation: "different password") }
    }.not_to change(User, :count)
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "does not overwrite an existing account" do
    user = User.create!(name: "Existing", email: "existing@cuhk.edu.hk", password: "existing password")
    expect {
      post registration_path, params: { user: details.merge(email: user.email) }
    }.not_to change(User, :count)
    expect(response).to have_http_status(:unprocessable_content)
    expect(user.reload.authenticate("existing password")).to eq(user)
  end
end
