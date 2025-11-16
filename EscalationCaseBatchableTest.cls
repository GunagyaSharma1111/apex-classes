@isTest
public class EscalationCaseBatchableTest {

    @testSetup
    static void escalationCaseTestData() {

        // Set up the test data
        Account testAccount = TestDataFactory.createTestAccount('Test Account','9283463485');
        insert testAccount;

        // Create and insert High Priority Case
        Case highPriorityCase = TestDataFactory.createTestCase(testAccount.Id, 'High Priority Case', 'Email', 'New', 'High');
        insert highPriorityCase;

        // Create and insert Medium Priority Case
        Case mediumPriorityCase = TestDataFactory.createTestCase(testAccount.Id, 'Medium Priority Case', 'Phone', 'New', 'Medium');
        insert mediumPriorityCase;

        // Create and insert Low Priority Case
        Case lowPriorityCase = TestDataFactory.createTestCase(testAccount.Id, 'Low Priority Case', 'Web', 'New', 'Low');
        insert lowPriorityCase;
    }

    @isTest
    static void escalationCaseBatchableTest() {

        // Executing the batchable class with startTest and stopTest
        Test.startTest();

        EscalationCaseBatchable batch = new EscalationCaseBatchable();
        Database.executeBatch(batch, 200);

        Test.stopTest();

        // List to verify the results according to the criteria set in the batchable class
        List<Case> updatedCases = [SELECT Id, Priority, Escalation_Time__c 
                                   FROM Case 
                                   WHERE Subject 
                                   IN ('High Priority Case', 'Medium Priority Case', 'Low Priority Case')];
        
        for (Case caseRecord : updatedCases) {
            if (caseRecord.Priority == 'High') {
                System.assertEquals(caseRecord.CreatedDate.addHours(4), caseRecord.Escalation_Time__c, 
                'Escalation Time for High priority case is incorrect');
            } else if (caseRecord.Priority == 'Medium') {
                System.assertEquals(caseRecord.CreatedDate.addHours(12), caseRecord.Escalation_Time__c, 
                'Escalation Time for Medium priority case is incorrect');
            } else if (caseRecord.Priority == 'Low') {
                System.assertEquals(caseRecord.CreatedDate.addHours(24), caseRecord.Escalation_Time__c, 
                'Escalation Time for Low priority case is incorrect');
            }
        }

        // Verify that those 3 cases were updated in the Escation Time 
        Integer updatedCount = [SELECT COUNT() 
                                FROM Case 
                                WHERE Escalation_Time__c != NULL];
        System.assertEquals(3, updatedCount, 'There should be 3 cases with updated Escalation Time');
    }
}
