@isTest(SeeAllData=false)
public with sharing class EmployeeProhibitionSchedulableTest {

    @testSetup
    static void employeeProhibitionSchedulableTestData() {

        // Create Employee records
        Date today = System.today();
        Employee__c employee1 = TestDataFactory.createTestEmployee('Gunagya', today.addYears(-30), today.addYears(-5), 'gunagya@gmail.com', 'Active');
        Employee__c employee2 = TestDataFactory.createTestEmployee('Satya', today.addYears(-25), today.addYears(-3), 'satya@gmail.com', 'Active');
        
        // Setting up supervisors and managers as Employee records
        employee1.Employee_Manager__c = '0051a00000P7J2GA0'; 
        employee1.Supervisor__c = '0051a00000P7J2GA1'; 

        // Insert Employee records
        insert new List<Employee__c>{ employee1, employee2 };
    }

    @isTest
    static void employeeProhibitionSchedulableTest() {

        // Executing this class with startTest and stopTest
        Test.startTest();

        // Schedule the job for execution
        EmployeeProhibitionSchedulable schedulable = new EmployeeProhibitionSchedulable();
        String jobName = 'EmployeeProhibitionJob';
        String cron = '0 0 0 * * ?'; // A test cron expression runs the job on a daily basis
        System.schedule(jobName, cron, schedulable);
        
        Test.stopTest();

        // Asserting for the number of emails which are sent
        Integer emailInvocations = Limits.getEmailInvocations();
        
        // Verifying if emails have been queued for sending or not
        System.assertEquals(2, emailInvocations, 'Expected two emails to be queued');
        System.assertNotEquals(null, emailInvocations, 'Expected emails to be sent');
    }
    
}
