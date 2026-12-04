package user.bean;

import java.sql.Timestamp;

public class UserBean {
	private String user_id;
	private String user_pw;
	private int permission;
	private String status;
	private Timestamp created_at;
	private Timestamp last_login_at;
	public String getUser_id() {
		return user_id;
	}
	public void setUser_id(String user_id) {
		this.user_id = user_id;
	}
	public String getUser_pw() {
		return user_pw;
	}
	public void setUser_pw(String user_pw) {
		this.user_pw = user_pw;
	}
	public int getPermission() {
		return permission;
	}
	public void setPermission(int permission) {
		this.permission = permission;
	}
	public String getStatus() {
		return status;
	}
	public void setStatus(String status) {
		this.status = status;
	}
	public Timestamp getCreated_at() {
		return created_at;
	}
	public void setCreated_at(Timestamp created_at) {
		this.created_at = created_at;
	}
	public Timestamp getLast_login_at() {
		return last_login_at;
	}
	public void setLast_login_at(Timestamp last_login_at) {
		this.last_login_at = last_login_at;
	}

	
}
