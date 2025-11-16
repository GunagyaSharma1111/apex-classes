@isTest(SeeAllData=false)
public with sharing class InactiveAccountHandlerTest {
    @testSetup
    static void inactiveAccountTestData(){
        // Creating test account records
        Account account1 = TestDataFactory.createTestAccount('Gunagya', '1234567890', 'Yes');
        Account account2 = TestDataFactory.createTestAccount('Satya', '1125532553', 'Yes');
        Account account3 = TestDataFactory.createTestAccount('Poorvi', '8712347623', 'Yes');

        // List to store and insert test accounts
        List<Account> accountsToBeInserted = new List<Account>{account1, account2, account3};
        insert accountsToBeInserted;

        // Creating the related Task, Event and Case records
        Task task1 = TestDataFactory.createTestTask(UserInfo.getUserId(), 'Test task', 'Medium', 'Not Started', account1.Id);
        Event event1 = TestDataFactory.createTestEvent(UserInfo.getUserId(), System.today().addDays(1), System.today().addDays(1), account1.Id);
        Case case1 = TestDataFactory.createTestCase(account1.Id, 'New', 'Phone');

        insert new List<SObject>{task1, event1, case1};
    }

    @isTest
    static void inactiveAccountsTest() {

        // Executing this class with startTest and stopTest
        Test.startTest();

        InactiveAccountHandler.inactiveAccounts();

        Test.stopTest();

        // Fetch updated accounts to check their status
        List<Account> updatedAccounts = [SELECT Id, Active__c 
                                         FROM Account 
                                         WHERE Name = 'Satya' 
                                         OR Name = 'Poorvi'];
        
        // Loop to verify that the desired accounts should be inactive                                 
        for (Account accountRecord : updatedAccounts) {
            System.assertEquals(false, accountRecord.Active__c, 'Account should be marked inactive.');
        }

        // Verify that review tasks are created
        List<Task> reviewTasks = [SELECT Id FROM Task WHERE Subject = 'Review Inactive Account'];
        System.assertNotEquals(0, reviewTasks.size(), 'A review task should be created.');
    }
}