/**
 * LWC Component for loan application submission
 * Allows applicants to submit new loan applications
 * @author Rehan Sheikh
 * @date 2025
 */
import { LightningElement, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import createLoanApplication from '@salesforce/apex/LoanApplicationController.createLoanApplication';
import getApprovalProbability from '@salesforce/apex/CreditScoreEvaluator.getApprovalProbability';

export default class LoanApplicationForm extends LightningElement {
    @track applicantId = '';
    @track loanAmount = '';
    @track loanType = '';
    @track loanTermMonths = 12;
    @track interestRate = 5.0;
    @track creditScore = '';
    @track annualIncome = '';
    @track approvalProbability = null;
    @track isLoading = false;

    // Loan type options
    loanTypeOptions = [
        { label: 'Personal Loan', value: 'Personal' },
        { label: 'Home Loan', value: 'Home' },
        { label: 'Auto Loan', value: 'Auto' },
        { label: 'Business Loan', value: 'Business' }
    ];

    // Loan term options
    loanTermOptions = [
        { label: '6 Months', value: 6 },
        { label: '12 Months', value: 12 },
        { label: '24 Months', value: 24 },
        { label: '36 Months', value: 36 },
        { label: '48 Months', value: 48 },
        { label: '60 Months', value: 60 }
    ];

    // Handle applicant selection
    handleApplicantChange(event) {
        this.applicantId = event.detail.value;
    }

    // Handle loan amount input
    handleLoanAmountChange(event) {
        this.loanAmount = event.detail.value;
        this.calculateProbability();
    }

    // Handle loan type selection
    handleLoanTypeChange(event) {
        this.loanType = event.detail.value;
    }

    // Handle loan term selection
    handleLoanTermChange(event) {
        this.loanTermMonths = event.detail.value;
    }

    // Handle interest rate input
    handleInterestRateChange(event) {
        this.interestRate = event.detail.value;
    }

    // Handle credit score input
    handleCreditScoreChange(event) {
        this.creditScore = event.detail.value;
        this.calculateProbability();
    }

    // Handle annual income input
    handleAnnualIncomeChange(event) {
        this.annualIncome = event.detail.value;
        this.calculateProbability();
    }

    // Calculate approval probability
    calculateProbability() {
        if (this.creditScore && this.loanAmount && this.annualIncome) {
            getApprovalProbability({
                creditScore: this.creditScore,
                loanAmount: this.loanAmount,
                annualIncome: this.annualIncome
            })
            .then(result => {
                this.approvalProbability = result;
            })
            .catch(error => {
                console.error('Error calculating probability:', error);
            });
        }
    }

    // Handle form submission
    handleSubmit() {
        // Validate required fields
        if (!this.applicantId || !this.loanAmount || !this.loanType) {
            this.showToast('Error', 'Please fill all required fields', 'error');
            return;
        }

        // Validate loan amount
        if (this.loanAmount < 1000) {
            this.showToast('Error', 'Minimum loan amount is $1,000', 'error');
            return;
        }

        this.isLoading = true;

        // Call Apex to create loan application
        createLoanApplication({
            applicantId: this.applicantId,
            loanAmount: this.loanAmount,
            loanType: this.loanType,
            loanTermMonths: this.loanTermMonths,
            interestRate: this.interestRate
        })
        .then(result => {
            this.showToast('Success', 'Loan application submitted successfully!', 'success');
            this.resetForm();
        })
        .catch(error => {
            const errorMessage = error.body ? error.body.message : 'Unknown error';
            this.showToast('Error', errorMessage, 'error');
        })
        .finally(() => {
            this.isLoading = false;
        });
    }

    // Reset form
    resetForm() {
        this.applicantId = '';
        this.loanAmount = '';
        this.loanType = '';
        this.loanTermMonths = 12;
        this.interestRate = 5.0;
        this.creditScore = '';
        this.annualIncome = '';
        this.approvalProbability = null;
    }

    // Show toast notification
    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(event);
    }

    // Check if probability should be shown
    get showProbability() {
        return this.approvalProbability !== null;
    }

    // Get probability color class
    get probabilityClass() {
        if (this.approvalProbability >= 70) {
            return 'slds-text-color_success';
        } else if (this.approvalProbability >= 50) {
            return 'slds-text-color_default';
        } else {
            return 'slds-text-color_error';
        }
    }
}
