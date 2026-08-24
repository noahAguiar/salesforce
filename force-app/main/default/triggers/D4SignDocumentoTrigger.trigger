trigger D4SignDocumentoTrigger on D4SignDocumento__c (before insert, before update, before delete, after insert, after update, after delete) {
    new D4SignDocumentoTriggerHandler().run();
}