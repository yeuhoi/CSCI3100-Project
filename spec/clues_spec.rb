require_relative "environment"
require "rspec/rails"

RSpec.describe "Lost notice clues", type: :request do
  self.use_transactional_tests = true
  let(:desk) { Facility.create!(name: "Test desk") }
  let(:owner) { User.create!(name: "Owner", email: "owner@example.test", password: "abcdef123") }
  let(:reader) { User.create!(name: "Reader", email: "reader@example.test", password: "abcdef123") }
  let(:notice) { owner.reports.create!(kind: "lost", category: "Other", title: "Lost notebook", facility: desk) }

  def sign_in(user)
    post session_path, params: { email: user.email, password: "abcdef123" }
  end

  it "lets another account post a clue the notice owner can read" do
    sign_in(reader)
    post item_clues_path(notice), params: { clue: { body: "  Check the reading room. <Desk 2>  " } }
    expect(response).to redirect_to(item_path(notice, anchor: "clues"))
    expect(notice.clues.sole.user).to eq(reader)
    sign_in(owner)
    get item_path(notice)
    expect(response.body).to include("Check the reading room. &lt;Desk 2&gt;")
    expect(response.body).not_to include(reader.email)
  end

  it "rejects guest posts, comments by the notice owner, and comments on found reports" do
    post item_clues_path(notice), params: { clue: { body: "Found a possible lead" } }
    expect(response).to redirect_to(new_session_path)
    sign_in(owner)
    post item_clues_path(notice), params: { clue: { body: "Test" } }
    expect(response).to have_http_status(:forbidden)
    found = owner.reports.create!(kind: "found", category: "Other", title: "Found notebook", facility: desk)
    sign_in(reader)
    post item_clues_path(found), params: { clue: { body: "Test" } }
    expect(response).to have_http_status(:not_found)
    expect(Clue.count).to eq(0)
  end

  it "keeps invalid clues off the notice and returns the form with an error" do
    sign_in(reader)
    post item_clues_path(notice), params: { clue: { body: " " } }
    expect(response).to have_http_status(:unprocessable_entity)
    expect(response.body).to include("Leave a clue", "can&#39;t be blank")
    expect(notice.clues).to be_empty
  end
end
