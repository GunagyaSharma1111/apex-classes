/*
    @Name: CaseController
    @Author: Gunagya Sharma

    @Description: Here in this CaseController Class, we will be performimg multiple types of operations 
    related to Case object like using collections (lists, sets, maps) and exception handlings.

    @CreatedDate: 02/02/2025
    @LastUpdatedDate: 02/02/2025
*/


public with sharing class CaseController {

    // This method is to delete all the case records of Last N Days
    public static void caseRecordsHandler() {
        try{
        // This is a list which stores cases which were created in last 30 days
        List<Case> listOfCasesOfLast30Day = [SELECT ID, CaseNumber
                                             FROM CASE 
                                             WHERE CreatedDate = LAST_N_DAYS:30];
        
        // Checks if this list of case 'listOfCasesOfLast30Day' is empty or not
        if(!listOfCasesOfLast30Day.isEmpty()){            
            // delete all the case records of last 30 days
            delete listOfCasesOfLast30Day;
            }
        }
        catch(Exception e){
            // Log an error message if an exception occurs
            System.debug('Error Occured: ' + e.getMessage());
        } 
    }
}