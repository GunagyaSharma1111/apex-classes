@isTest(SeeAllData=false)
public with sharing class EmployeeLeaveSchedulableTest {

    @testSetup
    static void employeeLeaveSchedulableTestData() {

        // Create Employee test records
        Date today = System.today();
        Employee__c employee1 = TestDataFactory.createTestEmployee('Gunagya', today.addYears(-30), today.addYears(-5), 'gunagya@gmail.com', 'Active');
        Employee__c employee2 = TestDataFactory.createTestEmployee('Satya', today.addYears(-25), today.addYears(-3), 'satya@gmail.com', 'Active');
        Employee__c employee3 = TestDataFactory.createTestEmployee('Poorvi', today.addYears(-35), today.addYears(-10), 'poorvi@gmail.com', 'Active');
        
        // Inserting Employee records
        insert new List<Employee__c>{employee1, employee2, employee3};

        // Create Leave Balance test records for the employees
        Leave_Balance__c leaveBalance1 = TestDataFactory.createTestLeaveBalance(employee1.Id, 10); 
        Leave_Balance__c leaveBalance2 = TestDataFactory.createTestLeaveBalance(employee2.Id, 12); 
        Leave_Balance__c leaveBalance3 = TestDataFactory.createTestLeaveBalance(employee3.Id, 15); 
        
        // Inserting Leave Balance records
        insert new List<Leave_Balance__c>{leaveBalance1, leaveBalance2, leaveBalance3};
    }

    @isTest
    static void employeeLeaveSchedulableTest() {

        // Executing this class with startTest and stopTest
        Test.startTest();

        // Create the schedulable instance
        EmployeeLeaveSchedulable schedulable = new EmployeeLeaveSchedulable();
        String jobName = 'EmployeeLeaveJob';

        // Schedule the job for 1st January
        String cron = '0 0 0 1 1 ?'; // Test cron expression for 1st January
        System.schedule(jobName, cron, schedulable);
        
        // Schedule the job for 31st December
        cron = '0 0 0 31 12 ?'; // Test cron expression for 31st December
        System.schedule(jobName, cron, schedulable);

        Test.stopTest();

        // Query to check if the leave balance was updated i.e 5 leaves were assigned for January or not
        List<Leave_Balance__c> leaveBalances = [SELECT Leave_Balance__c 
                                                FROM Leave_Balance__c 
                                                WHERE Employee__r.Status__c = 'Active'];

        // Verifying that 5 leaves have been assigned correctly for January 
        System.assertEquals(15, leaveBalances[0].Leave_Balance__c, 'Expected leave balance to be 15 for employee 1 after 1st Jan');
        System.assertEquals(17, leaveBalances[1].Leave_Balance__c, 'Expected leave balance to be 17 for employee 2 after 1st Jan');
        System.assertEquals(20, leaveBalances[2].Leave_Balance__c, 'Expected leave balance to be 20 for employee 3 after 1st Jan');
        
        // Verifying that leave balance was not incorrectly updated
        System.assertNotEquals(10, leaveBalances[0].Leave_Balance__c, 'Leave balance for employee 1 should have been updated');
        System.assertNotEquals(12, leaveBalances[1].Leave_Balance__c, 'Leave balance for employee 2 should have been updated');
        System.assertNotEquals(15, leaveBalances[2].Leave_Balance__c, 'Leave balance for employee 3 should have been updated');
        
        // Verifying the leave balance carry forward correctly for 31st December 
        System.assertEquals(5, leaveBalances[0].Leave_Balance__c, 'Expected leave balance to be 5 for employee 1 after carry forward');
        System.assertEquals(5, leaveBalances[1].Leave_Balance__c, 'Expected leave balance to be 5 for employee 2 after carry forward');
        System.assertEquals(5, leaveBalances[2].Leave_Balance__c, 'Expected leave balance to be 5 for employee 3 after carry forward');
        
        // Verifying that the leave balance was not incorrectly carried forward
        System.assertNotEquals(10, leaveBalances[0].Leave_Balance__c, 'Leave balance for employee 1 should not remain 10 after carry forward');
        System.assertNotEquals(12, leaveBalances[1].Leave_Balance__c, 'Leave balance for employee 2 should not remain 12 after carry forward');
        System.assertNotEquals(15, leaveBalances[2].Leave_Balance__c, 'Leave balance for employee 3 should not remain 15 after carry forward');
    }
}
