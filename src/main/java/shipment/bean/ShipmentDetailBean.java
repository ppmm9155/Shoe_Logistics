package shipment.bean;

import java.sql.Timestamp;

public class ShipmentDetailBean {

	private long shipment_id;
	private String carrier_id, tracking_number, shipment_status, registered_by;
	private Timestamp created_at, shipped_at, delivered_at, last_checked_at, cancelled_at;
	private String api_status;

	private long po_id;
	private long storage_id;
	private long supply_id;
	private int order_quantity;
	private String order_status, request_user_id, request_user_name;
	private Timestamp requested_at;

	private String product_name, brand, model_code, color, sku_code;
	private double shoe_size;
	private String supply_name, storage_name;
	
	
	public long getShipment_id() {
		return shipment_id;
	}
	public void setShipment_id(long shipment_id) {
		this.shipment_id = shipment_id;
	}
	public String getCarrier_id() {
		return carrier_id;
	}
	public void setCarrier_id(String carrier_id) {
		this.carrier_id = carrier_id;
	}
	public String getTracking_number() {
		return tracking_number;
	}
	public void setTracking_number(String tracking_number) {
		this.tracking_number = tracking_number;
	}
	public String getShipment_status() {
		return shipment_status;
	}
	public void setShipment_status(String shipment_status) {
		this.shipment_status = shipment_status;
	}
	public String getRegistered_by() {
		return registered_by;
	}
	public void setRegistered_by(String registered_by) {
		this.registered_by = registered_by;
	}
	public Timestamp getCreated_at() {
		return created_at;
	}
	public void setCreated_at(Timestamp created_at) {
		this.created_at = created_at;
	}
	public Timestamp getShipped_at() {
		return shipped_at;
	}
	public void setShipped_at(Timestamp shipped_at) {
		this.shipped_at = shipped_at;
	}
	public Timestamp getDelivered_at() {
		return delivered_at;
	}
	public void setDelivered_at(Timestamp delivered_at) {
		this.delivered_at = delivered_at;
	}
	public Timestamp getLast_checked_at() {
		return last_checked_at;
	}
	public void setLast_checked_at(Timestamp last_checked_at) {
		this.last_checked_at = last_checked_at;
	}
	public String getApi_status() {
		return api_status;
	}
	public void setApi_status(String api_status) {
		this.api_status = api_status;
	}
	public Timestamp getCancelled_at() {
		return cancelled_at;
	}
	public void setCancelled_at(Timestamp cancelled_at) {
		this.cancelled_at = cancelled_at;
	}
	public long getPo_id() {
		return po_id;
	}
	public void setPo_id(long po_id) {
		this.po_id = po_id;
	}
	public int getOrder_quantity() {
		return order_quantity;
	}
	public void setOrder_quantity(int order_quantity) {
		this.order_quantity = order_quantity;
	}
	public String getOrder_status() {
		return order_status;
	}
	public void setOrder_status(String order_status) {
		this.order_status = order_status;
	}
	public String getRequest_user_id() {
		return request_user_id;
	}
	public void setRequest_user_id(String request_user_id) {
		this.request_user_id = request_user_id;
	}
	public String getRequest_user_name() {
		return request_user_name;
	}
	public void setRequest_user_name(String request_user_name) {
		this.request_user_name = request_user_name;
	}
	public Timestamp getRequested_at() {
		return requested_at;
	}
	public void setRequested_at(Timestamp requested_at) {
		this.requested_at = requested_at;
	}
	public String getProduct_name() {
		return product_name;
	}
	public void setProduct_name(String product_name) {
		this.product_name = product_name;
	}
	public String getBrand() {
		return brand;
	}
	public void setBrand(String brand) {
		this.brand = brand;
	}
	public String getModel_code() {
		return model_code;
	}
	public void setModel_code(String model_code) {
		this.model_code = model_code;
	}
	public String getColor() {
		return color;
	}
	public void setColor(String color) {
		this.color = color;
	}
	public String getSku_code() {
		return sku_code;
	}
	public void setSku_code(String sku_code) {
		this.sku_code = sku_code;
	}
	public double getShoe_size() {
		return shoe_size;
	}
	public void setShoe_size(double shoe_size) {
		this.shoe_size = shoe_size;
	}
	public long getSupply_id() {
		return supply_id;
	}
	public void setSupply_id(long supply_id) {
		this.supply_id = supply_id;
	}
	public String getSupply_name() {
		return supply_name;
	}
	public void setSupply_name(String supply_name) {
		this.supply_name = supply_name;
	}
	public long getStorage_id() {
		return storage_id;
	}
	public void setStorage_id(long storage_id) {
		this.storage_id = storage_id;
	}
	public String getStorage_name() {
		return storage_name;
	}
	public void setStorage_name(String storage_name) {
		this.storage_name = storage_name;
	}
	
	

}
