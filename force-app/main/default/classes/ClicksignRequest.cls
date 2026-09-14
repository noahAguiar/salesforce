public with sharing class ClicksignRequest {
    

    // metodo privado que vai retornar o metadata da clicksign para ser usado nos outros metodos
    private static AssinaturaDigital__mdt getClicksignSettings(){
        AssinaturaDigital__mdt clicksignSettings = [SELECT cryptKey__c, host__c, uuid_safe__c, token__c, secret__c FROM AssinaturaDigital__mdt WHERE DeveloperName = 'Clicksign' LIMIT 1];
        return clicksignSettings;
    }


    // ENDPOINTS PASTAS:
    public static CalloutDTO getAllFolders(){
        // EXEMPLO:
        // curl --request GET \
        // --url https://sandbox.clicksign.com/api/v3/folders \
        // --header 'Authorization: token__c' \
        // --header 'Content-type: application/vnd.api+json' \
        // --header 'accept: application/json'
        AssinaturaDigital__mdt clicksignSettings = getClicksignSettings();

        String url = clicksignSettings.host__c + 'folders';

        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setHeader('Content-Type', 'application/vnd.api+json');
        req.setHeader('accept', 'application/vnd.api+json');
        req.setHeader('Authorization', clicksignSettings.token__c);
        req.setTimeout(120000);
        // EXEMPLO DE RESPONSE:
            //{
                // "data": [],
                // "meta": {
                    // "record_count": 0
                // },
                // "links": {
                    // "first": "https://sandbox.clicksign.com/api/v3/folders?filter%5Bin_root%5D=true&page%5Bnumber%5D=1&page%5Bsize%5D=20",
                    // "last": "https://sandbox.clicksign.com/api/v3/folders?filter%5Bin_root%5D=true&page%5Bnumber%5D=1&page%5Bsize%5D=20"
                // }
            // }
        return send(req, 'Buscando todas as pastas da clicksign');
    }


    public static CalloutDTO postFolder(String folderName, String folderRootId){
        AssinaturaDigital__mdt clicksignSettings = getClicksignSettings();

        /*
        * Montagem do payload no padrão JSON:API da Clicksign
        */
        Map<String, Object> attributes = new Map<String, Object>{
            'name' => folderName
        };

        Map<String, Object> data = new Map<String, Object>{
            'type' => 'folders',
            'attributes' => attributes
        };

        // Se for subpasta, adiciona relacionamento
        if(folderRootId != null){
            Map<String, Object> relationshipData = new Map<String, Object>{
                'type' => 'folders',
                'id'   => folderRootId
            };

            Map<String, Object> relationships = new Map<String, Object>{
                'folder' => new Map<String, Object>{
                    'data' => relationshipData
                }
            };

            data.put('relationships', relationships);
        }

        Map<String, Object> payload = new Map<String, Object>{
            'data' => data
        };

        HttpRequest req = new HttpRequest();
        req.setEndpoint(clicksignSettings.host__c + 'folders');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/vnd.api+json');
        req.setHeader('accept', 'application/vnd.api+json');
        req.setHeader('Authorization', clicksignSettings.token__c);
        req.setBody(JSON.serialize(payload));
        req.setTimeout(120000);

        return send(req, 'Criando pasta na Clicksign');
    }


    // ENDPOINTS ENVELOPES
    public static CalloutDTO postEnvelope(
        String name,
        String defaultSubject,
        String defaultMessage,
        String locale,
        Boolean autoClose,
        String remindInterval,
        Boolean blockAfterRefusal,
        String folderId
    ){
        AssinaturaDigital__mdt settings = getClicksignSettings();

        Map<String, Object> attributes = new Map<String, Object>{
            'name' => name,
            'default_subject' => defaultSubject,
            'default_message' => defaultMessage,
            'locale' => locale,
            'auto_close' => autoClose,
            'remind_interval' => remindInterval,
            'block_after_refusal' => blockAfterRefusal
        };

        Map<String, Object> data = new Map<String, Object>{
            'type' => 'envelopes',
            'attributes' => attributes
        };

        // Só inclui a pasta se folderId estiver preenchido
        if (!String.isBlank(folderId)) {
            data.put(
                'relationships',
                new Map<String, Object>{
                    'folder' => new Map<String, Object>{
                        'data' => new Map<String, Object>{
                            'type' => 'folders',
                            'id'   => folderId
                        }
                    }
                }
            );
        }

        Map<String, Object> payload = new Map<String, Object>{
            'data' => data
        };

        HttpRequest req = new HttpRequest();
        req.setEndpoint(settings.host__c + 'envelopes');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/vnd.api+json');
        req.setHeader('accept', 'application/vnd.api+json');
        req.setHeader('Authorization', settings.token__c);
        req.setBody(JSON.serialize(payload));
        req.setTimeout(120000);

        return send(req, 'Criando envelope na Clicksign');
    }



    public static CalloutDTO patchEnvelope(
        String envelopeId,
        String name,
        String defaultSubject,
        String defaultMessage,
        String locale,
        Boolean autoClose,
        String remindInterval,
        Boolean blockAfterRefusal,
        String status,
        String folderId
    ){
        AssinaturaDigital__mdt settings = getClicksignSettings();

        Map<String, Object> attributes = new Map<String, Object>{
            'name' => name,
            'default_subject' => defaultSubject,
            'default_message' => defaultMessage,
            'locale' => locale,
            'auto_close' => autoClose,
            'remind_interval' => remindInterval,
            'block_after_refusal' => blockAfterRefusal,
            'status' => status
        };

        Map<String, Object> data = new Map<String, Object>{
            'type' => 'envelopes',
            'id'   => envelopeId,
            'attributes' => attributes
        };

        // Só inclui a pasta se folderId estiver preenchido
        if (!String.isBlank(folderId)) {
            data.put(
                'relationships',
                new Map<String, Object>{
                    'folder' => new Map<String, Object>{
                        'data' => new Map<String, Object>{
                            'type' => 'folders',
                            'id'   => folderId
                        }
                    }
                }
            );
        }

        Map<String, Object> payload = new Map<String, Object>{
            'data' => data
        };

        HttpRequest req = new HttpRequest();
        req.setEndpoint(settings.host__c + 'envelopes/' + envelopeId);
        req.setMethod('PATCH');
        req.setHeader('Content-Type', 'application/vnd.api+json');
        req.setHeader('accept', 'application/vnd.api+json');
        req.setHeader('Authorization', settings.token__c);
        req.setBody(JSON.serialize(payload));
        req.setTimeout(120000);

        return send(req, 'Atualizando envelope na Clicksign');
    }



    public static CalloutDTO deleteEnvelope(String envelopeId){
        AssinaturaDigital__mdt settings = getClicksignSettings();

        HttpRequest req = new HttpRequest();
        req.setEndpoint(settings.host__c + 'envelopes/' + envelopeId);
        req.setMethod('DELETE');
        req.setHeader('Content-Type', 'application/vnd.api+json');
        req.setHeader('accept', 'application/vnd.api+json');
        req.setHeader('Authorization', settings.token__c);
        req.setTimeout(120000);

        return send(req, 'Excluindo envelope na Clicksign');
    }

    public static CalloutDTO getEnvelope(String envelopeId){
        AssinaturaDigital__mdt settings = getClicksignSettings();

        HttpRequest req = new HttpRequest();
        req.setEndpoint(settings.host__c + 'envelopes/' + envelopeId);
        req.setMethod('GET');
        req.setHeader('Content-Type', 'application/vnd.api+json');
        req.setHeader('accept', 'application/vnd.api+json');
        req.setHeader('Authorization', settings.token__c);
        req.setTimeout(120000);

        return send(req, 'Buscando envelope na Clicksign');
    }


    // ENDPOINTS DOCUMENTOS
    public static CalloutDTO postDocument(
        String envelopeId,
        String fileName,
        String base64Content
    ){
        AssinaturaDigital__mdt settings = getClicksignSettings();

        Map<String, Object> attributes = new Map<String, Object>{
            'filename' => fileName,
            'content_base64' => 'data:application/pdf;base64,' + base64Content
        };

        Map<String, Object> payload = new Map<String, Object>{
            'data' => new Map<String, Object>{
                'type' => 'documents',
                'attributes' => attributes
            }
        };

        HttpRequest req = new HttpRequest();
        req.setEndpoint(settings.host__c + 'envelopes/' + envelopeId + '/documents');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/vnd.api+json');
        req.setHeader('accept', 'application/vnd.api+json');
        req.setHeader('Authorization', settings.token__c);
        req.setBody(JSON.serialize(payload));
        req.setTimeout(120000);

        return send(req, 'Criando documento na Clicksign');
    }


    public static CalloutDTO patchDocument(
        String envelopeId,
        String documentId,
        String status
    ){
        AssinaturaDigital__mdt settings = getClicksignSettings();

        Map<String, Object> payload = new Map<String, Object>{
            'data' => new Map<String, Object>{
                'type' => 'documents',
                'id'   => documentId,
                'attributes' => new Map<String, Object>{
                    'status' => status
                }
            }
        };

        HttpRequest req = new HttpRequest();
        req.setEndpoint(
            settings.host__c +
            'envelopes/' + envelopeId +
            '/documents/' + documentId
        );
        req.setMethod('PATCH');
        req.setHeader('Content-Type', 'application/vnd.api+json');
        req.setHeader('accept', 'application/vnd.api+json');
        req.setHeader('Authorization', settings.token__c);
        req.setBody(JSON.serialize(payload));
        req.setTimeout(120000);

        return send(req, 'Atualizando documento na Clicksign');
    }


    public static CalloutDTO deleteDocument(
        String envelopeId,
        String documentId
    ){
        AssinaturaDigital__mdt settings = getClicksignSettings();

        HttpRequest req = new HttpRequest();
        req.setEndpoint(
            settings.host__c +
            'envelopes/' + envelopeId +
            '/documents/' + documentId
        );
        req.setMethod('DELETE');
        req.setHeader('Content-Type', 'application/vnd.api+json');
        req.setHeader('accept', 'application/vnd.api+json');
        req.setHeader('Authorization', settings.token__c);
        req.setTimeout(120000);

        return send(req, 'Excluindo documento na Clicksign');
    }


    public static CalloutDTO getDocument(
        String envelopeId,
        String documentId
    ){
        AssinaturaDigital__mdt settings = getClicksignSettings();

        HttpRequest req = new HttpRequest();
        req.setEndpoint(
            settings.host__c +
            'envelopes/' + envelopeId +
            '/documents/' + documentId
        );
        req.setMethod('GET');
        req.setHeader('Content-Type', 'application/vnd.api+json');
        req.setHeader('accept', 'application/vnd.api+json');
        req.setHeader('Authorization', settings.token__c);
        req.setTimeout(120000);

        return send(req, 'Buscando documento na Clicksign');
    }


    
    
    //ENDPOINTS SIGNATÁRIOS
    public static CalloutDTO postSigner(
        String envelopeId,
        String name,
        String email,
        String phoneNumber,
        Date birthday,
        String documentation,
        Boolean hasDocumentation,
        Boolean locationRequiredEnabled,
        Boolean refusable,
        Integer groupNumber
    ){
        AssinaturaDigital__mdt settings = getClicksignSettings();

        Map<String, Object> attributes = new Map<String, Object>{
            'name' => name,
            'email' => email,
            'phone_number' => phoneNumber,
            'birthday' => birthday,
            'documentation' => documentation,
            'has_documentation' => hasDocumentation,
            'location_required_enabled' => locationRequiredEnabled,
            'refusable' => refusable
        };

        // Group é opcional
        if(groupNumber != null){
            attributes.put('group', groupNumber);
        }

        Map<String, Object> payload = new Map<String, Object>{
            'data' => new Map<String, Object>{
                'type' => 'signers',
                'attributes' => attributes
            }
        };

        HttpRequest req = new HttpRequest();
        req.setEndpoint(settings.host__c + 'envelopes/' + envelopeId + '/signers');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/vnd.api+json');
        req.setHeader('accept', 'application/vnd.api+json');
        req.setHeader('Authorization', settings.token__c);
        req.setBody(JSON.serialize(payload));
        req.setTimeout(120000);

        return send(req, 'Criando signatário na Clicksign');
    }


    public static CalloutDTO deleteSigner(
        String envelopeId,
        String signerId
    ){
        AssinaturaDigital__mdt settings = getClicksignSettings();

        HttpRequest req = new HttpRequest();
        req.setEndpoint(
            settings.host__c +
            'envelopes/' + envelopeId +
            '/signers/' + signerId
        );
        req.setMethod('DELETE');
        req.setHeader('Content-Type', 'application/vnd.api+json');
        req.setHeader('accept', 'application/vnd.api+json');
        req.setHeader('Authorization', settings.token__c);
        req.setTimeout(120000);

        return send(req, 'Excluindo signatário na Clicksign');
    }
    
    public static CalloutDTO getSigner(
        String envelopeId,
        String signerId
    ){
        AssinaturaDigital__mdt settings = getClicksignSettings();

        HttpRequest req = new HttpRequest();
        req.setEndpoint(
            settings.host__c +
            'envelopes/' + envelopeId +
            '/signers/' + signerId
        );
        req.setMethod('GET');
        req.setHeader('Content-Type', 'application/vnd.api+json');
        req.setHeader('accept', 'application/vnd.api+json');
        req.setHeader('Authorization', settings.token__c);
        req.setTimeout(120000);

        return send(req, 'Buscando signatário na Clicksign');
    }


    //ENDPOINTS REQUISITOS
    public static CalloutDTO postRequirement(
        String envelopeId,
        String action,
        Map<String, Object> attributes,
        String documentId,
        String signerId
    ){
        AssinaturaDigital__mdt settings = getClicksignSettings();

        Map<String, Object> payload = new Map<String, Object>{
            'data' => new Map<String, Object>{
                'type' => 'requirements',
                'attributes' => attributes,
                'relationships' => new Map<String, Object>{
                    'document' => new Map<String, Object>{
                        'data' => new Map<String, Object>{
                            'type' => 'documents',
                            'id' => documentId
                        }
                    },
                    'signer' => new Map<String, Object>{
                        'data' => new Map<String, Object>{
                            'type' => 'signers',
                            'id' => signerId
                        }
                    }
                }
            }
        };

        HttpRequest req = new HttpRequest();
        req.setEndpoint(settings.host__c + 'envelopes/' + envelopeId + '/requirements');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/vnd.api+json');
        req.setHeader('accept', 'application/vnd.api+json');
        req.setHeader('Authorization', settings.token__c);
        req.setBody(JSON.serialize(payload));
        req.setTimeout(120000);

        return send(req, 'Criando requirement (' + action + ') na Clicksign');
    }

    public static CalloutDTO deleteRequirement(
        String envelopeId,
        String requirementId
    ){
        AssinaturaDigital__mdt settings = getClicksignSettings();

        HttpRequest req = new HttpRequest();
        req.setEndpoint(
            settings.host__c +
            'envelopes/' + envelopeId +
            '/requirements/' + requirementId
        );
        req.setMethod('DELETE');
        req.setHeader('Content-Type', 'application/vnd.api+json');
        req.setHeader('accept', 'application/vnd.api+json');
        req.setHeader('Authorization', settings.token__c);
        req.setTimeout(120000);

        return send(req, 'Excluindo requirement na Clicksign');
    }


    public static CalloutDTO postBulkRequirements(
        String envelopeId,
        String documentId,
        String signerId,
        String role,
        String auth,
        String pages
    ){
        AssinaturaDigital__mdt settings = getClicksignSettings();

        List<Object> operations = new List<Object>{
            // QUALIFICAÇÃO
            new Map<String, Object>{
                'op' => 'add',
                'data' => new Map<String, Object>{
                    'type' => 'requirements',
                    'attributes' => new Map<String, Object>{
                        'action' => 'agree',
                        'role' => role
                    },
                    'relationships' => buildRequirementRelationships(documentId, signerId)
                }
            },
            // AUTENTICAÇÃO
            new Map<String, Object>{
                'op' => 'add',
                'data' => new Map<String, Object>{
                    'type' => 'requirements',
                    'attributes' => new Map<String, Object>{
                        'action' => 'provide_evidence',
                        'auth' => auth
                    },
                    'relationships' => buildRequirementRelationships(documentId, signerId)
                }
            },
            // RÚBRICA
            new Map<String, Object>{
                'op' => 'add',
                'data' => new Map<String, Object>{
                    'type' => 'requirements',
                    'attributes' => new Map<String, Object>{
                        'action' => 'rubricate',
                        'pages' => pages
                    },
                    'relationships' => buildRequirementRelationships(documentId, signerId)
                }
            }
        };

        Map<String, Object> payload = new Map<String, Object>{
            'atomic:operations' => operations
        };

        HttpRequest req = new HttpRequest();
        req.setEndpoint(settings.host__c + 'envelopes/' + envelopeId + '/bulk_requirements');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/vnd.api+json');
        req.setHeader('accept', 'application/vnd.api+json');
        req.setHeader('Authorization', settings.token__c);
        req.setBody(JSON.serialize(payload));
        req.setTimeout(120000);

        return send(req, 'Criando requirements em BULK na Clicksign');
    }

    public static CalloutDTO postNotification(
        String envelopeId,
        String signerId,
        String message
    ){
        AssinaturaDigital__mdt settings = getClicksignSettings();

        HttpRequest req = new HttpRequest();

        if(!String.isBlank(signerId)){
            req.setEndpoint(
                settings.host__c +
                'envelopes/' + envelopeId +
                '/signers/' + signerId +
                '/notifications'
            );
        } else {
            req.setEndpoint(
                settings.host__c +
                'envelopes/' + envelopeId +
                '/notifications'
            );
        }
        
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/vnd.api+json');
        req.setHeader('accept', 'application/vnd.api+json');
        req.setHeader('Authorization', settings.token__c);

        
        Map<String, Object> attributes = new Map<String, Object>{
            'message' => message
        };
        
        Map<String, Object> payload = new Map<String, Object>{
            'data' => new Map<String, Object>{
                'type' => 'notifications',
                'attributes' => attributes
            }
        };
        

        req.setBody(JSON.serialize(payload));
        req.setTimeout(120000);

        return send(req, 'Encaminhando notificação');
    }

    
    private static Map<String, Object> buildRequirementRelationships(
        String documentId,
        String signerId
    ){
        return new Map<String, Object>{
            'document' => new Map<String, Object>{
                'data' => new Map<String, Object>{
                    'type' => 'documents',
                    'id' => documentId
                }
            },
            'signer' => new Map<String, Object>{
                'data' => new Map<String, Object>{
                    'type' => 'signers',
                    'id' => signerId
                }
            }
        };
    }



    private static CalloutDTO send(HttpRequest req, String operation) {
        CalloutDTO dto = new CalloutDTO();
        dto.request = req;
        dto.endpoint = req.getEndpoint();
        dto.method = req.getMethod();
        dto.executedAt = Datetime.now();
        dto.integrationName = 'D4Sign';
        dto.operation = operation;

        Long start = DateTime.now().getTime();

        try {
            Http http = new Http();
            HttpResponse res = http.send(req);

            dto.response = res;
            dto.statusCode = res.getStatusCode();
            dto.responseBody = res.getBody();
            dto.durationMs = DateTime.now().getTime() - start;
            dto.success = dto.isSuccess();
        } catch (Exception e) {
            dto.durationMs = DateTime.now().getTime() - start;
            dto.markError(e);
        }

        return dto;
    }
}