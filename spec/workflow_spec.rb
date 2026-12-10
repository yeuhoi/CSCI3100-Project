require_relative "environment"
require "rspec/rails"

RSpec.describe "Facility workflow", type: :request do
  self.use_transactional_tests = true
  let(:desk) { Facility.create!(name: "Test desk") }
  let(:student) { User.create!(email: "owner@example.test", name: "Owner", password: "abcdef123") }
  let(:other) { User.create!(email: "other@example.test", name: "Other", password: "abcdef123") }
  let(:item) { student.reports.create!(kind: "found", title: "Keys", facility: desk, category: "Other", location: "Room A") }
  let(:proof) { { evidence: "Hidden engraving", contact: "private@example.test" } }
  let(:staff) { User.create!(email: "desk@example.test", name: "Desk", facility: desk, password: "abcdef123") }
  def login(user)
    post session_path, params: { email: user.email, password: "abcdef123" }
  end

  it "preserves possible locations through editing and finds a report by its second place" do
    login(student)
    patch item_path(item), params: { item: { location: "Campus road\n Lawn or grassy area \nCampus road" } }
    expect(item.reload.location.lines.map(&:strip)).to eq(["Campus road", "Lawn or grassy area"])
    get root_path, params: { q: "grassy" }
    expect(response.body).to include(item_path(item))
    patch item_path(item), params: { item: { location: "" } }
    expect(item.reload.location).to eq("Location unknown")
  end

  it "lets a desk worker submit a personal claim and prevents self-approval" do
    item.receive!("Desk")
    login(staff)
    get item_path(item)
    expect(response.body).to include("Submit claim")
    post claim_item_path(item), params: { claim: proof }
    claim = item.claims.find_by!(user: staff)
    patch review_item_path(item), params: { claim_id: claim.id, decision: "approve" }
    expect(claim.reload.status).to eq("pending")
    expect(flash[:alert]).to include("Another staff member")
  end

  it "opens claims only after receipt and keeps the found and holding places distinct" do
    expect { item.claim!(student, proof) }.to raise_error(Item::InvalidAction)
    expect { item.receive!(" ") }.to raise_error(Item::InvalidAction)
    item.receive!("Desk B")
    expect(item.reload.location).to eq("Room A")
    expect(item.holding_location).to eq("Desk B")
    expect { item.collect!(staff) }.to raise_error(Item::InvalidAction)
    expect { item.claim!(other, proof.merge(evidence: "")) }.to raise_error(ActiveRecord::RecordInvalid)
    expect(item.reload.status).to eq("available")
  end

  it "allows one winner, closes competing claims and prevents repeat collection" do
    item.receive!("Desk B")
    item.claim!(student, proof)
    item.claim!(other, proof)
    winner, loser = item.claims.order(:id)
    item.review!(winner.id, "approve", reviewer: staff)
    expect(loser.reload.status).to eq("declined")
    expect { item.review!(loser.id, "approve", reviewer: staff) }.to raise_error(Item::InvalidAction)
    expect { Claim.transaction(requires_new: true) { loser.update_column(:status, "approved") } }.to raise_error(ActiveRecord::RecordNotUnique)
    item.collect!(staff)
    expect(item.reload.status).to eq("collected")
    expect { item.collect!(staff) }.to raise_error(Item::InvalidAction)
  end

  it "reopens after all claims are declined" do
    item.receive!("Desk B")
    item.claim!(student, proof)
    item.review!(item.claims.first.id, "decline", reviewer: staff)
    expect(item.reload.status).to eq("available")
  end

  it "blocks direct requests from another facility and keeps claimant details out of its pages" do
    item.receive!("Desk B")
    item.claim!(student, proof)
    other.update!(facility: Facility.create!(name: "Other desk"))
    login(other)
    [receive_item_path(item), review_item_path(item), collect_item_path(item), item_path(item)].each do |path|
      patch path, params: { holding_location: "Elsewhere", decision: "approve", claim_id: item.claims.first.id, item: { title: "Changed" } }
      expect(response).to have_http_status(:forbidden)
      expect(response.body).to include("Access restricted")
    end
    [item_path(item), activity_path, root_path].each do |path|
      get path
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("Hidden engraving")
      expect(response.body).not_to include("private@example.test")
    end
  end

  it "supports owner edits and prevents turning a notice into a claimable item" do
    login(student)
    post items_path, params: { item: { kind: "lost", title: "Book", category: "Other", facility_id: desk.id, location: "Shelf" } }
    notice = student.reports.last
    patch item_path(notice), params: { item: { title: "Notebook", kind: "found", status: "available" } }
    expect(notice.reload.attributes.values_at("title","kind","status")).to eq(["Notebook","lost","notice"])
    expect { notice.receive!("Desk B") }.to raise_error(Item::InvalidAction)
  end
  it "stores a public PNG and serves its original bytes" do
    login(student)
    png = Rails.root.join("public/icon.png")
    upload = Rack::Test::UploadedFile.new(png, "image/png")
    post items_path, params: { item: { title: "Photo test", facility_id: desk.id, kind: "found", category: "Other", location: "Room A", photo: upload } }
    report = student.reports.find_by!(title: "Photo test")
    blob = report.photo.blob
    get rails_blob_path(blob)
    follow_redirect!
    expect(response.media_type).to eq("image/png")
    expect(response.body.b).to eq(File.binread(png))
  ensure
    blob&.delete
  end
end
