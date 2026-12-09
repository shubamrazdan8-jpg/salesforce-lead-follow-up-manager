import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getLeadsPage from '@salesforce/apex/LeadFollowUpController.getLeadsPage';
import updateLeadStatus from '@salesforce/apex/LeadFollowUpController.updateLeadStatus';

const PAGE_SIZE = 25;

const COLUMNS = [
    { label: 'Name', fieldName: 'Name', type: 'text' },
    { label: 'Company', fieldName: 'Company', type: 'text' },
    { label: 'Email', fieldName: 'Email', type: 'email' },
    { label: 'Status', fieldName: 'Status', type: 'text' },
    {
        type: 'button',
        typeAttributes: {
            label: 'Mark Qualified',
            name: 'qualify',
            title: 'Set status to Qualified',
            variant: 'brand'
        }
    }
];

export default class LeadFollowUpManager extends LightningElement {
    columns = COLUMNS;
    leads = [];
    searchKey = '';
    errorMessage;
    isLoading = true;
    isLoadingMore = false;
    hasMore = false;
    cursorCreatedDate;
    cursorId;
    requestSequence = 0;

    connectedCallback() {
        this.loadPage(true);
    }

    get hasLeads() {
        return this.leads.length > 0;
    }

    get showEmptyState() {
        return !this.isLoading && !this.hasLeads && !this.errorMessage;
    }

    async loadPage(reset = false) {
        if (!reset && (this.isLoading || this.isLoadingMore || !this.hasMore)) return;

        const requestId = ++this.requestSequence;
        if (reset) {
            this.isLoading = true;
            this.isLoadingMore = false;
            this.leads = [];
            this.cursorCreatedDate = undefined;
            this.cursorId = undefined;
            this.hasMore = false;
        } else {
            this.isLoadingMore = true;
        }
        this.errorMessage = undefined;

        try {
            const page = await getLeadsPage({
                searchKey: this.searchKey,
                cursorCreatedDate: this.cursorCreatedDate || null,
                cursorId: this.cursorId || null,
                requestedPageSize: PAGE_SIZE
            });
            if (requestId !== this.requestSequence) return;

            this.leads = reset ? page.records : [...this.leads, ...page.records];
            this.cursorCreatedDate = page.nextCreatedDate;
            this.cursorId = page.nextId;
            this.hasMore = page.hasMore;
        } catch (error) {
            if (requestId === this.requestSequence) {
                this.errorMessage = this.reduceError(error);
            }
        } finally {
            if (requestId === this.requestSequence) {
                this.isLoading = false;
                this.isLoadingMore = false;
            }
        }
    }

    handleSearchChange(event) {
        this.searchKey = event.target.value;
        this.loadPage(true);
    }

    handleLoadMore() {
        this.loadPage(false);
    }

    async handleRowAction(event) {
        if (event.detail.action.name !== 'qualify') return;

        this.isLoading = true;
        try {
            await updateLeadStatus({
                leadId: event.detail.row.Id,
                newStatus: 'Qualified'
            });
            this.dispatchEvent(new ShowToastEvent({
                title: 'Lead updated',
                message: `${event.detail.row.Name} is now Qualified.`,
                variant: 'success'
            }));
            await this.loadPage(true);
        } catch (error) {
            this.errorMessage = this.reduceError(error);
            this.isLoading = false;
            this.dispatchEvent(new ShowToastEvent({
                title: 'Update failed',
                message: this.errorMessage,
                variant: 'error'
            }));
        }
    }

    reduceError(error) {
        if (Array.isArray(error?.body)) {
            return error.body.map(item => item.message).join(', ');
        }
        return error?.body?.message || error?.message || 'An unexpected error occurred.';
    }
}
