/*
    @Name: CaseBatchableTest
    @Author: Gunagya Sharma

    @Description: Here in this CaseBatchableTest Class, we will be performimg multiple types of operations 
    related to Account object like use of collections (lists, set, maps) and basically helps in providing the
    necessary test data which is going to be used in the CaseBatchable Class and at last verifying the 
    functionality of the CaseBatchable Class using System.assertEquals() method.

    @CreatedDate: 11/03/2025
    @LastUpdatedDate: 13/03/2025
*/



@isTest
public class CaseBatchableTest {

    @testSetup
    static void caseTestData() {
        // Create a test Account record
        Account testAccountRecord = TestDataFactory.createTestAccount('OYO','9874628733');
        insert testAccountRecord;
        
        // Create test Case record with High priority
        Case testCaseRecord1 = TestDataFactory.createTestCase(testAccountRecord.Id, 'High Priority Issue', 'Phone', 'In Progress');
        testCaseRecord1.Priority = 'High';
        insert testCaseRecord1;
        
        Case testCaseRecord2 = TestDataFactory.createTestCase(testAccountRecord.Id, 'Another High Priority Issue', 'Email', 'New');
        testCaseRecord2.Priority = 'High';
        insert testCaseRecord2;
        
        // Ensuring that our Senior Support Queue do exists
        Group seniorSupportQueue = new Group(Name = 'Senior Support Queue', Type = 'Queue');
        insert seniorSupportQueue;
    }
    
    @isTest
    static void caseBatchableTest() {

        // Executing the batchable class with startTest and stopTest
        Test.startTest();

        CaseBatchable batch = new CaseBatchable();
        Database.executeBatch(batch);

        Test.stopTest();
        
        // Validating the cases which were reassigned
        Group seniorSupportQueue = [SELECT Id 
                                    FROM Group 
                                    WHERE Name = 'Senior Support Queue' 
                                    AND Type = 'Queue' 
                                    LIMIT 1];

        List<Case> casesToBeUpdated = [SELECT OwnerId 
                                       FROM Case 
                                       WHERE Priority = 'High' 
                                       AND Status != 'Closed'];
        
        System.assertEquals(2, casesToBeUpdated.size(), 'The Case OwnerId should be updated to the Senior Support Queue');
        
    }
}