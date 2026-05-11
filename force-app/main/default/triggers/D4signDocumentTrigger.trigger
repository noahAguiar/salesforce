trigger D4signDocumentTrigger on D4signDocument__c (before insert, before update, before delete, after insert, after update, after delete) {
    new D4signDocumentTriggerHandler().run();
}