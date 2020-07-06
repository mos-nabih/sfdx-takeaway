/**
 * @description: Trigger handler for ApplicationForLeave__c custom object.
 *               Contains the business logic for creating a valid application for leave.
 *               As well as the submission of an approval process accordingly.
 */
public class ApplicationForLeaveTriggerHandler implements ITriggerHandler {
  /**
   * @description: Settings to make the duration logic configurable.
   *               Contains name of business hours and maximum duration of a leave.
   */
  private static ApplicationForLeaveSetting__mdt setting = [
    SELECT Id, BusinessHoursName__c, MaxDurationInDays__c
    FROM ApplicationForLeaveSetting__mdt
    LIMIT 1
  ];

  /**
   * @description: Static initializer to detect test context.
   */
  public static String businessHoursName;
  public static Decimal maxDurationInDays;
  static {
    if (Test.isRunningTest()) {
      businessHoursName = 'Germany';
      maxDurationInDays = 15;
    } else {
      businessHoursName = setting.BusinessHoursName__c;
      maxDurationInDays = setting.MaxDurationInDays__c;
    }
  }

  /**
   * @description: Controls if this trigger is disabled or not.
   */
  public static Boolean triggerDisabled = false;

  /**
   * @description: Makes the trigger control extendable.
   */
  public Boolean isDisabled() {
    // Here we can have a custom metadata types setting to control the tigger.
    return triggerDisabled;
  }

  /**
   * @description: Actions executed before the record is inserted.
   *               Contains field validations to ensure data integrity.
   * @param: list of trigger's newItems.
   */
  public void beforeInsert(List<SObject> newItems) {
    validateDates((List<ApplicationForLeave__c>) newItems);
    validateDuration((List<ApplicationForLeave__c>) newItems);
  }

  /**
   * @description: Actions executed before the record is updated.
   *               Contains field validations to ensure data integrity.
   * @param: map of trigger's newItems.
   * @param: map of trigger's oldItems.
   */
  public void beforeUpdate(
    Map<Id, SObject> newItems,
    Map<Id, SObject> oldItems
  ) {
    validateDates((List<ApplicationForLeave__c>) newItems.values());
    validateDuration((List<ApplicationForLeave__c>) newItems.values());
  }

  /**
   * @description: Actions executed before the record is deleted.
   * @param: map of trigger's oldItems.
   */
  public void beforeDelete(Map<Id, SObject> oldItems) {
  }

  /**
   * @description: Actions executed after the record is inserted.
   *               Contains the submission of an approval process.
   *               Contains the deduction of a user (vacation) balance (perhaps created via API).
   * @param: map of trigger's newItems.
   */
  public void afterInsert(Map<Id, SObject> newItems) {
    submitApprovalProcess((List<ApplicationForLeave__c>) newItems.values());
    deductUserBalance((List<ApplicationForLeave__c>) newItems.values());
  }

  /**
   * @description: Actions executed after the record is updated.
   *               Contains the deduction of a user (vacation) balance.
   * @param: map of trigger's newItems.
   * @param: map of trigger's oldItems.
   */
  public void afterUpdate(
    Map<Id, SObject> newItems,
    Map<Id, SObject> oldItems
  ) {
    deductUserBalance((List<ApplicationForLeave__c>) newItems.values());
  }

  /**
   * @description: Actions executed after the record is deleted.
   * @param: map of trigger's oldItems.
   */
  public void afterDelete(Map<Id, SObject> oldItems) {
  }

  /**
   * @description: Actions executed after the record is undeleted.
   * @param: map of trigger's oldItems.
   */
  public void afterUndelete(Map<Id, SObject> oldItems) {
  }

  /**
   * @description: Ensure the start date is in the future.
   *               And the end date is not before the start date.
   * @param: list of application for leaves.
   */
  private void validateDates(
    List<ApplicationForLeave__c> applicationsForLeave
  ) {
    for (ApplicationForLeave__c applicationForLeave : applicationsForLeave) {
      if (applicationForLeave.StartDate__c <= Date.today()) {
        applicationForLeave.StartDate__c.addError(
          'Start date must be in the future.'
        );
      }

      if (applicationForLeave.EndDate__c < applicationForLeave.startDate__c) {
        applicationForLeave.EndDate__c.addError(
          'End date can not be before the start date.'
        );
      }
    }
  }

  /**
   * @description: Calculate and validate how many working days are being requested.
   *               Store the requested working days duration.
   * @param: list of application for leaves.
   */
  private void validateDuration(
    List<ApplicationForLeave__c> applicationsForLeave
  ) {
    // Get the (vacation) balance of the current user requesting the leave.
    User currentUser = [
      SELECT LeftOverVacationDay__c
      FROM User
      WHERE Id = :UserInfo.getUserId()
      LIMIT 1
    ];

    // Get the business hours for the current setting.
    List<BusinessHours> bizHours = [
      SELECT Id
      FROM BusinessHours
      WHERE Name = :businessHoursName
      LIMIT 1
    ];

    if (bizHours.isEmpty()) {
      // Depending on the real life, either return or raise.
      return;
    }

    for (ApplicationForLeave__c applicationForLeave : applicationsForLeave) {
      // Get the working days duration requested by user in milliSeconds.
      Long milliSeconds = BusinessHours.diff(
        bizHours[0].Id,
        applicationForLeave.StartDate__c.addDays(-1),
        applicationForLeave.EndDate__c.addDays(1)
      );

      // Convert milliseconds to days. (seconds, minutes, hours, days)
      Long daysRequested = milliSeconds / 1000 / 60 / 60 / 24;

      // Make sure the user has sufficient (time off) balance.
      if (currentUser.LeftOverVacationDay__c < daysRequested) {
        applicationForLeave.addError('Insufficient time off balance.');
      }

      // Make sure the user is not requesting more than the maximum allowed days.
      if (daysRequested > maxDurationInDays) {
        applicationForLeave.addError(
          'Can not request more than ' +
          maxDurationInDays +
          ' working days in a row.'
        );
      }

      // Otherwise it is a valid request, store the working days duration.
      applicationForLeave.Duration__c = daysRequested;
    }
  }

  /**
   * @description: Upon an application approval, deducted the user (vacation) balance.
   *               Store the requested working days duration.
   * @param: list of application for leaves.
   */
  private static void deductUserBalance(
    List<ApplicationForLeave__c> applicationsForLeave
  ) {
    // List of users to update.
    List<User> usersToUpdate = new List<User>();

    // Get a mapping for applications for leave and user Ids.
    Map<Id, Id> leaveRequestIdToUserId = new Map<Id, Id>();

    for (ApplicationForLeave__c applicationForLeave : applicationsForLeave) {
      leaveRequestIdToUserId.put(
        applicationForLeave.Id,
        applicationForLeave.CreatedById
      );
    }

    // Get the user records with LeftOverVacationDay__c and PreviousLeftOverVacationDay__c.
    Map<Id, User> users = new Map<Id, User>(
      [
        SELECT LeftOverVacationDay__c, PreviousLeftOverVacationDay__c
        FROM User
        WHERE Id IN :leaveRequestIdToUserId.values()
        LIMIT 1
      ]
    );

    for (ApplicationForLeave__c applicationForLeave : applicationsForLeave) {
      Id userId = leaveRequestIdToUserId.get(applicationForLeave.Id);
      User userRecord = users.get(userId);

      // Check if the application for leave is approved.
      if (applicationForLeave.Status__c == 'Approved') {
        // Track the previous (vacation) balance.
        userRecord.PreviousLeftOverVacationDay__c = userRecord.LeftOverVacationDay__c;

        // Deducted the user balance by the reqeusted leave duration.
        userRecord.LeftOverVacationDay__c -= applicationForLeave.Duration__c;

        // Add the user to be updated.
        usersToUpdate.add(userRecord);
      }
    }

    // Finally update the user records.
    update usersToUpdate;
  }

  /**
   * @description: Submission of an approval process.
   * @param: list of application for leaves.
   */
  private static void submitApprovalProcess(
    List<ApplicationForLeave__c> applicationsForLeave
  ) {
    List<Approval.ProcessSubmitRequest> requests = new List<Approval.ProcessSubmitRequest>();
    Approval.ProcessResult[] processResults = null;

    // Construct the submission requests.
    for (ApplicationForLeave__c applicationForLeave : applicationsForLeave) {
      Approval.ProcessSubmitRequest request = new Approval.ProcessSubmitRequest();
      request.setObjectId(applicationForLeave.Id);
      requests.add(request);
    }

    // Initiate the submissions.
    try {
      processResults = Approval.process(requests, true);
    } catch (System.DmlException e) {
      System.debug('Exception Is ' + e.getMessage());
      // In real life do something useful.
    }
  }
}
