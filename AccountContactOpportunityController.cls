/*
    @Name: AccountContactOpportunityController
    @Author: Gunagya Sharma

    @Description: Here in this AccountContactOpportunityController class, we are controlling operations 
    related to Account object majorly. Those operations include updating rating of Account object for 
    specific condtions, creating contact for Account, updating Email addresses of contacts, 
    updating Opportunities and Cases.

    @CreatedDate: 27/02/2025
    @LastUpdatedDate: 28/02/2025
*/



public with sharing class AccountContactOpportunityController {

    // Method to update Account Ratings for Accounts without Contacts and update Email addresses for Contacts
    // that do not have Email addresses.
    
    public static void updateAccountsandContacts() {

        // Initialize Maps to store Account and Contact records by their Id 
        Map<Id, Account> accountsToBeUpdatedMap = new Map<Id, Account>();
        Map<Id, Contact> contactsToBeUpdatedMap = new Map<Id, Contact>();

        // Query Accounts that do not have associated Contacts
        List<Account> accountsWithoutContacts = [
            SELECT Id, Name, Rating 
            FROM Account 
            WHERE Id NOT IN (SELECT AccountId FROM Contact)
        ];

        // Add these Accounts to the map, with their Id as the key, and update the Rating
        for (Account thisAccount : accountsWithoutContacts) {
            thisAccount.Rating = 'Cold'; // Set the Rating to 'Cold' for Accounts with no Contacts
            accountsToBeUpdatedMap.put(thisAccount.Id, thisAccount); // Add Account to Map, using Id as key
        }

        // Query Contacts that are missing an Email address
        List<Contact> contactsWithoutEmail = [
            SELECT Id, Email, AccountId 
            FROM Contact 
            WHERE Email = NULL
        ];

        // Add Contacts to the map, with their Id as the key, and update the Email
        for (Contact thisContact : contactsWithoutEmail) {
            thisContact.Email = 'noemail@company.com'; // Set a placeholder email to allow follow-up
            contactsToBeUpdatedMap.put(thisContact.Id, thisContact); // Add Contact to Map, using Id as key
        }

        // Perform DML operations to update Accounts and Contacts accordingly only if they are populated
        if (!accountsToBeUpdatedMap.isEmpty()) {
            // Perform the update on Accounts with no Contacts to set their Rating to 'Cold'
            update accountsToBeUpdatedMap.values(); 
        }else {
            // If there were no Accounts to update, log a message indicating no records were found
            System.debug('No records were found that needs to be updated'); 
        }

        if (!contactsToBeUpdatedMap.isEmpty()) {
            // Perform the update on Contacts with no Email to set a placeholder email
            update contactsToBeUpdatedMap.values(); 
        }else {
            // If there were no Contacts to update, log a message indicating no records were found
            System.debug('No records were found that needs to be updated');
        }        
    }




    // Method to update the total revenue for each Account based on Closed-Won Opportunities
    public static void updateAccounts() {
    
        // Create a Map to store the total revenue for each Account.
        Map<Id, Decimal> accountRevenueMap = new Map<Id, Decimal>();
    
        // Query all Closed-Won Opportunities and sum the Amount by AccountId.
        List<AggregateResult> opportunityRevenueRecords = [
            SELECT AccountId, SUM(Amount) totalRevenue
            FROM Opportunity
            WHERE StageName = 'Closed Won' 
            GROUP BY AccountId
        ];
    
        // This loop populates the accountRevenueMap with the total revenue for each Account.
        for (AggregateResult result : opportunityRevenueRecords) {
            Id accountId = (Id)result.get('AccountId');  
            Decimal totalRevenue = (Decimal)result.get('totalRevenue');  
            accountRevenueMap.put(accountId, totalRevenue);  
        }
    
        // Query the Account records that need to be updated that have Closed-Won Opportunities.
        List<Account> accountsToUpdate = [
            SELECT Id, Total_Revenue__c  
            FROM Account
            WHERE Id IN :accountRevenueMap.keySet()  // Only select Accounts with a corresponding revenue in the Map
        ];
    
        // Iterate over the Accounts and update the Total Revenue.
        for (Account account : accountsToUpdate) {
            // Retrieve the total revenue from the Map and assign it to the Account field
            if (accountRevenueMap.containsKey(account.Id)) {
                account.Total_Revenue__c = accountRevenueMap.get(account.Id);
            }
        }
    
        // Here we check if the list is not empty before performing the DML operation.
        if(!accountsToUpdate.isEmpty()) {
            update accountsToUpdate;  // Bulk update the Accounts
            System.debug('Total revenue updated for ' + accountsToUpdate.size() + ' Accounts.');
        } else {
            // Log if there are no Accounts to update
            System.debug('No records to update - no Closed-Won Opportunities found.');
        }
    }   
    
    

    
    // Method to update count of associated contacts for each account
    public static void updateContactsWithAccounts(){
         
        // Map to store Account records with their Id
        Map<Id, Account> idToAccountMap = new Map<Id, Account>();

        // List to store account records that need to be updated
        List<Account> updatedAccountsList = new List<Account>();
    
        // List to store account Ids and their associated contact counts
        List<AggregateResult> listOfCountOfAccountWithContact = [
            SELECT AccountId, Count(Id) totalContacts 
            FROM Contact 
            WHERE Account.Name != NULL 
            GROUP BY AccountId 
        ];

         // Retrieve all accounts
         List<Account> allAccountslist = [
            SELECT Id, Name 
            FROM Account 
            ORDER BY Name
        ];

         //  Iterate over the all accounts and put account Ids as keys and Account records as values in map
         for (Account accountRecord : allAccountslist) {
            idToAccountMap.put(accountRecord.Id, accountRecord);
        }

        // Iterate over the aggregate result and update the accounts
        for (AggregateResult countOfAccountContacts : listOfCountOfAccountWithContact) {
            Id accountId = (Id) countOfAccountContacts.get('AccountId');
            Integer totalContactsHere = (Integer) countOfAccountContacts.get('totalContacts');
            
            // Check if the account is in the map and update it
            if (idToAccountMap.containsKey(accountId)) {
                Account updatedAccount = idToAccountMap.get(accountId);
                updatedAccount.Total_Contacts__c = totalContactsHere;
                
                // Add the updated account to the list
                updatedAccountsList.add(updatedAccount);
            }
        }
    
        // Check if updatedAccountsList is empty or not
        if (!updatedAccountsList.isEmpty()) {
            
            // Update the updatedAccountsList
            update updatedAccountsList;
        }
        else{
            System.debug('No account records to be updated');
        }
    }
}
