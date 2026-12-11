# CUFind

CSCI3100 course demonstration for **Option B, Lost and Found for CUHK Facilities**.

**Final project member** · SUN, Hon Yeung (solo)

**Live application** · [cufind-campus.vercel.app](https://cufind-campus.vercel.app/)

CUFind helps students report and find missing belongings. Staff at the WMY Learning Commons and University Library desks manage receipt, claims, and pickup for their own facilities.

## Demo accounts

Open [Sign in](https://cufind-campus.vercel.app/session/new). Each account uses the demo password `CUFind-demo-26`. Use fictional item details, photos, evidence, and contact information.

| Email | Role | Facility |
| --- | --- | --- |
| `alex@demo.test` | Student and reporter | — |
| `sam@demo.test` | Student and claimant | — |
| `wmy@demo.test` | Staff | WMY Learning Commons |
| `library@demo.test` | Staff | University Library |

## Walk through a claim

1. Sign in as Alex and select **Report an item → Found item**. Publish a fictional notebook under **WMY Learning Commons**. Use a new title for each run. The report shows **Awaiting receipt**.
2. Sign in as WMY staff. Select **Facility desk → Open reports**, open the notebook, enter a **Holding location**, and choose **Confirm receipt**. The item becomes **Available**. The report shows the original location under **Found at** and the pickup location under **Held at**.
3. Sign in as Sam. Search for the notebook on **Browse**, open it, and choose **Submit claim** after entering fictional ownership evidence and contact details. Open **My activity** to see the pending claim.
4. Sign in as Library staff and open the same report. The public listing is visible. Claim evidence and review controls are available only to the responsible desk. Append `/edit` to the report URL to see the server return **Access restricted**.
5. Sign back in as WMY staff. From **Open reports**, open the report and **Approve** Sam's claim. Open **Ready for collection**, select the same report, and choose **Record collection** after the simulated handover. **Collection history** shows the staff account and handover time. Sam's **My activity** shows **Claim approved · Item collected**.

## Implemented features

- Students can publish and manage their own lost notices and unreceived found reports. Search by keyword and filter by facility or location, category, and status. Reports support multiple possible locations, a route description, or an unknown location.
- Lost notices accept public clues with an optional JPEG or PNG photo. The reporter can mark the item **Recovered**, which closes new clues and keeps earlier ones visible.
- Found items accept claims after staff confirm receipt. Claim evidence and contact details are visible to the claimant and responsible desk. Staff from another facility cannot approve or record collection. Staff cannot approve their own claims.
- A PostgreSQL partial unique index enforces one approved claim per item. Item-row locks serialize updates. Approval closes competing pending claims, and declining the final pending claim makes the item available again. Collection requires an approved claim.

## How CUFind applies CSCI3100

| Course topic | Example in CUFind |
| --- | --- |
| **Chapter 3 · SaaS architecture and HTTP** | Browsing uses `GET`, creating a report uses `POST`, and recording collection uses `PATCH`. Library staff can read a public WMY report, while Rails returns HTTP 403 if they try to approve its claim. [Routes](config/routes.rb) · [Items controller](app/controllers/items_controller.rb) |
| **Chapter 4 · Rails MVC and persistence** | When a student publishes a report, the controller accepts the report fields, the `Item` model validates and saves the record through Active Record, and the ERB view presents its current status. [Items controller](app/controllers/items_controller.rb) · [Item model](app/models/item.rb) · [Report view](app/views/items/show.html.erb) |
| **Chapter 5 · Advanced Rails** | Active Record associations connect items to facilities, reporters, and claims. Session authentication identifies the current user, and a controller filter checks their facility before staff actions. A row lock and a PostgreSQL unique index enforce one approved claim even if two staff members act at the same time. [Item model](app/models/item.rb) · [User model](app/models/user.rb) · [Concurrent approval test](spec/concurrent_review_spec.rb) |
| **Chapter 6 · JavaScript and accessible HTML** | The location picker listens for browser events and updates the report form. It uses a labeled native select and an explicit **Add location** button, so keyboard users can move through options before adding a place. The form also accepts locations typed directly. [Location picker](app/assets/javascripts/location_picker.js) · [Report form](app/views/items/_form.html.erb) |
| **Chapter 7 · BDD and acceptance testing** | Given/When/Then scenarios turn the report-to-collection user story and the cross-facility restriction into executable examples. Capybara drives the student and staff forms. [Cucumber scenarios](features/collection.feature) |
| **Chapter 8 · TDD, regression tests, and coverage** | The access-denial request test specifies both HTTP 403 and the visible **Access restricted** message. SimpleCov measures which application lines the two suites exercise, and GitHub Actions runs both suites against PostgreSQL. [RSpec workflow example](spec/workflow_spec.rb) · [CI workflow](.github/workflows/test.yml) |

## Run locally

Use **Ruby 4.0.7**, **Bundler 4.0.23**, **Rails 8.1.4**, and a running **PostgreSQL 17** server. Rails is installed by Bundler. The default configuration uses the local PostgreSQL role, which needs permission to create `cufind_development` and `cufind_test`.

```bash
git clone https://github.com/yeuhoi/CSCI3100-Project.git
cd CSCI3100-Project
gem install bundler -v 4.0.23
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/rails server -b 127.0.0.1 -p 3100
```

Open [localhost:3100](http://127.0.0.1:3100/) and use the demo accounts above. The seed task loads four demo users, two facilities, and sample reports. Active Storage writes local uploads to `storage/`.

## Test and development evidence

```bash
RAILS_ENV=test bin/rails db:prepare
bundle exec rspec
bundle exec cucumber --publish-quiet
bin/rails zeitwerk:check
```

**Results** · 24 RSpec examples and 4 Cucumber scenarios passed. Running both suites together produced **95.18% line coverage** of Ruby application code under `app/` with SimpleCov. Open `coverage/index.html` after both suites complete to reproduce the report.

GitHub Actions runs RSpec and Cucumber against PostgreSQL. The latest test-code revision, `aec5be1`, passed both suites. The main-branch history also lists the run for this README revision. [Passing facility-isolation CI run](https://github.com/yeuhoi/CSCI3100-Project/actions/runs/48586268820) · [Main-branch CI history](https://github.com/yeuhoi/CSCI3100-Project/actions/workflows/test.yml?query=branch%3Amain)

**Cross-facility acceptance scenario** · University Library staff can view the public WMY notebook listing. Sam’s ownership evidence, contact details, and the approval button are absent from that view. A direct approval request returns HTTP 403 and displays **Access restricted**. Sam’s claim remains pending. [Cucumber scenario](features/collection.feature#L9)

**TDD iteration** · For the facility-isolation story, a request example sent receipt, approval, collection, and edit requests as an unauthorized account. The example expected HTTP 403 and a visible explanation. The empty 403 response failed the new text assertion. The controller then rendered the **Access restricted** page with a return link. The example also checks that private evidence and contact details stay out of the other facility's views. [RSpec workflow example](spec/workflow_spec.rb)

## Deployment and known limitations

- **Hosting.** Vercel forwards requests to the Rails service on Render. The Render Blueprint in `render.yaml` provisions the web service and PostgreSQL database. The Vercel project uses `deploy/vercel` as its root directory.
- **Free-tier persistence.** The Rails service may take time to wake up. Free Render PostgreSQL databases expire after 30 days. Uploaded item and clue photos use ephemeral storage and can disappear after a restart, spin-down, or redeploy. [Render free-tier limits](https://render.com/docs/free)
- **CUHK registration.** Sign-up accepts `@link.cuhk.edu.hk` and `@cuhk.edu.hk` addresses and creates a CUFind password. Email delivery and mailbox verification are disabled on the hosted course project. An accepted address therefore does not establish ownership, identity, or staff status. Facility permissions require a separate assignment. Avoid entering an existing university password. The optional code-based flow can be enabled with `CUFIND_EMAIL_VERIFICATION_ENABLED=true` and a configured mail provider.
- **Demo video.** The 2–3 minute recording is submitted separately through the course submission channel.

## Acknowledgements

The starting application structure was generated by Rails. Campus locations and floor-level references come from the [CUHK campus map](https://www.cuhk.edu.hk/english/images/campus/campus-map.pdf) and the [WMY 6/F floor plan](https://www.lib.cuhk.edu.hk/wp-content/uploads/2025/05/wmylc-20250508-en.pdf).

OpenAI Codex assisted with application implementation, RSpec and Cucumber tests, deployment configuration, browser checks, and documentation.
