/*
    @Name: TaskBatchableTest
    @Author: Gunagya Sharma

    @Description: Here in this TaskBatchableTest Class, we will be performimg multiple types of operations 
    related to Task object like use of collections (lists, set, maps) and basically helps in providing the
    necessary test data which is going to be used in the TaskBatchable Class and at last verifying the 
    functionality of the TaskBatchable Class using System.assertEquals() method.

    @CreatedDate: 11/03/2025
    @LastUpdatedDate: 13/03/2025
*/



@isTest
public class TaskBatchableTest {

    @testSetup
    static void taskTestData() {
        // Create a Task with a status other than 'Completed' and a Due Date in the past
        Task overdueTask = TestDataFactory.createTestTask(UserInfo.getUserId(),'Overdue Task','High','Not Started',Date.today().addDays(-1));
        insert overdueTask;
    }

    @isTest
    static void taskBatchableTest() {

        // Executing the batchable class with startTest and stopTest
        Test.startTest();
        
        TaskBatchable batch = new TaskBatchable();
        Database.executeBatch(batch);
        
        Test.stopTest();

        // List to store the Tasks to check if the status was updated to 'Completed'
        List<Task> updatedTasks = [SELECT Status 
                                   FROM Task 
                                   WHERE Status = 'Completed'];

        // Assert that one task was updated and its status is 'Completed'
        System.assertEquals(1, updatedTasks.size(), 'A task should be updated');
        System.assertEquals('Completed', updatedTasks[0].Status, 'Status for this task should be Completed');
    }
}
