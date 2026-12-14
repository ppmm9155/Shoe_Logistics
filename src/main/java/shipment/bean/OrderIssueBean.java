package shipment.bean;

import java.sql.Timestamp;

public class OrderIssueBean {
	// 업무 문제 (order_issues)
	private long issue_id, po_id;
	private String issue_type, title, reported_by, description, issue_status;
	private Timestamp detected_at;
	private String resolved_by, resolution;
	private Timestamp resolved_at;

	// 알림 읽음 여부 (목록 화면용, 'N' / 'Y' / null)
	private String is_read;

	// 발주 정보 (상세 화면용)
	private String order_status, product_name, supply_name, storage_name;
	private long order_quantity, supply_id, storage_id;
	private Timestamp expected_at;

	// 관련 배송 번호 (상세 화면 이동용, 없으면 0)
	private long shipment_id;
	
	
	public long getIssue_id() {
		return issue_id;
	}
	public void setIssue_id(long issue_id) {
		this.issue_id = issue_id;
	}
	public long getPo_id() {
		return po_id;
	}
	public void setPo_id(long po_id) {
		this.po_id = po_id;
	}
	public String getIssue_type() {
		return issue_type;
	}
	public void setIssue_type(String issue_type) {
		this.issue_type = issue_type;
	}
	public String getTitle() {
		return title;
	}
	public void setTitle(String title) {
		this.title = title;
	}
	public String getReported_by() {
		return reported_by;
	}
	public void setReported_by(String reported_by) {
		this.reported_by = reported_by;
	}
	public String getDescription() {
		return description;
	}
	public void setDescription(String description) {
		this.description = description;
	}
	public String getIssue_status() {
		return issue_status;
	}
	public void setIssue_status(String issue_status) {
		this.issue_status = issue_status;
	}
	public Timestamp getDetected_at() {
		return detected_at;
	}
	public void setDetected_at(Timestamp detected_at) {
		this.detected_at = detected_at;
	}
	public String getResolved_by() {
		return resolved_by;
	}
	public void setResolved_by(String resolved_by) {
		this.resolved_by = resolved_by;
	}
	public String getResolution() {
		return resolution;
	}
	public void setResolution(String resolution) {
		this.resolution = resolution;
	}
	public Timestamp getResolved_at() {
		return resolved_at;
	}
	public void setResolved_at(Timestamp resolved_at) {
		this.resolved_at = resolved_at;
	}
	public String getIs_read() {
		return is_read;
	}
	public void setIs_read(String is_read) {
		this.is_read = is_read;
	}
	public String getOrder_status() {
		return order_status;
	}
	public void setOrder_status(String order_status) {
		this.order_status = order_status;
	}
	public String getProduct_name() {
		return product_name;
	}
	public void setProduct_name(String product_name) {
		this.product_name = product_name;
	}
	public String getSupply_name() {
		return supply_name;
	}
	public void setSupply_name(String supply_name) {
		this.supply_name = supply_name;
	}
	public String getStorage_name() {
		return storage_name;
	}
	public void setStorage_name(String storage_name) {
		this.storage_name = storage_name;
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
	public long getOrder_quantity() {
		return order_quantity;
	}
	public void setOrder_quantity(long order_quantity) {
		this.order_quantity = order_quantity;
	}
	public Timestamp getExpected_at() {
		return expected_at;
	}
	public void setExpected_at(Timestamp expected_at) {
		this.expected_at = expected_at;
	}
	public long getShipment_id() {
		return shipment_id;
	}
	public void setShipment_id(long shipment_id) {
		this.shipment_id = shipment_id;
	}
	
}