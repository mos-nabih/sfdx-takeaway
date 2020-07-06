/**
 * @description: Test class for ApplicationForLeaveTriggerHandler.
 */
@isTest
private class TestApplicationForLeaveTriggerHandler {
  /**
   * @description: Test start date in the past should fail.
   */
  @isTest
  private static void testStarDateInThePast() {
    Test.startTest();
    try {
      insert new ApplicationForLeave__c(
        Type__c = 'Vacation',
        StartDate__c = Date.today().addDays(-1),
        EndDate__c = Date.today().addDays(1)
      );
    } catch (DmlException e) {
      System.assert(
        e.getMessage().contains('Start date must be in the future.'),
        'Should contain trigger error message'
      );
    }
    Test.stopTest();

    System.assertEquals(
      0,
      [SELECT COUNT() FROM ApplicationForLeave__c],
      'Application for leave should not be created'
    );
  }

  /**
   * @description: Test end date before start date should fail.
   */
  @isTest
  private static void testEndDateBeforeStartDate() {
    Test.startTest();
    try {
      insert new ApplicationForLeave__c(
        Type__c = 'Vacation',
        StartDate__c = Date.today().addDays(2),
        EndDate__c = Date.today().addDays(1)
      );
    } catch (DmlException e) {
      System.assert(
        e.getMessage().contains('End date can not be before the start date.'),
        'Should contain the trigger error message'
      );
    }
    Test.stopTest();

    System.assertEquals(
      0,
      [SELECT COUNT() FROM ApplicationForLeave__c],
      'Application for leave should not be created'
    );
  }

  /**
   * @description: Test duration longer than the maximum allowed should fail.
   */
  @isTest
  private static void testDurationTooLong() {
    Test.startTest();
    try {
      insert new ApplicationForLeave__c(
        Type__c = 'Vacation',
        StartDate__c = Date.today().addDays(1),
        EndDate__c = Date.today().addDays(30)
      );
    } catch (DmlException e) {
      System.assert(
        e.getMessage()
          .contains('Can not request more than 15 working days in a row.'),
        'Should contain the trigger error message'
      );
    }
    Test.stopTest();

    System.assertEquals(
      0,
      [SELECT COUNT() FROM ApplicationForLeave__c],
      'Application for leave should not be created'
    );
  }

  /**
   * @description: Test duration with insufficient time off balance should fail.
   */
  @isTest
  private static void testDurationInsufficientBalance() {
    User testUser = [
      SELECT Id, LeftOverVacationDay__c
      FROM User
      WHERE Id = :UserInfo.getUserId()
    ];

    testUser.LeftOverVacationDay__c = 10;
    update testUser;

    Test.startTest();
    try {
      insert new ApplicationForLeave__c(
        Type__c = 'Vacation',
        StartDate__c = Date.today().addDays(1),
        EndDate__c = Date.today().addDays(16)
      );
    } catch (DmlException e) {
      System.assert(
        e.getMessage().contains('Insufficient time off balance.'),
        'Should contain the trigger error message'
      );
    }
    Test.stopTest();

    System.assertEquals(
      0,
      [SELECT COUNT() FROM ApplicationForLeave__c],
      'Application for leave should not be created'
    );
  }

  /**
   * @description: Test successful creation of application for leave.
   */
  @isTest
  private static void testSuccessfulCreation() {
    String uniqueUserName = 'test' + DateTime.now().getTime() + '@testorg.com';
    Profile testProfile = [SELECT Id FROM Profile WHERE Name = 'Standard User'];

    User testUser = new User(
      Alias = 'standt',
      LastName = 'TestAFL',
      LocaleSidKey = 'en_US',
      Email = uniqueUserName,
      UserName = uniqueUserName,
      ProfileId = testProfile.Id,
      EmailEncodingKey = 'UTF-8',
      LanguageLocaleKey = 'en_US',
      TimeZoneSidKey = 'America/Los_Angeles'
    );
    insert testUser;

    Test.startTest();
    System.runAs(testUser) {
      insert new ApplicationForLeave__c(
        Type__c = 'Vacation',
        Status__c = 'Approved',
        StartDate__c = Date.today().addDays(1),
        EndDate__c = Date.today().addDays(6)
      );
    }
    Test.stopTest();

    // Refresh user record from DB.
    testUser = [
      SELECT Id, LeftOverVacationDay__c, PreviousLeftOverVacationDay__c
      FROM User
      WHERE Id = :testUser.Id
    ];

    // Get application for leave record from DB.
    ApplicationForLeave__c applicationForLeave = [
      SELECT Duration__c
      FROM ApplicationForLeave__c
      LIMIT 1
    ];

    System.assertEquals(
      testUser.LeftOverVacationDay__c,
      testUser.PreviousLeftOverVacationDay__c - applicationForLeave.duration__c,
      'Current vacation balance should be previous minus duration'
    );

    System.assertEquals(
      1,
      [SELECT COUNT() FROM ApplicationForLeave__c],
      'Application for leave should be created'
    );
  }
}
