/**
 * @description: Trigger for ApplicationForLeave__c custom object.
 *               Contains the business logic for creating a valid application for leave.
 *               As well as the submission of an approval process accordingly.
 */
trigger ApplicationForLeaveTrigger on ApplicationForLeave__c(
  before insert,
  before update,
  before delete,
  after insert,
  after update,
  after delete,
  after undelete
) {
  // In real life wrap this and store the errors in a persistent log object.
  TriggerDispatcher.run(
    new ApplicationForLeaveTriggerHandler(),
    Trigger.operationType
  );
}
