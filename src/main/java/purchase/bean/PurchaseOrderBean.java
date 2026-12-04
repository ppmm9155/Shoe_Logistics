package purchase.bean;

import java.sql.Timestamp;

public class PurchaseOrderBean {

    private long po_id;
    private long supply_id;
    private long storage_id;
    private long product_id;
    private long order_quantity;
    private Long order_unit_price;
    private String request_user_id;
    private String approve_user_id;
    private String order_status;
    private Timestamp requested_at;
    private Timestamp approved_at;
    private Timestamp expected_at;
    private String decision_reason;
	public long getPo_id() {
		return po_id;
	}
	public void setPo_id(long po_id) {
		this.po_id = po_id;
	}
	public long getSupply_id() {
		return supply_id;
	}
	public void setSupply_id(long supply_id) {
		this.supply_id = supply_id;
	}
	public long getStorage_id() {
		return storage_id;
	}
	public void setStorage_id(long storage_id) {
		this.storage_id = storage_id;
	}
	public long getProduct_id() {
		return product_id;
	}
	public void setProduct_id(long product_id) {
		this.product_id = product_id;
	}
	public long getOrder_quantity() {
		return order_quantity;
	}
	public void setOrder_quantity(long order_quantity) {
		this.order_quantity = order_quantity;
	}
	public Long getOrder_unit_price() {
		return order_unit_price;
	}
	public void setOrder_unit_price(Long order_unit_price) {
		this.order_unit_price = order_unit_price;
	}
	public String getRequest_user_id() {
		return request_user_id;
	}
	public void setRequest_user_id(String request_user_id) {
		this.request_user_id = request_user_id;
	}
	public String getApprove_user_id() {
		return approve_user_id;
	}
	public void setApprove_user_id(String approve_user_id) {
		this.approve_user_id = approve_user_id;
	}
	public String getOrder_status() {
		return order_status;
	}
	public void setOrder_status(String order_status) {
		this.order_status = order_status;
	}
	public Timestamp getRequested_at() {
		return requested_at;
	}
	public void setRequested_at(Timestamp requested_at) {
		this.requested_at = requested_at;
	}
	public Timestamp getApproved_at() {
		return approved_at;
	}
	public void setApproved_at(Timestamp approved_at) {
		this.approved_at = approved_at;
	}
	public Timestamp getExpected_at() {
		return expected_at;
	}
	public void setExpected_at(Timestamp expected_at) {
		this.expected_at = expected_at;
	}
	public String getDecision_reason() {
		return decision_reason;
	}
	public void setDecision_reason(String decision_reason) {
		this.decision_reason = decision_reason;
	}

}