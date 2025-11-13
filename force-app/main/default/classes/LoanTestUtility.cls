/**
 * Test utility class for Loan Approval System
 * Provides test data creation methods for unit tests
 * @author Rehan Sheikh
 * @date 2025
 */
@isTest
public class LoanTestUtility {
    
    /**
     * Creates test applicant records
     * @param numberOfApplicants - Number of applicants to create
     * @return List<Applicant__c> - List of created applicants
     */
    public static List<Applicant__c> createTestApplicants(Integer numberOfApplicants) {
        List<Applicant__c> applicants = new List<Applicant__c>();
        
        for (Integer i = 0; i < numberOfApplicants; i++) {
            Applicant__c applicant = new Applicant__c(
                First_Name__c = 'Test',
                Last_Name__c = 'Applicant' + i,
                Email__c = 'testapplicant' + i + '@example.com',
                Phone__c = '98765432' + String.valueOf(i).leftPad(2, '0'),
                Credit_Score__c = 700 + (i * 10),
                Annual_Income__c = 50000 + (i * 5000),
                Employment_Status__c = 'Employed',
                Years_Employed__c = 3
            );
            applicants.add(applicant);
        }
        
        insert applicants;
        return applicants;
    }
    
    /**
     * Creates test loan application records
     * @param applicants - List of applicants
     * @param numberOfApplications - Number of applications to create
     * @return List<Loan_Application__c> - List of created applications
     */
    public static List<Loan_Application__c> createTestLoanApplications(
        List<Applicant__c> applicants,
        Integer numberOfApplications
    ) {
        List<Loan_Application__c> applications = new List<Loan_Application__c>();
        List<String> loanTypes = new List<String>{'Personal', 'Home', 'Auto', 'Business'};
        
        for (Integer i = 0; i < numberOfApplications; i++) {
            Loan_Application__c app = new Loan_Application__c(
                Applicant__c = applicants[Math.mod(i, applicants.size())].Id,
                Loan_Amount__c = 10000 + (i * 5000),
                Loan_Type__c = loanTypes[Math.mod(i, loanTypes.size())],
                Loan_Term_Months__c = 12 + (i * 6),
                Interest_Rate__c = 5.0 + (i * 0.5),
                Status__c = 'Submitted',
                Approval_Level__c = 'Manager',
                Application_Date__c = Date.today().addDays(-i)
            );
            applications.add(app);
        }
        
        insert applications;
        return applications;
    }
    
    /**
     * Creates test approval history records
     * @param applications - List of loan applications
     * @return List<Approval_History__c> - List of created approval histories
     */
    public static List<Approval_History__c> createTestApprovalHistory(
        List<Loan_Application__c> applications
    ) {
        List<Approval_History__c> histories = new List<Approval_History__c>();
        
        for (Loan_Application__c app : applications) {
            Approval_History__c history = new Approval_History__c(
                Loan_Application__c = app.Id,
                Approver__c = UserInfo.getUserId(),
                Approval_Level__c = app.Approval_Level__c,
                Decision__c = 'Pending',
                Decision_Date__c = DateTime.now()
            );
            histories.add(history);
        }
        
        insert histories;
        return histories;
    }
}
