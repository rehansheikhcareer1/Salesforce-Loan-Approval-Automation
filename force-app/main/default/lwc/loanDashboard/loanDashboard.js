/**
 * LWC Component for loan application dashboard
 * Displays all loan applications with filtering and statistics
 * @author Rehan Sheikh
 * @date 2025
 */
import { LightningElement, track, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getLoansByStatus from '@salesforce/apex/LoanApplicationController.getLoansByStatus';
import getLoanStatistics from '@salesforce/apex/LoanApplicationController.getLoanStatistics';

export default class LoanDashboard extends LightningElement {
    @track selectedStatus = 'All';
    @track applications = [];
    @track statistics = {};
    @track isLoading = false;
    wiredApplicationsResult;

    // Status filter options
    statusOptions = [
        { label: 'All Applications', value: 'All' },
        { label: 'Submitted', value: 'Submitted' },
        { label: 'Under Review', value: 'Under Review' },
        { label: 'Approved', value: 'Approved' },
        { label: 'Rejected', value: 'Rejected' }
    ];

    // Wire method to get loan applications
    @wire(getLoansByStatus, { status: '$selectedStatus' })
    wiredApplications(result) {
        this.wiredApplicationsResult = result;
        if (result.data) {
            this.applications = result.data;
            this.isLoading = false;
        } else if (result.error) {
            console.error('Error loading applications:', result.error);
            this.isLoading = false;
        }
    }

    // Wire method to get statistics
    @wire(getLoanStatistics)
    wiredStatistics({ error, data }) {
        if (data) {
            this.statistics = data;
        } else if (error) {
            console.error('Error loading statistics:', error);
        }
    }

    // Handle status filter change
    handleStatusChange(event) {
        this.isLoading = true;
        this.selectedStatus = event.detail.value;
    }

    // Refresh data
    handleRefresh() {
        this.isLoading = true;
        return refreshApex(this.wiredApplicationsResult);
    }

    // Get total applications count
    get totalApplications() {
        return this.statistics.totalApplications || 0;
    }

    // Get approved count
    get approvedCount() {
        return this.statistics.approvedCount || 0;
    }

    // Get pending count
    get pendingCount() {
        return this.statistics.pendingCount || 0;
    }

    // Get approval rate
    get approvalRate() {
        return this.statistics.approvalRate || 0;
    }

    // Check if applications exist
    get hasApplications() {
        return this.applications && this.applications.length > 0;
    }

    // Format currency
    formatCurrency(amount) {
        return new Intl.NumberFormat('en-US', {
            style: 'currency',
            currency: 'USD'
        }).format(amount);
    }

    // Get status badge variant
    getStatusVariant(status) {
        switch(status) {
            case 'Approved':
                return 'success';
            case 'Rejected':
                return 'error';
            case 'Under Review':
                return 'warning';
            default:
                return 'default';
        }
    }
}
