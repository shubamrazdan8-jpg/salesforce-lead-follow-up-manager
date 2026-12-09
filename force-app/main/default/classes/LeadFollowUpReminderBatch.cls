public with sharing class LeadFollowUpReminderBatch
    implements Database.Batchable<SObject>, Database.Stateful {

    private Integer publishedCount = 0;

    public Database.QueryLocator start(Database.BatchableContext context) {
        Datetime staleBefore = System.now().addDays(-7);
        return Database.getQueryLocator([
            SELECT Id, Name
            FROM Lead
            WHERE Status = 'New'
              AND LastModifiedDate <= :staleBefore
            WITH USER_MODE
        ]);
    }

    public void execute(Database.BatchableContext context, List<Lead> scope) {
        List<Lead_Follow_Up_Alert__e> eventsToPublish =
            new List<Lead_Follow_Up_Alert__e>();

        for (Lead leadRecord : scope) {
            eventsToPublish.add(new Lead_Follow_Up_Alert__e(
                Lead_Id__c = String.valueOf(leadRecord.Id),
                Lead_Name__c = leadRecord.Name,
                Reason__c = 'Lead has remained in New status for at least seven days.'
            ));
        }

        if (!eventsToPublish.isEmpty()) {
            List<Database.SaveResult> results = EventBus.publish(eventsToPublish);
            for (Database.SaveResult result : results) {
                if (result.isSuccess()) {
                    publishedCount++;
                }
            }
        }
    }

    public void finish(Database.BatchableContext context) {
        System.debug(LoggingLevel.INFO,
            'Lead follow-up alert events published: ' + publishedCount);
    }
}
