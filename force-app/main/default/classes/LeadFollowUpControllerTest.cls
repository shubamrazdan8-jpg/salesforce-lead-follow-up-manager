@IsTest
private class LeadFollowUpControllerTest {
    @TestSetup
    static void createTestData() {
        insert new List<Lead>{
            new Lead(FirstName = 'Aarav', LastName = 'Sharma', Company = 'Northwind', Email = 'aarav@example.com', Status = 'New'),
            new Lead(FirstName = 'Mira', LastName = 'Patel', Company = 'Contoso', Email = 'mira@example.com', Status = 'Working - Contacted')
        };
    }

    @IsTest
    static void getLeadsReturnsMatchingRecords() {
        Test.startTest();
        List<Lead> results = LeadFollowUpController.getLeads('Northwind');
        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals('Northwind', results[0].Company);
    }

    @IsTest
    static void getLeadsWithBlankSearchReturnsRecords() {
        Test.startTest();
        List<Lead> results = LeadFollowUpController.getLeads('');
        Test.stopTest();

        System.assertEquals(2, results.size());
    }

    @IsTest
    static void updateLeadStatusChangesStatus() {
        Lead target = [SELECT Id FROM Lead WHERE Email = 'aarav@example.com' LIMIT 1];

        Test.startTest();
        LeadFollowUpController.updateLeadStatus(target.Id, 'Working - Contacted');
        Test.stopTest();

        Lead updatedLead = [SELECT Status FROM Lead WHERE Id = :target.Id];
        System.assertEquals('Working - Contacted', updatedLead.Status);
    }

    @IsTest
    static void updateLeadStatusRejectsMissingInput() {
        try {
            LeadFollowUpController.updateLeadStatus(null, 'Qualified');
            System.assert(false, 'Expected AuraHandledException.');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('required'));
        }
    }
}
