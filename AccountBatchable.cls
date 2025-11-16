/*
    @Name: AccountBatchable
    @Author: Gunagya Sharma

    @Description: Here in this AccountBatchable Class, we will be performimg multiple types of operations 
    related to Account object mainly like use of collections (lists, set, maps) and basically updates the 
    Rating field on Account records based on the total value of their related Closed-Won Opportunities.
    
    @CreatedDate: 11/03/2025
    @LastUpdatedDate: 13/03/2025
*/



global with sharing class AccountBatchable implements Database.Batchable<sObject>{

    global Database.QueryLocator start(Database.BatchableContext bc){

        // Query to fetch all the Opportities and their related records
         return Database.getQueryLocator([SELECT Id, AccountId, Amount 
                                          FROM Opportunity 
                                          WHERE AccountId != NULL 
                                          AND StageName = 'Closed Won'
                                          LIMIT 100]);
        }   


    global void execute(Database.BatchableContext bc, List<Opportunity> listOfClosedWonOpportunities){
        
        try{
            //Map to store total revenue per Account
            Map<Id, Decimal> accountRevenueMap = new Map<Id, Decimal>();
    
            //Loop to retrieve Opportunities and get the sum of the Amount for each Account
            for (Opportunity opportunityRecord : listOfClosedWonOpportunities) {

                // Check if the Account already exists in the map
                if (accountRevenueMap.containsKey(opportunityRecord.AccountId)) {
                    accountRevenueMap.put(opportunityRecord.AccountId, accountRevenueMap.get(opportunityRecord.AccountId) + opportunityRecord.Amount);
                } else {
                    accountRevenueMap.put(opportunityRecord.AccountId, opportunityRecord.Amount);
                }
             }

            // List to update Account records with the total revenue
            List<Account> accountsToBeUpdated = new List<Account>();
            
            // Loop to check the total revenue of each Account and update the rating based on it
            for(Id accountId : accountRevenueMap.keySet()) {
                Account accountRecord = new Account(Id = accountId);
                accountRecord.Total_Revenue__c = accountRevenueMap.get(accountId);
                if(accountRecord.Total_Revenue__c < 50000){
                    accountRecord.Rating = 'Cold';
                }
                else if(accountRecord.Total_Revenue__c >=50000 && accountRecord.Total_Revenue__c < 100000){
                    accountRecord.Rating = 'Warm';
                }
                else if(accountRecord.Total_Revenue__c > 100000){
                    accountRecord.Rating = 'Hot';
                }
                accountsToBeUpdated.add(accountRecord);
                }

                // Update the Account records
                if (!accountsToBeUpdated.isEmpty()) {
                    Database.update(accountsToBeUpdated);
                }
                
        }catch(Exception e) {
            System.debug('Exception occured in this execute method: ' + e.getMessage());
        }    
    }
    
    global void finish(Database.BatchableContext bc){
        System.debug('Success');
    }

}
