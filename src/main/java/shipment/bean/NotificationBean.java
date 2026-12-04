package shipment.bean;

import java.sql.Timestamp;

public class NotificationBean {

    private long notification_id;
    private String user_id;
    private long issue_id;
    private String message;
    private String is_read;
    private Timestamp created_at;
    private Timestamp read_at;
	public long getNotification_id() {
		return notification_id;
	}
	public void setNotification_id(long notification_id) {
		this.notification_id = notification_id;
	}
	public String getUser_id() {
		return user_id;
	}
	public void setUser_id(String user_id) {
		this.user_id = user_id;
	}
	public long getIssue_id() {
		return issue_id;
	}
	public void setIssue_id(long issue_id) {
		this.issue_id = issue_id;
	}
	public String getMessage() {
		return message;
	}
	public void setMessage(String message) {
		this.message = message;
	}
	public String getIs_read() {
		return is_read;
	}
	public void setIs_read(String is_read) {
		this.is_read = is_read;
	}
	public Timestamp getCreated_at() {
		return created_at;
	}
	public void setCreated_at(Timestamp created_at) {
		this.created_at = created_at;
	}
	public Timestamp getRead_at() {
		return read_at;
	}
	public void setRead_at(Timestamp read_at) {
		this.read_at = read_at;
	}

}