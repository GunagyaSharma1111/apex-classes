@isTest
public with sharing class ContactsControllerTest {
    @isTest
    static void contactsInsertionTest() {
        // Create a test account
        Account testAccountRecord = TestDataFactory.createTestAccount('Shrishti Chauhan', '9834275643', 'www.shrishti.com', 'Customer', 'Technology');
        insert testAccountRecord;

        // List to store all the test contacts 
        List<Contact> testContactRecords = new List<Contact>();

        // Creating multiple test contacts with unique emails
        for (Integer i = 1; i <= 4; i++) {
            testContactRecords.add(TestDataFactory.createTestContact(testAccountRecord.Id, 'Rohan' + i, 'Sharma' + i, '987654321' + i, 'rohan' + i + '@gmail.com'));
        }

        // Insert initial contact records
        insert testContactRecords;

        // Creating duplicate contacts 
        List<Contact> duplicateContactRecords = new List<Contact>();

        // Creating multiple test contacts with duplicate emails
        for (Integer i = 1; i <= 4; i++) {
            duplicateContactRecords.add(TestDataFactory.createTestContact(testAccountRecord.Id, 'Duplicate' + i, 'Sharma' + i, '987654321' + i, 'rohan' + i + '@gmail.com'));
        }

        // Call the ContactHandler method to insert contacts
        Test.startTest();
        ContactsController.contactHandler(duplicateContactRecords);
        Test.stopTest();

        // Verify that no new duplicate records were inserted
        Integer countOfContact = [SELECT COUNT() 
                                  FROM Contact 
                                  WHERE AccountId = :testAccountRecord.Id];
        System.assertEquals(4, countOfContact, 'No duplicate contacts should be inserted.');
    }
}

