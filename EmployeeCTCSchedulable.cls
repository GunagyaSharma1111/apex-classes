/*
    @Name: EmployeeCTCSchedulable
    @Author: Gunagya Sharma

    @Description: Here in this EmployeeCTCSchedulable Class, we will be performimg multiple types of
    operations related to Employee_CTC_c object mainly like use of collections (lists, set, maps) and this class 
    basically generates the Employee Salary record of every employee on the 1st of every month in the Employee 
    Salary Record and also the data will come from the Employee CTC Record and the month name and year should
    come from the Monthly Salary.

    @CreatedDate: 17/03/2025
    @LastUpdatedDate: 17/03/2025
*/



public with sharing class EmployeeCTCSchedulable implements Schedulable {
   
    /**
    * @description: Generates the Employee Salary record of every employee on the 1st of every month in the Employee 
       Salary Record.
    * @return: void
    */
    public void execute(SchedulableContext context) {
    try {    
        // Query to fetch the monthly salary record for the previous month
        List<Monthly_Salary__c> salaryForPreviousMonth = [SELECT Id, Name
                                                          FROM Monthly_Salary__c
                                                          WHERE CreatedDate = LAST_MONTH
                                                          LIMIT 1];
            
        if(salaryForPreviousMonth.isEmpty()){
            return;
        }
        
        // Query to fetch all active employees with their active employeeCTC details
        List<Employee_CTC__c> listOfEmployeeCTC = [SELECT Id, Employee_Name__r.Id, Employee_Name__r.Name,
                                                 Basic_Salary__c, HRA__c, Special_Allowance__c, Travel_Allowance__c,
                                                 Medical_Allowance__c, Internet_Allowance__c, Professional_Tax__c,
                                                 Employee_EPF__c, Employer_EPF__c, ESIC__c, Gross_Salary__c, Total_Deduction__c
                                                 FROM Employee_CTC__c
                                                 WHERE Employee_Name__r.Status__c = 'Active'
                                                 AND Active__c = TRUE];
        
        if (listOfEmployeeCTC.isEmpty()) {
            System.debug('No active employees found.');
            return;
        }
        
        // List to store all employee salary records 
        List<Employee_Salary__c> salaries = new List<Employee_Salary__c>();

        // Loop to create monthly salary records for each active employee CTC record
        for (Employee_CTC__c ctcRecord : listOfEmployeeCTC) {
            Employee_Salary__c salary = new Employee_Salary__c();
            salary.Employee_Name__c = ctcRecord.Employee_Name__r.Id;
            salary.HRA__c = ctcRecord.HRA__c;
            salary.Medical_Allowance__c = ctcRecord.Medical_Allowance__c;
            salary.Internet_Allowance__c = ctcRecord.Internet_Allowance__c;
            salary.Travel_Allowance__c = ctcRecord.Travel_Allowance__c;
            salary.Special_Allowance__c = ctcRecord.Special_Allowance__c;
            salary.Employee_EPF__c = ctcRecord.Employee_EPF__c;
            salary.Employer_EPF__c = ctcRecord.Employer_EPF__c;
            salary.ESIC__c = ctcRecord.ESIC__c;
            salary.Professional_Tax__c = ctcRecord.Professional_Tax__c;
            salaries.add(salary);
        }

        // Insert Employee Salary Records
        if (!salaries.isEmpty()) {
            insert salaries;
        }
    }catch(Exception e) {
        System.debug('Exception occured: ' + e.getMessage());
        }
    } 
}