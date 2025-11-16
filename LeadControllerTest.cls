@isTest
public with sharing class LeadControllerTest {

    @isTest
    static void leadDuplicateTest() {
        // Create a test Account 
        Account testAccountRecord = TestDataFactory.createTestAccount('Ramakant Dubey', '9182374562', 'www.dubey.com', 'Customer', 'Technology');
        insert testAccountRecord;

        // Create a test Contact with an email address associated with the test Account
        Contact testContactRecord = TestDataFactory.createTestContact(testAccountRecord.Id, 'John', 'Doe', '9183274626', 'john.doe@gmail.com');
        insert testContactRecord;

        // Create test Leads with duplicate email addresses
        List<Lead> testLeadRecords = new List<Lead>();
        String[] emails = new String[]{'john.doe@gmail.com', 'jane.doe@gmail.com'};
        String[] firstNames = new String[]{'John', 'Jane'};
        String[] lastNames = new String[]{'Doe', 'Doe'};
        String[] companies = new String[]{'ABC Company', 'XYZ Company'};

        for (Integer i = 0; i < emails.size(); i++) {
            Lead testLeadRecord = TestDataFactory.createTestLead(firstNames[i], lastNames[i], 'Open', companies[i]);
            testLeadRecord.Email = emails[i];
            testLeadRecords.add(testLeadRecord);
        }
        insert testLeadRecords;

        // Calling the respective test methods to update the Status of duplicate Lead records
        Test.startTest();
        LeadController.leadHandler();
        Test.stopTest();

        // Loop to check the results
        for (Lead lead : [SELECT Email, Status FROM Lead WHERE Email IN :emails]) {
            if (lead.Email == 'john.doe@gmail.com') {
                System.assertEquals(0, [SELECT COUNT() FROM Lead WHERE Email = 'john.doe@gmail.com']);
            } else if (lead.Email == 'jane.doe@gmail.com') {
                System.assertEquals('Qualified', lead.Status);
            }
        }
    }
}

