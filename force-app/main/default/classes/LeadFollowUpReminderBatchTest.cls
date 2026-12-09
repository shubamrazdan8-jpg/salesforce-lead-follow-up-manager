@IsTest
private class LeadFollowUpReminderBatchTest {
    @IsTest
    static void batchMethodsRunForProvidedScope() {
        Lead exampleLead = new Lead(
            LastName = 'Batch Example',
            Company = 'Practice Co',
            Status = 'New'
        );
        insert exampleLead;

        List<Lead> scope = [
            SELECT Id, Name
            FROM Lead
            WHERE Id = :exampleLead.Id
        ];

        LeadFollowUpReminderBatch batch = new LeadFollowUpReminderBatch();

        Test.startTest();
        Database.QueryLocator locator = batch.start(null);
        System.assertNotEquals(null, locator);
        batch.execute(null, scope);
        batch.finish(null);
        Test.stopTest();

        System.assertEquals(1, scope.size());
    }
}
