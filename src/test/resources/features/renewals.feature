@renewals
Feature: Renewals and named drivers
  A policy in its last 60 days gets a renewal offer with a loyalty discount; accepting it issues the
  next policy, starting the day the current one ends. Named drivers can be added to a policy.

  Scenario: A renewal offer is made for a policy nearing its end
    When I fetch the renewal offer for policy "POL-7002"
    Then the response status is 200
    And the response matches the schema "renewal.json"
    And the "renewalId" starts with "RN-"
    And the response contains the fields:
      | policyNumber           | POL-7002 |
      | currentPremium         | 1200.0   |
      | loyaltyDiscountPercent | 5        |
      | renewalPremium         | 1140.0   |
      | status                 | OFFERED  |

  Scenario: A cancelled policy cannot be renewed
    When I fetch the renewal offer for policy "POL-7003"
    Then the response status is 409
    And the error code is "POLICY_CANCELLED"

  Scenario: A renewal is not open while more than 60 days remain
    When I fetch the renewal offer for policy "POL-7004"
    Then the response status is 422
    And the error code is "RENEWAL_NOT_OPEN"
    And the response contains the fields:
      | error.renewableFrom | 2027-04-02 |

  Scenario: Accepting the offer issues the next policy
    When I accept the renewal offer for policy "POL-7002"
    Then the response status is 201
    And the response matches the schema "policy.json"
    And the "policyNumber" starts with "POL-"
    And the response contains the fields:
      | renewedFrom | POL-7002   |
      | holder      | Arjun Rao  |
      | status      | ACTIVE     |
      | startDate   | 2027-06-01 |
      | endDate     | 2028-05-31 |
      | premium     | 1140.0     |
    When I fetch the renewal offer for policy "POL-7002"
    Then the response contains the fields:
      | status | ACCEPTED |

  Scenario: An offer cannot be accepted twice
    When I accept the renewal offer for policy "POL-7002"
    Then the response status is 201
    When I accept the renewal offer for policy "POL-7002"
    Then the response status is 409
    And the error code is "ALREADY_RENEWED"

  Scenario: A named driver can be added to a policy
    When I add a named driver "Priya Rao" aged 29 to policy "POL-7002"
    Then the response status is 201
    And the "driverId" starts with "DRV-"
    And the response contains the fields:
      | policyNumber | POL-7002  |
      | name         | Priya Rao |
      | age          | 29        |
      | status       | NAMED     |

  Scenario: A named driver must be at least 18
    When I add a named driver "Kabir Rao" aged 17 to policy "POL-7002"
    Then the response status is 400
    And the error code is "VALIDATION_ERROR"
    And the response contains the fields:
      | error.fields[0] | age |

  Scenario: The named drivers of a policy are listed
    When I list the named drivers of policy "POL-7002"
    Then the response status is 200
    And the list has 2 named drivers
    And the response contains the fields:
      | drivers[0].name   | Arjun Rao |
      | drivers[0].status | MAIN      |
      | drivers[1].name   | Meera Rao |

  Scenario: Drivers cannot be added to an unknown policy
    When I add a named driver "Priya Rao" aged 29 to policy "POL-0000"
    Then the response status is 404
    And the error code is "POLICY_NOT_FOUND"
