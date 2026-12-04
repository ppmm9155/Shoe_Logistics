package masterdata.bean;

import java.sql.Timestamp;

public class SupplierBean {

    private long supply_id;
    private String supply_name;
    private String address;
    private String phone;
    private String email;
    private Timestamp contract_start_at;
    private Timestamp contract_end_at;
    private String status;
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
	public String getEmail() {
		return email;
	}
	public void setEmail(String email) {
		this.email = email;
	}
	public Timestamp getContract_start_at() {
		return contract_start_at;
	}
	public void setContract_start_at(Timestamp contract_start_at) {
		this.contract_start_at = contract_start_at;
	}
	public Timestamp getContract_end_at() {
		return contract_end_at;
	}
	public void setContract_end_at(Timestamp contract_end_at) {
		this.contract_end_at = contract_end_at;
	}
	public String getStatus() {
		return status;
	}
	public void setStatus(String status) {
		this.status = status;
	}

}