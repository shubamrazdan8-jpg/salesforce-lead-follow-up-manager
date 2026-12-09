public with sharing class LeadFollowUpController {
    @AuraEnabled(cacheable=true)
    public static List<Lead> getLeads(String searchKey) {
        String term = String.isBlank(searchKey) ? '%' : '%' + searchKey.trim() + '%';

        return [
            SELECT Id, Name, Company, Email, Status, Rating, LastActivityDate
            FROM Lead
            WHERE Name LIKE :term
               OR Company LIKE :term
               OR Email LIKE :term
            WITH USER_MODE
            ORDER BY LastModifiedDate DESC
            LIMIT 100
        ];
    }

    @AuraEnabled
    public static void updateLeadStatus(Id leadId, String newStatus) {
        if (leadId == null || String.isBlank(newStatus)) {
            throw new AuraHandledException('Lead and status are required.');
        }

        Set<String> allowedStatuses = new Set<String>();
        for (Schema.PicklistEntry entry : Lead.Status.getDescribe().getPicklistValues()) {
            if (entry.isActive()) {
                allowedStatuses.add(entry.getValue());
            }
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
