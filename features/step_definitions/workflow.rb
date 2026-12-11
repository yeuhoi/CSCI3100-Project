def sign_in_as(name)
  click_button "Sign out" if page.has_button?("Sign out", wait: 0)
  visit "/session/new"
  fill_in "Email", with: "#{name}@demo.test"
  fill_in "Password", with: "CUFind-demo-26"
  click_button "Sign in"
end

Given("Alex publishes a found notebook at WMY") do
  sign_in_as("alex")
  click_link "Report an item", exact: false
  fill_in "Item name", with: "Blue notebook"
  select "WMY Learning Commons", from: "Responsible facility"
  select "Stationery", from: "Category"
  fill_in "Where found or last seen", with: "Room 2"
  click_button "Save report"
  expect(page).to have_text("Claims open once facility staff confirm receipt.")
end
When("WMY staff confirm where the notebook is held") do
  sign_in_as("wmy")
  click_link "Blue notebook"
  fill_in "Holding location", with: "6/F Lost and Found"
  click_button "Confirm receipt"
  expect(page).to have_text("6/F Lost and Found")
end
When("Sam finds the notebook and submits private ownership evidence") do
  sign_in_as("sam")
  fill_in "Keyword", with: "notebook"
  click_button "Search"
  click_link "Blue notebook"
  fill_in "Private ownership evidence", with: "Initials on last page"
  fill_in "Private contact details", with: "sam@example.test"
  click_button "Submit claim"
  expect(page).to have_text("Claim pending")
end
When("WMY staff approve the claim and record collection") do
  sign_in_as("wmy")
  click_link "Blue notebook"
  expect(page).to have_text("Initials on last page")
  click_button "Approve"
  click_button "Record collection"
  expect(page).to have_text("Collection recorded")
  click_link "Facility desk"
  within(find("section", text: "Collection history")) do
    expect(page).to have_link("Blue notebook")
    expect(page).to have_text("HKT by Wmy")
  end
end
Then("Sam can see the collected notebook in their activity") do
  sign_in_as("sam")
  click_link "My activity"
  expect(page).to have_text("Claim approved · Item collected")
end
Given("I browse the seeded reports") { visit "/" }
When("I filter for lost stationery at WMY") do
  select "WMY Learning Commons desk", from: "Facility or location"
  select "Stationery", from: "Category"
  select "notice", from: "Status"
  click_button "Search"
end
Then("I see the pencil case alone") do
  expect(page).to have_link("Canvas pencil case")
  expect(page).to have_text("1 result")
end

When("I select the WMY printing station on Browse") do
  expect(page).to have_select("Facility or location", with_options: ["Campus road", "Chung Chi College Chapel"])
  select "WMY 6/F · Printing station", from: "Facility or location"
  click_button "Search"
  expect(page).to have_link("CUHK campus map ↗")
  expect(page).not_to have_link("WMY 6/F floor plan ↗")
end

When("University Library staff open the WMY report") do
  sign_in_as("library")
  click_link "Blue notebook"
end

Then("they can see the listing but cannot see the claim details or approval control") do
  expect(page).to have_css("h1", text: "Blue notebook")
  expect(page).to have_text("WMY Learning Commons")
  expect(page).not_to have_text("Initials on last page")
  expect(page).not_to have_text("sam@example.test")
  expect(page).not_to have_button("Approve")
end

When("they send an approval request directly") do
  item = Item.find_by!(title: "Blue notebook")
  @wmy_claim = item.claims.sole
  approval_path = Rails.application.routes.url_helpers.review_item_path(item)
  page.driver.submit :patch, approval_path, { claim_id: @wmy_claim.id, decision: "approve" }
end

Then("access is restricted and Sam's claim remains pending") do
  expect(page.status_code).to eq(403)
  expect(page).to have_css("h1", text: "Access restricted")
  expect(@wmy_claim.reload.status).to eq("pending")
end

Given("Alex signs in to report a lost item") do
  sign_in_as("alex")
  click_link "Report an item", exact: false
  choose "Lost notice", allow_label_click: true
end

When("Alex publishes a lost notebook at the Science Centre") do
  fill_in "Item name", with: "Green lab notebook"
  select "Science Centre", from: "Responsible facility"
  fill_in "Where found or last seen", with: "Near the benches"
  click_button "Save report"
  expect(page).to have_text("Report published.")
end

Then("the notebook can be found by filtering Browse to the Science Centre") do
  click_link "Browse"
  select "Science Centre", from: "Facility or location", exact: true
  click_button "Search"
  expect(page).to have_link("Green lab notebook")
end
