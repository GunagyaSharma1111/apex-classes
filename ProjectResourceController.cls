/*
    @Name: ProjectResourceController
    @Author: Gunagya Sharma

    @Description: Here in this ProjectResourceController Class, we will be performimg multiple types of operations 
    related to Project Resource object like exception handlings, use of collections and use of wrapper classes.

    @CreatedDate: 03/03/2025
    @LastUpdatedDate: 03/03/2025
*/


public with sharing class ProjectResourceController {
    
    // This is a Wrapper class named ProjectResourceWrapper to store the project resource data.
    public class ProjectResourceWrapper {
        public String employeeName {get; set;}    // Stores the name of the employee.
        public String projectName {get; set;}     // Stores the name of the project.
        public Decimal assignedHours {get; set;}  // Stores the assigned hours for the employee on the project.
    }

    // This is a method to fetch and process the project resource data.
    public static List<ProjectResourceWrapper> projectResourceWrapperHandler() {

        // Initializing an empty list to store the project resource wrapper records.
        List<ProjectResourceWrapper> projectResourceWrapperList = new List<ProjectResourceWrapper>();
        
        try {
            // Query to fetch the project resource records where employee is active and their status is 'Active'.
            List<Project_Resource__c> projectResourceList = [SELECT Employee__r.Name, Project__r.Name, Assigned_Hours__c 
                                                             FROM Project_Resource__c 
                                                             WHERE Employee__r.Status__c = 'Active' 
                                                             AND Employee__r.Active__c = TRUE
                                                             ]; 

            // Loop through each project resource record.
            for (Project_Resource__c projectResourceRecord : projectResourceList) {

                // Create a new instance of the ProjectResourceWrapper to store the data.
                ProjectResourceWrapper projectResourceWrapperRecord = new ProjectResourceWrapper();
                
                // Set the employee name from the related Employee record.
                projectResourceWrapperRecord.employeeName = projectResourceRecord.Employee__r.Name;
                
                // Set the project name from the related Project record.
                projectResourceWrapperRecord.projectName = projectResourceRecord.Project__r.Name;
                
                // Set the assigned hours from the Project Resource record.
                projectResourceWrapperRecord.assignedHours = projectResourceRecord.Assigned_Hours__c;
                
                // Add the populated wrapper record to the list.
                projectResourceWrapperList.add(projectResourceWrapperRecord);
                
                // Log to check the data in the wrapper record.
                System.debug(projectResourceWrapperRecord);
            }
        } catch (Exception e) {
            // Catch any exception that occurs and log the error message.
            System.debug('This exception has occurred as ' + e.getMessage());
        }
        
        // Return the populated list of ProjectResourceWrapper records.
        return projectResourceWrapperList;
    }
}
