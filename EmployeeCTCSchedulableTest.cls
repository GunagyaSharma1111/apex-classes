@isTest
public with sharing class EmployeeCTCSchedulableTest {
    
    @testSetup
    static void employeeCTCSchedulableTestData() {
        // Create test Monthly Salary Record
        Monthly_Salary__c monthlySalary = TestDataFactory.createTestMonthlySalary('February 2025');
        insert monthlySalary;
        
        // Create test Employees
        Date today = System.today();
        Employee__c employee1 = TestDataFactory.createTestEmployee('Gunagya', today.addYears(-30), today.addYears(-5), 'gunagya@gmail.com', 'Active');
        Employee__c employee2 = TestDataFactory.createTestEmployee('Poorvi', today.addYears(-25), today.addYears(-3), 'poorvi@gmail.com', 'Active');
        Employee__c employee3 = TestDataFactory.createTestEmployee('Satya', today.addYears(-35), today.addYears(-10), 'satya@gmail.com', 'Active');
        insert new List<Employee__c>{employee1, employee2, employee3};

        // Create test Employee CTC records
        Employee_CTC__c ctc1 = TestDataFactory.createTestEmployeeCTC(employee1.Id, 50000, 10000, 5000, 2000, 3000, 2000, 500);
        Employee_CTC__c ctc2 = TestDataFactory.createTestEmployeeCTC(employee2.Id, 40000, 8000, 4000, 1500, 2500, 1800, 500);
        Employee_CTC__c ctc3 = TestDataFactory.createTestEmployeeCTC(employee3.Id, 60000, 12000, 6000, 2500, 3500, 2200, 500);
        insert new List<Employee_CTC__c>{ctc1, ctc2, ctc3};
    }

    @isTest
    static void testEmployeeCTCSchedulable() {
        // Execute the schedulable class
        Test.startTest();

        EmployeeCTCSchedulable schedulable = new EmployeeCTCSchedulable();
        String jobName = 'EmployeeCTCJob';
        String cron = '0 0 0 * * ?';    // Schedule the job for daily execution
        System.schedule(jobName, cron, schedulable);

        Test.stopTest();

        
        // Query Employee Salary records to verify them
        List<Employee_Salary__c> salaries = [SELECT Id, Employee_Name__c, HRA__c, Medical_Allowance__c 
                                             FROM Employee_Salary__c];

        // Ensuring that salaries are generated for everyone
        System.assertEquals(3, salaries.size(), 'Employee salary records should be created for all employees');

        // Ensuring that incorrect salary assignments do not occur
        System.assertNotEquals(0, salaries[0].HRA__c, 'HRA should not be zero');
        System.assertNotEquals(0, salaries[1].Medical_Allowance__c, 'Medical Allowance should not be zero');
    }
}
