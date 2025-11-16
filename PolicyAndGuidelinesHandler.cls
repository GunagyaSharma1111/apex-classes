/*
@Name: PolicyAndGuidelinesHandler
@Author:Gunagya Sharma

@Description:This class is responsible for sharing policy guideline records with all active users.
             It retrieves all policy records and active users, then creates sharing records to grant read access.

@CreatedDate: 26/02/2025
@LastUpdatedDate: 26/02/2025
*/ 


public with sharing class PolicyAndGuidelinesHandler {
    
    /**
     * This method retrieves all policies and active users,
     * then creates and stores sharing records to grant read access to these policies.
     */
    public static void sharePolicyRecords() {

        //Get all policies Records.
        List<Policies_Guidelines__c> policies = [SELECT Id , Name , Policy_Type__c, Status__c, Version_Number__c 
                                                 FROM Policies_Guidelines__c];

        // Get All active users.
        List<User> activeUsers = [SELECT Id 
                                  FROM User 
                                  WHERE IsActive = TRUE];

        //List to store shared records of policy.
        List<Policies_Guidelines__Share> policyShares = new List<Policies_Guidelines__Share>();

        //Iterate all active users.
        for (User user : activeUsers) {

            for(Policies_Guidelines__c policy : policies) {
                Policies_Guidelines__Share policyShare = new Policies_Guidelines__Share();
                policyShare.ParentId = policy.Id;
                policyShare.UserOrGroupId = user.Id;
                policyShare.AccessLevel = 'Read';
                policyShare.RowCause = Schema.Policies_Guidelines__Share.RowCause.Manual;
                policyShares.add(policyShare);
            }
        }
    }
}
