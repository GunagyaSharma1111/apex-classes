/*
    @Name: CPUTimeLimitExceed
    @Author: Gunagya Sharma

    @Description: Here in this CPUTimeLimitExceed Class, we basically create a list of 10000 records and sort it.
    This method is used to check the CPU time limit exceeded exception.

    @CreatedDate: 28/02/2025
    @LastUpdatedDate: 28/02/2025
*/



public with sharing class CPUTimeLimitExceed {

    //This method throws an exception when the CPU time limit is exceeded
    public cPUTimeLimitExceedException() {

    // List to store 10000 records
    List<Integer> myList = new List<Integer>();
        try{
            // Add 10000 records to the list
            for(Integer i=0;i<10000;i++){
                myList.add(i);        
            }

            // Continuously sort the list to consume CPU time
            for(Integer j=0;j<1000;j++){
                myList.sort();
            }
        }
        catch(Exception e){
            // Log an error message and throw an exception
            System.debug('CPU time limit exceeded... ' + e.getMessage());
        }
    }
}