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
    expect(response.body).to include("Leave a clue", "unless you attach a photo")
    expect(notice.clues).to be_empty
  end

  it "publishes a photo-only clue and serves its image" do
    sign_in(reader)
    png = Rails.root.join("public/icon.png")
    upload = Rack::Test::UploadedFile.new(png, "image/png")
    post item_clues_path(notice), params: { clue: { photo: upload } }
    expect(response).to redirect_to(item_path(notice, anchor: "clues"))
    blob = notice.clues.sole.photo.blob
    follow_redirect!
    expect(response.body).to include("Open full-size clue photo")
    get rails_blob_path(blob)
    follow_redirect!
    expect(response.media_type).to eq("image/png")
    expect(response.body.b).to eq(File.binread(png))
  ensure
    blob&.delete
  end

  it "rejects a non-image attachment and keeps the comment off the notice" do
    sign_in(reader)
    upload = Rack::Test::UploadedFile.new(Rails.root.join("README.md"), "text/plain")
    post item_clues_path(notice), params: { clue: { body: "Check here", photo: upload } }
    expect(response).to have_http_status(422)
    expect(response.body).to include("must be a JPEG or PNG up to 4 MB")
    expect(notice.clues).to be_empty
  end


  it "lets only the reporter close a lost notice and preserves previous clues" do
    sign_in(reader)
    post item_clues_path(notice), params: { clue: { body: "Check the reading room" } }
    patch recover_item_path(notice)
    expect(response).to have_http_status(:forbidden)
    expect(notice.reload.status).to eq("notice")

    sign_in(owner)
    patch recover_item_path(notice)
    expect(response).to redirect_to(item_path(notice))
    expect(notice.reload.status).to eq("recovered")

    sign_in(reader)
    get item_path(notice)
    expect(response.body).to include("Check the reading room", "Clues are closed")
    expect(response.body).not_to include("Post clue")
    expect {
      post item_clues_path(notice), params: { clue: { body: "A late clue" } }
    }.not_to change(Clue, :count)
  end

end
