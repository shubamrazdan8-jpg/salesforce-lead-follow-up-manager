@IsTest
private class LeadFollowUpControllerTest {
    @TestSetup
    static void createTestData() {
        insert new List<Lead>{
            new Lead(FirstName = 'Aarav', LastName = 'Sharma', Company = 'Northwind', Email = 'aarav@example.com', Status = 'New'),
            new Lead(FirstName = 'Mira', LastName = 'Patel', Company = 'Contoso', Email = 'mira@example.com', Status = 'Working - Contacted'),
            new Lead(FirstName = 'Rohan', LastName = 'Mehta', Company = 'Fabrikam', Email = 'rohan@example.com', Status = 'New')
        };
    }

    @IsTest
    static void firstPageReturnsRequestedNumberAndCursor() {
        Test.startTest();
        LeadFollowUpPage page = LeadFollowUpController.getLeadsPage('', null, null, 2);
        Test.stopTest();

        System.assertEquals(2, page.records.size());
        System.assertEquals(true, page.hasMore);
        System.assertNotEquals(null, page.nextCreatedDate);
        System.assertNotEquals(null, page.nextId);
    }

    @IsTest
    static void nextPageReturnsRemainingRecord() {
        LeadFollowUpPage firstPage = LeadFollowUpController.getLeadsPage('', null, null, 2);

        Test.startTest();
        LeadFollowUpPage secondPage = LeadFollowUpController.getLeadsPage(
            '', firstPage.nextCreatedDate, firstPage.nextId, 2
        );
        Test.stopTest();

        System.assertEquals(1, secondPage.records.size());
        System.assertEquals(false, secondPage.hasMore);
    }

    @IsTest
    static void searchFiltersLeads() {
        LeadFollowUpPage page = LeadFollowUpController.getLeadsPage('Northwind', null, null, 25);
        System.assertEquals(1, page.records.size());
        System.assertEquals('Northwind', page.records[0].Company);
    }

    @IsTest
    static void statusUpdateChangesLead() {
        Lead target = [SELECT Id FROM Lead WHERE Email = 'aarav@example.com' LIMIT 1];

        Test.startTest();
        LeadFollowUpController.updateLeadStatus(target.Id, 'Working - Contacted');
        Test.stopTest();

        System.assertEquals(
            'Working - Contacted',
            [SELECT Status FROM Lead WHERE Id = :target.Id].Status
        );
    }

    @IsTest
    static void statusUpdateRejectsMissingInput() {
        try {
            LeadFollowUpController.updateLeadStatus(null, 'Qualified');
            System.assert(false, 'Expected AuraHandledException.');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('required'));
        }
    }

    @IsTest
    static void paginationRejectsIncompleteCursor() {
        try {
            LeadFollowUpController.getLeadsPage('', System.now(), null, 25);
            System.assert(false, 'Expected AuraHandledException.');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('cursor'));
        }
    }
}
