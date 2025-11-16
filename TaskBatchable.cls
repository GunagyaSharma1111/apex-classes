/*
    @Name: TaskBatchable
    @Author: Gunagya Sharma

    @Description: Here in this TaskBatchable Class, we will be performimg multiple types of operations 
    related to Task object mainly like use of collections (lists, set, maps) and basically it automatically 
    closes overdue tasks.
    
    @CreatedDate: 11/03/2025
    @LastUpdatedDate: 13/03/2025
*/

global with sharing class TaskBatchable implements  Database.Batchable<sObject>{

    global Integer countOfTasks = 0;

    global Database.QueryLocator start(Database.BatchableContext bc){

        //fetch all task record where status!=Completed and ActivityDate < today
        return Database.getQueryLocator([SELECT Id, Status 
                                         FROM Task 
                                         WHERE Status !='Completed' 
                                         AND  ActivityDate < today]);
    }

    global void execute(Database.BatchableContext bc, List<Task> ListOfTask){
    try{
        //List to store all the tasks that will be updated
        List<Task> tasksToBeUpdated = new List<Task>();

        // Loop to update the task's status to 'Completed'
        for(Task taskRecord : ListOfTask){
            taskRecord.Status = 'Completed';
            countOfTasks++;
            tasksToBeUpdated.add(taskRecord);
        }
        
        update tasksToBeUpdated;
        System.debug(tasksToBeUpdated);

        }catch(Exception e) {
            System.debug('Exception occured: ' + e.getMessage());
        }              
    }

    global void finish(Database.BatchableContext bc){
        System.debug('Success and no of tasks updated are: ' + countOfTasks);
    }      
}


