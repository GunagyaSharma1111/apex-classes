/*
    @Name: TimesheetProjectController
    @Author: Gunagya Sharma

    @Description: Here in this TimesheetProjectController Class, we will be performimg multiple types of operations 
    related to Timesheet and Project objects like calculating the total hours for each project.

    @CreatedDate: 26/02/2025
    @LastUpdatedDate: 26/02/2025
*/


public with sharing class TimesheetProjectController {

    // This method calculates the total hours that is spent on each project.
    public static void timesheetProjectHandler(){

        List<Project__c> projectsToUpdate = new List<Project__c>();    

        // Query to get the total spent hours for each project
        List<AggregateResult> timeSheetList = [SELECT Project__c, SUM(Spent_Hours__c) totalHours 
                                               FROM Time_Sheet__c 
                                               GROUP BY Project__c];

        // Loop through each aggregate result and create a Project__c record with updated total hours
        for(AggregateResult result : timeSheetList){
          Id projectId = (Id)result.get('Project__c');
          Decimal totalHours = (Decimal)result.get('totalHours');
          Project__c project = new Project__c(Id = projectId, Total_Hours__c = totalHours);
          projectsToUpdate.add(project);
          System.debug(project);
        }
        // If there are projects to update, perform this update operation
        if (!projectsToUpdate.isEmpty()) {                      
            update projectsToUpdate;
        }
    }
}