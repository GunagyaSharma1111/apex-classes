/*
    @Name: OpportunityBatchable
    @Author: Gunagya Sharma

    @Description: Here in this OpportunityBatchable Class, we will be performimg multiple types of operations 
    related to Opportunity object mainly like use of collections (lists, set, maps) and basically it automatically
    increases the discount for opportunities stuck in the Negotiation stage for more than 30 days.  
    
    @CreatedDate: 11/03/2025
    @LastUpdatedDate: 13/03/2025
*/



global with sharing class OpportunityBatchable implements Database.Batchable<sObject> {

    // Globally declaring the List to store all emails
    List<String> emails = new List<String>();
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
     
        // Query to fetch all the opportunities which are in Negotiation stage for more than 30 days
        return Database.getQueryLocator([SELECT Id,Name,Account.OwnerId,AccountId,StageName,Discount__c  
                                         FROM Opportunity 
                                         WHERE StageName = 'Negotiation/Review' 
                                         AND LastModifiedDate < LAST_N_DAYS:30
                                         LIMIT 100]);
    }

    global void execute(Database.BatchableContext bc, List<Opportunity> opportunityList) {
    try{   
        //List to store account owner Id:
        List<Id> listOfAccountOwnerId = new List<Id>();
        
        // List to store the opportunities to be updated:
        List<Opportunity> listOfupdatedOpportunities = new List<Opportunity>();

        // Loop to iterate over the opportunities:
        for (Opportunity opportunityRecord : opportunityList) {
            if(opportunityRecord.Discount__c == null){
                opportunityRecord.Discount__c = 0.05;
            }else{
                Decimal updatedDiscount = opportunityRecord.Discount__c * 1.05;
                listOfAccountOwnerId.add(opportunityRecord.Account.OwnerId);
                if (updatedDiscount > 0.25) {
                   updatedDiscount = 0.25;
                }
                opportunityRecord.Discount__c = updatedDiscount;
            }
               opportunityRecord.CloseDate = Date.today();
               listOfupdatedOpportunities.add(opportunityRecord);
        }

        update listOfupdatedOpportunities;

        // Query to fetch the list of those users with their related account owner Id
        List<User> listOfUser = [SELECT Email 
                                 FROM User 
                                 WHERE Id 
                                 IN :listOfAccountOwnerId
                                 AND IsActive = TRUE];

        for(User user: listOfUser){
            emails.add(user.Email);
        }
    }catch(Exception e){
        System.debug('An exception occurred: ' + e.getMessage());
    }
}

    global void finish(Database.BatchableContext bc) {
        sendEmailNotifications(emails);
        System.debug('Success. Opportunities are updated.');
    }

    public void sendEmailNotifications(List<String> emails) {

        // List to store email details
        List<Messaging.SingleEmailMessage> listOfEmailMessages = new List<Messaging.SingleEmailMessage>();
        
        // Loop to fill the list with the email details
        for (String emaildetails : emails) {
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new String[]{emaildetails});
            email.setSubject('Opportunity Discount is increased');
            email.setPlainTextBody('The discount for Opportunity  is increased by 5% (max 25%) because it was in the Negotiation stage for more than 30 days.');
            listOfEmailMessages.add(email);
        }

        if (!listOfEmailMessages.isEmpty()) {
            Messaging.sendEmail(listOfEmailMessages);
        }
    }
}