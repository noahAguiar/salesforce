trigger ClicksignAutenticacaoTrigger on ClicksignAutenticacao__c (before insert, before update, before delete, after insert, after update, after delete) {
    new ClicksignAutenticacaoTriggerHandler().run();
}