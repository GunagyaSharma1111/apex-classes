@isTest
public with sharing class AccountControllerTest {
        
    @isTest
    static void accountContactTest() {
        // Create a test Account
            Account testAccountRecord = TestDataFactory.createTestAccount('Pramod Kumar', '9384753433', 'www.pramod.com', 'Customer', 'Technology');
            insert testAccountRecord;
            
        // Create and insert multiple test Contacts associated with the Account
        List<Contact> testContactRecords = new List<Contact>();
        for (Integer i = 0; i < 4; i++) {
            testContactRecords.add(TestDataFactory.createTestContact(testAccountRecord.Id, 'Mohan' + i, 'Sharma' + i, '982374373' + i, 'mohan' + i + '@gmail.com'));
        }
        insert testContactRecords;
            
        // Calling the respective test methods to update the Total_Contacts__c field of Account
        Test.startTest();
        AccountContactOpportunityController.updateContactsWithAccounts();
        Test.stopTest();
            
        // Retrieving the updated Account record to check the assertion
        Account updatedAccountRecord = [SELECT Id, Total_Contacts__c 
                                        FROM Account 
                                        WHERE Id = :testAccountRecord.Id];
            
        // Cross-checking the update now to make sure the Account.Total_Contacts__c field is updated correctly
        System.assertEquals(4, updatedAccountRecord.Total_Contacts__c, 'The field of total contacts should be updated correctly.');
    }




    
    @isTest
    static void sumOfOpportunityAmountTest() {
        
        // Create a test Account
        Account testAccount = TestDataFactory.createTestAccount('Zhu Yuan', '9233824723', 'https://test.com', 'Customer', 'Technology');
        insert testAccount;
       
        
        // Create test Opportunities with 'Closed Won' stage
        List<Opportunity> opportunities = new List<Opportunity>();
        Integer[] amounts = new Integer[]{9000, 9000};
        
        for (Integer currentAmount : amounts) {
            Opportunity opportunityRecord = TestDataFactory.createTestOpportunity(testAccount.Id, 'Opportunity ' + currentAmount, 'Closed Won', Date.today());
            opportunityRecord.Amount = currentAmount;
            opportunities.add(opportunityRecord);
        }        
        insert opportunities;
        
        // Calling the respective test methods to update the Total_Revenue__c field of Account
        Test.startTest();
        AccountContactOpportunityController.updateAccounts();
        Test.stopTest();
        
        // Retrieves all updated Account records to check the assertion
        Account updatedAccountRecord = [SELECT Id, Total_Revenue__c 
                                        FROM Account 
                                        WHERE Id = :testAccount.Id 
                                        LIMIT 1];
        
        // Assert that the Total_Revenue__c field is correctly updated
        System.assertEquals(18000, updatedAccountRecord.Total_Revenue__c, 'Total Revenue should be the sum of all Closed Won Opportunities');
        
    }
}



    

   
