public class LeadFollowUpPage {
    @AuraEnabled public List<Lead> records { get; set; }
    @AuraEnabled public Boolean hasMore { get; set; }
    @AuraEnabled public Datetime nextCreatedDate { get; set; }
    @AuraEnabled public Id nextId { get; set; }

    public LeadFollowUpPage() {
        records = new List<Lead>();
        hasMore = false;
    }
}
