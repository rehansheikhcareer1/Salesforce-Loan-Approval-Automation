/**
 * Trigger for Loan_Application__c object
 * Handles loan application automation and business logic
 * @author Rehan Sheikh
 * @date 2025
 */
trigger LoanApplicationTrigger on Loan_Application__c (before insert, before update, after insert, after update) {
    
    // Before Insert - Validate application data
    if (Trigger.isBefore && Trigger.isInsert) {
        LoanTriggerHandler.validateApplications(Trigger.new);
    }
    
    // Before Update - Validate application data
    if (Trigger.isBefore && Trigger.isUpdate) {
        LoanTriggerHandler.validateApplications(Trigger.new);
    }
    
    // After Insert - Route and send notifications
    if (Trigger.isAfter && Trigger.isInsert) {
        LoanTriggerHandler.handleAfterInsert(Trigger.new);
    }
    
    // After Update - Send status change notifications
    if (Trigger.isAfter && Trigger.isUpdate) {
        LoanTriggerHandler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
    }
}
