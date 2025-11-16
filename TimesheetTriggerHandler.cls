/*
@Name: TimeSheetTriggerHandler
@Author:Gunagya Sharma

@Description: In TimeSheetTriggerHandler class, we have written all the methods required for the TimeSheetTriggerHandler 
class which is again invoked from the TimeSheetTrigger.

@CreatedDate: 10/03/2025
@LastUpdatedDate: 10/03/2025
*/ 



public class TimesheetTriggerHandler {

    /**
     * @description Updates employee details on Time_Sheet__c records before insert or update and also ensures
     *              that the Employee Name field is correctly populated and they are active as well.
     * timesheetRecords List of new or updated Time_Sheet__c records.
     */
    public static void processBeforeInsertOrUpdate(List<Time_Sheet__c> timesheetRecords) {
        Set<Id> employeeIds = new Set<Id>();

        // Gather Employee IDs associated with Timesheets
        for (Time_Sheet__c timesheet : timesheetRecords) {
            if (timesheet.Employee_Name__c != null) {
                employeeIds.add(timesheet.Employee_Name__c);
            }
        }

        if (!employeeIds.isEmpty()) {
            Map<Id, Employee__c> employeeMap = new Map<Id, Employee__c>(
                [SELECT Id, Name, Supervisor__c, Employee_Manager__c, 
                 Employee_Manager__r.Related_User__c, Supervisor__r.Related_User__c 
                 FROM Employee__c WHERE Id IN :employeeIds AND Status__c = 'Active']
            );

            for (Time_Sheet__c timesheet : timesheetRecords) {
                Employee__c employee = employeeMap.get(timesheet.Employee_Name__c);
                if (employee != null) {
                    // Ensure Employee Name is correctly assigned
                    timesheet.Employee_Name__c = employee.Id;
                }
            }
        }
    }

    /**
     * @description Creates sharing records for Time_Sheet__c after insert or update.
     *              Grantimesheet read access to the Employee's Supervisor and Manager.
     * timesheetRecords List of newly inserted or updated Time_Sheet__c records.
     */
    public static void processAfterInsertOrUpdate(List<Time_Sheet__c> timesheetRecords) {
        Set<Id> employeeIds = new Set<Id>();

        // Collect Employee IDs from Timesheets
        for (Time_Sheet__c timesheet : timesheetRecords) {
            if (timesheet.Employee_Name__c != null) {
                employeeIds.add(timesheet.Employee_Name__c);
            }
        }

        if (!employeeIds.isEmpty()) {
            Map<Id, Employee__c> employeeMap = new Map<Id, Employee__c>(
                [SELECT Id, Name, Supervisor__c, Employee_Manager__c, 
                 Employee_Manager__r.Related_User__c, Supervisor__r.Related_User__c 
                 FROM Employee__c WHERE Id IN :employeeIds AND Status__c = 'Active']
            );

            List<Time_Sheet__Share> shareRecords = new List<Time_Sheet__Share>();

            for (Time_Sheet__c timesheet : timesheetRecords) {
                Time_Sheet__Share shareRecord = New Time_Sheet__Share();
                Employee__c employee = employeeMap.get(timesheet.Employee_Name__c);
                if (employee != null) {
                    // Share with Supervisor
                    if (employee.Supervisor__c != null && employee.Supervisor__r.Related_User__c != null) {
                        shareRecord=(createShareRecord(timesheet.Id, employee.Supervisor__r.Related_User__c));
                    }

                    // Share with Manager
                    if (employee.Employee_Manager__c != null && employee.Employee_Manager__r.Related_User__c != null) {
                        shareRecord=(createShareRecord(timesheet.Id, employee.Employee_Manager__r.Related_User__c));
                    }

                    // Add share record to list
                    if (shareRecord != null) {
                        shareRecords.add(shareRecord);
                    }
                }
            }

            // Insert sharing records if any exist
            if (!shareRecords.isEmpty()) {
                insert shareRecords;
            }
        }
    }

    /**
     * @description Creates a Timesheet Share record
     * @return Time_Sheet__Share
     */
    private static Time_Sheet__Share createShareRecord(Id timesheetId, Id userId) {
        return new Time_Sheet__Share(
            ParentId = timesheetId,
            UserOrGroupId = userId,
            AccessLevel = 'Read',
            RowCause = Schema.Time_Sheet__Share.RowCause.Manual
        );
    }
}
