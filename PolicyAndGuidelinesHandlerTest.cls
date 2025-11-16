/*
@Name: PolicyAndGuidelinesHandlerTest
@Author:Gunagya Sharma

@Description: PolicyAndGuidlinesHandlerTest tests the sharePolicyRecords method in the 
PolicyAndGuidelinesHandler class. It sets up sample policies and active users to validate the sharing logic.

@CreatedDate: 26/02/2025
@LastUpdatedDate: 26/02/2025
*/ 


@isTest
public class PolicyAndGuidlinesHandlerTest {

    @testSetup
    static void setupData() {
        // Create Policies (you can create multiple policies here)
        Policies_Guidelines__c policy1 = TestDataFactory.createPolicy('Policy 1', ' HR', 'Published', 1);
        Policies_Guidelines__c policy2 = TestDataFactory.createPolicy('Policy 2', ' HR', 'Published', 2);

       // Create Users (you can create multiple active users here)
       // User user1 = TestDataFactory.createUser('John', 'Doe', 'john.doe@example.com');
       // User user2 = TestDataFactory.createUser('Jane', 'Smith', 'jane.smith@example.com');
    }

    @isTest
    static void testSharePolicyRecords() {
        // Retrieve the policies and active users
        List<Policies_Guidelines_c> policies = [SELECT Id 
                                                FROM Policies_Guidelines_c];
        List<User> activeUsers = [SELECT Id 
                                  FROM User 
                                  WHERE IsActive = TRUE];

        // Call the method to test
        Test.startTest();
        PolicyAndGuidelinesHandler.sharePolicyRecords();
        Test.stopTest();
    }
}
