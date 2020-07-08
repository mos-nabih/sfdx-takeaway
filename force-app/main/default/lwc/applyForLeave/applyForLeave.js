import { LightningElement, wire } from "lwc";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { getRecord } from "lightning/uiRecordApi";
import USER_ID from "@salesforce/user/Id";
import LEFT_OVER_VACATION_DAY_FIELD from "@salesforce/schema/User.LeftOverVacationDay__c";

/**
 * Class representation of c-apply-for-leave element.
 * @extends LightningElement
 */
export default class ApplyForLeave extends LightningElement {
  leftOverVacationDay;

  /**
   * Wired user to get the LeftOverVacationDay__c field.
   */
  @wire(getRecord, {
    recordId: USER_ID,
    fields: [LEFT_OVER_VACATION_DAY_FIELD]
  })
  wireuser({ error, data }) {
    if (error) {
      // In real life do something useful, perhaps show friendly message to user
      console.log(error);
    } else if (data) {
      this.leftOverVacationDay = data.fields.LeftOverVacationDay__c.value;
    }
  }

  /**
   * Handler when the application for leave form is succussfully submitted.
   * Refreshes the form again after submit.
   * @param event that trigged submit.
   */
  handleSuccess(event) {
    const inputFields = this.template.querySelectorAll("lightning-input-field");

    if (inputFields) {
      inputFields.forEach((field) => {
        field.reset();
      });
    }
    this.dispatchEvent(
      new ShowToastEvent({
        title: "Success",
        message: "Application for leave request is submitted for approval!",
        variant: "success"
      })
    );
  }
}
