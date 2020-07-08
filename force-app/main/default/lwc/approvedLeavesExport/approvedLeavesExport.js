import { LightningElement } from "lwc";
import { NavigationMixin } from "lightning/navigation";

/**
 * Class representation of c-approved-leaves-export element.
 * @extends LightningElement
 */
export default class ApprovedLeavesExport extends NavigationMixin(
  LightningElement
) {
  /**
   * Handler when the export button is clicked.
   * It naviagtes to a visualforce page rendered as pdf..
   */
  navigateToPdfPage() {
    this[NavigationMixin.Navigate]({
      type: "standard__webPage",
      attributes: {
        url: "/apex/YearlyApprovedApplicationsForLeave"
      }
    });
  }
}
