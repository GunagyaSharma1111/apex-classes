/*
    @Name: EmployeeTriggerHandler
    @Author: Gunagya Sharma

    @Description: Here in this EmployeeTriggerHandler Class, we will be performimg multiple types of operations 
    related to Employee object like:
    1. When an Employee record is created, update the Practice Head based on the Employee department and the 
       Practice Head department. 
    2. Implement a validation rule to restrict selecting a supervisor of a different department. 
    3. Ensure that if the profile is not System Admin, the logic executes; otherwise, no need to execute it.
    4. Also, Prevent the user from selecting a Practice Head of a different department.

    @CreatedDate: 08/03/2025
    @LastUpdatedDate: 09/03/2025
*/



public class EmployeeTriggerHandler {

    /**
     * @description Updates Practice Head, Supervisor, and Manager fields based on department and hierarchy.
     * @return void
     */
    public static void updateEmployeeFields(List<Employee__c> employeeRecords) {

        if (employeeRecords.isEmpty() || isSystemAdmin()) return;

        Set<String> namesOfDepartment = new Set<String>();
        Set<Id> supervisorIds = new Set<Id>();

        // Collecting names of various departments and the supervisor IDs
        for (Employee__c employee : employeeRecords) {
            if (employee.Department__c != null) namesOfDepartment.add(employee.Department__c);
            if (employee.Supervisor__c != null) supervisorIds.add(employee.Supervisor__c);
        }

        // Fetching required data in bulk
        Map<String, Id> mapOfDepartmentToPracticeHead = getPracticeHeads(namesOfDepartment);
        Map<Id, Employee__c> mapOfSupervisorDetails = getSupervisors(supervisorIds);

        // Loop for restricting supervisor selection, assigning Practice Head and Manager based on department
        for (Employee__c employee : employeeRecords) {

            // Restrict Supervisor selection to the same department
            if (employee.Supervisor__c != null && mapOfSupervisorDetails.containsKey(employee.Supervisor__c)) {
                String supervisorDepartment = mapOfSupervisorDetails.get(employee.Supervisor__c).Department__c;
                if (supervisorDepartment != employee.Department__c) {
                    employee.Supervisor__c = null;
                }
            }

            // Assign Practice Head based on the department
            if (employee.Department__c != null && mapOfDepartmentToPracticeHead.containsKey(employee.Department__c)) {
                employee.Practice_Head__c = mapOfDepartmentToPracticeHead.get(employee.Department__c);
            }

            // Assign Manager as Supervisor’s Supervisor according to the given hierarchy
            if (employee.Supervisor__c != null && mapOfSupervisorDetails.containsKey(employee.Supervisor__c)) {
                employee.Employee_Manager__c = mapOfSupervisorDetails.get(employee.Supervisor__c).Supervisor__c;
            }
        }
    }

    /**
     * @description Retrieves Practice Heads mapped to their respective departments.
     * @return Map of department names to Practice Head Ids.
     */
    private static Map<String, Id> getPracticeHeads(Set<String> namesOfDepartment) {
        Map<String, Id> practiceHeadMapping = new Map<String, Id>();

        if (!namesOfDepartment.isEmpty()) {
            List<Employee__c> practiceHeadRecords = [SELECT Id, Department__c, Practice_Head__c 
                                                     FROM Employee__c 
                                                     WHERE Status__c = 'Active' 
                                                     AND Practice_Head__c != NULL 
                                                     AND Department__c 
                                                     IN :namesOfDepartment];
            
            for (Employee__c practiceHead : practiceHeadRecords) {
                practiceHeadMapping.put(practiceHead.Department__c, practiceHead.Practice_Head__c);
            }
        }
        return practiceHeadMapping;
    }

    /**
     * @description Retrieves Supervisor details for validation.
     * @return Map of Supervisor Ids to Employee records.
     */
    private static Map<Id, Employee__c> getSupervisors(Set<Id> supervisorIds) {
        return supervisorIds.isEmpty() ? new Map<Id, Employee__c>() :
            new Map<Id, Employee__c>([SELECT Id, Department__c, Supervisor__c 
                                      FROM Employee__c 
                                      WHERE Status__c = 'Active' 
                                      AND Id IN :supervisorIds]);
    }

    /**
     * @description Checks if the current user is a System Administrator or not.
     * @return Boolean indicating if the user is a System Admin or not.
     */
    private static Boolean isSystemAdmin() {
        Profile currentUserProfile = [SELECT Name 
                                      FROM Profile 
                                      WHERE Id = :UserInfo.getProfileId() 
                                      LIMIT 1];
        return currentUserProfile.Name == 'System Administrator';
    }


    


    /** 
     * @description Calls a Welcome Flow to autolaunch the Welcome email template.
     * @return void
     */
    public static void welcomeFlow(List<Employee__c> newEmployees) {
        for (Employee__c employeeRecord : newEmployees) {
            // Prepare flow input parameters
            Map<String, Object> flowInputs = new Map<String, Object>();
            flowInputs.put('employeeId', employeeRecord.Id); // Ensure variable name matches Flow input

            // Start the Flow using Flow.Interview
            Flow.Interview startInterview = Flow.Interview.createInterview('Welcome_New_Employee_Autolaunch_Flow', flowInputs);
            startInterview.start();
        }
    }
}
