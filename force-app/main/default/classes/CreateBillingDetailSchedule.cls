global class CreateBillingDetailSchedule implements Schedulable{
    // System.schedule('CreateBillingDetail Job-00', '0 0 * * * ?', new CreateBillingDetailSchedule());
    // System.schedule('CreateBillingDetail Job-05', '0 5 * * * ?', new CreateBillingDetailSchedule());
    // System.schedule('CreateBillingDetail Job-10', '0 10 * * * ?', new CreateBillingDetailSchedule());
    // System.schedule('CreateBillingDetail Job-15', '0 15 * * * ?', new CreateBillingDetailSchedule());
    // System.schedule('CreateBillingDetail Job-20', '0 20 * * * ?', new CreateBillingDetailSchedule());
    // System.schedule('CreateBillingDetail Job-25', '0 25 * * * ?', new CreateBillingDetailSchedule());
    // System.schedule('CreateBillingDetail Job-30', '0 30 * * * ?', new CreateBillingDetailSchedule());
    // System.schedule('CreateBillingDetail Job-35', '0 35 * * * ?', new CreateBillingDetailSchedule());
    // System.schedule('CreateBillingDetail Job-40', '0 40 * * * ?', new CreateBillingDetailSchedule());
    // System.schedule('CreateBillingDetail Job-45', '0 45 * * * ?', new CreateBillingDetailSchedule());
    // System.schedule('CreateBillingDetail Job-50', '0 50 * * * ?', new CreateBillingDetailSchedule());
    // System.schedule('CreateBillingDetail Job-55', '0 55 * * * ?', new CreateBillingDetailSchedule());
    global void execute(SchedulableContext SC){ 
        Database.executeBatch(new BillingDetailCreateBatch(), 500);
    }
 }