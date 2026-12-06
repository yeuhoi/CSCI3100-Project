ENV["RAILS_ENV"] = "test"
require "simplecov"
SimpleCov.start do
  command_name File.basename($PROGRAM_NAME)
  cover "app/**/*.rb"
end
require_relative "../config/environment"
ActiveRecord::Migration.maintain_test_schema!
