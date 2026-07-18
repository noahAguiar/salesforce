public with sharing class Waiting {

    @InvocableMethod(label='Esperar tempo personalizado' description='Pausa a execução por X segundos')
    public static void esperarTempo(List<TempoInput> inputs) {
        for (TempoInput input : inputs) {
            Long inicio = DateTime.now().getTime();
            Long tempoMs = input.segundos * 1000;

            while (DateTime.now().getTime() - inicio < tempoMs) {
                // Espera ativa por X segundos
            }
        }
    }

    public class TempoInput {
        @InvocableVariable(label='Segundos para esperar')
        public Integer segundos;
    }
}