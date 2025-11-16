/*
    @Name: LeaveController
    @Author: Gunagya Sharma

    @Description: Here in this Leaveontroller Class, we will be performimg multiple types of operations 
    related to Leave object like operating on sharing leave records and exception handlings and to send
    email notifications to the employees whenever a new leave request is created.   

    @CreatedDate: 26/02/2025
    @LastUpdatedDate: 09/03/2025
*/



public with sharing class LeaveController {
    public static void leaveShareRecords() {

        // Fetching active employees based on their respective supervisors and managers from the Employee__c object
        List<Employee__c> activeEmployees = [SELECT Id, Email_Address__c, Supervisor__c, Supervisor__r.Email_Address__c,
                                             Employee_Manager__c, Employee_Manager__r.Email_Address__c
                                             FROM Employee__c
                                             WHERE Status__c = 'Active'];

        /* Declaring a set of employee emails to prepare a list of users whose email addresses needs to be
           shared with the leave records */
        Set<String> EmailsOfManagerAndSupervisor = new Set<String>();

        /* Looping through each employee record to prepare a set of emails of users whose leave records 
           needs to be shared with their respective employees */
        for(Employee__c employeeRecord : activeEmployees){
            if(employeeRecord.Employee_Manager__c != NULL){
                EmailsOfManagerAndSupervisor.add(employeeRecord.Employee_Manager__r.Email_Address__c);
            }
            if(employeeRecord.Supervisor__c != NULL){
                EmailsOfManagerAndSupervisor.add(employeeRecord.Supervisor__r.Email_Address__c);
            }
            
        }

        // Retrieving users with the email addresses that needs to be shared with the leave records 
        List<User> listOfUsers = [SELECT Id, Email 
                                  FROM User 
                                  WHERE Email 
                                  IN :EmailsOfManagerAndSupervisor];

        // Declaring a Map of email to user IDs which is to be used for record sharing later
        Map<String, Id> mapOfEmailToUserId = new Map<String, Id>();
 
        // Iterating over the user list and populating the map now
        for(User currentUser : listOfUsers){
            mapOfEmailToUserId.put(currentUser.Email, currentUser.Id);
        }

        // Maping employee IDs to their respective manager and supervisor user IDs 
        Map<Id, Set<Id>> employeeToManagersAndSupervisorsMap = new Map<Id, Set<Id>>();

        //  Iterating over the employee records to map the managers and supervisors to their respective employees
        for(Employee__c currentEmployee : activeEmployees) {
            Set<Id> IdsOfManagerAndSupervisor = new Set<Id>();
            if(currentEmployee.Supervisor__c != null && 
               mapOfEmailToUserId.containsKey(currentEmployee.Supervisor__r.Email_Address__c)){
                IdsOfManagerAndSupervisor.add(mapOfEmailToUserId.get(currentEmployee.Supervisor__r.Email_Address__c));
            }
            if(currentEmployee.Employee_Manager__c != null && 
               mapOfEmailToUserId.containsKey(currentEmployee.Employee_Manager__r.Email_Address__c)) {
                IdsOfManagerAndSupervisor.add(mapOfEmailToUserId.get(currentEmployee.Employee_Manager__r.Email_Address__c));
            }
            employeeToManagersAndSupervisorsMap.put(currentEmployee.Id, IdsOfManagerAndSupervisor);
        }

        /* List of leave records of the  employees whose leave records needs to be shared with their 
        respective managers and supervisors */
        List<Leave__c> leaveRequests = [SELECT Id, Employee__c  
                                        FROM Leave__c 
                                        WHERE Leave_Status__c 
                                        IN ('Approved', 'Pending') 
                                        AND Employee__c 
                                        IN :employeeToManagersAndSupervisorsMap.keySet()];

        // Checking if leaveRequests list is empty or not 
        if(leaveRequests.isEmpty()){
            System.debug('No leaves to share ...');
            return;
        }

        // Declaring a list of leave sharing records 
        List<Leave__Share> leaveSharingRecords = new List<Leave__Share>();

        // Iterating through leave records and sharing them with their respective managers and supervisors
        for(Leave__c leave : leaveRequests){
            Set<Id> usersToShareWith = employeeToManagersAndSupervisorsMap.get(leave.Employee__c);
            for(Id userId : usersToShareWith){
                Leave__Share leaveShare = new Leave__Share();
                leaveShare.ParentId = leave.Id;
                leaveShare.UserOrGroupId = userId;
                leaveShare.AccessLevel = 'Read';
                leaveShare.RowCause = Schema.Leave__Share.RowCause.Manual;
                leaveSharingRecords.add(leaveShare);
            }
        }

        // If sharing records exists, insert them
        if(!leaveSharingRecords.isEmpty()){
            insert leaveSharingRecords;
        }else{
                System.debug('No records to share ...');
        }

    }



    //This method attempts to update the LastModifiedDate or CreatedDate on Leave object. It throws an
    //exception when failed to do so.
    public static void updateDateException(){
    
    // Query to fetch all the Leave records.
    List<Leave__c> listOfLeave = [SELECT Id, LastModifiedDate, CreatedDate 
                                  FROM Leave__c];
    
    // List to update the Leave records.
    List<Leave__c>  listOfLeaveToUpdate = new List<Leave__c>();

    // Loop for each Leave record to update it.
    try{
        for(Leave__c leaveRecord : listOfLeave){
            if(leaveRecord.LastModifiedDate != null || leaveRecord.CreatedDate != null){
                System.debug('LastModifiedDate or CreatedDate of a record cant be worked upon');
                }
            else{
                //leaveRecord.LastModifiedDate = System.now(); 
                //leaveRecord.CreatedDate = System.now();
                listOfLeaveToUpdate.add(leaveRecord);
                }   
            }
        }
        catch(Exception e){
            System.debug('Error occured while updating Leave records' + e.getMessage());
        }

        // Update Leave record if list is not empty.
        if(!listOfLeaveToUpdate.isEmpty()){
            try{
                update listOfLeaveToUpdate;
            }
            catch(Exception e){
                System.debug('Error occured while updating Leave records' + e.getMessage());
            }
        }
    }



    //This method is used to check record retrieval. Generates exception if no record found.
    public static void checkRecordRetrievalException(Id recordId){
        try{
            // Query for fetching Leave record.
            Leave__c leaveRecords = [SELECT Id, Name
                                     FROM Leave__c
                                     WHERE Id = :recordId];
        }
        catch(Exception e){
            // Log an error message if an exception occurs.
            System.debug('No Records Found ...');
        }
    }



    // This method is used to generate "Too Many SOQL Queries: 101" Exception
    public static void generateTooManySOQLQueriesException(){

        // List to update the Leave records.
        List<Leave__C> listOfLeave = new List<Leave__C>();

        try{
        // Use a SOQL for loop to create records
        for(Integer i = 0; i<=101; i++){
            // Fetching Leave records 
            Leave__c leaveRecords = [SELECT Id, Name FROM Leave__c LIMIT 1];
            listOfLeave.add(leaveRecords);
        }
        }
        catch(Exception e){
            // Log an error message if an exception occurs
            System.debug('Too Many SOQL Queries: 101' + e.getMessage());
        }
    }




    // This method is used to send an email notification to both the Employee's Supervisor and Manager 
    // whenever an Employee submits a new leave request.

        /**
         * Handles the following logic after Leave__c records are inserted.
         * Fetches employee details, retrieves the email template, and sends notifications.
         */
        public static void handleAfterInsertion(List<Leave__c> listOfLeaveRecords) {
            if (listOfLeaveRecords.isEmpty()) return;
    
            try {
                // Collect unique Employee IDs from Leave records
                Set<Id> setOfEmployeeIds = new Set<Id>();
                for (Leave__c leaveRecord : listOfLeaveRecords) {
                    if (leaveRecord.Employee__c != null) {
                        setOfEmployeeIds.add(leaveRecord.Employee__c);
                    }
                }
    
                // Query Employee records to get Supervisor and Manager email addresses
                Map<Id, Employee__c> mapOfEmployeeDetails = new Map<Id, Employee__c>(
                    [SELECT Id, Supervisor__r.Email_Address__c, Employee_Manager__r.Email_Address__c 
                     FROM Employee__c 
                     WHERE Id IN :setOfEmployeeIds AND Status__c = 'Active']
                );
    
                // Retrieve the Email Template ID from the Email Template
                String emailTemplateId = getEmailTemplateId();
                if (emailTemplateId == null) {
                    System.debug('No valid email template found.');
                    return;
                }
    
                // Process emails and send notifications
                sendEmails(listOfLeaveRecords, mapOfEmployeeDetails, emailTemplateId);
    
            } catch (Exception e) {
                System.debug('Error occured: ' + e.getMessage());
            }
        }
    
        /**
         * Retrieves the Email Template ID for the Leave Request Notification.
         * Returns null if no template is found.
         */
        private static String getEmailTemplateId() {
            EmailTemplate emailTemplateRecord = [
                SELECT Id FROM EmailTemplate 
                WHERE DeveloperName = 'Employee_Leave_Request_Email_Template' 
                LIMIT 1
            ];
            return emailTemplateRecord != null ? emailTemplateRecord.Id : null;
        }
    
        /**
         * Sends leave request notification emails to Supervisors and Managers.
         */
        private static void sendEmails(List<Leave__c> listOfLeaveRecords, 
                                       Map<Id, Employee__c> mapOfEmployeeDetails, 
                                       String emailTemplateId) {
            List<Messaging.SingleEmailMessage> listOfEmailMessages = new List<Messaging.SingleEmailMessage>();
            Id currentUserId = UserInfo.getUserId();
    
            // Iterate over each Leave record and send emails to Supervisors & Managers
            for (Leave__c leaveRecord : listOfLeaveRecords) {
                Employee__c employeeDetails = mapOfEmployeeDetails.get(leaveRecord.Employee__c);
                if (employeeDetails == null) continue;
    
                // Send email to Supervisor
                if (employeeDetails.Supervisor__r?.Email_Address__c != null) {
                    listOfEmailMessages.add(createEmail(emailTemplateId, leaveRecord.Id, 
                                                        employeeDetails.Supervisor__r.Email_Address__c, 
                                                        currentUserId));
                }
    
                // Send email to Manager
                if (employeeDetails.Employee_Manager__r?.Email_Address__c != null) {
                    listOfEmailMessages.add(createEmail(emailTemplateId, leaveRecord.Id, 
                                                        employeeDetails.Employee_Manager__r.Email_Address__c, 
                                                        currentUserId));
                }
            }
    
            // Send emails if there are any messages in the list
            if (!listOfEmailMessages.isEmpty()) {
                Messaging.sendEmail(listOfEmailMessages);
            }
        }
    
        /**
         * Creates a Single Email Message using the specified email template.
         */
        private static Messaging.SingleEmailMessage createEmail(String emailTemplateId, 
                                                                Id leaveRecordId, 
                                                                String recipientEmail, 
                                                                Id currentUserId) {
            Messaging.SingleEmailMessage emailMessage = new Messaging.SingleEmailMessage();
            emailMessage.setTemplateId(emailTemplateId);
            emailMessage.setWhatId(leaveRecordId);
    
            // Render the email template to ensure merge fields populate correctly
            Messaging.SingleEmailMessage renderedEmail = Messaging.renderStoredEmailTemplate(emailTemplateId, 
                                                                                             currentUserId, 
                                                                                             leaveRecordId);
            emailMessage.setSubject(renderedEmail.getSubject());
            emailMessage.setPlainTextBody(renderedEmail.getPlainTextBody());
            emailMessage.setToAddresses(new String[] { recipientEmail });
    
            return emailMessage;
        }
    }
    
    