/**
 * Utility class for credit score evaluation and loan eligibility
 * Determines approval routing based on credit score and loan amount
 * @author Rehan Sheikh
 * @date 2025
 */
public with sharing class CreditScoreEvaluator {
    
    /**
     * Evaluates credit score and determines approval level
     * @param creditScore - Applicant's credit score
     * @param loanAmount - Requested loan amount
     * @return String - Approval level (Auto-Approved, Manager, Senior Manager)
     */
    public static String evaluateCreditScore(Decimal creditScore, Decimal loanAmount) {
        String approvalLevel;
        
        // High credit score (750+) - potential auto-approval
        if (creditScore >= 750) {
            if (loanAmount <= 10000) {
                approvalLevel = 'Auto-Approved';
            } else if (loanAmount <= 50000) {
                approvalLevel = 'Manager';
            } else {
                approvalLevel = 'Senior Manager';
            }
        }
        // Medium credit score (650-749) - manager approval
        else if (creditScore >= 650) {
            if (loanAmount <= 50000) {
                approvalLevel = 'Manager';
            } else {
                approvalLevel = 'Senior Manager';
            }
        }
        // Low credit score (below 650) - senior manager approval
        else {
            approvalLevel = 'Senior Manager';
        }
        
        return approvalLevel;
    }
    
    /**
     * Calculates risk level based on credit score
     * @param creditScore - Applicant's credit score
     * @return String - Risk level (Low, Medium, High)
     */
    public static String calculateRiskLevel(Decimal creditScore) {
        if (creditScore >= 750) {
            return 'Low';
        } else if (creditScore >= 650) {
            return 'Medium';
        } else {
            return 'High';
        }
    }
    
    /**
     * Checks if applicant is eligible for loan
     * @param creditScore - Applicant's credit score
     * @param annualIncome - Applicant's annual income
     * @param loanAmount - Requested loan amount
     * @return Boolean - True if eligible, false otherwise
     */
    @AuraEnabled
    public static Boolean checkEligibility(Decimal creditScore, Decimal annualIncome, Decimal loanAmount) {
        try {
            // Minimum credit score requirement
            if (creditScore < 550) {
                return false;
            }
            
            // Debt-to-income ratio check (loan should not exceed 40% of annual income)
            Decimal maxLoanAmount = annualIncome * 0.4;
            if (loanAmount > maxLoanAmount) {
                return false;
            }
            
            return true;
            
        } catch (Exception e) {
            System.debug('Error checking eligibility: ' + e.getMessage());
            return false;
        }
    }
    
    /**
     * Calculates recommended interest rate based on credit score
     * @param creditScore - Applicant's credit score
     * @param loanType - Type of loan
     * @return Decimal - Recommended interest rate
     */
    public static Decimal calculateInterestRate(Decimal creditScore, String loanType) {
        Decimal baseRate;
        
        // Base rates by loan type
        if (loanType == 'Home') {
            baseRate = 3.5;
        } else if (loanType == 'Auto') {
            baseRate = 4.0;
        } else if (loanType == 'Personal') {
            baseRate = 6.0;
        } else if (loanType == 'Business') {
            baseRate = 5.5;
        } else {
            baseRate = 6.0;
        }
        
        // Adjust rate based on credit score
        if (creditScore >= 750) {
            return baseRate;
        } else if (creditScore >= 700) {
            return baseRate + 0.5;
        } else if (creditScore >= 650) {
            return baseRate + 1.0;
        } else if (creditScore >= 600) {
            return baseRate + 2.0;
        } else {
            return baseRate + 3.0;
        }
    }
    
    /**
     * Validates credit score range
     * @param creditScore - Credit score to validate
     * @return Boolean - True if valid, false otherwise
     */
    public static Boolean isValidCreditScore(Decimal creditScore) {
        return creditScore >= 300 && creditScore <= 850;
    }
    
    /**
     * Gets approval probability based on credit score and loan details
     * @param creditScore - Applicant's credit score
     * @param loanAmount - Requested loan amount
     * @param annualIncome - Applicant's annual income
     * @return Decimal - Approval probability percentage
     */
    @AuraEnabled(cacheable=true)
    public static Decimal getApprovalProbability(
        Decimal creditScore, 
        Decimal loanAmount, 
        Decimal annualIncome
    ) {
        try {
            Decimal probability = 0;
            
            // Base probability from credit score
            if (creditScore >= 750) {
                probability = 90;
            } else if (creditScore >= 700) {
                probability = 75;
            } else if (creditScore >= 650) {
                probability = 60;
            } else if (creditScore >= 600) {
                probability = 40;
            } else {
                probability = 20;
            }
            
            // Adjust based on debt-to-income ratio
            Decimal dtiRatio = (loanAmount / annualIncome) * 100;
            if (dtiRatio < 20) {
                probability += 10;
            } else if (dtiRatio > 40) {
                probability -= 20;
            }
            
            // Ensure probability is between 0 and 100
            if (probability > 100) {
                probability = 100;
            } else if (probability < 0) {
                probability = 0;
            }
            
            return probability;
            
        } catch (Exception e) {
            throw new AuraHandledException('Error calculating approval probability: ' + e.getMessage());
        }
    }
}
