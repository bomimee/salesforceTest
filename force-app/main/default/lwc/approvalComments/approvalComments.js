import { LightningElement, api,wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import apexSetComments from '@salesforce/apex/ApprovalController.setComments';
export default class ApprovalComments extends LightningElement {
    
    @api reocrdId;
    approvalList = [];
    targetObjectName ='';
    intervalId;
    isView= false;
    connectedCallback() {
        this.setComments();
        this.setCss();
        this.getInterval();
        this.setModal();
        setTimeout(() => {
            clearInterval(this.intervalId);
            console.log('인터벌 중지');
        }, 5000);
    }
    renderedCallback(){
        this.setCss();
        this.setModal();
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

    disconnectedCallback() {
        this.targetObjectName ='';
        clearInterval(this.intervalId);
        if (this._headerMO) {
            this._headerMO.disconnect();
            this._headerMO = null;
        }
        if(this.modalHeader) {
            this.modalHeader.disconnect();
            this.modalHeader = null;
        }
    }

    setComments() {
        apexSetComments({
            recordId : this.recordId,
        }).then((result) => {
            //console.log(result[0].targetObjectId,' test111');
            if(result.length > 0) {
                this.targetObjectName = result[0].targetObjectId; 
                if (result[0].ApproverType == 'Buyer') {
                    this.approvalList = result.slice(1); // 0번 빼고 1번부터 끝까지 잘라서 담기
                } else {
                    this.approvalList = result;           // 그대로 전체 담기
                }
                console.log(JSON.stringify( this.approvalList),' test111');
                //this.approvalList = result;
                this.isView = true;
                this.setCss();
            } 
        }).catch((error) => {
            console.log(error, ' < === approval Comments error');
        });
    }
    
    setCss() {
        console.log('this.targetObjectName :: ',this.targetObjectName);
        if(this.targetObjectName =='MediaPlan__c') {
            // const card = document.querySelector('[data-aura-class="forceBaseCard runtime_approval_processCommentsCard"]');
            // if(card) {
            //     console.log(card.style.display,' :: card.style.display');
            //     card.style.display = 'none';
            //     // if(card.style.display !='none') {
                    
            //     // }
            // }
            const id = 'hide-approval-comments-style';
            if (document.getElementById(id)) return;
            const style = document.createElement('style');
            style.id = id;
            style.textContent = `
                /* data-aura-class 에 저 두 토큰이 모두 포함된 카드 숨김 */
                [data-component-id="runtime_approval_process_commentsCard"] {
                display: none !important;
                }
            `;
            document.head.appendChild(style);
            this.setHeader();
            console.log('setCss if' );
        } else {
            const id = 'hide-approval-comments-style';
            const styleEl = document.getElementById(id);
            if (styleEl) {
                styleEl.remove(); // 주입했던 숨김 스타일 제거
                console.log('숨김 스타일 제거');
            }
           
            console.log('setCss else' );
        }

    }
    
    getInterval() {
        this.intervalId = setInterval(() => {
            const card = document.querySelector('[data-component-id="runtime_approval_process_commentsCard"]');
            if(this.targetObjectName =='MediaPlan__c') {
                
                if (card) {
                    card.style.display = 'none';
                    //onsole.log('카드 숨김 처리됨');
                    this.setHeader();
                }
            } else {
                if (card) {
                    card.style.removeProperty('display');
                    //console.log('카드 숨김 처리취소');
                }
            }
        }, 500);
    }
    
    // 클래스 필드로 옵저버 핸들 저장(선택)
    _headerMO;

    /** 표준 화면 헤더 텍스트 패치: 엘리먼트가 생기는 타이밍에 맞춰 1회 적용 */
    setHeader() {
        const TEXT = 'Order Request Cancellation';
        const selector1 = 'span.runtime_approval_processOutputName';
        const selector2 = '[data-aura-class="uiOutputText runtime_approval_processOutputName"]';
        const headerEle = document.querySelector(selector2);
        // 실제 적용 로직(있으면 바꾸고 true 반환)
        const apply = () => {
            const el  = document.querySelector(selector1);
            const el2 = document.querySelector(selector2);
            let changed = false;
            //console.log(el2.textContent, ' test111');
            //console.log(el.textContent,' <=== test');
            if (el2) {
                const newEl = document.createElement('span');
                newEl.className = 'uiOutputText runtime_approval_processOutputName';
                //newEl.setAttribute('data-aura-class', 'uiOutputText runtime_approval_processOutputName');
                newEl.textContent = 'Order Request Cancellation';
                // 1) 원본 "바로 앞"에 새 노드 삽입
                headerEle?.parentNode?.insertBefore(newEl, headerEle);
                // 2) 원본 제거
                headerEle?.remove(); // 또는 headerEle.parentNode.removeChild(headerEle);
                changed = true;
                return changed;
            };
        }
        // 1) 이미 DOM에 있으면 즉시 적용하고 종료
        if (apply()) return;

        // 2) 아직 없으면 등장할 때까지 관찰 → 적용되면 해제
        this._headerMO = new MutationObserver((mutations, obs) => {
            if (apply()) {
                obs.disconnect();
                this._headerMO = null;
            }
        });

        this._headerMO.observe(document.body, { childList: true, subtree: true });

        // 3) 안전타이머: 10초 후 자동 해제(필요 시 시간 조절)
        setTimeout(() => {
            if (this._headerMO) {
                this._headerMO.disconnect();
                this._headerMO = null;
            }
        }, 5000);
    }

    modalHeader;
    approvalTypeText ='';
    /** 표준 화면 헤더 텍스트 패치: 엘리먼트가 생기는 타이밍에 맞춰 1회 적용 */
    setModal() {
        const TEXT = ' Order Request Cancellation';
        const selector1 = '[class="title slds-text-heading_medium slds-hyphenate"]';
        const apply = () => {
            const el  = document.querySelector(selector1);            
            let changed = false;

            if (el) {
                el.textContent = el.textContent.replace('Media Plan', ` ${TEXT}`);
                changed = true;
            }
            return changed;
        };

        if (apply()) return;

        // 2) 아직 없으면 등장할 때까지 관찰 → 적용되면 해제
        this.modalHeader = new MutationObserver((mutations, obs) => {
            if (apply()) {
                //obs.disconnect();
                this.modalHeader = null;
            }
        });

        this.modalHeader.observe(document.body, { childList: true, subtree: false});

        // // 3) 안전타이머: 10초 후 자동 해제(필요 시 시간 조절)
        // setTimeout(() => {
        //     if (this.modalHeader) {
        //         this.modalHeader.disconnect();
        //         this.modalHeader = null;
        //     }
        // }, 5000);
    }

}