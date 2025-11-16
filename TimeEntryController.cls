/*
@Name: TimeEntryController
@Author: Gunagya Sharma

@Description: Here in this TimeEntryController Class, we will be performimg multiple types of operations 
related to Time Entry object like exception handlings, use of collections and use of wrapper classes.

@CreatedDate: 03/03/2025
@LastUpdatedDate: 03/03/2025
*/



public with sharing class TimeEntryController {

// This is a Wrapper class named TimeEntryWrapper to store Time Entry details
public class TimeEntryWrapper{
public String name {get;set;}   // Name of the time entry
public String inTime {get;set;} // In time of the entry, formatted as a string
}

// This is a method to handle the Time Entry records and wrap them for return
public static List<TimeEntryWrapper> timeEntryWrapperHandler() {

// List to store the wrapped time entry records
List<TimeEntryWrapper> timeEntryList = new List<TimeEntryWrapper>();

try {
    // Query to retrieve Time Entry records with Name and In_Time__c fields
    List<Time_Entry__c> timeEntry = [SELECT Name, In_Time__c 
                                        FROM Time_Entry__c];

    // Loop through each Time Entry record
    for (Time_Entry__c timeEntryRecord : timeEntry) {

        // Create a new wrapper for each time entry
        TimeEntryWrapper timeEntryWrapperRecord = new TimeEntryWrapper();
        
        // Format the In_Time__c field to a string with the correct date format (dd MM yyyy)
        String correctDateFormat = timeEntryRecord.In_Time__c.format('dd MM yyyy');
        System.debug(correctDateFormat);

        // Populate the name and in time of the record
        timeEntryWrapperRecord.name = timeEntryRecord.Name;

        // Add the formatted time entry to the wrapper list
        timeEntryWrapperRecord.inTime = correctDateFormat;

        // Add the wrapper record to the list
        timeEntryList.add(timeEntryWrapperRecord);
    }
} catch(Exception e) {
    // Log any exceptions that occur during the process
    System.debug('The following exception has occurred: ' + e.getMessage());
}

// Return the list of wrapped time entry records
return timeEntryList;
}










// This is a VFPage question which uses a VFPage to upload a CSV file and insert a time entry record

// Declaring lists and variables globally
public Blob uploadedFile {get;set;}
public String fileName {get;set;}
public List<Time_Entry__c> insertedRecords {get;set;}

public TimeEntryController() {
    insertedRecords = new List<Time_Entry__c>();
}

public PageReference processFile() {

    // checking if the uploaded file is null?
    if (uploadedFile == null) {
        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Error: No file uploaded.'));
        return null;
    }

    // checking for the filename or it's extension is csv or not
    if (fileName == null || !fileName.endsWith('.csv')) {
        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Error: Please upload a CSV file.'));
        return null;
    }

    try {
        String fileContent = uploadedFile.toString();
        List<String> lines = fileContent.split('[\r\n]+');

        // file size should be appropriate
        if (lines.size() < 2) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Error: File contains no data.'));
            return null;
        }

        // Map to store Employee Name mapping to their Employee IDs
        Map<String, Id> employeeMap = new Map<String, Id>();

        // Query to fetch the employee records
        List<Employee__c> listOfEmployees = [SELECT Id, Name FROM Employee__c WHERE Status__c = 'Active'];
        
        // Loop to iterate over these records and get their 
        for (Employee__c employee : listOfEmployees) {
            employeeMap.put(employee.Name.toLowerCase(), employee.Id);
        }

        // Map to store the latest time entries
        Map<Id, Time_Entry__c> latestEntries = new Map<Id, Time_Entry__c>();

        for (Integer i = 1; i < lines.size(); i++) { // Skip header row
            String[] columns = lines[i].split(','); // spliting the comma seperated values

            if (columns.size() < 3) continue;

            String empName = columns[0].trim().toLowerCase();

            if (!employeeMap.containsKey(empName)) continue;

            Id empId = employeeMap.get(empName);
            DateTime inTime = dateTime(columns[1].trim());
            DateTime outTime = dateTime(columns[2].trim());

            if (inTime == null || outTime == null) continue;

            if (!latestEntries.containsKey(empId) || outTime > latestEntries.get(empId).Out_Time__c) {
                latestEntries.put(empId, new Time_Entry__c(Employee_Name__c = empId, In_Time__c = inTime,
                    Out_Time__c = outTime, OwnerId = UserInfo.getUserId()));
            }
        }

        // If latest entry is populated, then insert
        if (!latestEntries.isEmpty()) {
            insert latestEntries.values();
            insertedRecords = new List<Time_Entry__c>(latestEntries.values());
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, insertedRecords.size() + ' records inserted successfully!'));
        } else {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'No valid records found.'));
        }
    } catch (Exception e) {
        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Error: ' + e.getMessage()));
    }

    return null;
}

public DateTime dateTime(String dateString) {
    try { 
        return DateTime.valueOf(dateString); 
    } catch (Exception e) {
        return null; 
    }
    }
}    

