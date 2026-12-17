package inventory.bean;

import java.sql.Timestamp;

public class InventoryBean {
	
    private long storage_id;
    private long product_id;
    private long quantity;
    private long safety_stock;
    private Timestamp updated_at;
    
    //화면 출력용 Bean
    private String product_name;
    private String storage_name;
    
    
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
	public long getQuantity() {
		return quantity;
	}
	public void setQuantity(long quantity) {
		this.quantity = quantity;
	}
	public long getSafety_stock() {
		return safety_stock;
	}
	public void setSafety_stock(long safety_stock) {
		this.safety_stock = safety_stock;
	}
	public Timestamp getUpdated_at() {
		return updated_at;
	}
	public void setUpdated_at(Timestamp updated_at) {
		this.updated_at = updated_at;
	}

}