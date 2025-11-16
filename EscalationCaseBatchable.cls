/*
    @Name: EscalationCaseBatchable
    @Author: Gunagya Sharma

    @Description: Here in this EscalationCaseBatchable Class, we will be performimg multiple types of operations 
    related to Case object mainly like use of collections (lists, set, maps) and basically it automatically 
    closes overdue tasks.
    
    @CreatedDate: 11/03/2025
    @LastUpdatedDate: 13/03/2025
*/

global class EscalationCaseBatchable implements Database.Batchable<SObject> {

    global Database.QueryLocator start(Database.BatchableContext bc) {

        // Query to get all the cases which are Overdue
         return Database.getQueryLocator([SELECT Id, Status, Priority, CreatedDate, Escalation_Time__c 
                                          FROM Case 
                                          WHERE Status != 'Closed']);
     }
     
    global void execute(Database.BatchableContext bc, List<Case> cases) {
    try{
        List<Case> listOfCasesToUpdate = new List<Case>();
        for (Case caseRecords : cases) {
        if (caseRecords.Priority == 'High') {
            caseRecords.Escalation_Time__c = caseRecords.CreatedDate.addHours(4);  
            } else if (caseRecords.Priority == 'Medium') {
                caseRecords.Escalation_Time__c = caseRecords.CreatedDate.addHours(12); 
            } else if (caseRecords.Priority == 'Low') {
                caseRecords.Escalation_Time__c = caseRecords.CreatedDate.addHours(24); 
            }
 
            listOfCasesToUpdate.add(caseRecords);
        }
        //list of cases to update
        if (!listOfCasesToUpdate.isEmpty()) {
            update listOfCasesToUpdate;
        }
    }catch(Exception e){
        System.debug('Exception occured :' + e.getMessage());
    }
} 
    
    global void finish(Database.BatchableContext bc) {
         
        Integer updatedCount = [SELECT COUNT() 
                                FROM Case 
                                WHERE Escalation_Time__c != NULL];
        System.debug('Cases Updated are: ' + updatedCount);
    }
}
