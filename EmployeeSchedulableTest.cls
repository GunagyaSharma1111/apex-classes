@isTest(SeeAllData=false)
public with sharing class EmployeeSchedulableTest {
    
    @testSetup
    static void employeeSchedulableTestData() {

        // Create EmailTemplate records for Birthday and Work Anniversary
        EmailTemplate birthdayEmailTemplate = TestDataFactory.createTestEmailTemplate('Birthday_Email_Template', 'Birthday Email Template', 'Happy Birthday!', 'Dear Member, Happy Birthday!');
        EmailTemplate workAnniversaryEmailTemplate = TestDataFactory.createTestEmailTemplate('Work_Anniversary_Email_Template', 'Work Anniversary Email Template', 'Happy Work Anniversary!', 'Dear Member, Happy Work Anniversary!');
        insert new List<EmailTemplate>{birthdayEmailTemplate, workAnniversaryEmailTemplate};

        // Create Employee records
        Date today = System.today();
        Employee__c employee1 = TestDataFactory.createTestEmployee('Gunagya', today.addYears(-30), today.addYears(-5), 'gunagya@gmail.com', 'Active');
        Employee__c employee2 = TestDataFactory.createTestEmployee('Poorvi', today.addYears(-25), today.addYears(-3), 'poorvi@gmail.com','Active');
        insert new List<Employee__c>{employee1, employee2};
    }

    @isTest
    static void employeeSchedulableTest() {

    // Executing this class with startTest and stopTest
    Test.startTest();

    // Schedule the job for execution
    String jobName = 'EmployeeBirthdayAndAnniversaryJob';
    EmployeeSchedulable schedulable = new EmployeeSchedulable();
    String cron = '0 0 0 * * ?'; // A test cron expression runs the job on daily basis
    System.schedule(jobName, cron, schedulable);
        
    Test.stopTest();

    // Asserting for the no. of emails which are sent
    Integer emailInvocations = Limits.getEmailInvocations();
        
        // Verifying if emails have been queued for sending or not
        System.assertEquals(2, emailInvocations, 'Expected two emails to be queued');
        System.assertNotEquals(null, emailInvocations, 'Expected two emails to be sent');
    }
    
}

