/*
    @Name: InterviewTriggerHandler
    @Author: Gunagya Sharma

    @Description: Here in this InterviewTriggerHandler Class, we will be performimg multiple types of operations 
    related to Interview object like use of collections (lists, set, maps) and basically sending an email update
    notifications to the candidates whose interviews are scheduled for today.

    @CreatedDate: 10/03/2025
    @LastUpdatedDate: 10/03/2025
*/


public with sharing class InterviewTriggerHandler {


    /**
     * @description: Sends an interview update email to candidates when an Interview__c record is created.
     *               The candidate's email is set as the primary recipient and CC email addresses are fetched 
     *               from a custom label.
     * @return: A list of newly created Interview__c records.
     */
    public static void sendInterviewUpdateEmail(List<Interview__c> interviewRecords) {

        Set<Id> candidateApplicationIds = new Set<Id>();

        // Collect Candidate Application IDs from Interview records
        for (Interview__c interview : interviewRecords) {
            if (interview.Candidate__c != null) {
                candidateApplicationIds.add(interview.Candidate__c);
            }
        }

        // Query Candidate Applications for email addresses
        Map<Id, Candidate_Application__c> candidateMap = new Map<Id, Candidate_Application__c>(
                                                        [SELECT Id, Email__c  
                                                         FROM Candidate_Application__c 
                                                         WHERE Id 
                                                         IN :candidateApplicationIds]);

        List<Messaging.SingleEmailMessage> emailMessages = new List<Messaging.SingleEmailMessage>();

        // Retrieve CC email addresses from the custom label
        List<String> ccEmails = Label.HR_Interview_CC_Address.split(',');

        try {
            // Iterate over each interview record
            for (Interview__c interview : interviewRecords) {
                Candidate_Application__c candidate = candidateMap.get(interview.Candidate__c);
                
                if (candidate != null && String.isNotBlank(candidate.Email__c)) {
                    // Render the email template with Interview and Candidate context
                    EmailTemplate emailTemplate = [SELECT Id 
                                                   FROM EmailTemplate 
                                                   WHERE DeveloperName = 'Interview_Invitation' 
                                                   LIMIT 1];
                    if (emailTemplate == null) {
                        System.debug('Error: EmailTemplate was not found');
                        continue;
                    }

                    Messaging.SingleEmailMessage emailMessage = Messaging.renderStoredEmailTemplate(
                        emailTemplate.Id,
                        interview.Candidate__c, 
                        interview.Id
                    );

                    // Set email recipients (Candidate + CCs)
                    emailMessage.setToAddresses(new List<String>{candidate.Email__c});
                    emailMessage.setCcAddresses(ccEmails);
                    emailMessage.setTargetObjectId(candidate.Id); 
                    emailMessages.add(emailMessage);
                }
            }

            // Send emails in bulk if any are prepared
            if (!emailMessages.isEmpty()) {
                Messaging.sendEmail(emailMessages);
            }
        } catch (Exception e) {
            // Log any errors that occur during the email sending process
            System.debug('Error during sending email: ' + e.getMessage());
        }
    }
}
