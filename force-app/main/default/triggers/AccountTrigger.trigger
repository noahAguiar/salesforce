trigger AccountTrigger on Account (before update) {
    if (Trigger.isBefore && Trigger.isUpdate) {
        AccountTriggerHandler.updateAccount(Trigger.oldMap, Trigger.new); // Chama a classe handler passando os mapas old e new
    }
}