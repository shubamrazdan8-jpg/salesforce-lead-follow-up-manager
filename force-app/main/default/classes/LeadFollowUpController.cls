public with sharing class LeadFollowUpController {
    @AuraEnabled(cacheable=true)
    public static LeadFollowUpPage getLeadsPage(
        String searchKey,
        Datetime cursorCreatedDate,
        Id cursorId,
        Integer requestedPageSize
    ) {
        if ((cursorCreatedDate == null) != (cursorId == null)) {
            throw new AuraHandledException('Both pagination cursor values must be provided together.');
        }

        Integer pageSize = requestedPageSize == null ? 25 : requestedPageSize;
        if (pageSize < 1) pageSize = 1;
        if (pageSize > 100) pageSize = 100;

        String term = String.isBlank(searchKey) ? '%' : '%' + searchKey.trim() + '%';
        Integer queryLimit = pageSize + 1;
        List<Lead> fetched;

        if (cursorCreatedDate == null) {
            fetched = [
                SELECT Id, Name, Company, Email, Status, Rating, LastActivityDate, CreatedDate
                FROM Lead
                WHERE Name LIKE :term
                   OR Company LIKE :term
                   OR Email LIKE :term
                WITH USER_MODE
                ORDER BY CreatedDate DESC, Id DESC
                LIMIT :queryLimit
            ];
        } else {
            fetched = [
                SELECT Id, Name, Company, Email, Status, Rating, LastActivityDate, CreatedDate
                FROM Lead
                WHERE (Name LIKE :term OR Company LIKE :term OR Email LIKE :term)
                  AND (CreatedDate < :cursorCreatedDate
                       OR (CreatedDate = :cursorCreatedDate AND Id < :cursorId))
                WITH USER_MODE
                ORDER BY CreatedDate DESC, Id DESC
                LIMIT :queryLimit
            ];
        }

        LeadFollowUpPage page = new LeadFollowUpPage();
        page.hasMore = fetched.size() > pageSize;
        if (page.hasMore) {
            fetched.remove(pageSize);
        }

        page.records = fetched;
        if (page.hasMore && !fetched.isEmpty()) {
            Lead lastRecord = fetched[fetched.size() - 1];
            page.nextCreatedDate = lastRecord.CreatedDate;
            page.nextId = lastRecord.Id;
        }
        return page;
    }

    @AuraEnabled
    public static void updateLeadStatus(Id leadId, String newStatus) {
        if (leadId == null || String.isBlank(newStatus)) {
            throw new AuraHandledException('Lead and status are required.');
        }

        Set<String> allowedStatuses = new Set<String>();
        for (Schema.PicklistEntry entry : Lead.Status.getDescribe().getPicklistValues()) {
            if (entry.isActive()) allowedStatuses.add(entry.getValue());
        }
        if (!allowedStatuses.contains(newStatus)) {
            throw new AuraHandledException('The selected Lead Status is not valid.');
        }

        Lead updateRecord = new Lead(Id = leadId, Status = newStatus);
        try {
            update as user updateRecord;
        } catch (DmlException e) {
            throw new AuraHandledException('Unable to update this Lead. Check your access and try again.');
        }
    }
}
