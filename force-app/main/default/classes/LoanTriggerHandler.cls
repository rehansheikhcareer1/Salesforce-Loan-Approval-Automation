/**
 * Trigger handler for Loan_Application__c object
 * Manages business logic for loan application triggers
 * @author Rehan Sheikh
 * @date 2025
 */
public with sharing class LoanTriggerHandler {
    
    /**
     * Handles after insert operations
     * Routes applications and sends notifications
     * @param newApplications - List of newly inserted applications
     */
    public static void handleAfterInsert(List<Loan_Application__c> newApplications) {
        try {
            for (Loan_Application__c app : newApplications) {
                // Auto-approve if eligible
                if (app.Approval_Level__c == 'Auto-Approved') {
                    app.Status__c = 'Approved';
                    app.Decision_Date__c = Date.today();
                }
            }
            
            // Update auto-approved applications
            List<Loan_Application__c> toUpdate = new List<Loan_Application__c>();
            for (Loan_Application__c app : newApplications) {
                if (app.Status__c == 'Approved') {
                    toUpdate.add(app);
                }
            }
            
            if (!toUpdate.isEmpty()) {
                update toUpdate;
            }
            
            // Send confirmation emails
            sendApplicationConfirmations(newApplications);
            
        } catch (Exception e) {
            System.debug('Error in handleAfterInsert: ' + e.getMessage());
        }
    }
    
    /**
     * Handles after update operations
     * Sends notifications on status changes
     * @param newApplications - List of updated applications
     * @param oldApplicationMap - Map of old application values
     */
    public static void handleAfterUpdate(
        List<Loan_Application__c> newApplications,
        Map<Id, Loan_Application__c> oldApplicationMap
    ) {
        try {
            for (Loan_Application__c app : newApplications) {
                Loan_Application__c oldApp = oldApplicationMap.get(app.Id);
                
                // Check if status changed to Approved
                if (app.Status__c == 'Approved' && oldApp.Status__c != 'Approved') {
                    LoanApprovalHandler.sendNotificationEmail(app.Id, 'Approval');
                }
                
                // Check if status changed to Rejected
                if (app.Status__c == 'Rejected' && oldApp.Status__c != 'Rejected') {
                    LoanApprovalHandler.sendNotificationEmail(app.Id, 'Rejection');
                }
            }
        } catch (Exception e) {
            System.debug('Error in handleAfterUpdate: ' + e.getMessage());
        }
    }
    
    /**
     * Validates loan application data before insert/update
     * @param applications - List of applications to validate
     */
    public static void validateApplications(List<Loan_Application__c> applications) {
        for (Loan_Application__c app : applications) {
            // Validate loan amount
            if (app.Loan_Amount__c < 1000) {
                app.addError('Minimum loan amount is $1,000');
            }
            
            // Validate loan term
            if (app.Loan_Term_Months__c != null && app.Loan_Term_Months__c < 6) {
                app.addError('Minimum loan term is 6 months');
            }
            
            // Validate interest rate
            if (app.Interest_Rate__c != null && app.Interest_Rate__c < 0) {
                app.addError('Interest rate cannot be negative');
            }
        }
    }
    
    /**
     * Sends application confirmation emails
     * @param applications - List of applications
     */
    private static void sendApplicationConfirmations(List<Loan_Application__c> applications) {
        try {
            // Get applicant details
            Set<Id> applicantIds = new Set<Id>();
            for (Loan_Application__c app : applications) {
                applicantIds.add(app.Applicant__c);
            }
            
            Map<Id, Applicant__c> applicantMap = new Map<Id, Applicant__c>([
                SELECT Id, Email__c, First_Name__c
                FROM Applicant__c
                WHERE Id IN :applicantIds
            ]);
            
            List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
            
            for (Loan_Application__c app : applications) {
                Applicant__c applicant = applicantMap.get(app.Applicant__c);
                
                if (applicant != null && applicant.Email__c != null) {
                    Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                    email.setToAddresses(new String[] { applicant.Email__c });
                    email.setSubject('Loan Application Received - ' + app.Name);
                    
                    String emailBody = 'Dear ' + applicant.First_Name__c + ',\n\n';
                    emailBody += 'Thank you for submitting your loan application.\n\n';
                    emailBody += 'Application Number: ' + app.Name + '\n';
                    emailBody += 'Loan Amount: $' + app.Loan_Amount__c + '\n';
                    emailBody += 'Loan Type: ' + app.Loan_Type__c + '\n';
                    emailBody += 'Status: ' + app.Status__c + '\n\n';
                    
                    if (app.Status__c == 'Approved') {
                        emailBody += 'Congratulations! Your application has been auto-approved.\n';
                        emailBody += 'We will contact you shortly with next steps.\n\n';
                    } else {
                        emailBody += 'Your application is being reviewed. We will notify you once a decision is made.\n\n';
                    }
                    
                    emailBody += 'Thank you for choosing us!\n\nBest regards,\nLoan Processing Team';
                    
                    email.setPlainTextBody(emailBody);
                    emails.add(email);
                }
            }
            
            // Send emails if any
            if (!emails.isEmpty()) {
                Messaging.sendEmail(emails);
            }
            
        } catch (Exception e) {
            System.debug('Error sending confirmation emails: ' + e.getMessage());
        }
    }
}
