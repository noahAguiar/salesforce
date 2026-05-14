public class D4signIntegrationTriggerHandler extends TriggerHandler{

    public override void afterInsert() {
        integrateD4signDocuments(Trigger.new);
        integrateD4signSigners(Trigger.new);
        integrateD4signBinaryFiles(Trigger.new);
    }

    public static void integrateD4signDocuments(List<D4signIntegration__e> events) {
        Set<Id> d4signDocumentIds = new Set<Id>();
        for (D4signIntegration__e ev : events) {
            if (!String.isEmpty(ev.D4signDocument__c)) d4signDocumentIds.add(ev.D4signDocument__c);
        }
        if (d4signDocumentIds.isEmpty()) return;
        System.enqueueJob(new D4signDocumentQueueableIntegration(new List<Id>(d4signDocumentIds)));
    }

    public static void integrateD4signSigners(List<D4signIntegration__e> events) {
        Set<Id> d4signSignerIds = new Set<Id>();
        for (D4signIntegration__e ev : events) {
            if (!String.isEmpty(ev.D4signSigner__c)) d4signSignerIds.add(ev.D4signSigner__c);
        }
        if (d4signSignerIds.isEmpty()) return;
        System.enqueueJob(new D4signSignerQueueableIntegration(new List<Id>(d4signSignerIds)));
    }
    
    public static void integrateD4signBinaryFiles(List<D4signIntegration__e> events) {
        Set<Id> d4signBinaryFileIds = new Set<Id>();
        for (D4signIntegration__e ev : events) {
            if (!String.isEmpty(ev.D4signBinaryFile__c)) d4signBinaryFileIds.add(ev.D4signBinaryFile__c);
        }
        if (d4signBinaryFileIds.isEmpty()) return;
        System.enqueueJob(new D4signBinaryFileQueueableIntegration(new List<Id>(d4signBinaryFileIds)));
    }

}