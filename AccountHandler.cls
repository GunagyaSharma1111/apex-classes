/*
    @Name: AccountHandler
    @Author: Gunagya Sharma

    @Description: Here in this AccountHandler Class, we will be performimg multiple types of operations 
    related to Account object like exception handling.

    @CreatedDate: 28/02/2025
    @LastUpdatedDate: 28/02/2025
*/


public with sharing class AccountHandler {

    //This method throws an exception when the given Account ID is not found
    public static void accountExceptionHandler(Id recordId) {
        try{
            //Query the Account record based on the given Account ID
            List<Account> accountList = [SELECT Id, Name 
                                         FROM Account 
                                         WHERE Id = :recordId];

            // Iterate through the retrieved accounts (should be at most one due to ID filtering)
            for(Account accountRecord : accountList){
                System.debug('Account found: ' + accountRecord);
            }            
        }
        catch(Exception e){
         // Log an error message if an exception occurs
            System.debug('Exception Occured: ' + e.getMessage());
        }
    }
}