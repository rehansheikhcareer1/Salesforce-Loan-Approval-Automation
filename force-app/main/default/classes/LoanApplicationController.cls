/**
 * Controller class for managing Loan Applications
 * Handles loan application submission, retrieval, and updates
 * @author Rehan Sheikh
 * @date 2025
 */
public with sharing class LoanApplicationController {
    
    /**
     * Creates a new loan application
     * @param applicantId - ID of the applicant
     * @param loanAmount - Requested loan amount
     * @param loanType - Type of loan (Personal, Home, Auto, Business)
     * @param loanTermMonths - Loan term in months
     * @param interestRate - Interest rate percentage
     * @return Loan_Application__c - Newly created loan application
     */
    @AuraEnabled
    public static Loan_Application__c createLoanApplication(
        Id applicantId,
        Decimal loanAmount,
        String loanType,
        Integer loanTermMonths,
        Decimal interestRate
    ) {
        try {
            // Validate inputs
            if (applicantId == null || loanAmount == null || loanAmount < 1000) {
                throw new AuraHandledException('Invalid application data. Minimum loan amount is $1,000.');
            }
            
            // Get applicant credit score for routing
            Applicant__c applicant = [
                SELECT Id, Credit_Score__c 
                FROM Applicant__c 
                WHERE Id = :applicantId 
                LIMIT 1
            ];
            
            // Determine approval level using credit score evaluator
            String approvalLevel = CreditScoreEvaluator.evaluateCreditScore(
                applicant.Credit_Score__c, 
                loanAmount
            );
            
            // Create loan application
            Loan_Application__c newApplication = new Loan_Application__c(
                Applicant__c = applicantId,
                Loan_Amount__c = loanAmount,
                Loan_Type__c = loanType,
                Loan_Term_Months__c = loanTermMonths,
                Interest_Rate__c = interestRate,
                Status__c = 'Submitted',
                Approval_Level__c = approvalLevel,
                Application_Date__c = Date.today()
            );
            
            insert newApplication;
            
            return newApplication;
            
        } catch (Exception e) {
            throw new AuraHandledException('Error creating loan application: ' + e.getMessage());
        }
    }
    
    /**
     * Gets all loan applications for a specific applicant
     * @param applicantId - ID of the applicant
     * @return List<Loan_Application__c> - List of loan applications
     */
    @AuraEnabled(cacheable=true)
    public static List<Loan_Application__c> getApplicantLoans(Id applicantId) {
        try {
            return [
                SELECT Id, Name, Loan_Amount__c, Loan_Type__c, Status__c,
                       Interest_Rate__c, Loan_Term_Months__c, Application_Date__c,
                       Decision_Date__c, Risk_Level__c, Monthly_Payment__c
                FROM Loan_Application__c
                WHERE Applicant__c = :applicantId
                ORDER BY Application_Date__c DESC
                LIMIT 100
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching loan applications: ' + e.getMessage());
        }
    }
    
    /**
     * Gets loan applications by status
     * @param status - Application status filter
     * @return List<Loan_Application__c> - Filtered loan applications
     */
    @AuraEnabled(cacheable=true)
    public static List<Loan_Application__c> getLoansByStatus(String status) {
        try {
            String query = 'SELECT Id, Name, Loan_Amount__c, Loan_Type__c, Status__c, ' +
                          'Applicant__r.First_Name__c, Applicant__r.Last_Name__c, ' +
                          'Applicant__r.Credit_Score__c, Risk_Level__c, Application_Date__c ' +
                          'FROM Loan_Application__c ';
            
            if (String.isNotBlank(status) && status != 'All') {
                query += 'WHERE Status__c = :status ';
            }
            
            query += 'ORDER BY Application_Date__c DESC LIMIT 100';
            
            return Database.query(query);
            
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching loans by status: ' + e.getMessage());
        }
    }
    
    /**
     * Updates loan application status
     * @param applicationId - ID of the loan application
     * @param newStatus - New status value
     * @param comments - Comments for the status change
     * @return Boolean - Success status
     */
    @AuraEnabled
    public static Boolean updateApplicationStatus(Id applicationId, String newStatus, String comments) {
        try {
            Loan_Application__c application = [
                SELECT Id, Status__c 
                FROM Loan_Application__c 
                WHERE Id = :applicationId 
                LIMIT 1
            ];
            
            application.Status__c = newStatus;
            application.Comments__c = comments;
            
            if (newStatus == 'Approved' || newStatus == 'Rejected') {
                application.Decision_Date__c = Date.today();
            }
            
            update application;
            
            return true;
        } catch (Exception e) {
            throw new AuraHandledException('Error updating application status: ' + e.getMessage());
        }
    }
    
    /**
     * Gets pending approvals for current user
     * @return List<Loan_Application__c> - Applications pending approval
     */
    @AuraEnabled(cacheable=true)
    public static List<Loan_Application__c> getPendingApprovals() {
        try {
            return [
                SELECT Id, Name, Loan_Amount__c, Loan_Type__c, Status__c,
                       Applicant__r.First_Name__c, Applicant__r.Last_Name__c,
                       Applicant__r.Credit_Score__c, Risk_Level__c,
                       Application_Date__c, Approval_Level__c
                FROM Loan_Application__c
                WHERE Status__c = 'Under Review'
                ORDER BY Application_Date__c ASC
                LIMIT 50
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching pending approvals: ' + e.getMessage());
        }
    }
    
    /**
     * Calculates loan statistics
     * @return Map<String, Object> - Statistics data
     */
    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getLoanStatistics() {
        try {
            Map<String, Object> stats = new Map<String, Object>();
            
            // Total applications
            Integer totalApps = [SELECT COUNT() FROM Loan_Application__c];
            stats.put('totalApplications', totalApps);
            
            // Approved count
            Integer approvedCount = [
                SELECT COUNT() 
                FROM Loan_Application__c 
                WHERE Status__c = 'Approved'
            ];
            stats.put('approvedCount', approvedCount);
            
            // Pending count
            Integer pendingCount = [
                SELECT COUNT() 
                FROM Loan_Application__c 
                WHERE Status__c IN ('Submitted', 'Under Review')
            ];
            stats.put('pendingCount', pendingCount);
            
            // Approval rate
            if (totalApps > 0) {
                Decimal approvalRate = (Decimal.valueOf(approvedCount) / Decimal.valueOf(totalApps)) * 100;
                stats.put('approvalRate', approvalRate.setScale(1));
            } else {
                stats.put('approvalRate', 0);
            }
            
            return stats;
            
        } catch (Exception e) {
            throw new AuraHandledException('Error calculating statistics: ' + e.getMessage());
        }
    }
}
