@isTest
public class TimesheetTriggerHandlerTest {

    @testSetup
    static void setupTestData() {
        // Create a test Employee and Timesheet
        Employee__c testEmployee = TestDataFactory.createTestEmployee(
            'John Doe', 'john.doe@example.com', Date.today().addYears(-30), '123 Main St',
            '1234567890', 'Engineering', 'New York', 'Hybrid', Date.today().addYears(-5),
            5, '123456789012', 'ABCDE1234F', 'Active'
        );
        insert testEmployee;

        Time_Sheet__c testTimesheet = new Time_Sheet__c(Employee_Name__c = testEmployee.Id);
        insert testTimesheet;
    }

    @isTest
    static void testProcessBeforeInsertOrUpdate() {
        // Fetch the test employee and timesheet
        Employee__c testEmployee = [SELECT Id 
                                    FROM Employee__c 
                                    WHERE Status__c = 'Acitve' 
                                    LIMIT 1];
        Time_Sheet__c testTimesheet = new Time_Sheet__c(Employee_Name__c = testEmployee.Id);
        
        Test.startTest();
        TimesheetTriggerHandler.processBeforeInsertOrUpdate(new List<Time_Sheet__c>{ testTimesheet });
        Test.stopTest();
        
        // Assert that the Employee_Name__c field is correctly set
        System.assertEquals(testEmployee.Id, testTimesheet.Employee_Name__c, 'Employee name should be assigned correctly.');
    }

    @isTest
    static void testProcessAfterInsertOrUpdate() {
        // Fetch the test employee and their supervisor/manager
        Employee__c testEmployee = [SELECT Id, Supervisor__c, Employee_Manager__c 
                                    FROM Employee__c
                                    WHERE Status__c = 'Active'
                                    LIMIT 1];
        
        // Create and insert a Timesheet record
        Time_Sheet__c testTimesheet = new Time_Sheet__c(Employee_Name__c = testEmployee.Id);
        insert testTimesheet;
        
        List<Time_Sheet__c> timesheetRecords = [SELECT Id FROM Time_Sheet__c WHERE Id = :testTimesheet.Id];
        
        Test.startTest();
        TimesheetTriggerHandler.processAfterInsertOrUpdate(timesheetRecords);
        Test.stopTest();
        
        // Verify that sharing records were created for the Timesheet
        List<Time_Sheet__Share> shareRecords = [SELECT Id FROM Time_Sheet__Share WHERE ParentId = :testTimesheet.Id];
        System.assert(shareRecords.size() > 0, 'Sharing records should be created for the Timesheet.');
    }
}
