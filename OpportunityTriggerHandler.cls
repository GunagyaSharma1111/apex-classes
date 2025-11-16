/*
    @Name: OpportunityTriggerHandler
    @Author: Gunagya Sharma

    @Description: Here in this OpportunityTriggerHandler Class, we will be performimg multiple types of operations 
    related to  object like use of collections (lists, set, maps) and basically it handles the submission
    of approval requests for opportunities with an amount greater than 50,000 and it also handles the creation 
    of tasks when an opportunity is moved to "Closed Won" stage and send them a thank-you email.

    @CreatedDate: 10/03/2025
    @LastUpdatedDate: 11/03/2025
*/



public with sharing class OpportunityTriggerHandler {

    /**
    * @description If the opportunity's amount is greater than 50,000, submits an approval request.
    * @return List of new Employee CTC records.
    */
    public static Void handleSubmitApproval(List<Opportunity> newOpportunitiesList) {
    try {
        // Get the current user's Id 
        Id userId = UserInfo.getUserId();
            
        // Looping on each Opportunity record in the newOpportunitiesList
        for(Opportunity opportunityRecord : newOpportunitiesList) {
                
                // Check if the opportunity's amount is greater than 50,000
                if(opportunityRecord.Amount > 50000) {
                    // Create an approval request for the opportunity
                    Approval.ProcessSubmitRequest request = new Approval.ProcessSubmitRequest();
                      
                    request.setComments('Submitting the request for approval.');
                    request.setObjectId(opportunityRecord.Id);
                    request.setSubmitterId(userId);
                    request.setProcessDefinitionNameOrId('Opportunity_Approval_Request');
                    request.setSkipEntryCriteria(true);
                        
                    // Check if the request object was successfully created
                    if (request != null) {
                        Approval.ProcessResult result = Approval.process(request);
                    }
                }
            }
            }catch(Exception e) {
                System.debug('Exception: ' + e.getMessage());
            }
        }
        
    /**
    * @description A task will be created for the opportunity owner to send a thank-you email to the 
       customer when an opportunity is moved to "Closed Won" stage.
    * @return List of new Opportunities and Map of old Opportunities.
    */
    public static void handleCreateTask(List<Opportunity> newOpportunitiesList, Map<Id, Opportunity> oldOpportunitiesMap) {
    try{    
        // List to hold the tasks that will be created
        List<Task> tasks = new List<Task>();
            
        // Loop through each opportunity in newOpportunitiesList
        for (Opportunity opportunityRecord : newOpportunitiesList) {
                
                // Check if the Opportunity's Stage has changed to "Closed Won" from a different stage
                if (opportunityRecord.StageName == 'Closed Won' && oldOpportunitiesMap.get(opportunityRecord.Id).StageName != 'Closed Won') {
                    // Now creating a new task for the opportunity owner
                    Task newTask = new Task(
                        Subject = 'Thank-You Email',
                        Priority = 'Normal',                         
                        Status = 'Not Started',                      
                        OwnerId = opportunityRecord.OwnerId,                       
                        WhatId = opportunityRecord.Id,                             
                        ActivityDate = System.today().addDays(30),  
                        Description = 'Opportunity is Closed Won. Now send a thank-you email to the customer.'
                    );
                        
                    // Add the created task to the list
                    tasks.add(newTask);
                }
            } 
            
            // Insert the tasks if there are any
            if (!tasks.isEmpty()) {
            insert tasks;
            }
        }catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }               
    }       
}