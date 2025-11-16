/*
    @Name: EmployeeCTCTriggerHandler
    @Author: Gunagya Sharma

    @Description: Here in this EmployeeCTCTriggerHandler Class, we will be performimg multiple types of operations 
    related to Account object like use of collections (lists, set, maps) and basically preventing the creation
    or updation of an Employee CTC record, when this happens, Employee's profile is not HR Profile.

    @CreatedDate: 10/03/2025
    @LastUpdatedDate: 11/03/2025
*/



public with sharing class EmployeeCTCTriggerHandler {
    
        /**
        * @description When an Employee's profile is any other profile except HR Profile , it prevents the 
          creation or updation of an Employee CTC record.
        * @return List of new Employee CTC records.
        */
       public static void updateEmployeeCTCFields(List<Employee_CTC__c> newEmployeeCTCRecords) {
            // Map to store UserId and Profile Name
            Map<Id, String> mapOfUserProfile = new Map<Id, String>();

           // List to get All Active Users
           List<User> listOfUsers = [SELECT Id, Profile.Name 
                                     FROM User
                                     WHERE IsActive = true];
   
           // Loop to populate the map with User Id and Profile Name 
           for (User userRecord : listOfUsers) {
               mapOfUserProfile.put(userRecord.Id, userRecord.Profile.Name);
           }
           
           // Looping on employee CTC records
           for(Employee_CTC__c employeeCTCRecord : newEmployeeCTCRecords) {
               Id  currentUserId = UserInfo.getUserId(); 
               if(currentUserId != null  && mapOfUserProfile.containsKey(currentUserId)  && mapOfUserProfile.get(currentUserId) != 'HR Director') {
               employeeCTCRecord.addError('You dont have access to carry out changes on this object.');
               }
           }
       } 
}