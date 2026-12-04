package masterdata.bean;

public class StorageBean {

    private long storage_id;
    private String storage_name;
    private String address;
    private String phone;
    private String status;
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
	public String getAddress() {
		return address;
	}
	public void setAddress(String address) {
		this.address = address;
	}
	public String getPhone() {
		return phone;
	}
	public void setPhone(String phone) {
		this.phone = phone;
	}
	public String getStatus() {
		return status;
	}
	public void setStatus(String status) {
		this.status = status;
	}

}