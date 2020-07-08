/**
 * @description: Visualforce page controller.
 *               Gets a list of approved leaves for a certain user per in the current year.
 */
public with sharing class ApplicationForLeaveController {
  /**
   * @description: Property to store a list of approved applications for leave.
   */
  List<ApplicationForLeave__c> applicationsForLeave;

  /**
   * @description: Get approved applications for this year.
   */
  public List<ApplicationForLeave__c> getApplicationsForLeave() {
    if (applicationsForLeave == null)
      // Get only approved applications for the user current this year,
      // and sort them by latest start date.
      applicationsForLeave = [
        SELECT Type__c, Duration__c, StartDate__c, EndDate__c
        FROM ApplicationForLeave__c
        WHERE
          CreatedById = :UserInfo.getUserId()
          AND CreatedDate = THIS_YEAR
          AND Status__c = 'Approved'
        ORDER BY StartDate__c DESC
      ];
    return applicationsForLeave;
  }
}
