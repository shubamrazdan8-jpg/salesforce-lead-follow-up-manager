import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getLeads from '@salesforce/apex/LeadFollowUpController.getLeads';
import updateLeadStatus from '@salesforce/apex/LeadFollowUpController.updateLeadStatus';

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
    wiredLeadsResult;

    @wire(getLeads, { searchKey: '$searchKey' })
    wiredLeads(result) {
        this.wiredLeadsResult = result;
        const { data, error } = result;
        if (data) {
            this.leads = data;
            this.errorMessage = undefined;
            this.isLoading = false;
        } else if (error) {
            this.leads = [];
            this.errorMessage = this.reduceError(error);
            this.isLoading = false;
        }
    }

    get hasLeads() {
        return this.leads.length > 0;
    }

    handleSearchChange(event) {
        this.isLoading = true;
        this.searchKey = event.target.value;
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
            await refreshApex(this.wiredLeadsResult);
        } catch (error) {
            this.errorMessage = this.reduceError(error);
            this.dispatchEvent(new ShowToastEvent({
                title: 'Update failed',
                message: this.errorMessage,
                variant: 'error'
            }));
        } finally {
            this.isLoading = false;
        }
    }

    reduceError(error) {
        if (Array.isArray(error?.body)) {
            return error.body.map(item => item.message).join(', ');
        }
        return error?.body?.message || error?.message || 'An unexpected error occurred.';
    }
}
