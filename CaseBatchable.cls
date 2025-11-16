/*
    @Name: CaseBatchable
    @Author: Gunagya Sharma

    @Description: Here in this CaseBatchable Class, we will be performimg multiple types of operations 
    related to Case object mainly like use of collections (lists, set, maps) and basically it reassigns all 
    high-priority Case records to a Senior Support Queue.
    
    @CreatedDate: 11/03/2025
    @LastUpdatedDate: 13/03/2025
*/

global with sharing class CaseBatchable implements Database.Batchable<sObject>{

    global Integer countOfCases = 0;

    global Database.QueryLocator start(Database.BatchableContext bc){

        //fetch all account linked with opportunity that have closed won stage name.
        return Database.getQueryLocator([SELECT Id, OwnerId 
                                         FROM Case 
                                         WHERE Priority = 'High' 
                                         AND Status != 'Closed']);
    }

    global void execute(Database.BatchableContext bc, List<Case> caseList){
    try{
        // List to hold the case records to be updated
        List<Case> casesToBeUpdated = new List<Case>();

        // Query to fetch the Id of the Senior Support Queue
        Id seniorSupportQueueId= [SELECT Id 
                                  FROM Group 
                                  WHERE Name = 'Senior Support Queue' 
                                  AND Type = 'Queue'].Id;

        // Loop to iterate over the opportunities and assign the cases to Senior Support Queue
        for(Case caseRecord : caseList){
            caseRecord.OwnerId = seniorSupportQueueId;
            countOfCases++; 
            casesToBeUpdated.add(caseRecord);
        }
        
        update casesToBeUpdated;
        System.debug(casesToBeUpdated);

        }catch (Exception e) {
            System.debug('Exception Occured: ' + e.getMessage());
            }              
        }

    global void finish(Database.BatchableContext bc){
        System.debug('Success and no of cases are: ' + countOfCases);
        }
        
}
