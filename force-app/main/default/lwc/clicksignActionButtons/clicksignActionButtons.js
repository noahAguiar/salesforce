import { LightningElement, api } from 'lwc';
import {
    FlowAttributeChangeEvent,
    FlowNavigationNextEvent
} from 'lightning/flowSupport';

export default class ActionButtons extends LightningElement {

    @api recordId;
    @api status;
    @api selectedAction;
    @api availableActions;

    get actions() {
        switch ((this.status || '').toLowerCase()) {

            case 'draft':
                return [{
                    label: 'Ativar Envelope',
                    value: 'Ativar Envelope',
                    cssClass: 'btn btn-success'
                }];

            case 'canceled':
                return [{
                    label: 'Reaproveitar Documento',
                    value: 'Reaproveitar Documento',
                    cssClass: 'btn btn-warning'
                }];

            case 'closed':
                return [
                    {
                        label: 'Gerar Novo Documento',
                        value: 'Gerar Novo Documento',
                        cssClass: 'btn btn-primary'
                    },
                    {
                        label: 'Visualizar Documento Assinado',
                        value: 'Visualizar Documento Assinado',
                        cssClass: 'btn btn-secondary'
                    }
                ];

            case 'running':
                return [
                    {
                        label: 'Cancelar Documento',
                        value: 'Cancelar Documento',
                        cssClass: 'btn btn-danger'
                    },
                    {
                        label: 'Reenviar Notificação',
                        value: 'Reenviar Notificação',
                        cssClass: 'btn btn-info'
                    }
                ];

            default:
                return [];
        }
    }

    handleClick(event) {

        const value = event.currentTarget.dataset.value;

        // ação especial para download
        if (value === 'Visualizar Documento Assinado') {

            window.open(
                `/apex/ClicksignVisualizarDocumento?envId=${this.recordId}`,
                '_blank'
            );

            return;
        }

        this.selectedAction = value;

        this.dispatchEvent(
            new FlowAttributeChangeEvent(
                'selectedAction',
                value
            )
        );

        if (
            this.availableActions &&
            this.availableActions.includes('NEXT')
        ) {
            this.dispatchEvent(
                new FlowNavigationNextEvent()
            );
        }
    }
}