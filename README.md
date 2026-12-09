# CUFind
A local CSCI3100 Option B course demo by SUN, Hon Yeung. Students and facility staff report missing and found belongings, search notices, and manage ownership claims. Reports can include several possible campus locations, a route, or an unknown location. The directory uses the [CUHK campus map](https://www.cuhk.edu.hk/english/images/campus/campus-map.pdf) and includes WMY floor-level choices. WMY Learning Commons operates one demo desk. University Library has a separate facility desk. All accounts and reports are synthetic. CUHK OnePass is deferred.

## Run locally
Use Ruby 4.0.7, Rails 8.1.4 and a running PostgreSQL server (tested with PostgreSQL 17). The default database connection uses your local PostgreSQL role and socket. The role needs permission to create cufind_development and cufind_test. On a Mac with Homebrew you can install postgresql@17 and start it using Homebrew's service instructions.

    bundle install
    bin/rails db:prepare
    bin/rails server -b 127.0.0.1 -p 3100

Open http://127.0.0.1:3100. The initial database preparation loads db/seeds.rb. To explicitly seed an existing database, run bin/rails db:seed. Active Storage keeps public JPEG/PNG photos in storage/ on the local machine.

## Try the workflow
Each demo account uses the synthetic password **CUFind-demo-26**.

| Email | Role |
| --- | --- |
| alex@demo.test | Student and initial reporter |
| sam@demo.test | Second student and potential claimant |
| wmy@demo.test | WMY Learning Commons staff |
| library@demo.test | University Library staff |

1. As Alex, report a found item in WMY Group Study Room 2. Use the WMY floor-plan link in the form. Claims open after staff physically receive the item.
2. As WMY staff, open My activity, find the report in the facility queue, enter the actual holding location and confirm receipt.
3. As Sam, find the report through search and claim it with synthetic private evidence and contact details. Track the decision in My activity.
4. As Library staff, view the public report. Private evidence and WMY desk controls are restricted to the proper facility. The automated suite also sends direct unauthorized requests.
5. As WMY staff, review the evidence, approve the claim and record collection. Sam can now see that the item was collected.

Lost notices are searchable and do not accept claims. Reporters can edit their notices and unreceived found reports. Item-row locks serialize receipt, claims, decisions and collection. A PostgreSQL partial unique index enforces one approved claim per item. Approving closes other pending claims. Declining the final pending claim returns the item to available.

## Verification
    RAILS_ENV=test bin/rails db:prepare
    bundle exec rspec
    bundle exec cucumber --publish-quiet
    bin/rails zeitwerk:check

RSpec exercises model rules and direct HTTP authorization. Cucumber and Capybara drive the ERB forms using Rack Test. SimpleCov combines suite results in coverage/index.html and measures Ruby lines under app/. Run both suites together to reproduce combined coverage. GitHub Actions runs both suites on push and pull request.

**Development iteration.** For the facility-isolation story, a request example required both a forbidden response and readable feedback. The initial response returned HTTP 403 with an empty body, failing the new assertion. The controller now renders a restricted-access page with a return link. The same example exercises receipt, review, collection and report edits while checking that private details stay hidden.

## Scope and acknowledgements
Local demo only. Public cloud deployment, persistent cloud photo storage, final CI run link and submission video are pending. The final submission should identify the graded commit. The WMY reference is the [CUHK Library floor plan](https://www.lib.cuhk.edu.hk/wp-content/uploads/2025/05/wmylc-20250508-en.pdf). Rails generated the initial application skeleton. OpenAI Codex assisted with implementation, tests, local setup and documentation.

## CUHK email verification
Choose **Sign in with CUHK email** on the sign-in page. Students use @link.cuhk.edu.hk and staff use @cuhk.edu.hk. An eight-digit code verifies mailbox control and signs the user in. Each new code replaces the previous one, expires after ten minutes and permits five attempts. Facility desk membership is assigned separately. Seeded demo accounts still support password login.

Development delivers messages to tmp/demo-mail by default. To send real email, configure CUFIND_SMTP_HOST, CUFIND_SMTP_PORT (default 587), CUFIND_SMTP_USER, CUFIND_SMTP_PASSWORD and CUFIND_MAIL_FROM with an authorized sender. The SMTP connection requires STARTTLS. Production email verification requires SMTP configuration.

### Hosting the course demo
The Render Blueprint requests free web and PostgreSQL instances for the course demo. The database expires after 30 days. Local uploads are ephemeral on this tier. Durable photos require external storage. Initial database preparation installs the synthetic demo accounts. Use this deployment for fictional data only. The free web tier blocks ordinary SMTP ports. Use seeded accounts for grading until an HTTPS mail provider is configured.
Once Render assigns its HTTPS origin, run `ruby deploy/vercel/configure.rb https://YOUR-SERVICE.onrender.com` with the actual hostname. Deploy only the deploy/vercel directory as an Other project on Vercel. Verify /up, sign-in and form submissions through the public URL, facility isolation, and photo retrieval after a redeploy.
