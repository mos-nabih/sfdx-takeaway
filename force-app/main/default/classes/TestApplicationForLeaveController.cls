/**
 * @description: Test class for ApplicationForLeaveTriggerHandler.
 */
@isTest
private class TestApplicationForLeaveController {
  /**
   * @description: Test not rejected applications for leave should not be returned.
   */
  @isTest
  private static void testGetNotApprovedApplicationsForLeave() {
    generateApplicationForLeave('Not Approved');

    List<ApplicationForLeave__c> result;

    Test.startTest();
    ApplicationForLeaveController con = new ApplicationForLeaveController();
    result = con.getApplicationsForLeave();
    Test.stopTest();

    System.assertEquals(
      0,
      result.size(),
      'Application for leave should not be returned'
    );
  }

  /**
   * @description: Test approved applications for leave should be returned.
   */
  @isTest
  private static void testGetApprovedApplicationsForLeave() {
    generateApplicationForLeave('Approved');

    List<ApplicationForLeave__c> result;

    Test.startTest();
    ApplicationForLeaveController con = new ApplicationForLeaveController();
    result = con.getApplicationsForLeave();
    Test.stopTest();

    System.assertEquals(
      1,
      result.size(),
      'Application for leave should be returned'
    );
  }

  /**
   * @description: Helper method to generate an ApplicationForLeave__c record.
   * @param: status of the application for leave to be created.
   */
  private static void generateApplicationForLeave(String status) {
    insert new ApplicationForLeave__c(
      Status__c = status,
      Type__c = 'Vacation',
      StartDate__c = Date.today().addDays(1),
      EndDate__c = Date.today().addDays(2)
    );
  }
}
