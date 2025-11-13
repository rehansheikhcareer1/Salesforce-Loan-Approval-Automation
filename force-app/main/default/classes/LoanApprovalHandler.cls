/**
 * Handler class for loan approval workflow
 * Manages approval routing and history tracking
 * @author Rehan Sheikh
 * @date 2025
 */
public with sharing class LoanApprovalHandler {
    
    /**
     * Routes loan application to appropriate approver
     * @param applicationId - ID of the loan application
     * @param approverId - ID of the approver user
     * @return Boolean - Success status
     */
    @AuraEnabled
    public static Boolean routeToApprover(Id applicationId, Id approverId) {
        try {
            // Get loan application details
            Loan_Application__c application = [
                SELECT Id, Status__c, Approval_Level__c
                FROM Loan_Application__c
                WHERE Id = :applicationId
                LIMIT 1
            ];
            
            // Update status to Under Review
            application.Status__c = 'Under Review';
            update application;
            
            // Create approval history record
            Approval_History__c history = new Approval_History__c(
                Loan_Application__c = applicationId,
                Approver__c = approverId,
                Approval_Level__c = application.Approval_Level__c,
                Decision__c = 'Pending',
                Decision_Date__c = DateTime.now()
            );
            insert history;
            
            return true;
            
        } catch (Exception e) {
            throw new AuraHandledException('Error routing to approver: ' + e.getMessage());
        }
    }
    
    /**
     * Processes approval decision
     * @param applicationId - ID of the loan application
     * @param decision - Approval decision (Approved/Rejected)
     * @param comments - Approver comments
     * @return Boolean - Success status
     */
    @AuraEnabled
    public static Boolean processApprovalDecision(
        Id applicationId, 
        String decision, 
        String comments
    ) {
        try {
            // Validate decision
            if (decision != 'Approved' && decision != 'Rejected') {
                throw new AuraHandledException('Invalid decision. Must be Approved or Rejected.');
            }
            
            // Get loan application
            Loan_Application__c application = [
                SELECT Id, Status__c, Approval_Level__c
                FROM Loan_Application__c
                WHERE Id = :applicationId
                LIMIT 1
            ];
            
            // Update application status
            application.Status__c = decision;
            application.Decision_Date__c = Date.today();
            application.Comments__c = comments;
            update application;
            
            // Update approval history
            List<Approval_History__c> histories = [
                SELECT Id, Decision__c
                FROM Approval_History__c
                WHERE Loan_Application__c = :applicationId
                  AND Decision__c = 'Pending'
                ORDER BY Decision_Date__c DESC
                LIMIT 1
            ];
            
            if (!histories.isEmpty()) {
                histories[0].Decision__c = decision;
                histories[0].Comments__c = comments;
                histories[0].Decision_Date__c = DateTime.now();
                update histories[0];
            }
            
            return true;
            
        } catch (Exception e) {
            throw new AuraHandledException('Error processing approval: ' + e.getMessage());
        }
    }
    
    /**
     * Gets approval history for a loan application
     * @param applicationId - ID of the loan application
     * @return List<Approval_History__c> - Approval history records
     */
    @AuraEnabled(cacheable=true)
    public static List<Approval_History__c> getApprovalHistory(Id applicationId) {
        try {
            return [
                SELECT Id, Approval_Level__c, Decision__c, Decision_Date__c,
                       Comments__c, Approver__r.Name
                FROM Approval_History__c
                WHERE Loan_Application__c = :applicationId
                ORDER BY Decision_Date__c DESC
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching approval history: ' + e.getMessage());
        }
    }
    
    /**
     * Checks if current user can approve the application
     * @param applicationId - ID of the loan application
     * @return Boolean - True if user can approve
     */
    @AuraEnabled
    public static Boolean canUserApprove(Id applicationId) {
        try {
            // Get current user's profile
            Id currentUserId = UserInfo.getUserId();
            User currentUser = [
                SELECT Profile.Name 
                FROM User 
                WHERE Id = :currentUserId 
                LIMIT 1
            ];
            
            // Get application approval level
            Loan_Application__c application = [
                SELECT Approval_Level__c 
                FROM Loan_Application__c 
                WHERE Id = :applicationId 
                LIMIT 1
            ];
            
            // Check if user has appropriate permissions
            String profileName = currentUser.Profile.Name;
            String approvalLevel = application.Approval_Level__c;
            
            if (approvalLevel == 'Manager' && 
                (profileName.contains('Manager') || profileName.contains('System Administrator'))) {
                return true;
            }
            
            if (approvalLevel == 'Senior Manager' && 
                (profileName.contains('Senior') || profileName.contains('System Administrator'))) {
                return true;
            }
            
            return false;
            
        } catch (Exception e) {
            System.debug('Error checking user approval permission: ' + e.getMessage());
            return false;
        }
    }
    
    /**
     * Sends notification email to applicant
     * @param applicationId - ID of the loan application
     * @param emailType - Type of email (Approval/Rejection)
     */
    public static void sendNotificationEmail(Id applicationId, String emailType) {
        try {
            // Get application and applicant details
            Loan_Application__c application = [
                SELECT Id, Name, Loan_Amount__c, Status__c,
                       Applicant__r.Email__c, Applicant__r.First_Name__c
                FROM Loan_Application__c
                WHERE Id = :applicationId
                LIMIT 1
            ];
            
            if (application.Applicant__r.Email__c == null) {
                return;
            }
            
            // Prepare email
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new String[] { application.Applicant__r.Email__c });
            
            String subject;
            String body;
            
            if (emailType == 'Approval') {
                subject = 'Loan Application Approved - ' + application.Name;
                body = 'Dear ' + application.Applicant__r.First_Name__c + ',\n\n';
                body += 'Congratulations! Your loan application has been approved.\n\n';
                body += 'Loan Amount: $' + application.Loan_Amount__c + '\n';
                body += 'Application Number: ' + application.Name + '\n\n';
                body += 'We will contact you shortly with next steps.\n\n';
                body += 'Thank you for choosing us!\n\nBest regards,\nLoan Processing Team';
            } else {
                subject = 'Loan Application Status Update - ' + application.Name;
                body = 'Dear ' + application.Applicant__r.First_Name__c + ',\n\n';
                body += 'Thank you for your loan application.\n\n';
                body += 'Application Number: ' + application.Name + '\n';
                body += 'Status: ' + application.Status__c + '\n\n';
                body += 'We will review your application and get back to you soon.\n\n';
                body += 'Best regards,\nLoan Processing Team';
            }
            
            email.setSubject(subject);
            email.setPlainTextBody(body);
            
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
            
        } catch (Exception e) {
            System.debug('Error sending notification email: ' + e.getMessage());
        }
    }
}
