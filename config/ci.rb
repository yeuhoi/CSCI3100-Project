CI.run do
  step "Prepare test database", "env RAILS_ENV=test bin/rails db:prepare"
  step "Business rules and permissions", "bundle exec rspec"
  step "Acceptance scenarios", "bundle exec cucumber --publish-quiet"
end
