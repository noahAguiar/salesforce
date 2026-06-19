public with sharing class D4signBinaryFileQueueableIntegration 
    implements Queueable, Database.AllowsCallouts {
    
        private final List<Id> binIds;

    public D4signBinaryFileQueueableIntegration(List<Id> binIds) {
        this.binIds = binIds; 
    }

    public void execute(QueueableContext context) {

        List<D4signBinaryFile__c> bins =
            D4signBinaryFileDAO.getInstance().getByIds(new Set<Id>(binIds));

        D4signBinaryFileUpdateService.integrateD4signBinaryFiles(bins);
    }
}