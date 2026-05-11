trigger D4signBinaryFileTrigger on D4signBinaryFile__c (before insert, before update, before delete, after insert, after update, after delete) {
    new D4signBinaryFileTriggerHandler().run();
}