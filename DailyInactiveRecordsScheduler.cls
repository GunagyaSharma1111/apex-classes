public with sharing class DailyInactiveRecordsScheduler implements Schedulable {

    public void execute(SchedulableContext context) {
    try{    
        // Query to count active vs inactive accounts which are created today
        List<AggregateResult> accountStatus = [SELECT Active__c, COUNT(Id) recordCount 
                                               FROM Account 
                                               WHERE CreatedDate = TODAY        
                                               GROUP BY Active__c];

        // Initialize counter variables for active and inactive records
        Integer inactiveCount, activeCount = 0;

        // Looping through the aggregate results
        for (AggregateResult result : accountStatus) {
            String activeStatus = (String) result.get('Active__c'); // This will take the Picklist value
            Integer count = (Integer) result.get('recordCount');  // This will have the count of records
            
            // Checking if the status is 'Yes' or 'No'
            if (activeStatus == 'Yes') {
                activeCount = count;
            } else if (activeStatus == 'No') {
                inactiveCount = count;
            }
        }

        // Logging them for debugging purposes
        System.debug('Active Records: ' + activeCount);
        System.debug('Inactive Records: ' + inactiveCount);

    }catch(Exception e){
        System.debug('Exception occured: ' + e.getMessage());
    }  
}

    // Scheduling the job to run daily
    public static void scheduleJob() {
        String jobName = 'DailyInactiveRecordsJob';
        String cronExpression = '0 0 0 * * ?';      // This will run at midnight every day
        System.schedule(jobName, cronExpression, new DailyInactiveRecordsScheduler());
    }
}
