public with sharing class D4signLoteService {

    // =========================================
    // 1. CRIAR BINARY FILES
    // =========================================
    public static void criarBinaryFiles(Integer quantidade) {

        List<D4signBinaryFile__c> binaries = new List<D4signBinaryFile__c>();

        for (Integer i = 1; i <= quantidade; i++) {
            binaries.add(new D4signBinaryFile__c(
                Name = 'Documento Teste ' + Datetime.now().getTime() + '_' + i,
                AdicionarAnexo__c = true,
                ContentDocumentId__c = '069bm00000KLOLaAAP',
                mimeType__c = 'application/pdf'
            ));
        }

        insert binaries;

        System.debug('Binary Files criados: ' + binaries.size());
    }


    // =========================================
    // 2. CRIAR SIGNATÁRIOS (BUSCA binary)
    // =========================================
    public static void criarSignatarios(Integer quantidade) {

        // Apenas binaries com DocumentId preenchido (já passou na API)
        List<D4signBinaryFile__c> binaries = [
            SELECT Id, DocumentId__c, Name
            FROM D4signBinaryFile__c
            WHERE DocumentId__c != NULL
            ORDER BY CreatedDate DESC
            LIMIT :quantidade
        ];

        List<D4signSigner__c> signers = new List<D4signSigner__c>();

        Integer i = 1;

        for (D4signBinaryFile__c bin : binaries) {

            signers.add(new D4signSigner__c(
                Name = 'Signatário Teste',
                D4sign_sms_number__c = '16996420887',
                D4signAct__c = '1',
                D4signEmail__c = 'email' + i + '@teste.com',
                documentId__c = bin.DocumentId__c, // ainda necessário pra API
                ClicksignIntegrar__c = true
            ));

            i++;
        }

        insert signers;

        System.debug('Signatários criados: ' + signers.size());
    }


    // =========================================
    // 3. CRIAR DOCUMENTOS (LOOKUP REAL)
    // =========================================
    public static void criarDocumentosEnvio(Integer quantidade) {

        // Binary Files válidos
        List<D4signBinaryFile__c> binaries = [
            SELECT Id, DocumentId__c
            FROM D4signBinaryFile__c
            WHERE DocumentId__c != NULL
            ORDER BY CreatedDate DESC
            LIMIT :quantidade
        ];

        // Signers válidos (já processados pela API)
        List<D4signSigner__c> signers = [
            SELECT Id, documentId__c
            FROM D4signSigner__c
            WHERE documentId__c != NULL
            ORDER BY CreatedDate DESC
            LIMIT :quantidade
        ];

        // Mapear signer pelo documentId
        Map<String, D4signSigner__c> signerPorDocumento = new Map<String, D4signSigner__c>();

        for (D4signSigner__c s : signers) {
            signerPorDocumento.put(s.documentId__c, s);
        }

        List<D4signDocument__c> docs = new List<D4signDocument__c>();

        for (D4signBinaryFile__c bin : binaries) {

            if (!signerPorDocumento.containsKey(bin.DocumentId__c)) {
                continue;
            }

            D4signSigner__c signer = signerPorDocumento.get(bin.DocumentId__c);

            docs.add(new D4signDocument__c(
                Name = 'Documento Teste',
                D4sign_BinaryFile__c = bin.Id, 
                D4sign_Signer__c = signer.Id,
                D4sign_document_n__c = false,
                D4sign_message__c = 'Prezado(a), você foi atribuído como signatário do documento.',
                D4sign_skip_email__c = '0',
                D4signFile__c = 'PDF',
                D4signWorkFlow__c = '1',
                EnviarPara__c = 'Email',
                Fase__c = '1 - Processando',
                ClicksignIntegrar__c = true,
                Ativar__c = true,
                language__c = 'pt',
                sign_limit_date__c = Date.today().addDays(7)
            ));
        }

        insert docs;

        System.debug('Documentos enviados: ' + docs.size());
    }
}