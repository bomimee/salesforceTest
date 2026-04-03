global class FeeOrderIOCreateSchedule implements Schedulable{
    /*
    System.schedule('FeeOrderIOCreate Job-00', '0 0 * * * ?', new FeeOrderIOCreateSchedule());
    System.schedule('FeeOrderIOCreate Job-05', '0 5 * * * ?', new FeeOrderIOCreateSchedule());
    System.schedule('FeeOrderIOCreate Job-10', '0 10 * * * ?', new FeeOrderIOCreateSchedule());
    System.schedule('FeeOrderIOCreate Job-15', '0 15 * * * ?', new FeeOrderIOCreateSchedule());
    System.schedule('FeeOrderIOCreate Job-20', '0 20 * * * ?', new FeeOrderIOCreateSchedule());
    System.schedule('FeeOrderIOCreate Job-25', '0 25 * * * ?', new FeeOrderIOCreateSchedule());
    System.schedule('FeeOrderIOCreate Job-30', '0 30 * * * ?', new FeeOrderIOCreateSchedule());
    System.schedule('FeeOrderIOCreate Job-35', '0 35 * * * ?', new FeeOrderIOCreateSchedule());
    System.schedule('FeeOrderIOCreate Job-40', '0 40 * * * ?', new FeeOrderIOCreateSchedule());
    System.schedule('FeeOrderIOCreate Job-45', '0 45 * * * ?', new FeeOrderIOCreateSchedule());
    System.schedule('FeeOrderIOCreate Job-50', '0 50 * * * ?', new FeeOrderIOCreateSchedule());
    System.schedule('FeeOrderIOCreate Job-55', '0 55 * * * ?', new FeeOrderIOCreateSchedule());
    */
    global void execute(SchedulableContext SC){ 
        Database.executeBatch(new FeeOrderIOCreateBatch(), 500);
    }
 }