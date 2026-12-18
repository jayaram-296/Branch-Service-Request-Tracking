/**
 * @description Contract for routing Service Request records and applying SLA defaults.
 */
public interface IServiceRequestRouter {
    void applyRoutingAndSla(List<Service_Request__c> requests);
}
