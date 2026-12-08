package inventory.bean;

import java.sql.Date;

public class ReceiptBean {
	//조회용 Bean
	private int po_id; //발주 번호
	private int storage_id; //창고 번호
	private int product_id; //상품 번호
	private int order_quantity;	 //	발주 수량
	private int order_status;	//	발주 상태 
	private int shipment_id;	//배송 번호 
	private int shipment_status;	//	배송 상태 
	private Date delivered_at;	//배송 완료 시각
	private int tracking_number;	//	운송장 번호
	
	
	public int getPo_id() {
		return po_id;
	}
	public void setPo_id(int po_id) {
		this.po_id = po_id;
	}
	public int getStorage_id() {
		return storage_id;
	}
	public void setStorage_id(int storage_id) {
		this.storage_id = storage_id;
	}
	public int getProduct_id() {
		return product_id;
	}
	public void setProduct_id(int product_id) {
		this.product_id = product_id;
	}
	public int getOrder_quantity() {
		return order_quantity;
	}
	public void setOrder_quantity(int order_quantity) {
		this.order_quantity = order_quantity;
	}
	public int getOrder_status() {
		return order_status;
	}
	public void setOrder_status(int order_status) {
		this.order_status = order_status;
	}
	public int getShipment_id() {
		return shipment_id;
	}
	public void setShipment_id(int shipment_id) {
		this.shipment_id = shipment_id;
	}
	public int getShipment_status() {
		return shipment_status;
	}
	public void setShipment_status(int shipment_status) {
		this.shipment_status = shipment_status;
	}
	public Date getDelivered_at() {
		return delivered_at;
	}
	public void setDelivered_at(Date delivered_at) {
		this.delivered_at = delivered_at;
	}
	public int getTracking_number() {
		return tracking_number;
	}
	public void setTracking_number(int tracking_number) {
		this.tracking_number = tracking_number;
	}
	
	
	
	
	
}
