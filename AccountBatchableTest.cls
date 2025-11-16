/*
    @Name: AccountBatchableTest
    @Author: Gunagya Sharma

    @Description: Here in this AccountBatchableTest Class, we will be performimg multiple types of operations 
    related to Account object like use of collections (lists, set, maps) and basically helps in providing the
    necessary test data which is going to be used in the AccountBatchable Class and at last verifying the 
    functionality of the AccountBatchable Class using System.assertEquals() method.

    @CreatedDate: 11/03/2025
    @LastUpdatedDate: 13/03/2025
*/



@isTest
public with sharing class AccountBatchableTest {
    
    @TestSetup
    static void accountOpportunityTestData(){

        Date closeDate = date.today() + 5;
        
        // Creating account record
        Account account1  = TestDataFactory.createTestAccount('Gunagya','1234567890');
        Account account2  = TestDataFactory.createTestAccount('Satya','1125532553');
        Account account3  = TestDataFactory.createTestAccount('Poorvi','8712347623');

        // List to store test account records and insert them
        List<Account> accountsToBeInserted = new List<Account>{account1, account2, account3};
        insert accountsToBeInserted;

        // Creating account record
        Opportunity opportunity1 = TestDataFactory.createTestOpportunity(account1.Id,'Lenskart','Closed Won',closeDate,95000);
        Opportunity opportunity2 = TestDataFactory.createTestOpportunity(account2.Id,'Ola','Closed Won',closeDate,150000);
        Opportunity opportunity3 = TestDataFactory.createTestOpportunity(account3.Id,'Bangur','Closed Won',closeDate,17000);
        
        
        // List to store test opportunity records
        List<Opportunity> opportunitiesToBeInserted = new List<Opportunity>{opportunity1, opportunity2, opportunity3};
        insert opportunitiesToBeInserted;
    }
    
    @isTest
    static void accountOpportunityBatchableTest(){
        
        // Executing the batchable class with startTest and stopTest
        Test.startTest();

        AccountBatchable batch = new AccountBatchable();
        Database.executeBatch(batch, 200); 
        
        Test.stopTest(); 

        // Query the accounts to verify the changes to the Rating field based on total amount
        Account updatedAccount1 = [SELECT Id, Total_Revenue__c, Rating FROM Account WHERE Name = 'Gunagya' LIMIT 1];
        Account updatedAccount2 = [SELECT Id, Total_Revenue__c, Rating FROM Account WHERE Name = 'Satya' LIMIT 1];
        Account updatedAccount3 = [SELECT Id, Total_Revenue__c, Rating FROM Account WHERE Name = 'Poorvi' LIMIT 1];
        
        // Assertions to verify the functionality of the batchable class
        System.assertEquals('Warm', updatedAccount1.Rating, 'The rating for Account1 should be Warm');
        System.assertEquals('Hot', updatedAccount2.Rating, 'The rating for Account2 should be Hot');
        System.assertEquals('Cold', updatedAccount3.Rating, 'The rating for Account3 should be Cold');
        
    }
    
}
