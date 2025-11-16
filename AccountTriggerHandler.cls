/*
    @Name: AccountTriggerHandler
    @Author: Gunagya Sharma

    @Description: Here in this AccountTriggerHandler Class, we will be performimg multiple types of operations 
    related to Account object like use of collections (lists, set, maps) and basically preventing deactivation
    of an Account if there is at least one open Opportunity, when this happens, the Account is updated.

    @CreatedDate: 10/03/2025
    @LastUpdatedDate: 11/03/2025
*/



public with sharing class AccountTriggerHandler {

        /**
        * @description When an Account is updated, it prevents deactivating an Account if there is at least
          one open Opportunity i.e. which is not closed lost or closed won.
        * @return List of new Accounts, Map of old Accounts
        */
        public static void beforeUpdate(List<Account> newAccounts, Map<Id, Account> oldAccounts) {
            try {
                // Set to store AccountIds of Accounts with open Opportunities
                Set<Id> accountIdSet = new Set<Id>();

                // Query all open Opportunities 
                List<Opportunity> listOfOpportunities = [SELECT Id, AccountId 
                                                         FROM Opportunity 
                                                         WHERE StageName 
                                                         NOT IN ('Closed Won', 'Closed Lost')];

                for (Opportunity opportunityRecord : listOfOpportunities) {
                    if (opportunityRecord.AccountId != null) {
                        accountIdSet.add(opportunityRecord.AccountId);
                    }
                }
    
                // Loop to check if any of them are deactivated with an open Opportunity
                for (Account accountRecord : newAccounts) {

                    // Checking if it's active status has changed or not
                    Account oldAccount = oldAccounts.get(accountRecord.Id);
    
                    // Check if the account has an open opportunity and is deactivated 
                    // And if the Active__c = FALSE
                    if (accountIdSet.contains(accountRecord.Id) && accountRecord.Active__c == 'FALSE' && oldAccount.Active__c != 'FALSE') {
                        accountRecord.addError('Account can\'t be deactivated if there is atleast one open opportunity.');
                    }
                }
            } catch (Exception e) {
                // Log exception if any error occurs during execution
                System.debug('Exception occurred in beforeUpdate: ' + e.getMessage());
            }
        } 
    
}