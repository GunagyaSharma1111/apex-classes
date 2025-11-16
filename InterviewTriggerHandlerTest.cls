@isTest
public class InterviewTriggerHandlerTest {
    
    @isTest
    static void testSendInterviewUpdateEmail() {
        // Start the test context
        Test.startTest();

        // Create a test candidate application
        Candidate_Application__c candidate = TestDataFactory.createTestCandidateApplication('Jane Doe', 'janedoe@gmail.com');
        insert candidate;

        // Get the initial email invocation count before inserting the interview
        Integer initialEmailCount = Limits.getEmailInvocations();

        // Create a test interview for the candidate
        Interview__c interview = new Interview__c(
            Candidate__c = candidate.Id,
            Interview_Date__c = Date.today().addDays(3),
            Interview_Status__c = 'Scheduled'
        );
        insert interview;

        // Stop the test context
        Test.stopTest(); 

        // Get the email invocation count after the interview record is inserted
        Integer finalEmailCount = Limits.getEmailInvocations();

        // Assert that at least one email was sent
        System.assert(finalEmailCount > initialEmailCount, 'An email should have been sent when an interview is scheduled.');

    }
}
