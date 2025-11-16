public with sharing class ActiveEmployeeCTCAndLeaveBalance{
    public static void ActiveEmployees(){
        // SOQL query to fetch active employees with their leave balance and related employee records
        List <Employee__c> ctcLbList = [SELECT Id, 
                                   (SELECT Leave_Balance__c FROM Employeee__r), 
                                   (SELECT Id FROM Employee_Name2__r) 
                                   FROM Employee__c 
                                   WHERE Active__c = True AND Status__c = 'Active'];
        // Loop through each Employee__c record and debug its details
        for(Employee__c emp : ctcLbList){
            System.debug(emp);
        }
    }
}