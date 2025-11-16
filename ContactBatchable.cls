/*
    @Name: ContactBatchable
    @Author: Gunagya Sharma

    @Description: Here in this ContactBatchable Class, we will be performimg multiple types of operations 
    related to Contact object mainly like use of collections (lists, set, maps) and basically updates the 
    Last_Activity_Date__c field on Contact records based on the their most recent completed task.  
    
    @CreatedDate: 11/03/2025
    @LastUpdatedDate: 13/03/2025
*/



global with sharing class ContactBatchable implements Database.Batchable<sObject>{
   
    global Database.QueryLocator start(Database.BatchableContext bc) {

       // Query on Task records to get the most recent completed Task for each Contact record
       List<Task> listOfRecentTasks = [SELECT Id, WhoId, ActivityDate 
                                       FROM Task 
                                       WHERE WhoId != NULL 
                                       AND Status = 'Completed' 
                                       ORDER BY ActivityDate DESC];
       
       // Set to store the Ids of the Contacts for which the most recent Task is already completed                                
       Set<Id> contactIds = new Set<Id>();
       for (Task taskRecord : listOfRecentTasks) {    
           contactIds.add(taskRecord.WhoId);
       }

       return Database.getQueryLocator([SELECT Id FROM Contact 
                                        WHERE Id IN :contactIds]);
   }

   global void execute(Database.BatchableContext bc, List<Contact> contactList) {
    try{
       // List to store all the updated Contact records
       List<Contact> contactsToBeUpdated = new List<Contact>();
   
       // Set to store all the Contact Ids
       Set<Id> contactIds = new Set<Id>();
       
       // Collect all Contact Ids from the batch list
       for (Contact contactRecord : contactList) {
           contactIds.add(contactRecord.Id);
       }
   
       // Map to store the Contact record with the most recent completed Task
       Map<Id, Task> mapOfRecentTasks = new Map<Id, Task>();

       // List to fetch all the tasks associated with the Contact record for the most recent completed task
       List<Task> recentTaskRecordList = [SELECT WhoId, ActivityDate FROM Task 
                                          WHERE WhoId IN :contactIds  
                                          AND Status = 'Completed' 
                                          ORDER BY ActivityDate DESC];

        // Loop to populate the map with the Contact as key and the Task record as value                             
       for (Task recentTask :recentTaskRecordList ) {
           if (!mapOfRecentTasks.containsKey(recentTask.WhoId)) {
               mapOfRecentTasks.put(recentTask.WhoId, recentTask);
           }
       }
   
       // Loop through each Contact to update their Last_Activity_Date__c
       for (Contact contactRecord : contactList) {
           Task recentTask = mapOfRecentTasks.get(contactRecord.Id);
           
           // If there is a completed Task, update the Last_Activity_Date__c field on the Contact
           if (recentTask != null && recentTask.ActivityDate != null) {
               contactRecord.Last_Activity_Date__c = recentTask.ActivityDate;
               contactsToBeUpdated.add(contactRecord);
           }
       }
   
       // Update the Contact records with the most recent ActivityDate
       if (!contactsToBeUpdated.isEmpty()) {
           update contactsToBeUpdated;
       }
   } catch(Exception e) {
         System.debug('Exception occured in this execute method: ' + e.getMessage());
        }
   } 

   // Finish method to log the completion of the batch job
   global void finish(Database.BatchableContext bc) {
       System.debug('Last Activity Date successfully updated.');
   }
}
