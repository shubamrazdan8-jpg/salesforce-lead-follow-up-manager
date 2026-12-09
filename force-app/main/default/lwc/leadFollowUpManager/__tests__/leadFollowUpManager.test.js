import { createElement } from 'lwc';
import LeadFollowUpManager from 'c/leadFollowUpManager';
import getLeadsPage from '@salesforce/apex/LeadFollowUpController.getLeadsPage';
import updateLeadStatus from '@salesforce/apex/LeadFollowUpController.updateLeadStatus';

jest.mock(
    '@salesforce/apex/LeadFollowUpController.getLeadsPage',
    () => ({ default: jest.fn() }),
    { virtual: true }
);
jest.mock(
    '@salesforce/apex/LeadFollowUpController.updateLeadStatus',
    () => ({ default: jest.fn() }),
    { virtual: true }
);

const flushPromises = () => new Promise(resolve => setTimeout(resolve, 0));

const firstLead = {
    Id: '00Q000000000001AAA',
    Name: 'Aarav Sharma',
    Company: 'Northwind',
    Email: 'aarav@example.com',
    Status: 'New'
};

describe('c-lead-follow-up-manager', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
        jest.clearAllMocks();
    });

    it('loads and displays the first page', async () => {
        getLeadsPage.mockResolvedValue({
            records: [firstLead],
            hasMore: false,
            nextCreatedDate: null,
            nextId: null
        });

        const element = createElement('c-lead-follow-up-manager', {
            is: LeadFollowUpManager
        });
        document.body.appendChild(element);
        await flushPromises();

        const table = element.shadowRoot.querySelector('lightning-datatable');
        expect(table.data).toHaveLength(1);
        expect(table.data[0].Name).toBe('Aarav Sharma');
        expect(getLeadsPage).toHaveBeenCalledTimes(1);
    });

    it('reloads the first page when the search term changes', async () => {
        getLeadsPage.mockResolvedValue({
            records: [firstLead],
            hasMore: false,
            nextCreatedDate: null,
            nextId: null
        });

        const element = createElement('c-lead-follow-up-manager', {
            is: LeadFollowUpManager
        });
        document.body.appendChild(element);
        await flushPromises();

        const search = element.shadowRoot.querySelector('lightning-input');
        search.value = 'Northwind';
        search.dispatchEvent(new CustomEvent('change'));
        await flushPromises();

        expect(getLeadsPage).toHaveBeenLastCalledWith({
            searchKey: 'Northwind',
            cursorCreatedDate: null,
            cursorId: null,
            requestedPageSize: 25
        });
        expect(getLeadsPage).toHaveBeenCalledTimes(2);
    });

    it('loads the next page when the datatable requests more rows', async () => {
        getLeadsPage
            .mockResolvedValueOnce({
                records: [firstLead],
                hasMore: true,
                nextCreatedDate: '2026-01-01T00:00:00.000Z',
                nextId: firstLead.Id
            })
            .mockResolvedValueOnce({
                records: [{ ...firstLead, Id: '00Q000000000002AAA', Name: 'Mira Patel' }],
                hasMore: false,
                nextCreatedDate: null,
                nextId: null
            });

        const element = createElement('c-lead-follow-up-manager', {
            is: LeadFollowUpManager
        });
        document.body.appendChild(element);
        await flushPromises();

        const table = element.shadowRoot.querySelector('lightning-datatable');
        table.dispatchEvent(new CustomEvent('loadmore'));
        await flushPromises();

        expect(getLeadsPage).toHaveBeenCalledTimes(2);
        expect(table.data).toHaveLength(2);
        expect(table.data[1].Name).toBe('Mira Patel');
    });

    it('updates a Lead and reloads the first page', async () => {
        getLeadsPage.mockResolvedValue({
            records: [firstLead],
            hasMore: false,
            nextCreatedDate: null,
            nextId: null
        });
        updateLeadStatus.mockResolvedValue();

        const element = createElement('c-lead-follow-up-manager', {
            is: LeadFollowUpManager
        });
        document.body.appendChild(element);
        await flushPromises();

        const table = element.shadowRoot.querySelector('lightning-datatable');
        table.dispatchEvent(new CustomEvent('rowaction', {
            detail: { action: { name: 'qualify' }, row: firstLead }
        }));
        await flushPromises();

        expect(updateLeadStatus).toHaveBeenCalledWith({
            leadId: firstLead.Id,
            newStatus: 'Qualified'
        });
        expect(getLeadsPage).toHaveBeenCalledTimes(2);
    });
});
