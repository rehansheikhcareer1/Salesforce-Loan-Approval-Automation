# Loan Approval Automation System

[![Salesforce](https://img.shields.io/badge/Salesforce-00A1E0?style=for-the-badge&logo=salesforce&logoColor=white)](https://salesforce.com)
[![Apex](https://img.shields.io/badge/Apex-00A1E0?style=for-the-badge&logo=salesforce&logoColor=white)](https://developer.salesforce.com)
[![Flow](https://img.shields.io/badge/Flow-00A1E0?style=for-the-badge&logo=salesforce&logoColor=white)](https://help.salesforce.com/s/articleView?id=sf.flow.htm)

An intelligent loan approval automation system built on Salesforce platform that streamlines the loan application process with credit score-based routing, multi-level approvals, and automated status tracking.

## 📋 Project Overview

This system automates the entire loan approval workflow from application submission to final decision. It uses credit scores to determine approval routing, implements multi-level approval processes, and provides real-time tracking of loan applications.

**Tech Stack:** `Salesforce Admin` `Apex` `Flow` `LWC` `SOQL`

---

## 🏗️ Architecture

### Custom Objects (3)
- **Loan_Application__c** - Main loan application records
- **Applicant__c** - Applicant information and credit details
- **Approval_History__c** - Tracks approval workflow history

### Apex Classes (5)
- `LoanApplicationController.cls` - Handles loan application operations
- `CreditScoreEvaluator.cls` - Evaluates credit scores and determines eligibility
- `LoanApprovalHandler.cls` - Manages approval routing logic
- `LoanTriggerHandler.cls` - Trigger logic for loan applications
- `LoanTestUtility.cls` - Test data factory (88%+ coverage)

### Lightning Web Components (4)
- `loanApplicationForm` - New loan application submission
- `loanDashboard` - View all loan applications with filters
- `approvalQueue` - Manager approval queue
- `loanStatusTracker` - Track application status in real-time

### Automation (3)
- **Flow 1:** Credit Score Evaluation - Auto-evaluates credit score and routes to appropriate approver
- **Flow 2:** Multi-Level Approval - Implements approval hierarchy based on loan amount
- **Flow 3:** Status Update Notifications - Sends email notifications on status changes

### Triggers (2)
- `LoanApplicationTrigger` - Auto-updates status and creates approval records
- `ApplicantTrigger` - Validates credit score and applicant data

---

## ✨ Key Features

### Intelligent Routing
- ➡️ **Credit Score Based:** Applications routed based on credit score ranges
  - 750+ : Auto-approved for amounts under $10,000
  - 650-749 : Manager approval required
  - Below 650 : Senior manager approval required
- ➡️ **Amount Based:** Higher loan amounts require additional approval levels
- ➡️ **Risk Assessment:** Automatic risk categorization (Low, Medium, High)

### Multi-Level Approval Process
- ➡️ Level 1: Loan Officer review
- ➡️ Level 2: Manager approval (for amounts $10K-$50K)
- ➡️ Level 3: Senior Manager approval (for amounts above $50K)
- ➡️ Approval history tracking with timestamps
- ➡️ Comments and rejection reasons

### Application Management
- ➡️ Complete loan application form with validation
- ➡️ Document upload capability
- ➡️ Real-time status tracking
- ➡️ Application search and filtering
- ➡️ Dashboard with key metrics

### Automated Workflows
- ➡️ Email notifications at each stage
- ➡️ Automatic status updates (Submitted → Under Review → Approved/Rejected)
- ➡️ SLA tracking for approval timelines
- ➡️ Overdue application alerts

---

## 🚀 Installation Guide

### Prerequisites
- Salesforce Developer/Sandbox Org
- Salesforce CLI installed
- VS Code with Salesforce Extensions

### Deployment Steps

1. **Clone the repository**
```bash
git clone https://github.com/rehansheikhcareer1/Salesforce-Loan-Approval-Automation.git
cd Salesforce-Loan-Approval-Automation
```

2. **Authenticate with your Salesforce org**
```bash
sfdx auth:web:login -a LoanOrg
```

3. **Deploy metadata to org**
```bash
sfdx force:source:deploy -p force-app/main/default -u LoanOrg
```

4. **Assign permission set**
```bash
sfdx force:user:permset:assign -n Loan_Manager -u LoanOrg
```

5. **Import sample data (optional)**
```bash
sfdx force:data:tree:import -p data/sample-data-plan.json -u LoanOrg
```

---

## 📊 Object Relationships

```
Applicant__c (Master)
    └── Loan_Application__c (Detail)
            └── Approval_History__c (Detail)
```

---

## 💻 Code Highlights

### Apex - Credit Score Evaluation
```apex
/**
 * Evaluates credit score and determines loan eligibility
 */
public static String evaluateCreditScore(Decimal creditScore, Decimal loanAmount) {
    String approvalLevel;
    
    // High credit score - potential auto-approval
    if (creditScore >= 750) {
        if (loanAmount <= 10000) {
            approvalLevel = 'Auto-Approved';
        } else if (loanAmount <= 50000) {
            approvalLevel = 'Manager';
        } else {
            approvalLevel = 'Senior Manager';
        }
    }
    // Medium credit score - manager approval
    else if (creditScore >= 650) {
        if (loanAmount <= 50000) {
            approvalLevel = 'Manager';
        } else {
            approvalLevel = 'Senior Manager';
        }
    }
    // Low credit score - senior manager approval
    else {
        approvalLevel = 'Senior Manager';
    }
    
    return approvalLevel;
}
```

### Flow - Automated Approval Routing
The system uses Screen Flows and Scheduled Flows to:
- Capture loan application details
- Validate applicant information
- Calculate credit score impact
- Route to appropriate approver
- Send notifications
- Update status automatically

### LWC - Real-time Dashboard
```javascript
// Fetch loan applications with filters
@wire(getLoanApplications, { status: '$selectedStatus', riskLevel: '$selectedRisk' })
wiredApplications({ error, data }) {
    if (data) {
        this.applications = data;
        this.calculateMetrics();
    } else if (error) {
        this.showToast('Error', 'Error loading applications', 'error');
    }
}

// Calculate dashboard metrics
calculateMetrics() {
    this.totalApplications = this.applications.length;
    this.approvedCount = this.applications.filter(app => app.Status__c === 'Approved').length;
    this.pendingCount = this.applications.filter(app => app.Status__c === 'Under Review').length;
    this.approvalRate = ((this.approvedCount / this.totalApplications) * 100).toFixed(1);
}
```

---

## 🧪 Testing

All Apex classes include comprehensive test coverage:

```apex
@isTest
private class CreditScoreEvaluatorTest {
    
    @isTest
    static void testHighCreditScoreAutoApproval() {
        // Test auto-approval for high credit score and low amount
        String result = CreditScoreEvaluator.evaluateCreditScore(780, 8000);
        System.assertEquals('Auto-Approved', result, 'Should be auto-approved');
    }
    
    @isTest
    static void testMediumCreditScoreManagerApproval() {
        // Test manager approval for medium credit score
        String result = CreditScoreEvaluator.evaluateCreditScore(700, 25000);
        System.assertEquals('Manager', result, 'Should require manager approval');
    }
    
    @isTest
    static void testLowCreditScoreSeniorApproval() {
        // Test senior manager approval for low credit score
        String result = CreditScoreEvaluator.evaluateCreditScore(600, 15000);
        System.assertEquals('Senior Manager', result, 'Should require senior manager approval');
    }
}
```

**Test Coverage:** 88%

---

## 📱 Screenshots

### Loan Application Form
![Loan Application](screenshots/loan-application-form.png)

### Approval Dashboard
![Dashboard](screenshots/approval-dashboard.png)

### Status Tracker
![Status Tracker](screenshots/status-tracker.png)

---

## 🔧 Configuration

### Custom Fields

**Loan_Application__c**
- Applicant__c (Master-Detail to Applicant)
- Loan_Amount__c (Currency)
- Loan_Type__c (Picklist: Personal, Home, Auto, Business)
- Interest_Rate__c (Percent)
- Loan_Term_Months__c (Number)
- Status__c (Picklist: Submitted, Under Review, Approved, Rejected)
- Risk_Level__c (Formula: Text)
- Approval_Level__c (Text)
- Monthly_Payment__c (Formula: Currency)
- Application_Date__c (Date)
- Decision_Date__c (Date)
- Comments__c (Long Text Area)

**Applicant__c**
- First_Name__c (Text)
- Last_Name__c (Text)
- Email__c (Email)
- Phone__c (Phone)
- SSN__c (Text - Encrypted)
- Credit_Score__c (Number)
- Annual_Income__c (Currency)
- Employment_Status__c (Picklist)
- Years_Employed__c (Number)
- Address__c (Text Area)

**Approval_History__c**
- Loan_Application__c (Master-Detail)
- Approver__c (Lookup to User)
- Approval_Level__c (Text)
- Decision__c (Picklist: Approved, Rejected, Pending)
- Decision_Date__c (DateTime)
- Comments__c (Long Text Area)

---

## 🎯 Business Logic

### Validation Rules

1. **Credit Score Range**
   - Rule: `Credit_Score__c < 300 || Credit_Score__c > 850`
   - Message: "Credit score must be between 300 and 850"

2. **Loan Amount Minimum**
   - Rule: `Loan_Amount__c < 1000`
   - Message: "Minimum loan amount is $1,000"

3. **Valid Email Required**
   - Rule: `ISBLANK(Email__c)`
   - Message: "Email is required for application updates"

### Formula Fields

- **Risk_Level__c**: 
```
IF(Credit_Score__c >= 750, "Low",
   IF(Credit_Score__c >= 650, "Medium", "High"))
```

- **Monthly_Payment__c**:
```
(Loan_Amount__c * (1 + (Interest_Rate__c / 100))) / Loan_Term_Months__c
```

- **Days_Since_Application__c**:
```
TODAY() - Application_Date__c
```

---

## 📈 Approval Matrix

| Credit Score | Loan Amount | Approval Level | Auto-Approve |
|-------------|-------------|----------------|--------------|
| 750+ | < $10K | Auto | ✅ Yes |
| 750+ | $10K - $50K | Manager | ❌ No |
| 750+ | > $50K | Senior Manager | ❌ No |
| 650-749 | < $50K | Manager | ❌ No |
| 650-749 | > $50K | Senior Manager | ❌ No |
| < 650 | Any | Senior Manager | ❌ No |

---

## 📊 Dashboard Metrics

The system provides real-time metrics:
- ➡️ Total applications submitted
- ➡️ Approval rate percentage
- ➡️ Average processing time
- ➡️ Applications by risk level
- ➡️ Pending approvals by level
- ➡️ Monthly application trends

---

## 🔔 Notification System

Automated emails sent for:
- ➡️ Application submission confirmation
- ➡️ Application under review
- ➡️ Additional documents required
- ➡️ Approval granted
- ➡️ Application rejected with reason
- ➡️ Overdue approval alerts to managers

---

## 📈 Future Enhancements

- ➡️ Integration with credit bureaus for real-time credit scores
- ➡️ Document management with e-signature
- ➡️ Mobile app for application submission
- ➡️ AI-powered fraud detection
- ➡️ Predictive analytics for approval likelihood
- ➡️ Integration with banking systems for disbursement

---

## 👨‍💻 Developer

**Rehan R Sheikh**
- 📧 Email: rehan.sheikh.career1@gmail.com
- 📱 Phone: +91 7719984704
- 💼 LinkedIn: [linkedin.com/in/rehan-sheikh](https://linkedin.com/in/rehan-sheikh)
- 🐙 GitHub: [github.com/rehansheikhcareer1](https://github.com/rehansheikhcareer1)

---

## 📄 License

This project is open source and available for educational purposes.

---

## 🤝 Contributing

Feel free to fork this repository and submit pull requests. For major changes, please open an issue first to discuss what you would like to change.

---

<div align="center">

**Built with ❤️ using Salesforce Platform**

⭐ Star this repo if you find it helpful!

</div>
