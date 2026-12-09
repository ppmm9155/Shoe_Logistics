package shipment.bean;

import java.sql.Timestamp;

public class ShipmentBean {

    private long shipment_id;
    private long po_id;
    private String carrier_id;
    private String tracking_number;
    private String shipment_status;
    private String registered_by;
    private Timestamp created_at;
    private Timestamp shipped_at;
    private Timestamp delivered_at;
    private Timestamp last_checked_at;
    private String api_status;
    private Timestamp cancelled_at;
    
    
	public long getShipment_id() {
		return shipment_id;
	}
	public void setShipment_id(long shipment_id) {
		this.shipment_id = shipment_id;
	}
	public long getPo_id() {
		return po_id;
	}
	public void setPo_id(long po_id) {
		this.po_id = po_id;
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

}