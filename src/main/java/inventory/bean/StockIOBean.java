package inventory.bean;

import java.sql.Timestamp;

public class StockIOBean {

    private long io_id;
    private long storage_id;
    private long product_id;
    private Long po_id;
    private String user_id;
    private String io_type;
    private long quantity;
    private String destination;
    private String reason;
    private Timestamp created_at;
    
    //물류이력에 쓰일 조회용 Bean
    private String storage_name;
    private String product_name;
    
	public String getStorage_name() {
		return storage_name;
	}
	public void setStorage_name(String storage_name) {
		this.storage_name = storage_name;
	}
	public String getProduct_name() {
		return product_name;
	}
	public void setProduct_name(String product_name) {
		this.product_name = product_name;
	}
	public long getIo_id() {
		return io_id;
	}
	public void setIo_id(long io_id) {
		this.io_id = io_id;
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
	public Long getPo_id() {
		return po_id;
	}
	public void setPo_id(Long po_id) {
		this.po_id = po_id;
	}
	public String getUser_id() {
		return user_id;
	}
	public void setUser_id(String user_id) {
		this.user_id = user_id;
	}
	public String getIo_type() {
		return io_type;
	}
	public void setIo_type(String io_type) {
		this.io_type = io_type;
	}
	public long getQuantity() {
		return quantity;
	}
	public void setQuantity(long quantity) {
		this.quantity = quantity;
	}
	public String getDestination() {
		return destination;
	}
	public void setDestination(String destination) {
		this.destination = destination;
	}
	public String getReason() {
		return reason;
	}
	public void setReason(String reason) {
		this.reason = reason;
	}
	public Timestamp getCreated_at() {
		return created_at;
	}
	public void setCreated_at(Timestamp created_at) {
		this.created_at = created_at;
	}

}