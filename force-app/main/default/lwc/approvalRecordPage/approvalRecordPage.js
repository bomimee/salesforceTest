import { LightningElement, track, api, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import apexGetURL from '@salesforce/apex/ApprovalController.getUrl';
import { NavigationMixin } from 'lightning/navigation';
export default class ApprovalRecordPage extends NavigationMixin(LightningElement) {
    @api reocrdId;
    isUrl = false;
    connectedCallback() {}

    renderedCallback() {
        console.log(this.recordId,' :: this.recordId');
        if(!this.isUrl) {
            this.getUrl();
        }
    }
    _pageRef;
    @wire(CurrentPageReference)
    setPageRef(pr) {
        this._pageRef = pr;
        // (2) 표준 레코드 페이지라면 여기에도 있음
        if (!this.recordId) {
            this.recordId = pr?.attributes?.recordId || pr?.state?.recordId || null;
        }

        
    }
    getUrl() {
        apexGetURL({
            recordId : this.recordId,
        }).then((result) => {
           console.log(result+ ' resul1!!t');
           this.isUrl = true;
            if(result !='') {
                //window.location.href = result;//`/lightning/r/ProcessInstanceWorkitem/${this.recordId}/view}`;
                this.goRecordView(result, '');
            }
            // const headerEle = document.querySelector(selector2);
            // if (headerEle) {
            //     let cloneEl = headerEle.cloneNode(true);
            //     cloneEl.textContent = TEXT;
            //     console.log(cloneEl.textContent,' :: test');
            //     //el2.style.display ='';
            //     headerEle.parentNode.replaceChild(cloneEl, headerEle);
            // }
        }).catch((error) => {
            console.log(error, ' < === approval RecordPage  error');
        });
    }

    goRecordView(recordId, objectApiName) {
        this[NavigationMixin.Navigate]({ type: 'standard__webPage', attributes: { url : recordId } });
        // this[NavigationMixin.GenerateUrl]({
        //     type: 'standard__recordPage',
        //     attributes: {
        //         url : recordId,
        //         actionName: 'view',
        //         objectApiName : 'ProcessInstanceWorkitem'
        //     }
        // }).then(url => {
        //     console.log('생성된 URL:', url);
        //     //window.location.href = `/lightning/r/ProcessInstanceWorkitem/${recordId}/view}`;
        //     // 여기서 url을 변수에 저장하거나, 화면에 뿌릴 수 있음
        // });

        console.log('recordId:', recordId);
        console.log('nav fn:', this[NavigationMixin.Navigate]);
    }
}