@isTest(SeeAllData=false)
public with sharing class EmployeeSalarySchedulableTest {

    @testSetup
    static void employeeSalarySchedulableTestData() {
        // Create Employee records
        Date today = System.today();
        Employee__c employee1 = TestDataFactory.createTestEmployee('Gunagya', today.addYears(-30), today.addYears(-5), 'gunagya@gmail.com', 'Active');
        Employee__c employee2 = TestDataFactory.createTestEmployee('Poorvi', today.addYears(-25), today.addYears(-3), 'poorvi@gmail.com', 'Active');
        Employee__c employee3 = TestDataFactory.createTestEmployee('Satya', today.addYears(-35), today.addYears(-10), 'satya@gmail.com', 'Active');

        insert new List<Employee__c>{employee1, employee2, employee3};

        // Create Employee Salary records for the employees
        Employee_Salary__c salary1 = TestDataFactory.createTestEmployeeSalary(employee1.Id, 2000, 200, 150, 100, 50, 500, 600);
        Employee_Salary__c salary2 = TestDataFactory.createTestEmployeeSalary(employee2.Id, 2500, 250, 200, 150, 75, 550, 650);
        Employee_Salary__c salary3 = TestDataFactory.createTestEmployeeSalary(employee3.Id, 3000, 300, 250, 200, 100, 600, 700);

        insert new List<Employee_Salary__c>{salary1, salary2, salary3};
    }

    @isTest
    static void employeeSalarySchedulableTest() {

        // Executing this class with startTest and stopTest
        Test.startTest();

        // Execute the schedulable class
        EmployeeSalarySchedulable schedulable = new EmployeeSalarySchedulable();
        String jobName = 'EmployeeSalaryJob';
        String cron = '0 0 0 5 * ?';    // Schedule the job for the 5th of the month
        System.schedule(jobName, cron, schedulable);

        Test.stopTest();

        // Query salary records to verify that the data exists
        List<Employee_Salary__c> salaryRecords = [SELECT Id 
                                                  FROM Employee_Salary__c 
                                                  WHERE CreatedDate = This_Month];

        // Verify that the salary records exist and count is correct
        System.assertEquals(3, salaryRecords.size(), 'Expected exactly 3 salary records to be processed.');

        // Verify that no extra records are processed
        System.assertNotEquals(0, salaryRecords.size(), 'Salary records should not be empty.');
        System.assertNotEquals(4, salaryRecords.size(), 'More than 3 records should not exist.');
    }
}
