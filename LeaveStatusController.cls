public class LeaveStatusController {

    // Declaring lists and variables globally
    public String selectedStatus {get;set;}
    public List<SelectOption> leaveStatus {get;set;}
    public List<Leave__c> employeeLeaves {get;set;}

    public LeaveStatusController(ApexPages.StandardSetController controller) {

        // Get the selected records from the list view
        List<Leave__c> leaveRecord = new List<Leave__c>();
        leaveRecord = controller.getSelected();
       
        // if leaveRecord is not empty then fetch records as per employeeLeaves
        if (leaveRecord != null && !leaveRecord.isEmpty()) {
            employeeLeaves = [SELECT Id, Name, Leave_Status__c, Owner.Email 
                              FROM Leave__c 
                              WHERE Id IN :leaveRecord];
        } else {
            employeeLeaves = new List<Leave__c>();
        }
       
        // Initialize the leave status options as ('value', 'label')
        leaveStatus = new List<SelectOption>();
        leaveStatus.add(new SelectOption('Approved', 'Approved'));
        leaveStatus.add(new SelectOption('Rejected', 'Rejected'));
    }

    // Method to update leave status
    public void updateLeaveStatus() {

        // Ensures that a leave status is selected
        if (String.isBlank(selectedStatus)) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Please select an appropriate leave status.'));
            return;
        }

        // Check if the employeeLeaves list is not empty
        if (employeeLeaves.isEmpty()) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'No leave records is selected.'));
            return;
        }

        // Looping through each selected leave record and updating the status accordingly
        for (Leave__c leave : employeeLeaves) {
            leave.Leave_Status__c = selectedStatus;
        }

        try {
            update employeeLeaves;
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, 'Leave status is updated successfully.'));
        } catch (Exception e) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Error occured while updating the leave status: ' + e.getMessage()));
        }

        // method call to send email and the method is defined below
        sendEmailToOwner();
    }

    // Method to send an email notification to the record owner
    public void sendEmailToOwner() {

        // List to store all emails
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
       
        for (Leave__c leave : employeeLeaves) {
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new String[] {leave.Owner.Email});
            email.setSubject('Update Leave Status');
            email.setPlainTextBody('The leave status for your leave request i.e.' + leave.Name + ' has been updated to ' + selectedStatus + '.');
            emails.add(email);
        }

        try {

            // finally sending email
            Messaging.sendEmail(emails);
        } catch (Exception e) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Error occured while sending the email: ' + e.getMessage()));
        }
    }
}