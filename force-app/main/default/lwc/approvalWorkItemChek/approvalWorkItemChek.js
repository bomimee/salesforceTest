import { LightningElement,api,wire } from 'lwc';
import { subscribe, unsubscribe, onError } from 'lightning/empApi';
import { NavigationMixin } from 'lightning/navigation';
import apexGetStepId from '@salesforce/apex/ApprovalController.getStepId';
export default class ApprovalWorkItemChek extends NavigationMixin(LightningElement) {
    channelName =`/topic/ProcessStepUpdates`;

    subscription = null;
    @api recordId
    
    processInstanceId = '';
    targetObjectId ='';
    connectedCallback() {
        apexGetStepId({
            workItemId : this.recordId
        }).then( result => {
            this.processInstanceId = result['ProcessInstanceId'];
            this.targetObjectId = result['TargetObjectId'];
            
            this.handleSubscribe();
            onError(error => {
                console.error('EMP API error: ', JSON.stringify(error));
            });
        }).catch(error => {
            console.log(JSON.stringify(error), ' error');
        });
    }

    // Change Data Capture 구독
    handleSubscribe() {
        console.log(' 구독 설정')
        subscribe(this.channelName, -1, message => {
            console.log(JSON.stringify(message),' ::: message');
            console.log(this.processInstanceId,' this; processInstanceId');
            const sobject = message.data.sobject;
            const changedId = sobject?.Id;
            apexGetStepId({
                workItemId : this.recordId
            }).then( result => {
                console.log(result,' :: result');
                if(result) {
                    if(changedId == this.targetObjectId) {
                        this.goRecordView(this.processInstanceId);
                    }
                }
            }).catch(error => {
                console.log(JSON.stringify(error), ' error');
            });
                
            
            // console.log(JSON.stringify(message) + ' :: Chage Data Capture message');
            // console.log(JSON.stringify(message.data.payload.ChangeEventHeader.recordIds[0]) + ' :: Chage Data Capture로');
            // console.log(message.data.payload.ChangeEventHeader.ProcessInstanceId + ' :: processInstanceId');
            // console.log(this.processInstanceId, ' :: processInstanceId this.');
            // if( changedId==this.processInstanceId ) {
                
                
            //     //this.goRecordView(message.data.payload.ChangeEventHeader.recordIds[0]);
            // }
        }).then(response => {
            console.log(response,' :: response');
            this.subscription = response;
            
        });
    }

    goRecordView(recordId) {
        console.log(recordId + ' :: processInstanceStep');
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: `/lightning/r/ProcessInstanceStep/${recordId}/view`
                // 또는 구버전 상대경로: `/${recordId}`
            }
        });
    }

    disconnectedCallback() {
        if (this.subscription) {
            unsubscribe(this.subscription, response => {
                console.log('Unsubscribed from channel: ', JSON.stringify(response));
            }).then(response => {
                console.log('Unsubscribed from channel: ',response);
                this.subscription = null;    
            });
            
        }
    }
}