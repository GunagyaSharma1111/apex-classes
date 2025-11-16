/*
    @Name: ContactBatchableTest
    @Author: Gunagya Sharma

    @Description: Here in this ContactBatchableTest Class, we will be performimg multiple types of operations 
    related to Contact object like use of collections (lists, set, maps) and basically helps in providing the
    necessary test data which is going to be used in the ContactBatchable Class and at last verifying the 
    functionality of the ContactBatchable Class using System.assertEquals() method.

    @CreatedDate: 11/03/2025
    @LastUpdatedDate: 13/03/2025
*/



@isTest
public class ContactBatchableTest {

    @TestSetup
    static void contactTestData() {
        
        // Create an Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Create Contacts related to the Account
        Contact contact1 = TestDataFactory.createTestContact(testAccount.Id, 'John', 'Doe', '1234567890', 'john.doe@example.com');
        Contact contact2 = TestDataFactory.createTestContact(testAccount.Id, 'Jane', 'Smith', '0987654321', 'jane.smith@example.com');
        insert new List<Contact>{ contact1, contact2 };

        // Create Completed Tasks for each Contact, using UserInfo.getUserId() for the OwnerId
        Task task1 = TestDataFactory.createTestTask(null, 'Follow-up Task 1', 'High', 'Completed', Date.today().addDays(-5));
        task1.WhoId = contact1.Id;
        insert task1;

        Task task2 = TestDataFactory.createTestTask(null, 'Follow-up Task 2', 'High', 'Completed', Date.today().addDays(-2));
        task2.WhoId = contact2.Id;
        insert task2;

        // Create an additional Task for contact1 to ensure the most recent task is selected
        Task task3 = TestDataFactory.createTestTask(null, 'Follow-up Task 3', 'High', 'Completed', Date.today().addDays(-1));
        task3.WhoId = contact1.Id;
        insert task3;
    }

    @isTest
    static void contactBatchableTest() {

        // Executing the batchable class with startTest and stopTest
        Test.startTest();

        ContactBatchable batch = new ContactBatchable();
        Database.executeBatch(batch);
       
        Test.stopTest();

        // Query the Contacts to check if the Last_Activity_Date__c field was updated correctly
        Contact contactJohn = [SELECT Id, Last_Activity_Date__c 
                               FROM Contact 
                               WHERE FirstName = 'John' 
                               AND LastName = 'Doe' LIMIT 1];
        Contact contactJane = [SELECT Id, Last_Activity_Date__c 
                               FROM Contact 
                               WHERE FirstName = 'Jane' 
                               AND LastName = 'Smith' LIMIT 1];

        // Assert the Last_Activity_Date__c for John and Jane directly
        System.assertEquals(Date.today().addDays(-1), contactJohn.Last_Activity_Date__c, 'Last Activity Date for John is incorrect');
        System.assertEquals(Date.today().addDays(-2), contactJane.Last_Activity_Date__c, 'Last Activity Date for Jane is incorrect');
    }
}