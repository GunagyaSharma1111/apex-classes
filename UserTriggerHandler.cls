/*
    @Name: UserTriggerHandler
    @Author: Gunagya Sharma

    @Description: Here in this UserTriggerHandler Class, we will be performimg multiple types of operations 
    related to User object like use of collections (lists, set, maps) and basically handling the reassignment
    of Accounts and Opportunities when a User is deactivated.

    @CreatedDate: 10/03/2025
    @LastUpdatedDate: 11/03/2025
*/



public with sharing class UserTriggerHandler {


    /**
     * @description Reassigns Accounts and Opportunities to a User's Manager when the User becomes inactive.
     * @return List of User records being updated.
     * @return Map of old User records with User Id as the key.
     */
    public static void handleDeactivatedUser(List<User> modifiedUsers, Map<Id, User> previousUserData) {
        
        // Mapping between the deactivated User's Id and the corresponding Manager's Id
        Map<Id, Id> userToManagerMapping = new Map<Id, Id>();

        // Query related Employee records for the modified Users outside of loops
        List<Employee__c> relatedEmployees = [SELECT Id, User__c, Employee_Manager__c 
                                              FROM Employee__c 
                                              WHERE User__c 
                                              IN :modifiedUsers
                                              ]; //here we didn't check for Status__C = 'Active' because
                                                 //below we are going to check for inactive records anyways.

        // Determine which Users are deactivated and map them to their Manager's Id
        for (User currentUser : modifiedUsers) {
             
            User originalUser = previousUserData.get(currentUser.Id);

            // Only consider Users who have been deactivated
            if (originalUser.IsActive && !currentUser.IsActive) {
                for (Employee__c employeeRecord : relatedEmployees) {
                    
                    // Check if this Employee's User is deactivated and assign Manager to the mapping
                    if (employeeRecord.User__c == currentUser.Id && employeeRecord.Employee_Manager__c != null) {
                        userToManagerMapping.put(currentUser.Id, employeeRecord.Employee_Manager__c);
                    }
                }
            }
        }

        // If no deactivated users are found, return early
        if (userToManagerMapping.isEmpty()) {
            return;
        }

        // Collect Account and Opportunity Ids to update
        Set<Id> ownerIds = userToManagerMapping.keySet();

        // Query Accounts and Opportunities that need their OwnerId reassigned
        List<Account> accountsToReassign = [SELECT Id, OwnerId 
                                            FROM Account 
                                            WHERE OwnerId 
                                            IN :ownerIds];

        List<Opportunity> opportunitiesToReassign = [SELECT Id, OwnerId 
                                                     FROM Opportunity 
                                                     WHERE OwnerId 
                                                     IN :ownerIds];

        // Reassign the ownership to the corresponding Manager for accounts
        for (Account acc : accountsToReassign) {
            acc.OwnerId = userToManagerMapping.get(acc.OwnerId);
        }

        // Reassign the ownership to the corresponding Manager for opportunities
        for (Opportunity opp : opportunitiesToReassign) {
            opp.OwnerId = userToManagerMapping.get(opp.OwnerId);
        }

        // Perform DML updates for Accounts and Opportunities if any records need updating
        if (!accountsToReassign.isEmpty() || !opportunitiesToReassign.isEmpty()) {
            update accountsToReassign;
            update opportunitiesToReassign;
        }
    }
}
