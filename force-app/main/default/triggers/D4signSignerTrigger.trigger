trigger D4signSignerTrigger on D4signSigner__c (before insert, before update, before delete, after insert, after update, after delete) {
    new D4signSignerTriggerHandler().run();
}