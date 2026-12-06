require_relative "../../spec/environment"
require "capybara/cucumber"
require "rspec/expectations"
Capybara.app = Rails.application
World(RSpec::Matchers)
Around do |_scenario, block|
  ActiveRecord::Base.transaction do
    load Rails.root.join("db/seeds.rb")
    block.call
    raise ActiveRecord::Rollback
  end
end
