/*
    @Name: PolicyAcknowledgementController
    @Author: Gunagya Sharma

    @Description: Here in this PolicyAcknowledgementController Class, we will be performimg multiple types of operations 
    related to Policy Acknowledgement object like exception handlings, use of collections and use of wrapper classes.

    @CreatedDate: 04/03/2025
    @LastUpdatedDate: 04/03/2025
*/



public with sharing class PolicyAcknowledgementController {
        
        // This is a wrapper class to hold employee details and their policy acknowledgement data.
        public class PolicyAcknowledgementWrapper {
            public Employee__c employee {get; set;}  // Name of the Employee
            public Policy_Acknowledgement__c policyAcknowledgement {get; set;}  // Name of the Policy Acknowledgement
            public Integer totalNoOfPolicies {get; set;}  // Total number of policies which are there for tracking
        }

        /**
        *description: This method tracks the policy acknowledgement for the current logged-in user.
        * @return: void
        */
        public static void policyAcknowledgementTracker() {
        try{
            // Fetch the current logged-in user
            String currentUserEmail = UserInfo.getUserEmail();
            
            // Query the related Employee record using the email address
            Employee__c currentEmployee = [SELECT Id, Email_Address__c 
                                           FROM Employee__c 
                                           WHERE Email_Address__c = :currentUserEmail 
                                           LIMIT 1];
            
            // Exit if no employee record was found
            if (currentEmployee == null) {
                System.debug('No employee was found for the current user.');
                return;
            }
            
            // Query all the Policies Guidelines records
            List<Policies_Guidelines__c> policies = [SELECT Id 
                                                     FROM Policies_Guidelines__c];

            Integer totalPolicies = policies.size();
            
            // Exit if no policies were found
            if (totalPolicies == 0) {
                return;  
            }
            
            // Query the Policy Acknowledgement record for this employee
            List<Policy_Acknowledgement__c> listOfExistingAcknowledgement = [SELECT Id, Acknowledged_Policies__c, Pending_Policies__c 
                                                                             FROM Policy_Acknowledgement__c 
                                                                             WHERE Employee__c = :currentEmployee.Id 
                                                                             LIMIT 1];
            
            PolicyAcknowledgementWrapper policyAcknowledgeWrapper = new PolicyAcknowledgementWrapper();
            
            // Set the policyAcknowledgeWrapper feilds
            policyAcknowledgeWrapper.employee = currentEmployee;
            policyAcknowledgeWrapper.totalNoOfPolicies = totalPolicies;
            
            // If no acknowledgement record exists, set policyAcknowledgement to null
            if (listOfExistingAcknowledgement.isEmpty()) {
                policyAcknowledgeWrapper.policyAcknowledgement = null;
            } else {
                policyAcknowledgeWrapper.policyAcknowledgement = listOfExistingAcknowledgement[0];
            }
            
            // If no acknowledgement record was found then create a new one and set 1 to acknowledged ones 
            // and -1 to total number of pending policies
            if (policyAcknowledgeWrapper.policyAcknowledgement == null) {
                Policy_Acknowledgement__c freshAcknowledgement = new Policy_Acknowledgement__c(
                Employee__c = policyAcknowledgeWrapper.employee.Id,
                Acknowledged_Policies__c = 1,  
                Pending_Policies__c = policyAcknowledgeWrapper.totalNoOfPolicies - 1 
                );
                insert freshAcknowledgement;
                System.debug('A new Policy Acknowledgement record was created');
            } else {
                // If an acknowledgement record alredy exists then update it
                if (policyAcknowledgeWrapper.policyAcknowledgement.Pending_Policies__c == 0) {
                    return;
                }
                policyAcknowledgeWrapper.policyAcknowledgement.Acknowledged_Policies__c += 1;
                policyAcknowledgeWrapper.policyAcknowledgement.Pending_Policies__c -= 1;
                update policyAcknowledgeWrapper.policyAcknowledgement;
                System.debug('The Policy Acknowledgement record was updated');
            }
        } catch(Exception e) {
            System.debug('Exception occured: ' + e.getMessage());
        }
    }
}
