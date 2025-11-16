public with sharing class PolicySharingController {    
    public static void grantPolicyAccessToAllActiveUsers(){
        
        // Querying all active users with specific roles (e.g., HR Director, Account Manager (Finance), Software Engineer, Delivery Head)
        List<User> activeUsers = [
            SELECT Id 
            FROM User 
            WHERE IsActive = TRUE 
            AND UserRole.Name IN ('HR Director', 'Account Manager (Finance)', 'Software Engineer', 'Delivery Head')  // Including specific roles whom to share policies to
        ];
        
        // Querying all policies now
        List<Policies_Guidelines__c> policies = [SELECT Id FROM Policies_Guidelines__c];
        
        // Preparing list to store shared records
        List<Policies_Guidelines__Share> policyShares = new List<Policies_Guidelines__Share>();
        
        // Creating shared records for each policy and active user
        for (Policies_Guidelines__c policy : policies) {
            for (User activeUser : activeUsers) {
                Policies_Guidelines__Share policyShare = new Policies_Guidelines__Share(
                    ParentId = policy.Id,
                    UserOrGroupId = activeUser.Id, // Sharing with each active user
                    AccessLevel = 'Read', // Setting Read access
                    RowCause = Schema.Policies_Guidelines__Share.RowCause.Manual
                );
                policyShares.add(policyShare);
            }
        }
        
        // Inserting shared records if there are any
        if (!policyShares.isEmpty()) {            
            insert policyShares;            
        } else {
            System.debug('No Policy records found.');
        }
    }
}
