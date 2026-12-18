import { LightningElement, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import getDashboardData from '@salesforce/apex/ServiceRequestController.getDashboardData';
import updateRequestStatus from '@salesforce/apex/ServiceRequestController.updateRequestStatus';

const STATUS_OPTIONS = [
    { label: 'All Statuses', value: 'All' },
    { label: 'New', value: 'New' },
    { label: 'Assigned', value: 'Assigned' },
    { label: 'In Progress', value: 'In Progress' },
    { label: 'Waiting for Customer', value: 'Waiting for Customer' },
    { label: 'Closed', value: 'Closed' }
];

export default class ServiceRequestSummary extends NavigationMixin(LightningElement) {
    statusFilter = 'All';
    statusOptions = STATUS_OPTIONS;

    isLoading = true;
    errorMessage;
    wiredResult;

    totalCount = 0;
    openCount = 0;
    overdueCount = 0;
    closedCount = 0;
    requests = [];

    showCloseModal = false;
    selectedRequestId;
    selectedRequestName;
    resolutionNotesInput = '';

    @wire(getDashboardData, { statusFilter: '$statusFilter' })
    wiredDashboardData(result) {
        this.wiredResult = result;
        const { data, error } = result;
        this.isLoading = false;

        if (data) {
            this.errorMessage = undefined;
            this.totalCount = data.totalCount || 0;
            this.openCount = data.openCount || 0;
            this.overdueCount = data.overdueCount || 0;
            this.closedCount = data.closedCount || 0;
            this.requests = (data.requests || []).map((row) => ({
                ...row,
                customerName: row.Customer__r ? row.Customer__r.Name : '-',
                branchName: row.Branch__r ? row.Branch__r.Name : '-',
                ownerName: row.Owner ? row.Owner.Name : '-',
                recordUrl: '/' + row.Id,
                canStart: row.Status__c === 'New' || row.Status__c === 'Assigned',
                canClose: row.Status__c !== 'Closed',
                statusClass: row.Status__c === 'Closed' ? 'status-pill status-closed' : 'status-pill status-open'
            }));
        } else if (error) {
            this.requests = [];
            this.errorMessage = error.body && error.body.message
                ? error.body.message
                : 'An unexpected error occurred while loading service requests.';
        }
    }

    get isEmpty() {
        return !this.isLoading && !this.errorMessage && this.requests.length === 0;
    }

    handleFilterChange(event) {
        this.isLoading = true;
        this.statusFilter = event.detail.value;
    }

    async handleRefresh() {
        this.isLoading = true;
        try {
            await refreshApex(this.wiredResult);
        } catch (err) {
            this.showToast('Refresh Failed', err.body ? err.body.message : err.message, 'error');
        } finally {
            this.isLoading = false;
        }
    }

    handleNavigateRecord(event) {
        event.preventDefault();
        const recordId = event.currentTarget.dataset.id;
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId,
                objectApiName: 'Service_Request__c',
                actionName: 'view'
            }
        });
    }

    async handleStartWork(event) {
        const requestId = event.currentTarget.dataset.id;
        this.isLoading = true;
        try {
            await updateRequestStatus({ requestId, newStatus: 'In Progress', resolutionNotes: null });
            this.showToast('Status Updated', 'Service Request moved to In Progress.', 'success');
            await refreshApex(this.wiredResult);
        } catch (err) {
            this.showToast('Update Failed', err.body ? err.body.message : err.message, 'error');
        } finally {
            this.isLoading = false;
        }
    }

    handleOpenCloseModal(event) {
        this.selectedRequestId = event.currentTarget.dataset.id;
        this.selectedRequestName = event.currentTarget.dataset.name;
        this.resolutionNotesInput = '';
        this.showCloseModal = true;
    }

    handleNotesChange(event) {
        this.resolutionNotesInput = event.detail.value;
    }

    handleCancelModal() {
        this.showCloseModal = false;
    }

    async handleConfirmClose() {
        this.isLoading = true;
        try {
            await updateRequestStatus({
                requestId: this.selectedRequestId,
                newStatus: 'Closed',
                resolutionNotes: this.resolutionNotesInput
            });
            this.showCloseModal = false;
            this.showToast('Request Closed', `${this.selectedRequestName} has been closed.`, 'success');
            await refreshApex(this.wiredResult);
        } catch (err) {
            this.showToast('Validation Error', err.body ? err.body.message : err.message, 'error');
        } finally {
            this.isLoading = false;
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}
