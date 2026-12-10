require_relative "environment"
require "rspec/rails"

RSpec.describe "Concurrent approvals" do
  it "commits exactly one winning decision across independent database connections" do
    facility = Facility.create!(name: "Concurrency test #{SecureRandom.hex(4)}")
    users = 2.times.map do |index|
      User.create!(name: "Student #{index}", email: "#{SecureRandom.uuid}@demo.test", password: "test-account")
    end
    item = users.first.reports.create!(facility: facility, title: "Calculator", location: "Room 2", kind: "found", category: "Electronics")
    item.receive!("Desk")
    users.each { |user| item.claim!(user, evidence: "Mark", contact: user.email) }
    staff = User.create!(name: "Desk", email: "#{SecureRandom.uuid}@demo.test", facility: facility, password: "test-account")
    ready = Queue.new
    start = Queue.new
    threads = item.claims.pluck(:id).map do |claim_id|
      Thread.new do
        ActiveRecord::Base.connection_pool.with_connection do
          copy = Item.find(item.id)
          ready << true
          start.pop
          copy.review!(claim_id, "approve", reviewer: staff)
          :approved
        rescue Item::InvalidAction
          :closed
        end
      end
    end
    2.times { ready.pop }
    2.times { start << true }
    expect(threads.map(&:value)).to contain_exactly(:approved, :closed)
    expect(item.claims.pluck(:status)).to contain_exactly("approved", "declined")
  ensure
    Claim.where(item_id: item.id).delete_all if item
    item&.destroy!
    users&.each(&:destroy!)
    staff&.destroy!
    facility&.destroy!
  end
end
