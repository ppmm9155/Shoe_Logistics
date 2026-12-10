package inventory.bean;

import java.sql.Timestamp;

public class ReceiptBean {
	// 조회용 Bean

	// 발주 정보 (purchase_orders)
	private long po_id;
	private long storage_id;
	private long product_id;
	private long order_quantity;
	private String order_status;

	// 배송 정보 (shipments)
	private long shipment_id;
	private String shipment_status;
	private String tracking_number;
	private Timestamp delivered_at;

	// 상품 정보 (products)
	private String product_name;

	// 창고 정보 (storage)
	private String storage_name;

	public long getPo_id() {
		return po_id;
	}

	public void setPo_id(long po_id) {
		this.po_id = po_id;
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

	public String getOrder_status() {
		return order_status;
	}

	public void setOrder_status(String order_status) {
		this.order_status = order_status;
	}

	public long getShipment_id() {
		return shipment_id;
	}

	public void setShipment_id(long shipment_id) {
		this.shipment_id = shipment_id;
	}

	public String getShipment_status() {
		return shipment_status;
	}

	public void setShipment_status(String shipment_status) {
		this.shipment_status = shipment_status;
	}

	public String getTracking_number() {
		return tracking_number;
	}

	public void setTracking_number(String tracking_number) {
		this.tracking_number = tracking_number;
	}

	public Timestamp getDelivered_at() {
		return delivered_at;
	}

	public void setDelivered_at(Timestamp delivered_at) {
		this.delivered_at = delivered_at;
	}

	public String getProduct_name() {
		return product_name;
	}

	public void setProduct_name(String product_name) {
		this.product_name = product_name;
	}

	public String getStorage_name() {
		return storage_name;
	}

	public void setStorage_name(String storage_name) {
		this.storage_name = storage_name;
	}
	
	
	
}
