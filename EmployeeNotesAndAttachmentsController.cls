/*
@Name: EmployeeNotesAndAttachmentsController
@Author: Gunagya Sharma

@Description: In this class we basically handle the update of Employee records when files are attached or
              removed. It updates the "Available_Notes_And_Attachments__c" checkbox and the "Image_URL__c" field to
              reflect the files uploaded for an Employee.
    
@CreatedDate: 18/03/2025
@LastUpdatedDate: 18/03/2025 
*/



public with sharing class EmployeeNotesAndAttachmentsController {

/**
@description: This method updates Employee records when files are added or removed. We pass a Set of employee
                Ids over here in this method.
@return: void
*/
public static void uploadFiles(Set<Id> employeeIds) {
try{
    // Return, if set of employeeIds is empty
    if(employeeIds.isEmpty()) {
        return;
    }
    
    /// Query for ContentDocumentLink records related to the Employee__c IDs
    List<ContentDocumentLink> listOfContentDocumentLink = [SELECT Id, LinkedEntityId, ContentDocumentId, ContentDocument.CreatedDate
                                                           FROM ContentDocumentLink
                                                           WHERE LinkedEntityId IN :employeeIds
                                                           ORDER BY LinkedEntityId, ContentDocument.CreatedDate DESC];

    // Map to track the latest ContentDocumentLink for each employee
    Map<Id, ContentDocumentLink> recentContentDocumentLinks = new Map<Id, ContentDocumentLink>();

    // List to store a single Content Document
    List<Id> listOfSingleContentDocument = new List<Id>();

    // Loop through ContentDocumentLinks to find the most recent one for each employee record
    for(ContentDocumentLink contentDocLink : listOfContentDocumentLink) {
        if (!recentContentDocumentLinks.containsKey(contentDocLink.LinkedEntityId)) {
        recentContentDocumentLinks.put(contentDocLink.LinkedEntityId, contentDocLink);
        listOfSingleContentDocument.add(contentDocLink.ContentDocumentId);
        }
    }

    // Query for the latest ContentVersion for the selected documents
    List<ContentVersion> listOfContentVersion = [SELECT Id, ContentDocumentId, FirstPublishLocationId, IsLatest 
                                                 FROM ContentVersion 
                                                 WHERE ContentDocumentId 
                                                 IN :listOfSingleContentDocument 
                                                 AND IsLatest = true];

    // Map of Employee Id to Version Id
    Map<Id, ContentVersion> mapOfEmployeeIDToVersionID = new Map<Id, ContentVersion>();

    // Loop to store Content Version Ids of Single ContentDocument 
    for (ContentVersion contentVersion : listOfContentVersion) {
         mapOfEmployeeIDToVersionID.put(contentVersion.FirstPublishLocationId, contentVersion);
    }

    // List for ContentDistribution records to insert
    List<ContentDistribution> contentDistributionsToBeInserted = new List<ContentDistribution>();

    // Map of Employee ID to URL
    Map<Id, String> mapOfEmployeeIDToURL = new Map<Id, String>();

    // Create ContentDistribution records for each employee record
    for (Id employeeId : mapOfEmployeeIDToVersionID.keySet()) {
        ContentDistribution contentDistribute = new ContentDistribution();
        contentDistribute.RelatedRecordId = employeeId;
        contentDistribute.ContentVersionId = mapOfEmployeeIDToVersionID.get(employeeId).Id;
        contentDistribute.Name = 'new file';
        contentDistribute.PreferencesAllowPDFDownload = true;
        contentDistribute.PreferencesAllowViewInBrowser = true;       

        contentDistributionsToBeInserted.add(contentDistribute); 
    }

    // Insert ContentDistribution records
    if(!contentDistributionsToBeInserted.isEmpty()) {
    insert contentDistributionsToBeInserted;
    }

    // After insertion, fetch the ContentDistribution records to get the DistributionPublicUrl
    List<ContentDistribution> nowInsertedContentDistributions = [SELECT Id, DistributionPublicUrl, RelatedRecordId 
                                                                 FROM ContentDistribution 
                                                                 WHERE Id 
                                                                 IN :contentDistributionsToBeInserted];

    // Now, map the DistributionPublicUrl to the Employee IDs
    for (ContentDistribution contentDistribute : nowInsertedContentDistributions) {
        mapOfEmployeeIDToURL.put(contentDistribute.RelatedRecordId, contentDistribute.DistributionPublicUrl);
    }

    // Update the employee records with the respective URLs
    List<Employee__c> listOfEmployeesToUpdate = [SELECT Id, Image_URL__c 
                                                 FROM Employee__c 
                                                 WHERE Id IN :mapOfEmployeeIDToURL.keySet()];
    

    for (Employee__c employeeRecord : listOfEmployeesToUpdate) {
        if (mapOfEmployeeIDToURL.containsKey(employeeRecord.Id)) {
            employeeRecord.Image_URL__c = mapOfEmployeeIDToURL.get(employeeRecord.Id); 
        }
    }

    // Update if there are employees found to be updated
    if (!listOfEmployeesToUpdate.isEmpty()) {
    update listOfEmployeesToUpdate;
    }

    }catch(Exception e){
        System.debug('Exception occured: ' + e.getMessage());
        }
    }
}


