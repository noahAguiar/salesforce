public with sharing class D4SignDocumentoQueueableIntegration 
    implements Queueable, Database.AllowsCallouts {
    
        private final List<Id> binIds;

    public D4SignDocumentoQueueableIntegration(List<Id> binIds) {
        this.binIds = binIds; 
    }

    public void execute(QueueableContext context) {

        List<D4signDocumento__c> bins =
            D4signDocumentoDAO.getInstance().getByIds(new Set<Id>(binIds));

        D4signDocumentoUpdateService.integrateD4signDocumentos(bins);
    }
}