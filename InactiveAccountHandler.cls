/*
    @Name: InactiveAccountHandler
    @Author: Gunagya Sharma

    @Description: In this class, we basically mark all those accounts as inactive which dont have any pending
    Task, Event or Case and then also create a task for owner to review.
    
    @CreatedDate: 17/03/2025
    @LastUpdatedDate: 17/03/2025
*/


public class InactiveAccountHandler {

    /**
     * @description This method marks all those accounts as inactive which dont have any pending Task, Event 
     * or Case and then also create a task for owner to review.
     * @return void
     */
    public static void inactiveAccounts() {
    try{    
        // Query accounts that have no pending tasks, events, or open cases
        List<Account> accountsToBeUpdated = [SELECT Id, OwnerId FROM Account 
                                             WHERE Id NOT IN (SELECT AccountId FROM Task WHERE Status != 'Completed') 
                                             AND Id NOT IN (SELECT AccountId FROM Event WHERE ActivityDate >= TODAY)
                                             AND Id NOT IN (SELECT AccountId FROM Case WHERE Status != 'Closed')
                                             AND Active__c = TRUE];

        // List to store the task which will be created for owner to review
        List<Task> reviewTask = new List<Task>();

        // Loop to iterate over all those accounts who dont have any Task, Event or Case pending and then 
        // marking them as inactive followed a new task creation for the owner to review
        for(Account accountRecord : accountsToBeUpdated){
            accountRecord.Active__c = 'Yes';    // Marking account as inactive here  
            reviewTask.add(new Task(OwnerId = accountRecord.OwnerId,        // New task for owner to review
                                    Subject = 'Review Inactive Account',
                                    Priority = 'Medium',
                                    Status = 'Open',                         
                                    WhatId = accountRecord.Id));
            }

        // if accountsToBeUpdated is not empty, then update them
        if(!accountsToBeUpdated.isEmpty()) update accountsToBeUpdated;

        // if reviewTask it not empty, then insert it
        if(!reviewTask.isEmpty()) insert reviewTask;

        }catch(Exception e){
            System.debug('Exception occured: ' + e.getMessage());
        } 
    }
}
