/*
    @Name: EmployeeMultipleRecordsController
    @Author: Gunagya Sharma

    @Description: Here in this EmployeeMultipleRecordsController Class, we make this controller class to be
    called by EmployeeMultipleRecordsVFPage which basically adds, deletes or saves multiple employee records.

    @CreatedDate: 23/03/2025
    @LastUpdatedDate: 23/03/2025
*/



public with sharing class EmployeeMultipleRecordsController {

    // This is the wrapper class which holds all the employees which got selected 
    public class multipleEmployeesWrapper{
        public Employee__c employeeRecord {get;set;}
        public Boolean selectedRecords {get;set;}
    }

    // List to store multiple employees of the wrapper
    public List<multipleEmployeesWrapper> listOfEmployees{get;set;}
    
    // Constructor to initiaize the controller 
    public EmployeeMultipleRecordsController(ApexPages.StandardController Controller) {
        listOfEmployees = new List<multipleEmployeesWrapper>();
        newEmployee();
    }
    
    
    /**
    * @description: A new instance of multipleEmployeesWrapper is created and that gets added to listOfEmployees
    * @return: void
    */
    public void newEmployee(){
        multipleEmployeesWrapper wrapper = new multipleEmployeesWrapper();
        wrapper.employeeRecord = new Employee__c();
        wrapper.selectedRecords = false;
        listOfEmployees.add(wrapper);
    }


    /**
    * @description: This method is used to remove the selected employees from the list.
    * @return: void
    */ 
    public void deleteSelectedEmployees(){
        for(Integer i = listOfEmployees.size()-1; i>=0; i--){
            if(listOfEmployees[i].selectedRecords){
                listOfEmployees.remove(i);
            }
        }
    }
    

    /**
    * @description: Populated employee records are inserted and saved to the database.
    * @return: PageReference type which redirects to our Employee__c object list.
    */
    public PageReference insertEmployee() {

        // List to store multiple employee records which are to be inserted.
        List<Employee__c> employeeRecordsToBeInserted = new List<Employee__c>();

        for (multipleEmployeesWrapper employeeToBeAdded : listOfEmployees) {
            if (employeeToBeAdded.employeeRecord.Name != null) {  
                employeeRecordsToBeInserted.add(employeeToBeAdded.employeeRecord);
            }
        }

        if (!employeeRecordsToBeInserted.isEmpty()) {
            insert employeeRecordsToBeInserted;
        }

        // Returns the PageReference of a fixed URL which redirects to the Employee object list view
        // (We can thenafter add ?filterName=All or __Recent or All_Active_Employees etc. to access various list views)
        return new PageReference('/lightning/o/Employee__c/list');       
    }
}