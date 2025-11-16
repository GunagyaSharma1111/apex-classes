/*
    @Name: OpportunityBatchableTest
    @Author: Gunagya Sharma

    @Description: Here in this OpportunityBatchableTest Class, we will be performimg multiple types of operations 
    related to Opportunity object like use of collections (lists, set, maps) and basically helps in providing the
    necessary test data which is going to be used in the OpportunityBatchable Class and at last verifying the 
    functionality of the OpportunityBatchable Class using System.assertEquals() method.

    @CreatedDate: 11/03/2025
    @LastUpdatedDate: 13/03/2025
*/



@isTest
public class OpportunityBatchableTest {
    
    @testSetup
    static void opportunityTestData() {

        // Creating the test account records with the required field values
        List<Account> accounts = new List<Account>();
        accounts.add(TestDataFactory.createTestAccount('Gunagya','7765757578'));
        accounts.add(TestDataFactory.createTestAccount('Poorvi','5566567897'));
        accounts.add(TestDataFactory.createTestAccount('Satya','8795445698'));
        accounts.add(TestDataFactory.createTestAccount('Arun','9878745688'));
        insert accounts;
        
        // List to store the Opportunity records
        List<Opportunity> opportunities = new List<Opportunity>();

        // Creating Opportunity records with different account Ids & StageName
        for (Account accountRecord : accounts) {
            Opportunity opportunityRecord = TestDataFactory.createTestOpportunity(accountRecord.Id, 
                'Test Opportunity' + accountRecord.Id, 'Negotiation/Review', 0.05, Date.today(), 5000);
            opportunities.add(opportunityRecord);
        }
        insert opportunities;
    }
    
    @isTest
    static void opportunityBatchableTestClass() {

        // Executing the batchable class with startTest and stopTest
        Test.startTest();

        OpportunityBatchable batch = new OpportunityBatchable();
        Database.executeBatch(batch, 200);

        Test.stopTest();
        
        // Query to fetch the opportunities with updated discount
        List<Opportunity> updatedOpportunities = [SELECT Discount__c, CloseDate
                                                  FROM Opportunity 
                                                  WHERE StageName = 'Negotiation/Review'];
        
        // Loop to check the following conditions by using asserts
        for (Opportunity opportunityRecord : updatedOpportunities) {
            System.assert(opportunityRecord.Discount__c <= 0.25, 'Discount should not exceed 25%');
            System.assertEquals(Date.today(), opportunityRecord.CloseDate, 'CloseDate should be updated to today');        }
    }
}

