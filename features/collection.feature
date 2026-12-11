Feature: Retrieve an item from the responsible facility
  Scenario: A student reports an item and staff oversee its claim and collection
    Given Alex publishes a found notebook at WMY
    When WMY staff confirm where the notebook is held
    And Sam finds the notebook and submits private ownership evidence
    And WMY staff approve the claim and record collection
    Then Sam can see the collected notebook in their activity

  Scenario: Another facility cannot read private evidence or approve a WMY claim
    Given Alex publishes a found notebook at WMY
    And WMY staff confirm where the notebook is held
    And Sam finds the notebook and submits private ownership evidence
    When University Library staff open the WMY report
    Then they can see the listing but cannot see the claim details or approval control
    When they send an approval request directly
    Then access is restricted and Sam's claim remains pending

  Scenario: Search public notices across facilities
    Given I browse the seeded reports
    When I filter for lost stationery at WMY
    Then I see the pencil case alone

  Scenario: Browse reports by a campus location
    Given I browse the seeded reports
    When I select the WMY printing station on Browse
    Then I see the pencil case alone

  Scenario: Report a lost item at a campus facility outside the two demo desks
    Given Alex signs in to report a lost item
    When Alex publishes a lost notebook at the Science Centre
    Then the notebook can be found by filtering Browse to the Science Centre
