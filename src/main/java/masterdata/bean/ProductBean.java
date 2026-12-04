package masterdata.bean;

public class ProductBean {

    private long product_id;
    private long supply_id;
    private String product_name;
    private String brand;
    private String model_code;
    private double shoe_size;
    private String color;
    private String sku_code;
    private Long supply_price;
    private String description;
    private String status;
	public long getProduct_id() {
		return product_id;
	}
	public void setProduct_id(long product_id) {
		this.product_id = product_id;
	}
	public long getSupply_id() {
		return supply_id;
	}
	public void setSupply_id(long supply_id) {
		this.supply_id = supply_id;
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
	public double getShoe_size() {
		return shoe_size;
	}
	public void setShoe_size(double shoe_size) {
		this.shoe_size = shoe_size;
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
	public Long getSupply_price() {
		return supply_price;
	}
	public void setSupply_price(Long supply_price) {
		this.supply_price = supply_price;
	}
	public String getDescription() {
		return description;
	}
	public void setDescription(String description) {
		this.description = description;
	}
	public String getStatus() {
		return status;
	}
	public void setStatus(String status) {
		this.status = status;
	}

}