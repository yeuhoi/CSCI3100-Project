Feature: Retrieve an item from the responsible facility
  Scenario: A student reports an item and staff oversee its claim and collection
    Given Alex publishes a found notebook at WMY
    When WMY staff confirm where the notebook is held
    And Sam finds the notebook and submits private ownership evidence
    And WMY staff approve the claim and record collection
    Then Sam can see the collected notebook in their activity

  Scenario: Search public notices across facilities
    Given I browse the seeded reports
    When I filter for lost stationery at WMY
    Then I see the pencil case alone

  Scenario: Browse reports by a campus location
    Given I browse the seeded reports
    When I select the WMY printing station on Browse
    Then I see the pencil case alone
