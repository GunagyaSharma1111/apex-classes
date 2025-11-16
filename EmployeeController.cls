/*
    @Name: EmployeeController
    @Author: Gunagya Sharma

    @Description: Here in this EmployeeController Class, we will be performimg multiple types of operations 
    related to Employee object like exception handlings, use of collections(lists, sets ans maps) and use
    of wrapper classes.

    @CreatedDate: 28/02/2025
    @LastUpdatedDate: 03/03/2025
*/


public with sharing class EmployeeController{

    // This is a custom exception class TheEmployeeIsNotFoundException which extends to Exception class
    public class TheEmployeeIsNotFoundException extends Exception{}



   //This method deactivates the employee record and then it deactivates the related User record but if 
   //the User record does not exist, then throws an exception
    public static void employeeUserHandler(Id employeeId) {
        try {
            // Fetching Employee records 
            Employee__c employeeRecord = [SELECT Id, Status__c, Active__c, Related_User__c 
                               FROM Employee__c 
                               WHERE Id = :employeeId];
    
            // Updating Employee record fields
            employeeRecord.Status__c = 'Inactive';
            employeeRecord.Active__c = false;
            update employeeRecord;
    
            // Now Fetching the related User record
            if (employeeRecord.Related_User__c != null) {
                User user = [SELECT Id, IsActive FROM User WHERE Id = :employeeRecord.Related_User__c];
    
                // Attempt to deactivate the User
                user.IsActive = false;
                update user;  // This will fail if the user is an admin or has restrictions
            }
        } catch (DmlException e) {  
            // Log an error message if an exception occurs
            System.debug('Failed to deactivate User. Reason: ' + e.getMessage());
        } catch (QueryException qe) {
            // Log an error message if an exception occurs
            System.debug('Employee record not found. Reason: ' + qe.getMessage());
        }
    }




    //This method checks whether the employee which is to be inserted has all required fields
    //filled or not. If not, it throws an exception.
    public static void employeeExceptionHandler(List<Employee__c> employeeRecordInputs) {
        try{
            // List of employee records which have all required fields
            List<Employee__c> employeeList = new List<Employee__c>();

            // Iterate through the list of employee records which are being inserted and check if the
            // employee has all required fields
            for(Employee__c employeeRecord : employeeRecordInputs){
                employeeList.add(employeeRecord);
            }
        }
        catch(Exception e){
            // Log an error message if an exception occurs
            System.debug('Required fields missing' + e.getMessage());
        }
    }


        

    // This method retrieves employee records. If it fails to retrieve any records, it throws an exception
    public static void employeeRecordsHandler(String employeeId){
        try{
            // Query to store list of employee whose id is equal to given employee id 
            List<Employee__c> employeeRecord = [SELECT Id, Name 
                                                FROM Employee__c 
                                                WHERE Id = :employeeId];
                
            if(employeeRecord.isEmpty()){
                // throw the custom exception when employee record is not found
                throw new TheEmployeeIsNotFoundException('Employee is not found therefor this exception');
            }
        }
        catch(TheEmployeeIsNotFoundException e){                
            // Log an error message if an exception occurs
            System.debug('Exception Occured: ' + e.getMessage());
        }
    }


   
    
    // This is a Wrapper class named EmployeeWrapper to store the employee data.
    public class EmployeeWrapper {
        public String employeeName {get; set;}          // Employee name from Employee__c object.        
        public String employeePracticehead {get; set;}  // Practice head for the employee.
        public String employeeDesignation {get; set;}   // Designation of the employee.
        public String employeeDepartment {get; set;}    // Department of the employee.
    }

    // This is a method to fetch and process the employee data.
    public static List<EmployeeWrapper> employeeWrapperHandler(String practicehead, String designation, String department) {
       
        // List to hold wrapped employee records.
        List<EmployeeWrapper> employeeWrapperList = new List<EmployeeWrapper>();
    
        try {
            // Query to retrieve employees based on input criteria.
            List<Employee__c> employeeList = [SELECT Name, Practice_Head__c, Designation__c, Department__c
                                              FROM Employee__c 
                                              WHERE Practice_Head__c = :practicehead 
                                              AND Designation__c = :designation 
                                              AND Department__c = :department
                                              ];
    
            // Loop through each employee record.
            for (Employee__c employeeRecord : employeeList) {

                // Create a new wrapper to store employee data.
                EmployeeWrapper employeeWrapperRecord = new EmployeeWrapper();
    
                // Check if employee matches the filtering conditions.
                if ((practicehead != NULL && designation == NULL && department == NULL)
                    || (practicehead == NULL && designation != NULL && department == NULL)
                    || (practicehead == NULL && designation == NULL && department != NULL)
                    || (practicehead != NULL && designation != NULL && department == NULL)
                    || (practicehead == NULL && designation != NULL && department != NULL)
                    || (practicehead != NULL && designation == NULL && department != NULL)
                    || (practicehead != NULL && designation != NULL && department != NULL)) {
    
                    // Populate wrapper with employee details.
                    employeeWrapperRecord.employeeName = employeeRecord.Name;
    
                    // Assign practice head from the employee record.
                    employeeWrapperRecord.employeePracticehead = employeeRecord.Practice_Head__c;
    
                    // Assign designation from the employee record.
                    employeeWrapperRecord.employeeDesignation = employeeRecord.Designation__c;
    
                    // Assign department from the employee record.
                    employeeWrapperRecord.employeeDepartment = employeeRecord.Department__c;
    
                    // Add the populated wrapper to the list.
                    employeeWrapperList.add(employeeWrapperRecord);
    
                    // Log to check the data in the wrapper record.
                    System.debug(employeeWrapperList);
                }
            }
        } catch (Exception e) {
            // Log any exceptions that occur.
            System.debug('Exception Occurred: ' + e.getMessage());
        }
    
        // Return the populated employee wrapper list.
        return employeeWrapperList;
    }




    // This is a Wrapper class to hold employee name and their corresponding icon for the event.
    public class BirthdayWorkAnniversaryWrapper{
        public String employeeName {get; set;}  // Stores the name of the employee.
        public String relatedIcon {get; set;}   // Stores the related icon for the particular event.
    }

    // This is a method to check the birthdays and work anniversaries of the employees
    // and return a list of wrapper class records.
    public static List<BirthdayWorkAnniversaryWrapper> birthdayWorkAnniversary(){
        Date ifToday = Date.today();
        
        // Fetching static resource for Birthday icon
        StaticResource birthdayResource = [SELECT Body, Name 
                                           FROM StaticResource 
                                           WHERE Name = 'Birthday']; 
        String birthdayRecord = birthdayResource.Body.toString();  // Convert the icon to String

        // Fetching static resource for Work Anniversary icon
        StaticResource workAnniversaryResource = [SELECT Body, Name 
                                                  FROM StaticResource 
                                                  WHERE Name = 'WorkAnniversary' 
                                                  LIMIT 1];
        String workAnniversaryRecord = workAnniversaryResource.Body.toString();  // Convert the icon to String

        // Query all the employees from the Employee__c object 
        List<Employee__c> listOfEmployees = [SELECT Name, Date_of_Birth__c, Joining_Date__c
                                             FROM Employee__c];

         // List to store the employee names and corresponding icons
        List<BirthdayWorkAnniversaryWrapper> birthdayAnniversaryWrapperRecord = new List<BirthdayWorkAnniversaryWrapper>();

        try{
            // Loop for employee records that checks the birthdays and work anniversaries.
            for(Employee__c employeeRecord : listOfEmployees){
                BirthdayWorkAnniversaryWrapper employeeWrapperRecord = new BirthdayWorkAnniversaryWrapper();
                if (employeeRecord.Date_of_Birth__c != null && employeeRecord.Date_of_Birth__c == ifToday){
                    employeeWrapperRecord.employeeName = employeeRecord.Name;
                    employeeWrapperRecord.relatedIcon = birthdayRecord; // Set birthday icon (from static resource)
                }
                else if (employeeRecord.Joining_Date__c != null && employeeRecord.Joining_Date__c == ifToday){
                    employeeWrapperRecord.employeeName = employeeRecord.Name;
                    employeeWrapperRecord.relatedIcon = workAnniversaryRecord; // Set work anniversary icon (from static resource)
                }
                birthdayAnniversaryWrapperRecord.add(employeeWrapperRecord);
            }
            // Log to check the data in the wrapper record.
            System.debug(birthdayAnniversaryWrapperRecord);
        }catch(Exception e){
            // Log any exceptions that occur.
            System.debug('Exception occured: ' + e.getMessage());
        }

        // Return the populated list of birthdayAnniversaryWrapperRecord records.
        return birthdayAnniversaryWrapperRecord;
    }




// This is a wrapper class to hold the leave balance and the total number of approved leaves of the employee.    
public class EmployeeLeaveWrapper {
    public String employeeName {get; set;}
    public Decimal employeeLeaveBalance {get; set;} // Corrected name (camelCase)
    public Integer totalNoOfLeaveApproved {get; set;}
}

// This is a method to fetch and process the leave-related data for every employee. 
public static List<EmployeeLeaveWrapper> employeeLeaveWrapperHandler() {

    // List to hold the leave records of the employee.
    List<EmployeeLeaveWrapper> employeeLeaveWrapperRecord = new List<EmployeeLeaveWrapper>();

    // Map to store the count of leave records by each employee ID
    Map<Id, Integer> approvedLeaveMap = new Map<Id, Integer>();

    try {
        // Query to fetch all the leave balance records for every employee
        List<Leave_Balance__c> fetchLeaveBalanceRecords = [SELECT Employee__c, Employee__r.Name, Leave_Balance__c 
                                                            FROM Leave_Balance__c];

        // Query to count the total number of approved leaves for every employee
        List<AggregateResult> countOfLeaveRecords = [SELECT Employee__c, COUNT(Id) totalNoOfApprovedLeaves
                                                      FROM Leave__c
                                                      WHERE Leave_Status__c = 'Approved'
                                                      GROUP BY Employee__c];

        // Loop to populate the map with the approved count of leaves for each employee.
        for (AggregateResult theResult : countOfLeaveRecords) {
            Id employeeId = (Id) theResult.get('Employee__c');
            Integer totalNoOfApprovedLeaves = (Integer) theResult.get('totalNoOfApprovedLeaves');
            approvedLeaveMap.put(employeeId, totalNoOfApprovedLeaves);
        }

        // Loop to populate the leave balance and the count of approved leaves 
        for (Leave_Balance__c leaveBalanceRecord : fetchLeaveBalanceRecords) {
            EmployeeLeaveWrapper wrapperOfEmployee = new EmployeeLeaveWrapper(); // Corrected variable name
            Id employeeId = leaveBalanceRecord.Employee__c;
            wrapperOfEmployee.employeeName = leaveBalanceRecord.Employee__r.Name;
            wrapperOfEmployee.employeeLeaveBalance = leaveBalanceRecord.Leave_Balance__c; // Corrected variable name
            wrapperOfEmployee.totalNoOfLeaveApproved = approvedLeaveMap.containsKey(employeeId) ? approvedLeaveMap.get(employeeId) : 0;
            employeeLeaveWrapperRecord.add(wrapperOfEmployee); // Corrected list addition
        }
    } catch (Exception e) {
        // Log any exceptions that occur.
        System.debug('Exception occurred: ' + e.getMessage());
    }

    // Return the populated list of employeeLeaveWrapperRecord records.
    return employeeLeaveWrapperRecord;
}





// This is a wrapper class instance to hold employee payslip details
public EmployeePayslipWrapper employeeWrapper {get; set;}

// This is a wrapper class to hold employee details and leave balance
public class EmployeePayslipWrapper {
    public Employee__c employee {get; set;}     // Employee record details
    public Leave_Balance__c leaveBalance {get; set;}      // Employee leave balance
}

// Constructor to initialize the controller and fetch employee details
public EmployeeController() {
    fetchEmployeeDetails(); // Fetch employee details when the controller is initialized
}

/**
* @description: This method fetches employee details and their leave balance.
* @return: void
*/
public void fetchEmployeeDetails() {
    
    // Query to fetch the employee's personal details and leave balance
    Employee__c employeeFields = [SELECT Id, Name, Email_Address__c, Primary_Contact_No__c, 
                                  Secondary_Contact_Number__c, Emergency_Contact_Number__c, Gender__c, 
                                  Address__c, Correspondence_Address__c, Work_Email__c, 
                                  Total_Experience_In_years__c, Techmatrix_Experience_In_years__c, 
                                  Department__c, Designation__c, Work_Mode__c, Work_Location__c, 
                                  Supervisor__r.Name, Employee_Manager__r.Name, Practice_Head__r.Name,
                                  (SELECT Leave_Balance__c FROM Employeee__r LIMIT 1)
                                  FROM Employee__c 
                                  WHERE Related_User__c = :UserInfo.getUserID() 
                                  AND Status__c = 'Active' 
                                  LIMIT 1];

    // Initialize the wrapper class and assign fetched employee details
    employeeWrapper = new EmployeePayslipWrapper();
    employeeWrapper.employee = employeeFields;

    // Assign the leave balance from the fetched employee data
    employeeWrapper.leaveBalance = employeeFields.Employeee__r[0];

    if(!employeeFields.Employeee__r.isEmpty()){
        employeeWrapper.leaveBalance=employeeFields.Employeee__r[0];
        }
    }
}




